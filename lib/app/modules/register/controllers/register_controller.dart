import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart'; // Impor Google Sign-In
import '../../../routes/app_pages.dart';

class RegisterController extends GetxController {
  final namaController = TextEditingController();
  final teleponController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  var isPasswordObscured = true.obs;
  var isConfirmPasswordObscured = true.obs;

  void togglePasswordVisibility() {
    isPasswordObscured.value = !isPasswordObscured.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordObscured.value = !isConfirmPasswordObscured.value;
  }

  void register() async {
    String nama = namaController.text.trim();
    String telepon = teleponController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text;
    String confirmPassword = confirmPasswordController.text;

    if (nama.isEmpty || telepon.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      Get.snackbar(
        'Validasi Gagal',
        'Semua kolom input wajib diisi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar(
        'Validasi Gagal',
        'Kata sandi dan konfirmasi kata sandi tidak cocok',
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
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 15));

      await userCredential.user?.updateDisplayName(nama).timeout(const Duration(seconds: 5));

      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'name': nama,
        'phone': telepon,
        'email': email,
        'address': '',
      }).timeout(const Duration(seconds: 10));

      Get.back(); // Tutup loading

      Get.snackbar(
        'Pendaftaran Berhasil',
        'Selamat bergabung, $nama!',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.offAllNamed(Routes.HOME);

    } on FirebaseAuthException catch (e) {
      Get.back(); // Tutup loading

      String errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      if (e.code == 'weak-password') {
        errorMessage = 'Kata sandi terlalu lemah. Minimal 6 karakter.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Alamat email sudah terdaftar digunakan akun lain.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Format alamat email tidak valid.';
      }

      Get.snackbar(
        'Pendaftaran Gagal',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } catch (e) {
      Get.back(); // Tutup loading
      Get.snackbar(
        'Pendaftaran Gagal',
        'Terjadi kesalahan eksternal: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    }
  }

  // MENDAFTAR/LOGIN MENGGUNAKAN AKUN GOOGLE SECARA NYATA
  void registerWithGoogle() async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize();

      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final authorization = await googleUser.authorizationClient
          .authorizationForScopes(['email', 'profile']);

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: authorization?.accessToken,
        idToken: googleAuth.idToken,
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

      Get.snackbar(
        'Pendaftaran Berhasil',
        'Selamat bergabung, ${user?.displayName ?? 'Pengguna Google'}!',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.offAllNamed(Routes.HOME);

    } on GoogleSignInException catch (e) {
      Get.back();
      if (e.code != GoogleSignInExceptionCode.canceled) {
        Get.snackbar(
          'Pendaftaran Google Gagal',
          'Gagal mengautentikasi akun Google: ${e.description ?? e.code}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      }
    } catch (e) {
      Get.back();
      Get.snackbar(
        'Pendaftaran Google Gagal',
        'Gagal mengautentikasi akun Google: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    }
  }

  @override
  void onClose() {
    namaController.dispose();
    teleponController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}