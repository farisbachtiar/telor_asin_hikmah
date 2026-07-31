import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/edit_product_controller.dart';

const Color primaryColor = Color(0xFF0F3D69); // Biru Gelap
const Color goldColor = Color(0xFFC18F00);    // Emas/Amber

class EditProductView extends GetView<EditProductController> {
  const EditProductView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF8),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: primaryColor), onPressed: () => Get.back()),
        title: const Text('Ubah Produk', style: TextStyle(color: primaryColor, fontSize: 20, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0, top: 12.0, bottom: 12.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(12)),
              child: const Center(child: Text('Admin', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: controller.changeProductPhoto,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Obx(() {
                          final path = controller.selectedImagePath.value;
                          return Container(
                            width: double.infinity,
                            height: 200,
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade300, width: 1.5)),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: path.isEmpty
                                  ? const Center(child: Icon(Icons.camera_alt_outlined, size: 28, color: Colors.grey))
                                  : (path.startsWith('http')
                                      ? Image.network(path, fit: BoxFit.cover)
                                      : Image.file(File(path), fit: BoxFit.cover)),
                            ),
                          );
                        }),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(color: Color(0xFF8B6B1B), shape: BoxShape.circle),
                            child: const Icon(Icons.edit, color: Colors.white, size: 16),
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildLabel('Nama Produk'),
                  const SizedBox(height: 8),
                  _buildTextField(controller: controller.nameController, hintText: 'Nama lengkap produk Anda'),
                  const SizedBox(height: 20),
                  _buildLabel('Deskripsi Produk'),
                  const SizedBox(height: 8),
                  _buildTextField(controller: controller.descController, hintText: 'Jelaskan keunggulan produk telor asin Anda...', maxLines: 4),
                  const SizedBox(height: 20),
                  
                  // INPUT KELOLA STOK INDEPENDEN TIGA PAKET
                  Row(
                    children: const [
                      Icon(Icons.inventory_2_outlined, color: goldColor, size: 20),
                      SizedBox(width: 8),
                      Text('Stok per Paket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildStockInput('Stok Isi 6', controller.stock6Controller),
                  _buildStockInput('Stok Isi 10', controller.stock10Controller),
                  _buildStockInput('Stok Isi 15', controller.stock15Controller),

                  const SizedBox(height: 24),
                  Row(
                    children: const [
                      Icon(Icons.payments_outlined, color: goldColor, size: 20),
                      SizedBox(width: 8),
                      Text('Harga per Paket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildPriceInput('Isi 6', controller.price6Controller),
                  _buildPriceInput('Isi 10', controller.price10Controller),
                  _buildPriceInput('Isi 15', controller.price15Controller),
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
                child: ElevatedButton.icon(
                  onPressed: controller.updateProduct,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: const Text('Simpan Perubahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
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

  // Widget pembantu pembuat form input stok
  Widget _buildStockInput(String label, TextEditingController textController) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primaryColor)),
          ),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: textController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFFAFAFA),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryColor)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceInput(String label, TextEditingController textController) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primaryColor)),
          ),
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: textController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: 'Rp ',
                prefixStyle: const TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                hintText: '0',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFFAFAFA),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryColor)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}