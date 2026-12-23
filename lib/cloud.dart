// طبقة السحابة: Firebase Auth + Firestore.
// لو مفيش إعدادات مشروع (firebase_options.dart فاضي) البرنامج بيشتغل محلي زي الأول،
// فأي جهاز من غير نت أو من غير مشروع بيفضل شغال.
import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

const _passwordSalt = 'tkhtkh';

/// أسماء المجموعات في قاعدة البيانات.
const cloudCollections = [
  'services', 'barbers', 'customers', 'invoices', 'bookings', 'advances',
  'settlements', 'expenses', 'stock', 'stockMoves', 'equipment', 'messages',
  'tickets',
];

class Cloud {
  final FirebaseFirestore db;
  final FirebaseAuth auth;
  Cloud._(this.db, this.auth);

  static bool get configured => FirebaseOptionsHolder.current != null;

  static Future<Cloud?> init() async {
    final opts = FirebaseOptionsHolder.current;
    if (opts == null) return null;
    await Firebase.initializeApp(options: opts);
    final db = FirebaseFirestore.instance;
    // كاش محلي: الكاشير بيكمل شغل من غير نت، والكتابة بتتبعت لما النت يرجع.
    try {
      db.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (_) {
      // المتصفح ممكن يرفض الكاش لو التخزين مقفول؛ الشغل بيكمل عادي.
    }
    return Cloud._(db, FirebaseAuth.instance);
  }

  String get uid => auth.currentUser?.uid ?? '';

  /// الدخول: إيميل وباسورد، أو (للحسابات القديمة) كود ورقم سري.
  /// الحساب الحقيقي في Firebase Auth، والدور بيتقرأ من staff/{uid}.
  Future<Map<String, dynamic>?> signIn(String id, String secret) async {
    final raw = id.trim();
    final isEmail = raw.contains('@');
    final email = isEmail ? raw.toLowerCase() : '${raw.toLowerCase()}@tkhtkh.salon';
    final password = isEmail ? secret : '$secret$_passwordSalt';
    final cred = await auth.signInWithEmailAndPassword(
      email: email, password: password);
    final doc = await db.collection('staff').doc(cred.user!.uid).get();
    final data = doc.data();
    if (data == null) {
      await auth.signOut();
      throw 'الحساب موجود بس من غير دور. اطلب من المدير يبعتلك دعوة.';
    }
    if (data['active'] == false) {
      await auth.signOut();
      throw 'الحساب ده متوقف. كلم المدير.';
    }
    return {...data, 'uid': cred.user!.uid};
  }

  /// المدير بيعمل دعوة لإيميل: الدور والاسم والحلاق (لو حلاق) بيتحددوا هنا.
  /// بيرجع كود الدعوة اللي المدير يبعته للموظف.
  Future<String> createInvite({
    required String email,
    required String name,
    required String role,
    String? barberId,
  }) async {
    final code = _inviteCode();
    await db.collection('staffInvites').doc(code).set({
      'email': email.trim().toLowerCase(),
      'name': name.trim(),
      'role': role,
      'barberId': barberId ?? '',
      'used': false,
      'at': FieldValue.serverTimestamp(),
      'by': uid,
    });
    return code;
  }

  /// الموظف المدعو: بيعمل حسابه بنفسه بكود الدعوة وإيميله وباسورد من عنده.
  /// الدعوة مربوطة بالإيميل، فمحدش غير صاحب الإيميل يقدر يستخدمها.
  Future<void> acceptInvite({
    required String code,
    required String email,
    required String password,
  }) async {
    final inviteCode = code.trim().toLowerCase();
    final mail = email.trim().toLowerCase();
    UserCredential cred;
    try {
      cred = await auth.createUserWithEmailAndPassword(
          email: mail, password: password);
    } catch (e) {
      rethrow;
    }
    final newUid = cred.user!.uid;
    try {
      final snap = await db.collection('staffInvites').doc(inviteCode).get();
      final d = snap.data();
      if (d == null) throw 'الدعوة مش موجودة. اتأكد من الكود.';
      if (d['used'] == true) throw 'الدعوة دي اتستخدمت قبل كده.';
      if ((d['email'] as String? ?? '') != mail) {
        throw 'الدعوة مش متسجلة على الإيميل ده.';
      }
      final role = d['role'] as String? ?? 'worker';
      final barberId = d['barberId'] as String? ?? '';
      final batch = db.batch();
      batch.set(db.collection('staff').doc(newUid), {
        'name': d['name'] ?? mail,
        'role': role,
        'email': mail,
        'invite': inviteCode,
        if (barberId.isNotEmpty) 'barberId': barberId,
        'active': true,
        'at': FieldValue.serverTimestamp(),
      });
      batch.update(db.collection('staffInvites').doc(inviteCode), {'used': true});
      await batch.commit();
    } catch (e) {
      // الحساب اتعمل بس مفيش دور: بنقفل الجلسة عشان ما يفضلش حساب معلق.
      try {
        await auth.signOut();
      } catch (_) {}
      rethrow;
    }
  }

  String _inviteCode() {
    const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    final r = Random.secure();
    return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
  }

  /// أول تشغيل على قاعدة فاضية: حساب المالك وإعداد الصالون في نفس الطلب.
  /// القواعد بتشترط الاتنين مع بعض عشان باب «أول مالك» يتقفل في نفس اللحظة.
  Future<String> createFirstOwner({
    required String email,
    required String password,
    required String name,
    required Map<String, dynamic> shopConfig,
  }) async {
    final mail = email.trim().toLowerCase();
    final cred = await auth.createUserWithEmailAndPassword(
      email: mail, password: password);
    final uid = cred.user!.uid;
    final batch = db.batch();
    batch.set(db.collection('staff').doc(uid), {
      'name': name, 'role': 'owner', 'email': mail,
      'active': true, 'at': FieldValue.serverTimestamp(),
    });
    batch.set(db.collection('shop').doc('config'), shopConfig, SetOptions(merge: true));
    await batch.commit();
    return uid;
  }

  Future<void> signOut() => auth.signOut();

  /// متابعة مجموعة لحظيًا. أي تغيير من أي جهاز بيوصل هنا في أقل من ثانية.
  /// الحلاق بيسمع فواتيره هو بس (القواعد بتمنع غير كده)، فبنفلتر من الأول.
  Stream<List<Map<String, dynamic>>> watch(String col, {String? barberId}) {
    Query<Map<String, dynamic>> q = db.collection(col);
    if (barberId != null && barberId.isNotEmpty) {
      if (col == 'invoices') {
        q = q.where('barberIds', arrayContains: barberId);
      } else if (col == 'advances' || col == 'settlements') {
        q = q.where('barberId', isEqualTo: barberId);
      } else if (col == 'tickets') {
        q = q.where('barberId', isEqualTo: barberId);
      }
    }
    return q.snapshots().map((s) => s.docs.map((d) => {...d.data(), 'id': d.id}).toList());
  }

  /// كتابة الفروق بس: المستندات اللي اتغيرت بتتكتب، اللي اتشالت بتتمسح.
  Future<void> push(Map<String, Map<String, Map<String, dynamic>>> snapshot,
      Map<String, String> hash) async {
    final batch = db.batch();
    var ops = 0;
    final written = <String, String>{};
    final removedKeys = <String>[];
    for (final col in snapshot.keys) {
      final docs = snapshot[col]!;
      for (final e in docs.entries) {
        final key = '$col/${e.key}';
        final json = encode(e.value);
        if (hash[key] == json) continue;
        batch.set(db.collection(col).doc(e.key), e.value, SetOptions(merge: false));
        written[key] = json;
        ops++;
      }
      final prefix = '$col/';
      final removed = hash.keys.where((k) => k.startsWith(prefix) && !docs.containsKey(k.substring(prefix.length))).toList();
      for (final k in removed) {
        batch.delete(db.collection(col).doc(k.substring(prefix.length)));
        removedKeys.add(k);
        ops++;
      }
    }
    if (ops == 0) return;
    await batch.commit();
    // بعد ما الطلب ينجح بس بنعلّم المستندات إنها اتبعتت. لو الـ batch اترفض
    // (صلاحية أو نت) المحاولة الجاية بتحاول تاني بدل ما الشغل يضيع في صمت.
    hash.addAll(written);
    for (final k in removedKeys) {
      hash.remove(k);
    }
  }

  static String encode(Map<String, dynamic> m) {
    final keys = m.keys.toList()..sort();
    return keys.map((k) => '$k=${m[k]}').join('&');
  }

  /// الدعوات (للمدير): عشان يشوف اللي لسه مستني والكود بتاعه.
  Stream<List<Map<String, dynamic>>> watchInvites() => db
      .collection('staffInvites')
      .snapshots()
      .map((s) => s.docs.map((d) => {...d.data(), 'id': d.id}).toList());

  /// كل حسابات الفريق (للمدير).
  Stream<List<Map<String, dynamic>>> watchStaff() => db
      .collection('staff')
      .snapshots()
      .map((s) => s.docs.map((d) => {...d.data(), 'uid': d.id}).toList());

  /// هل القاعدة اتظبطت قبل كده؟ (شاشة الدخول بتعرف منها أول تشغيل ولا لأ.)
  Future<bool> shopExists() async =>
      (await db.collection('shop').doc('config').get()).exists;

  /// إعدادات الصالون المشتركة (سقف الخصم، المواعيد، الأسبوع...).
  Stream<Map<String, dynamic>?> watchShopConfig() => db
      .collection('shop').doc('config').snapshots()
      .map((d) => d.data());

  Future<void> saveShopConfig(Map<String, dynamic> data) =>
      db.collection('shop').doc('config').set(data, SetOptions(merge: true));

  /// علامة «التذكرة اتحصّلت» بتتكتب في ترانزاكشن،
  /// فلو جهازين حاولوا يحصّلوا نفس التذكرة واحد بس بينجح.
  Future<bool> claimTicket(String ticketId, String invoiceId) async {
    final ref = db.collection('tickets').doc(ticketId);
    try {
      return await db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final d = snap.data();
        if (d == null) return false;
        if ((d['status'] as String? ?? 'open') != 'open') return false;
        tx.update(ref, {
          'status': 'charged',
          'invoiceId': invoiceId,
          'chargedAt': FieldValue.serverTimestamp(),
          'chargedBy': uid,
        });
        return true;
      });
    } catch (_) {
      return false;
    }
  }
}
