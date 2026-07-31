import 'package:firebase_auth/firebase_auth.dart'; // Impor Firebase Auth
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart'; // Impor GetStorage

class AuthProvider extends GetxController {
  final _box = GetStorage();

  // PERBAIKAN: Diubah menjadi selalu 'false' agar setiap kali aplikasi di-run/di-restart,
  // aplikasi akan selalu memulai dari halaman Onboarding terlebih dahulu untuk kebutuhan tes/demo Anda.
  bool get hasCompletedOnboarding => false;

  // Fungsi untuk menyimpan status bahwa Onboarding telah diselesaikan
  void completeOnboarding() {
    _box.write('hasCompletedOnboarding', true);
  }

  // Memeriksa apakah pengguna saat ini sedang login secara nyata di Firebase
  bool get isLoggedIn => FirebaseAuth.instance.currentUser != null;

  // Menentukan Akun Admin (Hanya Email admin@gmail.com)
  bool get isAdmin {
    final user = FirebaseAuth.instance.currentUser;
    
    // Hanya mengizinkan email admin@gmail.com untuk masuk ke panel admin
    return user != null && user.email == 'admin@gmail.com';
  }
}