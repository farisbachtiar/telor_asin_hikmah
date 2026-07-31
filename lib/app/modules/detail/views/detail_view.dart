import 'dart:io'; // Impor berkas File
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/detail_controller.dart';

const Color primaryColor = Color(0xFF0F3D69); // Biru Gelap
const Color goldColor = Color(0xFFC18F00);    // Emas/Kecokelatan

String _formatCurrency(int amount) {
  if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(0)}.000';
  }
  return amount.toString();
}

class DetailView extends GetView<DetailController> {
  const DetailView({super.key});

  // Widget pembantu pembuat gambar cadangan agar tidak muncul garis merah / crash jika file hilang
  Widget _buildPlaceholderImage() {
    return Container(
      height: 380,
      color: const Color(0xFFF9F5E8), // Warna krem hangat lembut
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Colors.grey,
          size: 60,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8),
      body: Stack(
        children: [
          // 1. GAMBAR BACKGROUND PRODUK (Mendukung Foto Lokal/Internet dengan proteksi ErrorBuilder)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Obx(() {
              final String path = controller.productImageUrl.value;
              return ClipRRect(
                child: path.startsWith('http')
                    ? Image.network(
                        path, 
                        height: 380, 
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(), // PROTEKSI ANTI-CRASH
                      )
                    : Image.file(
                        File(path), 
                        height: 380, 
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(), // PROTEKSI ANTI-CRASH
                      ),
              );
            }),
          ),

          // 2. KARTU DETAIL PRODUK
          Positioned.fill(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 340),
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFFDF8),
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 28.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Obx(() => Text(
                                    controller.productName.value,
                                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: primaryColor),
                                  )),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3D6),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: goldColor, width: 1.5),
                              ),
                              child: const Text('Best Seller', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold, fontSize: 12)),
                            )
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 20),
                            const SizedBox(width: 4),
                            Obx(() => Text(
                                  '${controller.rating.value} (${controller.reviewsCount.value} Reviews)',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                                )),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Obx(() => Text(
                              controller.description.value,
                              style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5),
                            )),
                        const SizedBox(height: 24),

                        // PILIH PAKET & INFORMASI SISA STOK PAKET SPESIFIK
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Pilih Paket',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
                            ),
                            // Memunculkan sisa stok paket secara dinamis sesuai pilihan user
                            Obx(() {
                              int stock = controller.currentPackageStock;
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: stock > 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  stock > 0 ? 'Tersedia: $stock paket' : 'Stok Habis',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: stock > 0 ? Colors.green.shade800 : Colors.red.shade800,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: List.generate(controller.packages.length, (index) {
                            final package = controller.packages[index];
                            return Obx(() {
                              bool isSelected = controller.selectedPackageIndex.value == index;
                              return GestureDetector(
                                onTap: () => controller.selectPackage(index),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: isSelected ? const Color(0xFFFFF9E6) : Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: isSelected ? goldColor : Colors.grey.shade300, width: 1.5),
                                  ),
                                  child: Text(
                                    '${package['label']} - Rp${_formatCurrency(package['price'])}',
                                    style: TextStyle(color: isSelected ? goldColor : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 14),
                                  ),
                                ),
                              );
                            });
                          }),
                        ),
                        const SizedBox(height: 24),

                        // JUMLAH PESANAN (MENDETEKSI STOK)
                        const Text('Jumlah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor)),
                        const SizedBox(height: 12),
                        Obx(() {
                          int stock = controller.currentPackageStock;
                          // Jika stok habis total, tampilkan pesan stok kosong
                          if (stock <= 0) {
                            return const Text(
                              'Stok paket ini sedang tidak tersedia.',
                              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14),
                            );
                          }

                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.grey.shade200)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: controller.decrementQuantity,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
                                    child: const Icon(Icons.remove, size: 16, color: Colors.black87),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Obx(() => Text('${controller.quantity.value}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87))),
                                const SizedBox(width: 16),
                                GestureDetector(
                                  onTap: controller.incrementQuantity,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(color: primaryColor, shape: BoxShape.circle),
                                    child: const Icon(Icons.add, size: 16, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Tombol Melayang Atas
          Positioned(
            top: 0,
            left: 16,
            right: 16,
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildFloatingButton(Icons.arrow_back, () => Get.back()),
                  _buildFloatingButton(Icons.share, () => Get.snackbar('Bagikan', 'Membagikan produk ini')),
                ],
              ),
            ),
          ),
        ],
      ),

      // BILAH SUB-TOTAL BAWAH
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))]),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Subtotal', style: TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 4),
                  Obx(() => Text(
                        'Rp${_formatCurrency(controller.subtotal)}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor),
                      )),
                ],
              ),
              
              // Tombol Tambah ke Keranjang (Otomatis dinonaktifkan jika stok habis)
              Obx(() {
                bool isStockEmpty = controller.currentPackageStock <= 0;
                return ElevatedButton.icon(
                  onPressed: isStockEmpty ? null : controller.addToCart, // Nonaktif jika stok 0
                  icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                  label: Text(
                    isStockEmpty ? 'Stok Habis' : 'Tambah ke Keranjang',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isStockEmpty ? Colors.grey : primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    elevation: 0,
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))]),
        child: Icon(icon, color: primaryColor, size: 22),
      ),
    );
  }
}