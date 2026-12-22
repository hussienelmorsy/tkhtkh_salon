// طبقة السحابة: Firebase Auth + Firestore.
// لو مفيش إعدادات مشروع (firebase_options.dart فاضي) البرنامج بيشتغل محلي زي الأول،
// فأي جهاز من غير نت أو من غير مشروع بيفضل شغال.
import 'dart:async';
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

  /// الدخول: كل موظف ليه رمز (owner / cashier / b1 ...) ورقم سري.
  /// الحساب الحقيقي في Firebase Auth، والدور بيتقرأ من staff/{uid} اللي المالك بيكتبه.
  Future<Map<String, dynamic>?> signIn(String code, String pin) async {
    final email = '${code.trim().toLowerCase()}@tkhtkh.salon';
    final cred = await auth.signInWithEmailAndPassword(
      email: email, password: '$pin$_passwordSalt');
    final doc = await db.collection('staff').doc(cred.user!.uid).get();
    final data = doc.data();
    if (data == null) {
      await auth.signOut();
      throw 'الحساب موجود بس من غير دور. اطلب من المالك يظبط الصلاحيات.';
    }
    return {...data, 'uid': cred.user!.uid};
  }

  /// إنشاء حساب موظف (المالك بيعملها مرة واحدة لكل واحد).
  /// إنشاء الحساب بيسجل دخول بالحساب الجديد، فبنرجع ندخل المالك تاني بعدها.
  Future<String> createStaffAccount({
    required String code,
    required String pin,
    required String name,
    required String role,
    String? barberId,
  }) async {
    final email = '${code.trim().toLowerCase()}@tkhtkh.salon';
    final cred = await auth.createUserWithEmailAndPassword(
      email: email, password: '$pin$_passwordSalt');
    final newUid = cred.user!.uid;
    await db.collection('staff').doc(newUid).set({
      'name': name, 'role': role, 'code': code.trim().toLowerCase(),
      if (barberId != null) 'barberId': barberId,
      'active': true,
      'at': FieldValue.serverTimestamp(),
    });
    return newUid;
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
    for (final col in snapshot.keys) {
      final docs = snapshot[col]!;
      for (final e in docs.entries) {
        final key = '$col/${e.key}';
        final json = encode(e.value);
        if (hash[key] == json) continue;
        batch.set(db.collection(col).doc(e.key), e.value, SetOptions(merge: false));
        hash[key] = json;
        ops++;
      }
      final prefix = '$col/';
      final removed = hash.keys.where((k) => k.startsWith(prefix) && !docs.containsKey(k.substring(prefix.length))).toList();
      for (final k in removed) {
        batch.delete(db.collection(col).doc(k.substring(prefix.length)));
        hash.remove(k);
        ops++;
      }
    }
    if (ops > 0) await batch.commit();
  }

  static String encode(Map<String, dynamic> m) {
    final keys = m.keys.toList()..sort();
    return keys.map((k) => '$k=${m[k]}').join('&');
  }

  /// كل حسابات الفريق (للمالك).
  Stream<List<Map<String, dynamic>>> watchStaff() => db
      .collection('staff')
      .snapshots()
      .map((s) => s.docs.map((d) => {...d.data(), 'uid': d.id}).toList());

  Future<int> staffCount() async => (await db.collection('staff').limit(1).get()).docs.length;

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
