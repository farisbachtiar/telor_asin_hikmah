import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Cloud Firestore
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart'; // Impor GetStorage
import 'package:image_picker/image_picker.dart';
import '../../../routes/app_pages.dart';

// --- KELAS MODEL CART ITEM ---
class CartItem {
  final String name;
  final String package;
  final int price;
  final RxInt quantity;
  final String imageUrl;

  CartItem({
    required this.name,
    required this.package,
    required this.price,
    required int quantity,
    required this.imageUrl,
  }) : quantity = quantity.obs;
}

class HomeController extends GetxController {
  var selectedTab = 0.obs;

  // --- DATA PROFIL USER ---
  var userName = 'Pengguna Baru'.obs;
  var userEmail = ''.obs;
  var userPhone = ''.obs;
  var userAddress = ''.obs;
  var userProfileUrl = ''.obs;

  var selectedProfilePath = ''.obs;

  final _box = GetStorage();
  final ImagePicker _picker = ImagePicker();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- PENAMBAHAN: KONTROLER & VARIABEL REAKTIF PENCARIAN ---
  final searchController = TextEditingController();
  var searchQuery = ''.obs;

  // --- STATE PENYARING KATEGORI REAKTIF (.obs) ---
  var selectedCategory = 'Semua'.obs; // Default ke "Semua" di awal
  final List<String> categories = [
    'Semua',
    'Rebus',
    'Bakar',
    'Panggang',
    'Pindang',
  ];

  // --- DAFTAR PRODUK UTAMA REAKTIF (Cloud Firestore) ---
  final RxList<Map<String, String>> products = <Map<String, String>>[].obs;

  var cartItems = <CartItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    listenToAuthChanges();
    listenToFirestoreProducts();
  }

  // Membaca live data produk dari Firestore tanpa ada fungsi seeding paksa
  void listenToFirestoreProducts() {
    _firestore.collection('products').snapshots().listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        products.value = snapshot.docs.map((doc) {
          Map<String, String> item = {};
          doc.data().forEach((key, value) {
            item[key] = value.toString();
          });
          item['id'] = doc.id;
          return item;
        }).toList();
        products.refresh();
      } else {
        // Jika kosong, biarkan kosong agar admin bisa memasukkan produk sendiri secara mandiri
        products.clear();
        products.refresh();
      }
    });
  }

  void listenToAuthChanges() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        _firestore.collection('users').doc(user.uid).snapshots().listen((
          doc,
        ) async {
          if (doc.exists) {
            userName.value = doc.data()?['name'] ?? 'Pengguna Baru';
            userEmail.value = doc.data()?['email'] ?? '';
            userPhone.value = doc.data()?['phone'] ?? '';
            userAddress.value = doc.data()?['address'] ?? '';
          } else {
            await _firestore.collection('users').doc(user.uid).set({
              'name': user.displayName ?? 'Pengguna Baru',
              'email': user.email ?? '',
              'phone': '',
              'address': '',
            });
          }
        });

        String? savedPath = _box.read('profile_path_${user.uid}');
        if (savedPath != null && savedPath.isNotEmpty) {
          selectedProfilePath.value = savedPath;
        } else {
          selectedProfilePath.value = '';
        }
      } else {
        userName.value = 'Pengguna Baru';
        userEmail.value = '';
        userPhone.value = '';
        userAddress.value = '';
        selectedProfilePath.value = '';
      }
    });
  }

  void changeProfilePhoto() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Foto Profil',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F3D69),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_outlined,
                color: Color(0xFF0F3D69),
              ),
              title: const Text(
                'Ambil dari Kamera',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              onTap: () => _pickImage(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: Color(0xFF0F3D69),
              ),
              title: const Text(
                'Pilih dari Galeri',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              onTap: () => _pickImage(ImageSource.gallery),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 80,
      );
      if (image != null) {
        selectedProfilePath.value = image.path;

        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          _box.write('profile_path_${user.uid}', image.path);
        }

        Get.back();
        Get.snackbar(
          'Foto Diperbarui',
          'Foto profil Anda berhasil disimpan.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Gagal mengakses foto: ${e.toString()}');
    }
  }

  // --- PERBAIKAN UTAMA: MENYARING PRODUK SECARA DINAMIS BERDASARKAN KATEGORI & KATA KUNCI PENCARIAN ---
  List<Map<String, String>> get filteredProducts {
    List<Map<String, String>> tempProducts = products;

    // 1. Saring berdasarkan Kategori Pilihan (jika tidak memilih "Semua")
    if (selectedCategory.value != 'Semua') {
      tempProducts = tempProducts.where((product) {
        final name = product['name']?.toLowerCase() ?? '';
        return name.contains(selectedCategory.value.toLowerCase());
      }).toList();
    }

    // 2. Saring berdasarkan Kata Kunci Pencarian (jika kolom pencarian tidak kosong)
    if (searchQuery.value.trim().isNotEmpty) {
      final query = searchQuery.value.toLowerCase().trim();
      tempProducts = tempProducts.where((product) {
        final name = product['name']?.toLowerCase() ?? '';
        final desc = product['desc']?.toLowerCase() ?? '';
        return name.contains(query) || desc.contains(query);
      }).toList();
    }

    return tempProducts;
  }

  // Mengubah pilihan kategori filter aktif
  void changeCategory(String category) {
    selectedCategory.value = category;
  }

  int get totalItems {
    int total = 0;
    for (var item in cartItems) {
      total += item.quantity.value;
    }
    return total;
  }

  int get totalCartPrice {
    int total = 0;
    for (var item in cartItems) {
      total += item.price * item.quantity.value;
    }
    return total;
  }

  void incrementCartItem(int index) {
    final item = cartItems[index];
    final product = products.firstWhereOrNull((p) => p['name'] == item.name);
    if (product != null) {
      String suffix = '';
      if (item.package.contains('Isi 6')) suffix = '_6';
      if (item.package.contains('Isi 10')) suffix = '_10';
      if (item.package.contains('Isi 15')) suffix = '_15';

      int availableStock = int.parse(product['stock$suffix'] ?? '0');
      if (item.quantity.value < availableStock) {
        item.quantity.value++;
        cartItems.refresh();
      } else {
        Get.snackbar(
          'Batas Stok Terpenuhi',
          'Anda tidak dapat memesan melebihi batas stok tersedia ($availableStock paket).',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  void decrementCartItem(int index) {
    if (cartItems[index].quantity.value > 1) {
      cartItems[index].quantity.value--;
      cartItems.refresh();
    }
  }

  void removeCartItem(int index) {
    String name = cartItems[index].name;
    cartItems.removeAt(index);
    Get.snackbar(
      'Dihapus',
      '$name berhasil dikeluarkan dari keranjang.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void checkout() async {
    if (cartItems.isEmpty) {
      Get.snackbar(
        'Keranjang Kosong',
        'Silakan tambahkan produk terlebih dahulu sebelum checkout.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.1),
        colorText: Colors.orange.shade800,
      );
      return;
    }

    for (var item in cartItems) {
      var product = products.firstWhereOrNull((p) => p['name'] == item.name);
      if (product != null && product['id'] != null) {
        String suffix = '';
        if (item.package.contains('Isi 6')) suffix = '_6';
        if (item.package.contains('Isi 10')) suffix = '_10';
        if (item.package.contains('Isi 15')) suffix = '_15';

        if (suffix.isNotEmpty) {
          int currentStock = int.parse(product['stock$suffix'] ?? '0');
          currentStock -= item.quantity.value;
          if (currentStock < 0) currentStock = 0;

          await _firestore.collection('products').doc(product['id']).update({
            'stock$suffix': currentStock.toString(),
          });
        }
      }
    }

    Get.toNamed(Routes.CHECKOUT);
  }

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void logout() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Konfirmasi Keluar',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F3D69),
          ),
        ),
        content: const Text('Apakah Anda yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Tidak', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await FirebaseAuth.instance.signOut();
              Get.offAllNamed(Routes.LOGIN);
              Get.snackbar(
                'Keluar Berhasil',
                'Anda telah keluar dari akun.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text(
              'Ya',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void onClose() {
    searchController.dispose(); // Hapus kontroler input pencarian dari memori saat controller ditutup
    super.onClose();
  }
}