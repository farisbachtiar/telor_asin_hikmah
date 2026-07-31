import 'dart:async'; // Impor StreamSubscription untuk menangani penutupan koneksi aman
import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_auth/firebase_auth.dart'; // Impor Firebase Auth
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';

// --- KELAS MODEL ALAMAT (Reaktif) ---
class AddressItem {
  final String id;
  final String type; // 'Rumah' atau 'Kantor'
  final String name;
  final String phone;
  final String address;
  final String? mapImageUrl;
  final RxBool isUtama;

  AddressItem({
    required this.id,
    required this.type,
    required this.name,
    required this.phone,
    required this.address,
    this.mapImageUrl,
    required bool isUtama,
  }) : isUtama = isUtama.obs;
}

class AddressController extends GetxController {
  // Daftar alamat reaktif (.obs) - Sekarang diubah menjadi kosong bawaan untuk pengguna baru
  var addresses = <AddressItem>[].obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Variabel untuk melacak status koneksi database agar tidak terjadi kebocoran data antar-akun
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<QuerySnapshot>? _addressSubscription;

  @override
  void onInit() {
    super.onInit();
    listenToAuthAndAddresses(); // Mulai mendengarkan secara reaktif perubahan login akun Anda
  }

  // PERBAIKAN: Memutus paksa koneksi akun lama & membuka koneksi baru sesuai akun yang aktif saat itu
  void listenToAuthAndAddresses() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((User? user) {
      // Putus koneksi aliran data alamat lama jika ada
      _addressSubscription?.cancel();

      if (user != null) {
        // Hanya memuat subkoleksi alamat milik UID user yang sedang login aktif saat ini saja
        _addressSubscription = _firestore
            .collection('users')
            .doc(user.uid)
            .collection('addresses')
            .snapshots()
            .listen((snapshot) {
          addresses.value = snapshot.docs.map((doc) {
            final data = doc.data();
            return AddressItem(
              id: doc.id, // ID Dokumen Firestore
              type: data['type'] ?? '',
              name: data['name'] ?? '',
              phone: data['phone'] ?? '',
              address: data['address'] ?? '',
              mapImageUrl: data['mapImageUrl'],
              isUtama: data['isUtama'] ?? false,
            );
          }).toList();
          addresses.refresh();
        });
      } else {
        // Jika user logout, langsung bersihkan daftar alamat di layar HP Anda
        addresses.clear();
        addresses.refresh();
      }
    });
  }

  // Mengubah alamat utama di subkoleksi dan sekaligus sinkron ke profil utama user di Cloud
  void setUtama(int index) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      // 1. Update status 'isUtama' untuk semua dokumen alamat di subkoleksi Firestore
      for (int i = 0; i < addresses.length; i++) {
        bool isUtama = (i == index);
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('addresses')
            .doc(addresses[i].id)
            .update({'isUtama': isUtama});
      }

      // 2. SINKRONISASI NYATA: Update kolom 'address' di dokumen profil utama user agar langsung tampil di Ubah Data Diri!
      await _firestore.collection('users').doc(user.uid).update({
        'address': addresses[index].address,
      });

      Get.back(); // Tutup loading

      Get.snackbar(
        'Alamat Utama Berubah',
        'Alamat ${addresses[index].type} kini menjadi Alamat Utama pengiriman.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Gagal merubah alamat utama: ${e.toString()}');
    }
  }

  // Mengaktifkan fungsi editAddress sesungguhnya (Bukan Dummy Lagi)
  void editAddress(int index) {
    final item = addresses[index];
    // Navigasi ke halaman tambah alamat dengan membawa data alamat aktif untuk diedit
    Get.toNamed(Routes.ADD_ADDRESS, arguments: item);
  }

  // Menghapus alamat dari daftar (dengan dialog konfirmasi)
  void deleteAddress(int index) {
    final item = addresses[index];
    String type = item.type;
    
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Alamat', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
        content: Text('Apakah Anda yakin ingin menghapus alamat $type dari daftar?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(), // Tutup dialog
            child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                // 1. Hapus dokumen dari subkoleksi Firestore
                await _firestore
                    .collection('users')
                    .doc(user.uid)
                    .collection('addresses')
                    .doc(item.id)
                    .delete();

                // 2. Jika alamat yang dihapus adalah alamat Utama, bersihkan kolom 'address' di profil utama
                if (item.isUtama.value) {
                  await _firestore.collection('users').doc(user.uid).update({
                    'address': '',
                  });
                }
              }

              Get.back(); // Tutup dialog
              Get.snackbar(
                'Berhasil Dihapus',
                'Alamat $type telah dihapus dari daftar.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void addAddress() {
    Get.toNamed('/add-address');
  }

  void contactCourier() {
    Get.snackbar(
      'Hubungi Kurir',
      'Mengarahkan Anda ke WhatsApp kurir ekspres internal kami.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    // Matikan semua aliran data pendengar di latar belakang saat halaman ditutup untuk efisiensi memori HP
    _authSubscription?.cancel();
    _addressSubscription?.cancel();
    super.onClose();
  }
}