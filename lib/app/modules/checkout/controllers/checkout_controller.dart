import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_auth/firebase_auth.dart'; // Impor Firebase Auth
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../address/controllers/address_controller.dart'; // Impor model AddressItem
import '../../home/controllers/home_controller.dart';
import '../../../routes/app_pages.dart';

// Fungsi pembantu memformat tanggal kustom (Contoh: "29 Jul 2026, 01:16")
String _formatDateTime(DateTime dt) {
  final List<String> months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  String day = dt.day.toString();
  String month = months[dt.month - 1];
  String year = dt.year.toString();
  String hour = dt.hour.toString().padLeft(2, '0');
  String minute = dt.minute.toString().padLeft(2, '0');
  return '$day $month $year, $hour:$minute';
}

class CheckoutController extends GetxController {
  final namaController = TextEditingController();
  final teleponController = TextEditingController();
  final alamatController = TextEditingController();
  final catatanController = TextEditingController();

  final HomeController homeController = Get.find<HomeController>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- DATA DAFTAR ALAMAT TERSEMPAN PELANGGAN REAKTIF (.obs) ---
  var savedAddresses = <AddressItem>[].obs;
  var selectedAddressIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    listenToSavedAddresses(); // <--- Mulai mendengarkan alamat tersimpan dari database nyata
  }

  // MENDENGARKAN SECARA REAL-TIME ALAMAT TERSEMPAN DARI FIRESTORE NYATA
  void listenToSavedAddresses() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection('addresses')
          .snapshots()
          .listen((snapshot) {
        savedAddresses.value = snapshot.docs.map((doc) {
          final data = doc.data();
          return AddressItem(
            id: doc.id,
            type: data['type'] ?? '',
            name: data['name'] ?? '',
            phone: data['phone'] ?? '',
            address: data['address'] ?? '',
            mapImageUrl: data['mapImageUrl'],
            isUtama: data['isUtama'] ?? false,
          );
        }).toList();

        // Urutkan secara dinamis agar Alamat Utama selalu berada di bagian paling atas
        savedAddresses.sort((a, b) => b.isUtama.value ? 1 : -1);
        savedAddresses.refresh();

        // JIKA ADA ALAMAT TERSEDIA: Isi otomatis form pertama kali dengan data Alamat Utama
        if (savedAddresses.isNotEmpty) {
          selectAddress(0);
        }
      });
    }
  }

  // FUNGSI SINKRONISASI AKTIF: Mengisi otomatis seluruh kolom input form sesuai alamat yang dipilih
  void selectAddress(int index) {
    selectedAddressIndex.value = index;
    final address = savedAddresses[index];
    
    namaController.text = address.name;
    // Hilangkan awalan +62 jika ada agar terisi ke form nomor telepon biasa
    teleponController.text = address.phone.replaceFirst('+62 ', '');
    alamatController.text = address.address;
  }

  void confirmOrder() async {
    String nama = namaController.text.trim();
    String telepon = teleponController.text.trim();
    String alamat = alamatController.text.trim();
    String catatan = catatanController.text.trim();

    if (nama.isEmpty || telepon.isEmpty || alamat.isEmpty) {
      Get.snackbar(
        'Gagal',
        'Nama, Nomor Telepon, dan Alamat wajib diisi.',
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
        
        // 1. PROSES PEMOTONGAN STOK PAKET SECARA NYATA DI CLOUD FIRESTORE
        for (var item in homeController.cartItems) {
          var product = homeController.products.firstWhereOrNull((p) => p['name'] == item.name);
          if (product != null && product['id'] != null) {
            String suffix = '';
            if (item.package.contains('Isi 6')) suffix = '_6';
            if (item.package.contains('Isi 10')) suffix = '_10';
            if (item.package.contains('Isi 15')) suffix = '_15';

            if (suffix.isNotEmpty) {
              int currentStock = int.parse(product['stock$suffix'] ?? '0');
              currentStock -= item.quantity.value; // Potong stok
              if (currentStock < 0) currentStock = 0;
              
              await _firestore.collection('products').doc(product['id']).update({
                'stock$suffix': currentStock.toString(),
              });
            }
          }
        }
        homeController.products.refresh(); // Sync UI lokal

        // 2. PROSES PEMBUATAN STRUKTUR RIWAYAT PESANAN BARU
        String invoiceNo = '#INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
        
        List<Map<String, dynamic>> itemsList = homeController.cartItems.map((item) => {
          'name': '${item.name} (${item.package.replaceFirst('Paket ', '')})',
          'qty': item.quantity.value,
        }).toList();

        // SIMPAN DOKUMEN PESANAN BARU KE KOLEKSI UTAMA '/orders/' DI FIRESTORE
        await _firestore
            .collection('orders') 
            .add({
          'userId': user.uid, 
          'customerName': nama,
          'invoiceNo': invoiceNo,
          'dateTime': _formatDateTime(DateTime.now()), 
          'status': 'MENUNGGU', 
          'items': itemsList,
          'totalPayment': homeController.totalCartPrice,
          'imageUrl': homeController.cartItems.first.imageUrl, 
        });
      }

      Get.back(); // Tutup loading

      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Pesanan Diterima',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F3D69)),
          ),
          content: Text(
            'Terima kasih, $nama. Pesanan Telor Asin Hikmah Anda sedang diproses dan akan segera dikirim.',
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                homeController.cartItems.clear(); // Bersihkan keranjang belanja
                Get.back(); // Tutup dialog
                Get.offAllNamed(Routes.HOME); // Kembali ke halaman utama (Home)
              },
              child: const Text(
                'Selesai',
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFC18F00)),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      Get.back(); // Tutup loading
      Get.snackbar(
        'Gagal Menyimpan',
        'Terjadi kesalahan saat memproses pesanan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    namaController.dispose();
    teleponController.dispose();
    alamatController.dispose();
    catatanController.dispose();
    super.onClose();
  }
}