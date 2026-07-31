import 'dart:io'; // Impor berkas File
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/history_controller.dart';

// --- KONSTANTA GLOBAL WARNA ---
const Color primaryColor = Color(0xFF0F3D69); // Biru Gelap
const Color goldColor = Color(0xFFC18F00);    // Emas/Kecokelatan

// Fungsi pembantu memformat ribuan rupiah (Contoh: 95000 -> 95.000)
String _formatCurrency(int amount) {
  if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(0)}.000';
  }
  return amount.toString();
}

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  // Widget pembantu pembuat gambar riwayat transaksi yang aman dari kerusakan file lokal
  Widget _buildHistoryImage(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: path.startsWith('http')
          ? Image.network(
              path,
              width: 44,
              height: 44,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildHistoryPlaceholder(), 
            )
          : Image.file(
              File(path),
              width: 44,
              height: 44,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildHistoryPlaceholder(), 
            ),
    );
  }

  Widget _buildHistoryPlaceholder() {
    return Container(
      width: 44,
      height: 44,
      color: Colors.grey.shade100,
      child: const Icon(
        Icons.broken_image_outlined, 
        color: Colors.grey, 
        size: 20,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8), // Latar belakang hangat/warm off-white
      
      // Header AppBar Riwayat Pesanan
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF8),
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: primaryColor, size: 20),
              onPressed: () => Get.back(),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('Riwayat Pesanan', style: TextStyle(color: primaryColor, fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 2),
            Text('Kelola pembelian Anda', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        actions: [
          // PERBAIKAN: Mengubah tombol struk statis di pojok kanan atas menjadi tombol Bantuan CS WhatsApp yang aktif
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: primaryColor), 
            onPressed: () => controller.contactAdmin(), // Memicu konsultasi bantuan pesanan
          ),
        ],
      ),
      
      body: Column(
        children: [
          const SizedBox(height: 16),

          // 1. HORIZONTAL TAB FILTERS (Semua, Berlangsung, Selesai, Dibatalkan)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: List.generate(controller.tabs.length, (index) {
                return Obx(() {
                  bool isActive = controller.activeTab.value == index;
                  return GestureDetector(
                    onTap: () => controller.changeTab(index),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: isActive ? primaryColor : Colors.grey.shade200, borderRadius: BorderRadius.circular(16)),
                      child: Text(
                        controller.tabs[index],
                        style: TextStyle(color: isActive ? Colors.white : Colors.grey.shade700, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  );
                });
              }),
            ),
          ),

          const SizedBox(height: 20),

          // 2. DAFTAR KARTU RIWAYAT PESANAN (Membaca & Menyaring Dinamis)
          Expanded(
            child: Obx(() {
              final filteredOrders = controller.filteredOrders;

              if (filteredOrders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.history, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Tidak ada riwayat pesanan', style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: filteredOrders.length,
                itemBuilder: (context, index) {
                  final order = filteredOrders[index];

                  Color badgeBg;
                  Color badgeText;
                  String badgeLabel;

                  if (order.status == 'SELESAI') {
                    badgeBg = const Color(0xFFE8F5E9); 
                    badgeText = const Color(0xFF2E7D32); 
                    badgeLabel = 'Selesai';
                  } else if (order.status == 'MENUNGGU') {
                    badgeBg = const Color(0xFFFFF3D6); 
                    badgeText = const Color(0xFFC18F00); 
                    badgeLabel = 'Menunggu Konfirmasi';
                  } else if (order.status == 'DIPROSES') {
                    badgeBg = primaryColor;
                    badgeText = Colors.white;
                    badgeLabel = 'Diproses';
                  } else {
                    badgeBg = Colors.grey.shade100;
                    badgeText = Colors.grey.shade600;
                    badgeLabel = 'Dibatalkan';
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Menggunakan fungsi pembuat gambar riwayat reaktif anti-crash
                            _buildHistoryImage(order.imageUrl),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Order ${order.invoiceNo}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primaryColor)),
                                  const SizedBox(height: 4),
                                  Text(order.dateTime, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(12)),
                              child: Text(badgeLabel, style: TextStyle(color: badgeText, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(color: Colors.grey.shade100, height: 12, thickness: 1),
                        const SizedBox(height: 8),
                        Column(
                          children: List.generate(order.items.length, (itemIndex) {
                            final item = order.items[itemIndex];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item['name'],
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: order.status == 'BATAL' ? Colors.grey : Colors.black87,
                                      decoration: order.status == 'BATAL' ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  Text('x${item['qty']}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                ],
                              ),
                            );
                          }),
                        ),
                        Divider(color: Colors.grey.shade100, height: 24, thickness: 1),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Pembayaran', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                const SizedBox(height: 4),
                                Text('Rp${_formatCurrency(order.totalPayment)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: goldColor)),
                              ],
                            ),
                            
                            // Menampilkan tombol hijau "Barang Sampai" HANYA ketika status sedang "DIPROSES"
                            order.status == 'DIPROSES'
                                ? ElevatedButton(
                                    onPressed: () => controller.completeOrder(order.id), // Memicu konfirmasi barang sampai nyata
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2E7D32), // Hijau Sukses
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                    child: const Text('Barang Sampai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  )
                                : (order.status == 'MENUNGGU'
                                    ? ElevatedButton(
                                        onPressed: () => controller.viewDetail(order),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.grey.shade200,
                                          foregroundColor: Colors.grey.shade800,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        ),
                                        child: const Text('Detail', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      )
                                    : ElevatedButton(
                                        onPressed: () => controller.rebuy(order),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: primaryColor,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        ),
                                        child: const Text('Beli Lagi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      )),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: const [
                Icon(Icons.opacity, color: Colors.grey, size: 24), 
                SizedBox(height: 8),
                Text('Menampilkan riwayat pesanan dalam 30 hari terakhir', style: TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}