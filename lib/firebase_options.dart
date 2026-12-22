import 'package:firebase_core/firebase_core.dart';

/// إعدادات مشروع Firebase بتتكتب هنا بعد إنشاء المشروع.
/// وهي مش أسرار: المفتاح ده بيفضل في التطبيق وبيتحمى بقواعد الوصول على السيرفر.
class FirebaseOptionsHolder {
  static const FirebaseOptions? current = FirebaseOptions(
    apiKey: 'AIzaSyCjpDEptU8D3qflNjaMwEBHi9KDNzAU8TM',
    appId: '1:75314808314:android:c61516d2bfe2c84aaa5043',
    messagingSenderId: '75314808314',
    projectId: 'tkhtkh',
    storageBucket: 'tkhtkh.firebasestorage.app',
  );
}
