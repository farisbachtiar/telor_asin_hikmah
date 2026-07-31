import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';

// --- KELAS MODEL PRODUK ADMIN ---
class AdminProduct {
  final String name;
  final String packageText;
  final String statusText;
  final Color statusColor;
  final String imageUrl;

  AdminProduct({
    required this.name,
    required this.packageText,
    required this.statusText,
    required this.statusColor,
    required this.imageUrl,
  });
}

// --- KELAS MODEL PESANAN MASUK REAKTIF ---
class AdminOrder {
  final String id; 
  final String customerName;
  final String itemsText;
  final int totalPrice;
  final String dateTime;
  final RxString status; // 'MENUNGGU', 'DIPROSES', 'SELESAI'

  AdminOrder({
    required this.id,
    required this.customerName,
    required this.itemsText,
    required this.totalPrice,
    required this.dateTime,
    required String initialStatus,
  }) : status = initialStatus.obs;
}

// Pembantu format rupiah di dalam Controller
String _formatCurrency(int amount) {
  if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(0)}.000';
  }
  return amount.toString();
}

class AdminProductController extends GetxController {
  var selectedTab = 0.obs;

  // State filter tab pesanan masuk admin
  var activeOrderTab = 0.obs; // 0: Menunggu, 1: Diproses, 2: Selesai
  final List<String> orderTabs = ['Menunggu', 'Diproses', 'Selesai'];

  final HomeController homeController = Get.find<HomeController>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- DATA DAFTAR PESANAN MASUK REAKTIF ---
  var orders = <AdminOrder>[].obs;

  @override
  void onInit() {
    super.onInit();
    listenToFirestoreOrders(); 
  }

  void listenToFirestoreOrders() {
    _firestore
        .collection('orders') 
        .snapshots()
        .listen((snapshot) {
      orders.value = snapshot.docs.map((doc) {
        final data = doc.data();
        
        String formattedItems = (data['items'] as List<dynamic>?)
                ?.map((item) => '${item['name']} x${item['qty']}')
                .join(', ') ?? '';

        return AdminOrder(
          id: doc.id, 
          customerName: data['customerName'] ?? '',
          itemsText: formattedItems,
          totalPrice: data['totalPayment'] ?? 0,
          dateTime: data['dateTime'] ?? '',
          initialStatus: data['status'] ?? 'MENUNGGU',
        );
      }).toList();

      orders.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      orders.refresh();
    });
  }

  // GETTER DINAMIS: Menampilkan pesanan sesuai tab filter aktif
  List<AdminOrder> get filteredOrders {
    if (activeOrderTab.value == 0) {
      return orders.where((o) => o.status.value == 'MENUNGGU').toList();
    } else if (activeOrderTab.value == 1) {
      return orders.where((o) => o.status.value == 'DIPROSES').toList();
    } else {
      return orders.where((o) => o.status.value == 'SELESAI').toList();
    }
  }

  int get totalDailyOrders => orders.length; 

  String get dailyRevenueText {
    int total = 0;
    for (var order in orders) {
      if (order.status.value == 'SELESAI') {
        total += order.totalPrice;
      }
    }
    return 'Rp${_formatCurrency(total)}';
  }

  int get waitingCount => orders.where((o) => o.status.value == 'MENUNGGU').length;
  int get completedCount => orders.where((o) => o.status.value == 'SELESAI').length;

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void changeOrderTab(int index) {
    activeOrderTab.value = index;
  }

  // Navigasi halaman edit produk kustom
  void editProduct(int index) {
    Get.toNamed(
      Routes.EDIT_PRODUCT, 
      arguments: index, 
    );
  }

  // PERBAIKAN: Mengubah teks konfirmasi hapus & notifikasi snackbar menjadi sangat sopan dan profesional
  void deleteProduct(int index) {
    final product = homeController.products[index];
    String name = product['name']!;
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Produk', 
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus produk "$name"?',
          style: const TextStyle(fontSize: 15, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () async {
              if (product['id'] != null) {
                await _firestore.collection('products').doc(product['id']).delete();
              }
              Get.back(); 
              Get.snackbar(
                'Berhasil Dihapus', 
                'Produk "$name" telah berhasil dihapus dari sistem.', 
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void addProduct() {
    Get.toNamed(Routes.ADD_PRODUCT);
  }

  void showChangeStatusSheet(int index) {
    final order = filteredOrders[index]; 

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ubah Status - ${order.customerName}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F3D69)),
            ),
            const SizedBox(height: 16),
            _buildStatusOption(index, 'MENUNGGU', 'Menunggu Konfirmasi', const Color(0xFFC18F00)),
            _buildStatusOption(index, 'DIPROSES', 'Diproses', const Color(0xFF0F3D69)),
            const SizedBox(height: 12),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildStatusOption(int orderIndex, String statusKey, String label, Color color) {
    return ListTile(
      leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(Icons.circle, color: color, size: 12)),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      onTap: () async {
        await _firestore.collection('orders').doc(orders[orderIndex].id).update({
          'status': statusKey, 
        });

        Get.back(); 
        Get.snackbar(
          'Status Diperbarui',
          'Status pesanan kini berhasil diubah menjadi: $label',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
  }

  void logout() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Konfirmasi Keluar',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F3D69)),
        ),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Tidak', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await FirebaseAuth.instance.signOut(); 
              Get.offAllNamed(Routes.LOGIN); 
              Get.snackbar(
                'Keluar Berhasil',
                'Anda telah keluar dari admin.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text(
              'Ya',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}