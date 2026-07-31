import 'dart:convert'; // Impor converter JSON
import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_auth/firebase_auth.dart'; // Impor Firebase Auth
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http; // Impor paket HTTP
import '../../address/controllers/address_controller.dart';

class AddAddressController extends GetxController {
  // Controller untuk menangkap input teks form
  final labelController = TextEditingController();
  final namaController = TextEditingController();
  final teleponController = TextEditingController();
  final alamatController = TextEditingController();

  // --- DATA DAFTAR WILAYAH REAKTIF (.obs) ---
  var provinces = <Map<String, dynamic>>[].obs;
  var regencies = <Map<String, dynamic>>[].obs;
  var districts = <Map<String, dynamic>>[].obs;
  var villages = <Map<String, dynamic>>[].obs; 

  // --- STATE REAKTIF ID WILAYAH TERPILIH ---
  var selectedProvinceId = ''.obs;
  var selectedRegencyId = ''.obs;
  var selectedDistrictId = ''.obs;
  var selectedVillageId = ''.obs; 

  // --- STATE REAKTIF NAMA WILAYAH TERPILIH ---
  var selectedProvinsi = ''.obs;
  var selectedKota = ''.obs;
  var selectedKecamatan = ''.obs;
  var selectedDesa = ''.obs; 

  // Status Alamat Utama (Toggle Switch - Diatur TRUE secara default sesuai permintaan Anda)
  var isUtama = true.obs; 

  // PERBAIKAN: Variabel penampung mode pengeditan (Edit Mode)
  AddressItem? editingItem;
  bool get isEditing => editingItem != null;

  final AddressController addressController = Get.find<AddressController>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    fetchProvinces(); // Ambil daftar semua Provinsi pertama kali saat halaman dibuka
    
    // PERBAIKAN: Jika masuk ke halaman ini dengan arguments, tandanya sedang melakukan EDIT alamat
    if (Get.arguments != null && Get.arguments is AddressItem) {
      editingItem = Get.arguments as AddressItem;
      
      // Isi form field otomatis dengan data lama Anda yang ingin diedit
      labelController.text = editingItem!.type;
      namaController.text = editingItem!.name;
      isUtama.value = editingItem!.isUtama.value;
      
      // Mengubah +62 kembali menjadi input biasa agar tidak dobel
      String rawPhone = editingItem!.phone;
      if (rawPhone.startsWith('+62 ')) {
        teleponController.text = rawPhone.replaceFirst('+62 ', '');
      } else {
        teleponController.text = rawPhone;
      }
      
      // Isi kolom alamat dengan data alamat lama
      alamatController.text = editingItem!.address;
    }
  }

  // 1. MENGAMBIL DAFTAR PROVINSI SE-INDONESIA DARI INTERNET (REAL-TIME)
  Future<void> fetchProvinces() async {
    try {
      final response = await http.get(Uri.parse('https://emsifa.github.io/api-wilayah-indonesia/api/provinces.json'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        provinces.value = List<Map<String, dynamic>>.from(data);
      }
    } catch (e) {
      Get.snackbar('Koneksi Lambat', 'Gagal memuat daftar Provinsi: ${e.toString()}');
    }
  }

  // 2. MENGAMBIL DAFTAR KOTA/KABUPATEN
  Future<void> fetchRegencies(String provinceId) async {
    try {
      final response = await http.get(Uri.parse('https://emsifa.github.io/api-wilayah-indonesia/api/regencies/$provinceId.json'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        regencies.value = List<Map<String, dynamic>>.from(data);
      }
    } catch (e) {
      Get.snackbar('Koneksi Lambat', 'Gagal memuat daftar Kota: ${e.toString()}');
    }
  }

  // 3. MENGAMBIL DAFTAR KECAMATAN
  Future<void> fetchDistricts(String regencyId) async {
    try {
      final response = await http.get(Uri.parse('https://emsifa.github.io/api-wilayah-indonesia/api/districts/$regencyId.json'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        districts.value = List<Map<String, dynamic>>.from(data);
      }
    } catch (e) {
      Get.snackbar('Koneksi Lambat', 'Gagal memuat daftar Kecamatan: ${e.toString()}');
    }
  }

  // 4. MENGAMBIL DAFTAR DESA/KELURAHAN SECARA DINAMIS
  Future<void> fetchVillages(String districtId) async {
    try {
      final response = await http.get(Uri.parse('https://emsifa.github.io/api-wilayah-indonesia/api/villages/$districtId.json'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        villages.value = List<Map<String, dynamic>>.from(data);
      }
    } catch (e) {
      Get.snackbar('Koneksi Lambat', 'Gagal memuat daftar Desa: ${e.toString()}');
    }
  }

  // --- LOGIKA BERTAHAP SELEKSI WILAYAH ---

  void onProvinceChanged(String id, String name) {
    selectedProvinceId.value = id;
    selectedProvinsi.value = name;

    // Reset pilihan di bawahnya
    selectedRegencyId.value = '';
    selectedKota.value = '';
    selectedDistrictId.value = '';
    selectedKecamatan.value = '';
    selectedVillageId.value = '';
    selectedDesa.value = '';
    regencies.clear();
    districts.clear();
    villages.clear();

    fetchRegencies(id); 
  }

  void onRegencyChanged(String id, String name) {
    selectedRegencyId.value = id;
    selectedKota.value = name;

    // Reset pilihan di bawahnya
    selectedDistrictId.value = '';
    selectedKecamatan.value = '';
    selectedVillageId.value = '';
    selectedDesa.value = '';
    districts.clear();
    villages.clear();

    fetchDistricts(id); 
  }

  void onDistrictChanged(String id, String name) {
    selectedDistrictId.value = id;
    selectedKecamatan.value = name;

    // Reset pilihan di bawahnya
    selectedVillageId.value = '';
    selectedDesa.value = '';
    villages.clear();

    fetchVillages(id); 
  }

  void onVillageChanged(String id, String name) {
    selectedVillageId.value = id;
    selectedDesa.value = name;
  }

  void toggleUtama(bool value) {
    isUtama.value = value;
  }

  // Fungsi menyimpan/memperbarui alamat ke database nyata Cloud Firestore
  void saveAddress() async {
    String label = labelController.text.trim();
    String nama = namaController.text.trim();
    String telepon = teleponController.text.trim();
    String alamat = alamatController.text.trim();

    // Validasi input: dalam mode edit, kita tidak perlu memvalidasi dropdown provinsi baru jika tidak diubah
    if (label.isEmpty || nama.isEmpty || telepon.isEmpty || alamat.isEmpty) {
      Get.snackbar(
        'Gagal Menyimpan',
        'Semua kolom input wajib diisi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    // Jika membuat alamat baru, wajib memilih wilayah dari dropdown API
    if (!isEditing && 
        (selectedProvinsi.value.isEmpty || 
         selectedKota.value.isEmpty || 
         selectedKecamatan.value.isEmpty ||
         selectedDesa.value.isEmpty)) {
      Get.snackbar(
        'Gagal Menyimpan',
        'Silakan lengkapi pilihan wilayah pengiriman Anda (Provinsi, Kota, Kecamatan, Desa).',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    // Menyusun alamat lengkap otomatis untuk alamat baru
    String alamatLengkap = isEditing 
        ? alamat 
        : '$alamat, Desa/Kel. ${selectedDesa.value}, Kec. ${selectedKecamatan.value}, ${selectedKota.value}, ${selectedProvinsi.value}';

    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // 1. Jika alamat baru diset sebagai Utama, matikan semua alamat Utama lama di Firestore terlebih dahulu
        if (isUtama.value) {
          final existingAddresses = await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('addresses')
              .get();
          
          for (var doc in existingAddresses.docs) {
            // Hindari mengubah diri sendiri jika dalam mode edit
            if (isEditing && doc.id == editingItem!.id) continue;
            await doc.reference.update({'isUtama': false});
          }
        }

        final addressData = {
          'type': label,
          'name': nama,
          'phone': '+62 $telepon',
          'address': alamatLengkap,
          'isUtama': isUtama.value,
          'mapImageUrl': isUtama.value 
              ? 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/16/Map_of_Menteng%2C_Jakarta.svg/512px-Map_of_Menteng%2C_Jakarta.svg.png'
              : null,
        };

        if (isEditing) {
          // UPDATE ALAMAT YANG SUDAH ADA
          await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('addresses')
              .doc(editingItem!.id)
              .update(addressData);
        } else {
          // SIMPAN SEBAGAI DOKUMEN BARU DI FIRESTORE
          await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('addresses')
              .add(addressData);
        }

        // 3. SINKRONISASI UTAMA: Jika diset Utama, update langsung kolom 'address' di dokumen profil utama user
        if (isUtama.value) {
          await _firestore.collection('users').doc(user.uid).update({
            'address': alamatLengkap,
          });
        }
      }

      Get.back(); // Tutup loading
      Get.back(); // Kembali ke halaman Alamat Tersimpan / Checkout

      Get.snackbar(
        isEditing ? 'Alamat Diperbarui' : 'Alamat Disimpan',
        isEditing 
            ? 'Alamat "$label" berhasil diperbarui secara permanen.'
            : 'Alamat "$label" berhasil disimpan secara permanen di database Cloud!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.back();
      Get.snackbar(
        'Gagal Menyimpan',
        'Terjadi kesalahan saat mengirim data ke server: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    labelController.dispose();
    namaController.dispose();
    teleponController.dispose();
    alamatController.dispose();
    super.onClose();
  }
}