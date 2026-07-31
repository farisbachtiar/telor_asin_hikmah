import 'dart:async'; // Impor Timer untuk Timeout
import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart'; // Impor Google Sign-In
import 'package:telor_asin_hikmah/app/data/auth_provider.dart';
import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var isPasswordObscured = true.obs;

  void togglePasswordVisibility() {
    isPasswordObscured.value = !isPasswordObscured.value;
  }

  // LOGIN MENGGUNAKAN EMAIL & PASSWORD NYATA
  void login() async {
    String email = emailController.text.trim();
    String password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Gagal',
        'Email dan password tidak boleh kosong',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 15));

      Get.back(); // Tutup loading

      final authProvider = Get.find<AuthProvider>();

      Get.snackbar(
        'Login Berhasil',
        'Selamat datang kembali!',
        snackPosition: SnackPosition.BOTTOM,
      );

      if (authProvider.isAdmin) {
        Get.offAllNamed(Routes.ADMIN_PRODUCT);
      } else {
        Get.offAllNamed(Routes.HOME);
      }

    } on FirebaseAuthException catch (e) {
      Get.back(); // Tutup loading

      String errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      if (e.code == 'user-not-found') {
        errorMessage = 'Akun belum terdaftar. Silakan daftar terlebih dahulu.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Kata sandi salah. Silakan periksa kembali.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Format alamat email tidak valid.';
      } else if (e.code == 'invalid-credential') {
        errorMessage = 'Email atau Kata Sandi yang Anda masukkan salah.';
      }

      Get.snackbar(
        'Login Gagal',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } catch (e) {
      Get.back(); // Tutup loading

      String errorMessage = 'Terjadi kesalahan eksternal: ${e.toString()}';
      if (e is TimeoutException) {
        errorMessage = 'Koneksi terputus atau server lambat. Silakan periksa jaringan internet HP Anda.';
      }

      Get.snackbar(
        'Login Gagal',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    }
  }

  // MASUK MENGGUNAKAN GOOGLE SIGN-IN SECARA NYATA & AUTO-REGISTER DI CLOUD
  void loginWithGoogle() async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      
      // Mengatasi error: serverClientId must be provided on Android
      await googleSignIn.initialize(
        serverClientId: '316255919431-mdpkrgcobqc9elrpf1hsp1o217bc2u7p.apps.googleusercontent.com',
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.authenticate();

      // Menangani kondisi jika user membatalkan proses pemilihan akun Google
      if (googleUser == null) {
        Get.back(); // Tutup loading dialog
        return;
      }

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      // Validasi idToken jika seandainya bernilai null
      if (idToken == null) {
        Get.back();
        Get.snackbar(
          'Login Google Gagal',
          'Gagal mendapatkan ID Token dari Google.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
        return;
      }

      // Pada google_sign_in v7.x, kita hanya memerlukan idToken untuk masuk ke Firebase
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      User? user = userCredential.user;

      if (user != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'name': user.displayName ?? 'Pengguna Google',
            'email': user.email ?? '',
            'phone': user.phoneNumber ?? '',
            'address': '',
          });
        }
      }

      Get.back(); // Tutup loading

      final authProvider = Get.find<AuthProvider>();

      Get.snackbar(
        'Login Berhasil',
        'Selamat datang, ${user?.displayName ?? 'Pengguna Google'}!',
        snackPosition: SnackPosition.BOTTOM,
      );

      if (authProvider.isAdmin) {
        Get.offAllNamed(Routes.ADMIN_PRODUCT);
      } else {
        Get.offAllNamed(Routes.HOME);
      }

    } on GoogleSignInException catch (e) {
      Get.back(); // Tutup loading
      if (e.code != GoogleSignInExceptionCode.canceled) {
        Get.snackbar(
          'Login Google Gagal',
          'Gagal mengautentikasi akun Google: ${e.description ?? e.code}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      }
    } catch (e) {
      Get.back(); // Tutup loading
      Get.snackbar(
        'Login Google Gagal',
        'Gagal mengautentikasi akun Google: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}