import 'dart:io'; // Impor berkas File
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/edit_profile_controller.dart';

const Color primaryColor = Color(0xFF0F3D69); // Biru Gelap
const Color goldColor = Color(0xFFC18F00);    // Emas/Amber

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8), // Latar belakang hangat/warm off-white
      
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryColor),
          onPressed: () => Get.back(), // Kembali ke halaman sebelumnya
        ),
        title: const Text(
          'Ubah Data Diri',
          style: TextStyle(
            color: primaryColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Obx(() {
            final String path = controller.homeController.selectedProfilePath.value;
            return Padding(
              padding: const EdgeInsets.only(right: 16.0, top: 12.0, bottom: 12.0),
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: path.isNotEmpty
                      ? FileImage(File(path)) as ImageProvider
                      : (controller.homeController.userProfileUrl.value.isNotEmpty ? NetworkImage(controller.homeController.userProfileUrl.value) : null),
                  child: path.isEmpty && controller.homeController.userProfileUrl.value.isEmpty
                      ? const Icon(Icons.person, size: 16, color: Colors.grey)
                      : null,
                ),
              ),
            );
          })
        ],
      ),
      
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  
                  // FOTO PROFIL BESAR (KOSONG DEFAULT & MENDUKUNG KAMERA/GALERI NYATA)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Obx(() {
                        final String path = controller.homeController.selectedProfilePath.value;
                        return Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade200, // Lingkaran abu-abu kosong bawaan
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
                            ],
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(65),
                            child: path.isNotEmpty
                                ? Image.file(File(path), fit: BoxFit.cover)
                                : (controller.homeController.userProfileUrl.value.isNotEmpty
                                    ? Image.network(controller.homeController.userProfileUrl.value, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, size: 60, color: Colors.grey))
                                    : const Icon(Icons.person, size: 60, color: Colors.grey)), 
                          ),
                        );
                      }),
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: controller.homeController.changeProfilePhoto, // Mematikan tombol ganti foto
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(color: Color(0xFF8B6B1B), shape: BoxShape.circle),
                            child: const Icon(Icons.edit, color: Colors.white, size: 16),
                          ),
                        ),
                      )
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Teks Informasi Nama & Member Premium
                  Obx(() => Text(
                    controller.homeController.userName.value,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
                  )),
                  const SizedBox(height: 4),
                  const Text('Member Premium', style: TextStyle(fontSize: 13, color: Colors.grey)),

                  const SizedBox(height: 28),

                  _buildLabel('Nama Lengkap'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: controller.namaController,
                    hintText: 'Nama lengkap Anda',
                    prefixIcon: Icons.person_outline,
                  ),

                  const SizedBox(height: 16),

                  _buildLabel('Nomor Telepon'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: controller.teleponController,
                    hintText: 'Nomor telepon aktif',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildLabel('Email'),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
                        child: const Text('TERKUNCI', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: controller.emailController,
                    hintText: 'Alamat email Anda',
                    prefixIcon: Icons.email_outlined,
                    enabled: false, 
                  ),

                  const SizedBox(height: 16),

                  _buildLabel('Alamat Pengiriman'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: controller.alamatController,
                    hintText: 'Alamat pengiriman lengkap (Kosong secara bawaan)',
                    prefixIcon: Icons.location_on_outlined,
                    maxLines: 3,
                  ),

                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: const Color(0xFFE3EDF7), borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.verified_user_outlined, color: primaryColor, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Data Anda Aman', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryColor)),
                              SizedBox(height: 4),
                              Text('Kami menjamin privasi data diri Anda tetap terjaga.', style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.4)),
                            ],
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

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))]),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.saveChanges, // Menyimpan perubahan nyata ke Cloud Firestore
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('Simpan Perubahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryColor));
  }

  Widget _buildTextField({required TextEditingController controller, required String hintText, required IconData prefixIcon, int maxLines = 1, TextInputType keyboardType = TextInputType.text, bool enabled = true}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      enabled: enabled,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: Icon(prefixIcon, color: Colors.grey, size: 20),
        filled: true,
        fillColor: enabled ? const Color(0xFFFAFAFA) : Colors.grey.shade100, 
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryColor)),
      ),
    );
  }
}