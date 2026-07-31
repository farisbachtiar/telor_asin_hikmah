import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_storage/firebase_storage.dart'; // Impor Firebase Storage
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../home/controllers/home_controller.dart';

class EditProductController extends GetxController {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  
  // Tiga buah controller stok kustom paket
  final stock6Controller = TextEditingController();
  final stock10Controller = TextEditingController();
  final stock15Controller = TextEditingController();

  // Controller harga paket
  final price6Controller = TextEditingController();
  final price10Controller = TextEditingController();
  final price15Controller = TextEditingController();

  var selectedImagePath = ''.obs;

  late int productIndex;
  String? productId; // Menyimpan ID dokumen dari Firestore

  final HomeController homeController = Get.find<HomeController>();
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is int) {
      productIndex = Get.arguments as int;
      final product = homeController.products[productIndex];

      productId = product['id']; // Ambil ID unik dokumen Firestore dari produk aktif
      nameController.text = product['name'] ?? '';
      descController.text = product['desc'] ?? '';
      selectedImagePath.value = product['imageUrl'] ?? '';
      
      // Memuat nilai stok dari masing-masing paket ke form input
      stock6Controller.text = product['stock_6'] ?? '10';
      stock10Controller.text = product['stock_10'] ?? '5';
      stock15Controller.text = product['stock_15'] ?? '2';

      // Memuat nilai harga dari masing-masing paket ke form input secara dinamis
      if (productIndex == 0) {
        price6Controller.text = '24000';
        price10Controller.text = '38000';
        price15Controller.text = '55000';
      } else if (productIndex == 1) {
        price6Controller.text = '26000';
        price10Controller.text = '40000';
        price15Controller.text = '60000';
      } else if (productIndex == 2) {
        price6Controller.text = '28000';
        price10Controller.text = '42000';
        price15Controller.text = '65000'; // Memperbaiki typo pemanggilan kontroler
      } else {
        price6Controller.text = '27000';
        price10Controller.text = '41000';
        price15Controller.text = '62000';
      }
    }
  }

  void changeProductPhoto() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ubah Foto Produk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F3D69))),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFF0F3D69)),
              title: const Text('Ambil dari Kamera', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              onTap: () => _pickImage(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF0F3D69)),
              title: const Text('Pilih dari Galeri', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              onTap: () => _pickImage(ImageSource.gallery),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source, maxWidth: 500, maxHeight: 500, imageQuality: 80);
      if (image != null) {
        selectedImagePath.value = image.path;
        Get.back();
      }
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Gagal mengakses foto: ${e.toString()}');
    }
  }

  // Mengunggah file lokal ke Firebase Storage sebelum memperbarui database Firestore
  void updateProduct() async {
    String name = nameController.text.trim();
    String desc = descController.text.trim();
    String stock6 = stock6Controller.text.trim();
    String stock10 = stock10Controller.text.trim();
    String stock15 = stock15Controller.text.trim();
    String price6 = price6Controller.text.trim();

    if (name.isEmpty || desc.isEmpty || stock6.isEmpty || stock10.isEmpty || stock15.isEmpty || price6.isEmpty) {
      Get.snackbar(
        'Gagal Menyimpan',
        'Semua kolom input wajib diisi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    // Tampilkan indikator loading agar proses upload berjalan lancar
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      String finalImageUrl = selectedImagePath.value;

      // Cek jika gambar yang dipilih adalah berkas lokal (bukan tautan internet http)
      if (finalImageUrl.isNotEmpty && !finalImageUrl.startsWith('http')) {
        File file = File(finalImageUrl);
        
        // Membuat penamaan berkas unik di Firebase Storage (contoh: products/timestamp.jpg)
        String fileName = 'products/${DateTime.now().millisecondsSinceEpoch}.jpg';
        
        // Mulai mengunggah berkas gambar ke server Firebase Storage
        Reference storageRef = FirebaseStorage.instance.ref().child(fileName);
        UploadTask uploadTask = storageRef.putFile(file);
        
        TaskSnapshot snapshot = await uploadTask;
        
        // Mengambil download URL permanen dari Google Cloud setelah proses unggah selesai
        finalImageUrl = await snapshot.ref.getDownloadURL();
      }

      final updatedData = {
        'name': name,
        'desc': desc,
        'price': 'Mulai dari Rp${_formatPriceForHome(productIndex, stock6)} / paket',
        'imageUrl': finalImageUrl, // Menyimpan URL internet permanen dari Firebase Storage
        'stock_6': stock6,  
        'stock_10': stock10, 
        'stock_15': stock15, 
        'packageText': '3 paket tersedia: 6, 10, 15',
      };

      // Memperbarui perubahan langsung ke Firestore
      if (productId != null) {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(productId)
            .update(updatedData);
      }

      Get.back(); // Tutup loading dialog
      Get.back(); // Kembali ke halaman admin

      Get.snackbar(
        'Produk Diperbarui',
        'Data produk "$name" berhasil disimpan permanen ke database Firestore.',
        snackPosition: SnackPosition.BOTTOM,
      );

    } catch (e) {
      Get.back(); // Tutup loading dialog jika terjadi kegagalan
      Get.snackbar(
        'Gagal Menyimpan',
        'Terjadi kesalahan saat menyimpan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    }
  }

  String _formatPriceForHome(int index, String stock6) {
    int s6 = int.parse(stock6);
    if (s6 > 0) return '24.000';
    if (index == 1) return '26.000';
    if (index == 2) return '28.000';
    return '27.000';
  }

  @override
  void onClose() {
    nameController.dispose();
    descController.dispose();
    stock6Controller.dispose();
    stock10Controller.dispose();
    stock15Controller.dispose();
    price6Controller.dispose();
    price10Controller.dispose();
    price15Controller.dispose();
    super.onClose();
  }
}