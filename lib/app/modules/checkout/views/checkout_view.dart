import 'dart:io'; // Impor berkas File untuk membaca foto lokal kamera/galeri
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/checkout_controller.dart';
import '../../../routes/app_pages.dart'; // Impor rute aplikasi untuk navigasi tambah alamat

// --- KONSTANTA GLOBAL WARNA ---
const Color primaryColor = Color(0xFF0F3D69); // Biru Gelap
const Color goldColor = Color(0xFFC18F00);    // Emas/Kecokelatan

String _formatCurrency(int amount) {
  if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(0)}.000';
  }
  return amount.toString();
}

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8), // Latar belakang hangat/warm off-white
      
      // Header AppBar
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryColor),
          onPressed: () => Get.back(), // Kembali ke halaman Keranjang
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: primaryColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      
      body: Column(
        children: [
          // 1. AREA UTAMA YANG BISA DI-SCROLL
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  
                  // KARTU 1: DATA PEMESAN & PILIHAN ALAMAT (DENGAN TOMBOL TAMBAH LANGSUNG)
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // MODIFIKASI DINAMIS: Mengecek apakah pengguna memiliki Alamat Tersimpan di Firestore
                        Obx(() {
                          if (controller.savedAddresses.isNotEmpty) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Baris Judul Pilihan Alamat & Tombol Tambah Baru Langsung
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Pilih Alamat Pengiriman',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryColor),
                                    ),
                                    // Tombol emas "+ Tambah Baru" yang langsung membuka form tambah alamat dari checkout
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => Get.toNamed(Routes.ADD_ADDRESS), // Menghubungkan langsung ke form tambah alamat
                                      child: const Text(
                                        '+ Tambah Baru',
                                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: goldColor),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                // Menampilkan daftar alamat kustom meluncur horizontal yang bisa diklik
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: List.generate(controller.savedAddresses.length, (index) {
                                      final address = controller.savedAddresses[index];
                                      bool isSelected = controller.selectedAddressIndex.value == index;
                                      
                                      return GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => controller.selectAddress(index), // Memasukkan data ke form secara Auto-Fill
                                        child: Container(
                                          margin: const EdgeInsets.only(right: 12),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isSelected ? const Color(0xFFFFF9E6) : Colors.white,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: isSelected ? goldColor : Colors.grey.shade300,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    address.type,
                                                    style: const TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
                                                  ),
                                                  if (isSelected) ...[
                                                    const SizedBox(width: 8),
                                                    const Icon(Icons.check_circle, color: goldColor, size: 16),
                                                  ]
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(address.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                              Text(address.phone, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Divider(color: Colors.grey.shade200, thickness: 1),
                                const SizedBox(height: 16),
                              ],
                            );
                          } else {
                            // Tampilan khusus yang memandu pengguna baru jika belum memiliki alamat tersimpan sama sekali
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Belum Ada Alamat Tersimpan',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryColor),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: () => Get.toNamed(Routes.ADD_ADDRESS), // Langsung arahkan pendaftaran alamat
                                  icon: const Icon(Icons.add_location_alt_outlined, size: 16, color: goldColor),
                                  label: const Text(
                                    'Tambah Alamat Baru',
                                    style: TextStyle(color: goldColor, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: goldColor, width: 1.5),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Divider(color: Colors.grey.shade200, thickness: 1),
                                const SizedBox(height: 16),
                              ],
                            );
                          }
                        }),

                        Row(
                          children: const [
                            Icon(Icons.person_outline, color: goldColor, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Data Pemesan',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        _buildLabel('Nama Penerima'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: controller.namaController,
                          hintText: 'Masukkan nama lengkap',
                        ),

                        const SizedBox(height: 16),

                        _buildLabel('Nomor Telepon'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: controller.teleponController,
                          hintText: 'Contoh: 08123456789',
                          keyboardType: TextInputType.phone,
                        ),

                        const SizedBox(height: 16),

                        _buildLabel('Alamat Pengiriman / Pengambilan'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: controller.alamatController,
                          hintText: 'Masukkan alamat lengkap pengiriman atau lokasi pengambilan',
                          maxLines: 3,
                        ),

                        const SizedBox(height: 16),

                        _buildLabel('Catatan tambahan'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: controller.catatanController,
                          hintText: 'Contoh: Titip di satpam, minta telor yang sangat masir',
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // KARTU 2: RINGKASAN PESANAN
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.shopping_bag_outlined, color: goldColor, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Ringkasan Pesanan',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Obx(() => Column(
                          children: List.generate(controller.homeController.cartItems.length, (index) {
                            final item = controller.homeController.cartItems[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // PERBAIKAN: Deteksi otomatis pemuatan foto internet (http) atau berkas lokal kamera/galeri di dalam ringkasan checkout
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: item.imageUrl.startsWith('http')
                                        ? Image.network(item.imageUrl, width: 48, height: 48, fit: BoxFit.cover)
                                        : Image.file(File(item.imageUrl), width: 48, height: 48, fit: BoxFit.cover),
                                  ),
                                  const SizedBox(width: 12),
                                  
                                  // Nama Produk & Jumlah Pesanan
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${item.name} - ${item.package.replaceFirst('Paket ', '')}',
                                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryColor),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'x${item.quantity.value}',
                                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  // Harga Item (price * quantity)
                                  Text(
                                    'Rp${_formatCurrency(item.price * item.quantity.value)}',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: goldColor),
                                  ),
                                ],
                              ),
                            );
                          }),
                        )),

                        // Garis Pembatas
                        Divider(color: Colors.grey.shade200, thickness: 1, height: 24),

                        // Baris Total Pesanan
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pesanan',
                              style: TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                            Obx(() => Text(
                                  'Rp${_formatCurrency(controller.homeController.totalCartPrice)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: primaryColor,
                                  ),
                                )),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // KARTU 3: SPANDUK UMKM
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5EFEB), 
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.verified, color: goldColor, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Produk UMKM Terjamin Kualitas & Kebersihannya.',
                            style: TextStyle(color: Color(0xFF8B6B1B), fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // 2. BILAH AKSI KONFIRMASI PESANAN DI BAWAH (Bottom Bar)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                )
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.confirmOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26), // Kapsul membulat sesuai gambar
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'Konfirmasi Pesanan',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Pembantu untuk Membuat Label Form
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: primaryColor,
      ),
    );
  }

  // Widget Pembantu untuk Membuat TextField Form secara Konsisten
  Widget _buildTextField({required TextEditingController controller, required String hintText, int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryColor)),
      ),
    );
  }
}