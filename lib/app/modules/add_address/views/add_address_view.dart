import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/add_address_controller.dart';

// --- KONSTANTA GLOBAL WARNA ---
const Color primaryColor = Color(0xFF0F3D69); // Biru Gelap
const Color goldColor = Color(0xFFC18F00);    // Emas/Amber

class AddAddressView extends GetView<AddAddressController> {
  const AddAddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8), // Latar belakang hangat
      
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryColor),
          onPressed: () => Get.back(), // Kembali ke halaman sebelumnya
        ),
        title: const Text(
          'Tambah Alamat Baru',
          style: TextStyle(
            color: primaryColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  // FORM INPUT: LABEL ALAMAT
                  _buildLabel('Label Alamat'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: controller.labelController,
                    hintText: 'Rumah / Kantor / Apartemen',
                    suffixIcon: Icons.tag,
                  ),

                  const SizedBox(height: 16),

                  // FORM INPUT: NAMA PENERIMA
                  _buildLabel('Nama Penerima'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: controller.namaController,
                    hintText: 'Nama Lengkap',
                    suffixIcon: Icons.person_outline,
                  ),

                  const SizedBox(height: 16),

                  // FORM INPUT: NOMOR TELEPON
                  _buildLabel('Nomor Telepon'),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            '+62',
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildTextField(
                          controller: controller.teleponController,
                          hintText: '812 3456 7890',
                          suffixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 1. DROPDOWN REAKTIF PROVINSI
                  _buildDynamicDropdown(
                    label: 'Provinsi',
                    hint: 'Pilih Provinsi',
                    items: controller.provinces,
                    selectedId: controller.selectedProvinceId,
                    onChanged: controller.onProvinceChanged,
                  ),

                  const SizedBox(height: 16),

                  // 2. DROPDOWN REAKTIF KOTA / KABUPATEN
                  _buildDynamicDropdown(
                    label: 'Kota / Kabupaten',
                    hint: 'Pilih Kota/Kabupaten',
                    items: controller.regencies,
                    selectedId: controller.selectedRegencyId,
                    onChanged: controller.onRegencyChanged,
                  ),

                  const SizedBox(height: 16),

                  // 3. DROPDOWN REAKTIF KECAMATAN
                  _buildDynamicDropdown(
                    label: 'Kecamatan',
                    hint: 'Pilih Kecamatan',
                    items: controller.districts,
                    selectedId: controller.selectedDistrictId,
                    onChanged: controller.onDistrictChanged,
                  ),

                  const SizedBox(height: 16),

                  // 4. MODIFIKASI: Menambahkan Dropdown reaktif baru khusus untuk pilihan Desa/Kelurahan
                  _buildDynamicDropdown(
                    label: 'Desa / Kelurahan',
                    hint: 'Pilih Desa/Kelurahan',
                    items: controller.villages,
                    selectedId: controller.selectedVillageId,
                    onChanged: controller.onVillageChanged,
                  ),

                  const SizedBox(height: 16),

                  // FORM INPUT: ALAMAT LENGKAP
                  _buildLabel('Alamat Lengkap'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: controller.alamatController,
                    hintText: 'Nama Jalan, Nomor Rumah, RT/RW',
                    maxLines: 3,
                  ),

                  const SizedBox(height: 24),

                  // TOGGLE SWITCH: JADIKAN ALAMAT UTAMA
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Jadikan alamat utama',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'PENGIRIMAN DEFAULT',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Obx(() => Switch(
                              value: controller.isUtama.value,
                              onChanged: controller.toggleUtama,
                              activeColor: const Color(0xFF8B6B1B), 
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // BILAH AKSI TOMBOL SIMPAN DI BAGIAN PALING BAWAH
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
                child: ElevatedButton.icon(
                  onPressed: controller.saveAddress,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: const Text(
                    'Simpan Alamat',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26), 
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    IconData? suffixIcon, 
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: Colors.grey, size: 20) : null,
        filled: true,
        fillColor: enabled ? const Color(0xFFFAFAFA) : Colors.grey.shade100,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor),
        ),
      ),
    );
  }

  Widget _buildDynamicDropdown({
    required String label,
    required String hint,
    required List<Map<String, dynamic>> items,
    required RxString selectedId,
    required Function(String id, String name) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 6),
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: Text(hint, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                  value: selectedId.value.isEmpty ? null : selectedId.value,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                  items: items.map((Map<String, dynamic> item) {
                    return DropdownMenuItem<String>(
                      value: item['id'].toString(),
                      child: Text(
                        item['name'].toString(), 
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                    );
                  }).toList(),
                  onChanged: (newId) {
                    if (newId != null) {
                      final name = items.firstWhere((item) => item['id'].toString() == newId)['name'];
                      onChanged(newId, name);
                    }
                  },
                ),
              ),
            )),
      ],
    );
  }
}