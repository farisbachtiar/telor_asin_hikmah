import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../home/controllers/home_controller.dart';

class EditProfileController extends GetxController {
  final namaController = TextEditingController();
  final teleponController = TextEditingController();
  final emailController = TextEditingController();
  final alamatController = TextEditingController();

  final HomeController homeController = Get.find<HomeController>();

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    // MEMUAT DATA ASLI PENDAFTARAN DARI HOME CONTROLLER YANG DISINKRONKAN DARI FIRESTORE
    namaController.text = homeController.userName.value;
    emailController.text = homeController.userEmail.value;
    teleponController.text = homeController.userPhone.value; // Nomor HP asli pendaftaran muncul!
    alamatController.text = homeController.userAddress.value; // Alamat kosong bawaan untuk user baru!
  }

  void changeProfilePhoto() {
    Get.snackbar(
      'Foto Profil',
      'Silakan ubah foto profil langsung dari tombol edit lingkaran di halaman profil utama Anda.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // MENYIMPAN PERUBAHAN SECARA NYATA LANGSUNG MEMPERBARUI DOKUMEN USER DI FIRESTORE
  void saveChanges() async {
    String namaBaru = namaController.text.trim();
    String teleponBaru = teleponController.text.trim();
    String alamatBaru = alamatController.text.trim();

    if (namaBaru.isEmpty || teleponBaru.isEmpty) {
      Get.snackbar(
        'Gagal Menyimpan',
        'Nama Lengkap dan Nomor Telepon wajib diisi.',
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
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // UPDATE DOKUMEN USER DI CLOUD FIRESTORE SECARA NYATA
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'name': namaBaru,
          'phone': teleponBaru,
          'address': alamatBaru, // Menyimpan alamat utama baru di database
        });
      }

      Get.back(); // Tutup loading
      Get.back(); // Kembali ke halaman sebelumnya

      Get.snackbar(
        'Pemberitahuan',
        'Data diri Anda berhasil diperbarui',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.back(); // Tutup loading
      Get.snackbar(
        'Gagal Menyimpan',
        'Gagal memperbarui data ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    namaController.dispose();
    teleponController.dispose();
    emailController.dispose();
    alamatController.dispose();
    super.onClose();
  }
}