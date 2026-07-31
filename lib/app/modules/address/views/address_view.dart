import 'dart:io'; // Impor berkas File untuk membaca foto profil lokal
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart'; // Impor HomeController untuk mengakses profil dinamis Anda
import '../controllers/address_controller.dart';

// --- KONSTANTA GLOBAL WARNA ---
const Color primaryColor = Color(0xFF0F3D69); // Biru Gelap
const Color goldColor = Color(0xFFC18F00); // Emas/Amber

class AddressView extends GetView<AddressController> {
  const AddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8), // Latar belakang hangat/warm off-white
      
      // Header AppBar Alamat Tersimpan
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryColor),
          onPressed: () => Get.back(), // Kembali ke halaman sebelumnya (Profil)
        ),
        title: const Text(
          'Alamat Tersimpan',
          style: TextStyle(
            color: primaryColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Mini Avatar Reaktif di Sebelah Kanan Atas Mengikuti Foto Profil yang Anda Ubah
          Padding(
            padding: const EdgeInsets.only(
              right: 16.0,
              top: 12.0,
              bottom: 12.0,
            ),
            child: Obx(() {
              final HomeController homeController = Get.find<HomeController>();
              final String path = homeController.selectedProfilePath.value;
              return Container(
                padding: const EdgeInsets.all(1.5),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: path.isNotEmpty
                      ? FileImage(File(path)) as ImageProvider
                      : (homeController.userProfileUrl.value.isNotEmpty
                          ? NetworkImage(homeController.userProfileUrl.value)
                          : null),
                  child: path.isEmpty && homeController.userProfileUrl.value.isEmpty
                      ? const Icon(Icons.person, size: 16, color: Colors.grey)
                      : null,
                ),
              );
            }),
          ),
        ],
      ),

      body: Column(
        children: [
          // 1. AREA KARTU DAFTAR ALAMAT YANG BISA DI-SCROLL (Sangat Ramping & Elegan)
          Expanded(
            child: Obx(() {
              if (controller.addresses.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.location_off_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Belum ada alamat tersimpan',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // DAFTAR KARTU ALAMAT (REAKTIF & DINAMIS)
                    Column(
                      children: List.generate(controller.addresses.length, (
                        index,
                      ) {
                        final item = controller.addresses[index];
                        final bool isRumah = item.type.toLowerCase() == 'rumah';

                        // Koreksi Huruf Kapital otomatis tipe alamat (misal: "rumah" -> "Rumah")
                        final String formattedType = item.type.isNotEmpty 
                            ? (item.type[0].toUpperCase() + item.type.substring(1).toLowerCase()) 
                            : '';

                        return GestureDetector(
                          // Klik di mana saja pada kartu untuk mengatur alamat ini sebagai alamat Utama
                          onTap: () => controller.setUtama(index),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: item.isUtama.value
                                    ? goldColor
                                    : Colors.grey.shade100,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 15,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Baris Atas: Ikon Tipe, Judul, Lencana Utama, & Tombol Aksi (Ubah/Hapus)
                                Row(
                                  children: [
                                    // Ikon di dalam bulatan berwarna pastel
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: isRumah
                                            ? const Color(0xFFFFF3D6)
                                            : const Color(0xFFE3EDF7),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isRumah
                                            ? Icons.home_outlined
                                            : Icons.business_outlined,
                                        color: isRumah
                                            ? goldColor
                                            : primaryColor,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 10),

                                    // Judul Tipe Alamat (Rumah/Kantor) yang sudah rapi huruf kapitalnya
                                    Text(
                                      formattedType,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: primaryColor,
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Lencana "Utama" Emas (Hanya muncul jika isUtama sejati)
                                    Obx(
                                      () => item.isUtama.value
                                          ? Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF9A825),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Text(
                                                'Utama',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),

                                    const Spacer(),

                                    // Tombol Aksi "Ubah" dengan frame opasitas halus yang cantik
                                    Material(
                                      color: primaryColor.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(10),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(10),
                                        onTap: () => controller.editAddress(index),
                                        child: const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Icon(Icons.edit_outlined, color: primaryColor, size: 18),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),

                                    // Tombol Aksi "Hapus" dengan frame opasitas halus yang cantik
                                    Material(
                                      color: Colors.red.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(10),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(10),
                                        onTap: () => controller.deleteAddress(index),
                                        child: const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 14),

                                // Informasi Penerima & No Telepon
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.phone,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Detail Alamat Pengiriman
                                Text(
                                  item.address,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 8),

                    // SPANDUK KURIR EKSPRES DI BAWAH DAFTAR
                    GestureDetector(
                      onTap: controller.contactCourier,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFE9EAEB,
                          ), // Warna abu-abu lembut sesuai gambar
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Butuh bantuan pengiriman?',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Hubungi kurir internal kami untuk layanan ekspres.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Ikon Truk Pengantar (Watermark Transparan di Kanan)
                            Opacity(
                              opacity: 0.2,
                              child: const Icon(
                                Icons.local_shipping_outlined,
                                color: primaryColor,
                                size: 44,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }),
          ),

          // 2. TOMBOL TAMBAH ALAMAT BARU DI BAGIAN PALING BAWAH (Bottom Bar)
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Get.toNamed(
                    Routes.ADD_ADDRESS,
                  ), // Menghubungkan halaman secara dinamis
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: primaryColor, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        26,
                      ), // Kapsul membulat sesuai gambar
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.add, color: primaryColor, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Tambah Alamat Baru',
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
}