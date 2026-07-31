import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../home/controllers/home_controller.dart';

class DetailController extends GetxController {
  // --- DATA PRODUK REAKTIF ---
  var productName = 'Telor Asin Bakar'.obs;
  var productImageUrl = 'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?q=80&w=500&auto=format&fit=crop'.obs;
  var rating = 4.9.obs;
  var reviewsCount = '120+'.obs;
  var description = 'Telor asin yang diproses dengan cara dibakar, menghasilkan aroma asap yang khas dan tekstur masir yang sempurna. Dibuat dari telur bebek pilihan dengan proses pengasinan tradisional yang terjaga kualitasnya.'.obs;

  // --- DATA PILIHAN PAKET ---
  final List<Map<String, dynamic>> packages = [
    {'label': 'Isi 6', 'price': 27000},
    {'label': 'Isi 10', 'price': 42000},
    {'label': 'Isi 15', 'price': 60000},
  ];

  // --- STATE REAKTIF NAVIGASI ---
  var selectedPackageIndex = 1.obs; // Default "Isi 10"
  var quantity = 1.obs;             

  final HomeController homeController = Get.find<HomeController>();

  // GETTER DINAMIS: Menghitung subtotal
  int get subtotal => packages[selectedPackageIndex.value]['price'] * quantity.value;

  // GETTER DINAMIS REAKTIF: Membaca jumlah stok khusus untuk jenis paket yang sedang dipilih
  int get currentPackageStock {
    final product = homeController.products.firstWhereOrNull((p) => p['name'] == productName.value);
    if (product != null) {
      String suffix = selectedPackageIndex.value == 0 ? '_6' : (selectedPackageIndex.value == 1 ? '_10' : '_15');
      return int.parse(product['stock$suffix'] ?? '0');
    }
    return 0;
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is Map<String, String>) {
      var args = Get.arguments as Map<String, String>;
      if (args['name'] != null) productName.value = args['name']!;
      if (args['imageUrl'] != null) productImageUrl.value = args['imageUrl']!;
      if (args['desc'] != null) description.value = args['desc']!;
    }
    
    // Set kuantitas awal disesuaikan dengan ketersediaan stok
    _adjustQuantityToStock();
  }

  // Mengganti pilihan paket (sekaligus menyesuaikan ulang jumlah pesanan & kunci stok)
  void selectPackage(int index) {
    selectedPackageIndex.value = index;
    _adjustQuantityToStock();
  }

  // Menyesuaikan kuantitas agar selalu valid sesuai stok yang ada
  void _adjustQuantityToStock() {
    int stock = currentPackageStock;
    if (stock <= 0) {
      quantity.value = 0; // Set 0 jika stok habis total
    } else {
      quantity.value = 1; // Set 1 jika stok tersedia
    }
  }

  // Menambah jumlah pesanan (DIKUNCI SECARA KETAT SESUAI STOK AKTIF)
  void incrementQuantity() {
    int stock = currentPackageStock;
    if (quantity.value < stock) {
      quantity.value++;
    } else {
      Get.snackbar(
        'Batas Stok Terpenuhi',
        'Persediaan paket ini terbatas hanya tinggal $stock paket saja.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.1),
        colorText: Colors.orange.shade800,
      );
    }
  }

  // Mengurangi jumlah pesanan
  void decrementQuantity() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  // MENAMBAH BARANG SECARA NYATA DENGAN VERIFIKASI BATAS STOK DALAM KERANJANG
  void addToCart() {
    int stock = currentPackageStock;

    if (stock <= 0) {
      Get.snackbar('Stok Habis', 'Mohon maaf, persediaan paket ini sedang habis.');
      return;
    }

    String packageName = packages[selectedPackageIndex.value]['label'];
    int packagePrice = packages[selectedPackageIndex.value]['price'];

    // Cari apakah barang yang sama sudah ada di keranjang untuk divalidasi total kuantitasnya
    var existingItem = homeController.cartItems.firstWhereOrNull(
      (item) => item.name == productName.value && item.package == 'Paket $packageName'
    );

    int currentInCart = existingItem != null ? existingItem.quantity.value : 0;
    int totalNewQuantity = currentInCart + quantity.value;

    // VALIDASI KETAT: Mencegah gabungan isi keranjang + pesanan baru melebihi kapasitas stok asli
    if (totalNewQuantity > stock) {
      int allowedToAdd = stock - currentInCart;
      Get.snackbar(
        'Gagal Menambahkan',
        'Batas maksimal pembelian terlampaui. Anda hanya diperbolehkan menambahkan maksimal $allowedToAdd paket lagi karena sudah ada $currentInCart di keranjang belanja.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.1),
        colorText: Colors.orange.shade800,
      );
      return;
    }

    if (existingItem != null) {
      existingItem.quantity.value = totalNewQuantity;
    } else {
      homeController.cartItems.add(
        CartItem(
          name: productName.value,
          package: 'Paket $packageName',
          price: packagePrice,
          quantity: quantity.value,
          imageUrl: productImageUrl.value,
        ),
      );
    }

    Get.back(); // Kembali ke Beranda

    Get.snackbar(
      'Berhasil Ditambahkan',
      '${quantity.value}x ${productName.value} ($packageName) masuk ke keranjang belanja.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}