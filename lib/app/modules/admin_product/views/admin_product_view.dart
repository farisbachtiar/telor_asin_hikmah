import 'dart:io'; // Impor berkas File
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admin_product_controller.dart';

const Color primaryColor = Color(0xFF0F3D69); // Biru Gelap
const Color goldColor = Color(0xFFC18F00);    // Emas/Amber

// Fungsi untuk menormalisasi penulisan huruf kapital di setiap awal kata secara otomatis
String _capitalizeEachWord(String text) {
  if (text.trim().isEmpty) return '';
  return text.split(' ').map((word) {
    if (word.isEmpty) return '';
    return word[0].toUpperCase() + word.substring(1).toLowerCase();
  }).join(' ');
}

String _formatCurrency(int amount) {
  if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(0)}.000';
  }
  return amount.toString();
}

class AdminProductView extends GetView<AdminProductController> {
  const AdminProductView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8), // Latar belakang hangat/warm off-white
      
      body: Obx(() {
        if (controller.selectedTab.value == 0) {
          return _buildManageProductsTab();
        } else {
          return _buildIncomingOrdersTab();
        }
      }),

      // Extended FAB bertuliskan "Tambah Produk" agar berkelas profesional
      floatingActionButton: Obx(() => controller.selectedTab.value == 0
          ? FloatingActionButton.extended(
              onPressed: controller.addProduct,
              backgroundColor: const Color(0xFF8B6B1B), 
              icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
              label: const Text(
                'Tambah Produk',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            )
          : const SizedBox.shrink()),

      // Lengkungan melengkung premium pada Bottom Navigation Bar
      bottomNavigationBar: Obx(() => Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04), 
              blurRadius: 15, 
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BottomNavigationBar(
            backgroundColor: Colors.white,
            selectedItemColor: goldColor,
            unselectedItemColor: Colors.grey.shade500,
            currentIndex: controller.selectedTab.value,
            onTap: controller.changeTab,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), label: 'Produk'),
              BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), label: 'Pesanan Masuk'),
            ],
          ),
        ),
      )),
    );
  }

  Widget _buildManageProductsTab() {
    return Column(
      children: [
        // HEADER ADMIN KUSTOM
        Container(
          color: Colors.white,
          padding: const EdgeInsets.only(top: 16, bottom: 20, left: 16, right: 16),
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo Kustom Bulat di Sebelah Kiri Atas
                Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(23),
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Center(
                        child: Text(
                          'HI',
                          style: TextStyle(color: primaryColor, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ),
                
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Kelola Produk', style: TextStyle(color: primaryColor, fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFF9A825), borderRadius: BorderRadius.circular(12)),
                          child: const Text('ADMIN', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  ),
                ),
                
                IconButton(icon: const Icon(Icons.logout, color: primaryColor, size: 26), onPressed: controller.logout),
              ],
            ),
          ),
        ),

        // KONTEN KATALOG PRODUK ADMIN
        Expanded(
          child: Obx(() {
            final adminProducts = controller.homeController.products; 

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kartu Dashboard Statistik Cepat di Bagian Atas Halaman Admin (Kini Interaktif & Dapat Diklik)
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade100, width: 1.5),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: () {
                                controller.changeTab(0); // Tetap di tab Produk
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withOpacity(0.08),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.inventory_2_rounded, color: primaryColor, size: 18),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Produk Aktif', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600)),
                                        Text('${adminProducts.length} Item', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryColor)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade100, width: 1.5),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            // PENGEMBANGAN: Mengaktifkan klik interaktif agar langsung pindah ke tab antrean pesanan
                            child: InkWell(
                              onTap: () {
                                controller.changeTab(1); // Alihkan navigasi bawah ke tab "Pesanan Masuk"
                                controller.changeOrderTab(0); // Otomatis aktifkan sub-tab filter "Menunggu"
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: goldColor.withOpacity(0.08),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.pending_actions_rounded, color: goldColor, size: 18),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Antrean Baru', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600)),
                                        Text('${controller.waitingCount} Pesanan', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: goldColor)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Text('KATALOG PRODUK', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                  const SizedBox(height: 16),

                  Column(
                    children: List.generate(adminProducts.length, (index) {
                      final product = adminProducts[index];
                      final String imgUrl = product['imageUrl'] ?? '';
                      final int s6 = int.parse(product['stock_6'] ?? '0');
                      final int s10 = int.parse(product['stock_10'] ?? '0');
                      final int s15 = int.parse(product['stock_15'] ?? '0');
                      final int totalStock = s6 + s10 + s15;

                      // Menormalisasi teks penulisan nama produk menggunakan fungsi kapitalisasi kata
                      final String formattedName = _capitalizeEachWord(product['name'] ?? '');

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.grey.shade100, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02), 
                              blurRadius: 15, 
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.grey.shade100, width: 1.5),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: imgUrl.startsWith('http')
                                    ? Image.network(imgUrl, width: 85, height: 85, fit: BoxFit.cover)
                                    : Image.file(
                                        File(imgUrl), 
                                        width: 85, 
                                        height: 85, 
                                        fit: BoxFit.cover, 
                                        errorBuilder: (c, e, s) => Container(
                                          width: 85, 
                                          height: 85, 
                                          color: Colors.grey.shade100, 
                                          child: const Icon(Icons.image, color: Colors.grey),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    formattedName, 
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product['packageText'] ?? '3 paket tersedia: 6, 10, 15', 
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                  const SizedBox(height: 10),
                                  
                                  // Indikator stok dalam bentuk Stok Chip Modern bulat yang sangat cantik
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: totalStock > 0 ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          totalStock > 0 ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                          size: 12,
                                          color: totalStock > 0 ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          totalStock > 0 ? 'Stok: $totalStock' : 'Stok Habis',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: totalStock > 0 ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            // Tampilan tombol aksi berbasis Material Card dengan opasitas halus
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Material(
                                  color: primaryColor.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => controller.editProduct(index),
                                    child: const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Icon(Icons.edit_rounded, color: primaryColor, size: 20),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Material(
                                  color: Colors.red.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => controller.deleteProduct(index),
                                    child: const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 80), // Memberikan ruang ekstra di bawah agar tidak tertutup Extended FAB
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildIncomingOrdersTab() {
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.only(top: 16, bottom: 20, left: 16, right: 16),
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text('Pesanan Masuk', style: TextStyle(color: primaryColor, fontSize: 22, fontWeight: FontWeight.bold)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(12)),
                  child: const Text('Admin', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                )
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Daftar Antrean', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor)),
                const SizedBox(height: 4),
                const Text('Kelola status pesanan pelanggan hari ini.', style: TextStyle(fontSize: 14, color: Colors.grey)),
                
                const SizedBox(height: 20), 

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(controller.orderTabs.length, (index) {
                      return Obx(() {
                        bool isActive = controller.activeOrderTab.value == index;
                        return GestureDetector(
                          onTap: () => controller.changeOrderTab(index),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(color: isActive ? primaryColor : Colors.grey.shade200, borderRadius: BorderRadius.circular(16)),
                            child: Text(
                              controller.orderTabs[index],
                              style: TextStyle(color: isActive ? Colors.white : Colors.grey.shade700, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        );
                      });
                    }),
                  ),
                ),

                const SizedBox(height: 24),

                Obx(() {
                  final filteredOrders = controller.filteredOrders; 

                  if (filteredOrders.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey),
                            SizedBox(height: 12),
                            Text(
                              'Tidak ada antrean pesanan di tab ini',
                              style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: List.generate(filteredOrders.length, (index) {
                      final order = filteredOrders[index];
                      return Obx(() {
                        Color badgeBg;
                        Color badgeText;
                        String badgeLabel;

                        if (order.status.value == 'MENUNGGU') {
                          badgeBg = const Color(0xFFFFF3D6);
                          badgeText = const Color(0xFFC18F00);
                          badgeLabel = 'MENUNGGU KONFIRMASI';
                        } else if (order.status.value == 'DIPROSES') {
                          badgeBg = primaryColor;
                          badgeText = Colors.white;
                          badgeLabel = 'DIPROSES';
                        } else {
                          badgeBg = const Color(0xFFE8F5E9);
                          badgeText = const Color(0xFF2E7D32);
                          badgeLabel = 'SELESAI';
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
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(12)),
                                    child: Text(badgeLabel, style: TextStyle(color: badgeText, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ),
                                  Text(order.dateTime, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(order.customerName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor)),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.shopping_bag_outlined, color: Colors.grey, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(order.itemsText, style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.4))),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.payments_outlined, color: Colors.grey, size: 16),
                                  const SizedBox(width: 8),
                                  RichText(
                                    text: TextSpan(
                                      text: 'Total: ',
                                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                                      children: [
                                        TextSpan(text: 'Rp${_formatCurrency(order.totalPrice)}', style: const TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (order.status.value != 'SELESAI') ...[
                                Divider(color: Colors.grey.shade100, height: 24, thickness: 1),
                                Center(
                                  child: GestureDetector(
                                    onTap: () => controller.showChangeStatusSheet(index),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Text('Ubah Status', style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 14)),
                                        SizedBox(width: 4),
                                        Icon(Icons.keyboard_arrow_down, color: primaryColor, size: 18),
                                      ],
                                    ),
                                  ),
                                )
                              ],
                            ],
                          ),
                        );
                      });
                    }),
                  );
                }),
                const SizedBox(height: 8),

                // KARTU "RINGKASAN HARI INI"
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ringkasan Hari Ini', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildSummarySubCard('Total Pesanan', '${controller.totalDailyOrders}')),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummarySubCard('Pendapatan', controller.dailyRevenueText)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Obx(() => Row(
                        children: [
                          Expanded(child: _buildSummarySubCard('Menunggu', '${controller.waitingCount}')),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummarySubCard('Selesai', '${controller.completedCount}')),
                        ],
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummarySubCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}