import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Kullanıcı durumunu dinle
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Mevcut kullanıcı
  User? get currentUser => _auth.currentUser;

  // Email ile kayıt ol
  Future<UserCredential?> signUpWithEmail(String email, String password) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Kullanıcı bilgilerini Firestore'a kaydet
      try {
        await _firestore.collection('users').doc(result.user!.uid).set({
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
        print('Kullanıcı Firestore\'a kaydedildi: ${result.user!.uid}');
      } catch (firestoreError) {
        print('Firestore kayıt hatası: $firestoreError');
        // Firestore hatası olsa bile kullanıcı oluşturuldu, devam et
      }
      
      return result;
    } catch (e) {
      print('Kayıt hatası: $e');
      return null;
    }
  }

  // Email ile giriş yap
  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Son giriş zamanını güncelle veya kullanıcı dokümanı oluştur
      try {
        await _firestore.collection('users').doc(result.user!.uid).update({
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
        print('Son giriş zamanı güncellendi: ${result.user!.uid}');
      } catch (updateError) {
        // Doküman yoksa oluştur
        print('Doküman bulunamadı, oluşturuluyor: $updateError');
        await _firestore.collection('users').doc(result.user!.uid).set({
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
        print('Kullanıcı dokümanı oluşturuldu: ${result.user!.uid}');
      }
      
      return result;
    } catch (e) {
      print('Giriş hatası: $e');
      return null;
    }
  }

  // Çıkış yap
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Şifre sıfırlama
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Kullanıcı sil
  Future<void> deleteUser() async {
    final user = _auth.currentUser;
    if (user != null) {
      // Firestore'dan kullanıcı verilerini sil
      await _firestore.collection('users').doc(user.uid).delete();
      
      // Kullanıcıyı sil
      await user.delete();
    }
  }
}
