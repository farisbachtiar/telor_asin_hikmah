import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart'; // <--- IMPOR YANG DITAMBAHKAN
import '../../home/controllers/home_controller.dart'; 

class AddProductController extends GetxController {
  // Controller untuk menangkap input teks form tambah produk
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final stock6Controller = TextEditingController();
  final stock10Controller = TextEditingController();
  final stock15Controller = TextEditingController();
  final price6Controller = TextEditingController();
  final price10Controller = TextEditingController();
  final price15Controller = TextEditingController();

  // Status reaktif untuk path foto produk
  var selectedImagePath = ''.obs;

  final HomeController homeController = Get.find<HomeController>();
  final ImagePicker _picker = ImagePicker();

  // Membuka bottom sheet kustom untuk mengambil foto asli dari kamera / galeri
  void pickImage() {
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
            const Text(
              'Pilih Foto Produk Baru',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F3D69)),
            ),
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

  // Fungsi Menyimpan Produk Baru ke Database Nyata Cloud Firestore
  void saveProduct() async {
    String name = nameController.text.trim();
    String desc = descController.text.trim();
    String stock6 = stock6Controller.text.trim();
    String stock10 = stock10Controller.text.trim();
    String stock15 = stock15Controller.text.trim();
    String price6 = price6Controller.text.trim();

    // Validasi input wajib
    if (name.isEmpty || desc.isEmpty || stock6.isEmpty || stock10.isEmpty || stock15.isEmpty || price6.isEmpty) {
      Get.snackbar(
        'Gagal Menyimpan',
        'Semua kolom input wajib diisi, termasuk harga dan semua stok paket.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    String imageUrl = selectedImagePath.value.isNotEmpty 
        ? selectedImagePath.value 
        : 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=200&auto=format&fit=crop';

    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      // MENYIMPAN DATA PRODUK BARU LANGSUNG KE CLOUD FIRESTORE NYATA
      await FirebaseFirestore.instance.collection('products').add({
        'name': name,
        'desc': desc,
        'price': 'Mulai dari Rp$price6 / paket',
        'imageUrl': imageUrl,
        'stock_6': stock6,  
        'stock_10': stock10, 
        'stock_15': stock15, 
        'packageText': '3 paket tersedia: 6, 10, 15',
      });

      Get.back(); // Tutup loading
      Get.back(); // Kembali ke halaman Kelola Produk Admin

      Get.snackbar(
        'Produk Disimpan',
        'Produk "$name" berhasil ditambahkan ke database Firestore Anda!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.back(); // Tutup loading
      Get.snackbar(
        'Gagal Menyimpan',
        'Gagal mengirim data ke server database: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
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