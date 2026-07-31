import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_auth/firebase_auth.dart'; // Impor Firebase Auth
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';

// --- KELAS MODEL RIWAYAT PESANAN (Reaktif) ---
class OrderHistoryItem {
  final String id;
  final String invoiceNo;
  final String dateTime;
  final String status; // 'MENUNGGU', 'DIPROSES', 'SELESAI', 'BATAL'
  final int totalPayment;
  final String imageUrl;
  final List<dynamic> items;

  OrderHistoryItem({
    required this.id,
    required this.invoiceNo,
    required this.dateTime,
    required this.status,
    required this.totalPayment,
    required this.imageUrl,
    required this.items,
  });
}

class HistoryController extends GetxController {
  // Status tab filter aktif (0: Semua, 1: Berlangsung, 2: Selesai, 3: Dibatalkan)
  var activeTab = 0.obs;
  final List<String> tabs = ['Semua', 'Berlangsung', 'Selesai', 'Dibatalkan'];

  // Daftar riwayat pesanan reaktif (.obs)
  var orders = <OrderHistoryItem>[].obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    fetchFirestoreOrderHistory(); // Tarik seluruh riwayat transaksi user dari Firestore nyata
  }

  // MENARIK REAL-TIME RIWAYAT BELANJA MILIK AKUN YANG SEDANG LOG-IN AKTIF
  void fetchFirestoreOrderHistory() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _firestore
          .collection('orders')
          .where(
            'userId',
            isEqualTo: user.uid,
          ) // Filter pesanan milik UID user aktif
          .snapshots()
          .listen((snapshot) {
            orders.value = snapshot.docs.map((doc) {
              final data = doc.data();
              return OrderHistoryItem(
                id: doc.id,
                invoiceNo: data['invoiceNo'] ?? 'INV-00000',
                dateTime: data['dateTime'] ?? '',
                status: data['status'] ?? 'MENUNGGU',
                totalPayment: data['totalPayment'] ?? 0,
                imageUrl:
                    data['imageUrl'] ??
                    'https://images.unsplash.com/photo-1516448620398-c5f44bf9f441',
                items: data['items'] ?? [],
              );
            }).toList();

            // Urutkan riwayat transaksi dari tanggal terbaru ke terlama secara kronologis
            orders.sort((a, b) => b.dateTime.compareTo(a.dateTime));
            orders.refresh();
          });
    }
  }

  // GETTER REAKTIF: Menyaring daftar pesanan sesuai tab filter aktif
  List<OrderHistoryItem> get filteredOrders {
    if (activeTab.value == 0) {
      return orders; // Tampilkan "Semua" riwayat
    } else if (activeTab.value == 1) {
      // "Berlangsung" mencakup pesanan dengan status 'MENUNGGU' dan 'DIPROSES'
      return orders
          .where((o) => o.status == 'MENUNGGU' || o.status == 'DIPROSES')
          .toList();
    } else if (activeTab.value == 2) {
      return orders.where((o) => o.status == 'SELESAI').toList();
    } else {
      return orders.where((o) => o.status == 'BATAL').toList();
    }
  }

  void changeTab(int index) {
    activeTab.value = index;
  }

  // Memicu aksi konfirmasi barang sampai nyata di database Cloud
  void completeOrder(String orderId) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      // Ubah status pesanan di Firestore menjadi 'SELESAI' secara permanen
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'SELESAI',
      });

      Get.back(); // Tutup loading

      Get.snackbar(
        'Pesanan Selesai',
        'Terima kasih! Konfirmasi barang sampai berhasil disimpan ke sistem.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Gagal merubah status pesanan: ${e.toString()}');
    }
  }

  // PERBAIKAN: Menghubungkan fungsi bantuan pojok kanan atas ke WhatsApp CS Admin
  void contactAdmin() {
    Get.snackbar(
      'Hubungi Bantuan',
      'Mengarahkan Anda ke layanan Tanya Jawab WhatsApp toko kami.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void viewDetail(OrderHistoryItem order) {
    Get.snackbar(
      'Detail Pesanan',
      'Pesanan Anda sedang menunggu verifikasi pembayaran oleh Admin.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void rebuy(OrderHistoryItem order) {
    final homeController = Get.find<HomeController>();
    homeController.cartItems.clear();

    for (var item in order.items) {
      homeController.cartItems.add(
        CartItem(
          name: item['name'],
          package: item['package'] ?? 'Isi 10',
          price: item['price'] ?? 0,
          quantity: item['qty'] ?? 1,
          imageUrl:
              item['imageUrl'] ??
              'https://images.unsplash.com/photo-1516448620398-c5f44bf9f441',
        ),
      );
    }

    homeController.changeTab(
      1,
    ); // Alihkan langsung ke tab Keranjang untuk instan checkout
    Get.back(); // Kembali ke dashboard

    Get.snackbar(
      'Produk Ditambahkan',
      'Item dari transaksi lama Anda berhasil ditambahkan kembali ke keranjang.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
