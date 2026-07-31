import 'dart:io'; // Impor berkas File
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../controllers/home_controller.dart';

const Color primaryColor = Color(0xFF0F3D69); // Biru Gelap Header
const Color goldColor = Color(0xFFC18F00);    // Warna menu aktif

String _formatCurrency(int amount) {
  if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(0)}.000';
  }
  return amount.toString();
}

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8), // Latar belakang hangat/warm off-white
      
      body: Obx(() {
        switch (controller.selectedTab.value) {
          case 0:
            return _buildHomeTab(context);
          case 1:
            return _buildCartTab();
          case 2:
            return _buildProfileTab();
          default:
            return _buildHomeTab(context);
        }
      }),

      // BILAH NAVIGASI BAWAH (Bottom Navigation Bar)
      bottomNavigationBar: Obx(() => BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: goldColor,
        unselectedItemColor: Colors.grey.shade500,
        currentIndex: controller.selectedTab.value,
        onTap: controller.changeTab,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Keranjang'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      )),
    );
  }

  // ==========================================
  // TAB 1: BERANDA PREMIUM DENGAN REAL-TIME CATEGORY & SEARCH FILTERING
  // ==========================================
  Widget _buildHomeTab(BuildContext context) {
    return Column(
      children: [
        // Header Lengkung Biru Gelap dengan Search Bar
        Container(
          decoration: const BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.only(top: 16, bottom: 24, left: 20, right: 20),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(() => Text(
                          'Hi, ${controller.userName.value}',
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w500),
                        )),
                        const SizedBox(height: 4),
                        const Text(
                          'Telor Asin Hikmah',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.1),
                        ),
                      ],
                    ),
                    
                    // PERBAIKAN 2: Keranjang Belanja Ber-Badge Dinamis Mengikuti Jumlah Isi Keranjang Real-time
                    Obx(() => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => controller.changeTab(1), 
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 28),
                          Positioned(
                            right: -4,
                            top: -4,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Color(0xFFF9A825), shape: BoxShape.circle),
                              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                              child: Center(
                                child: Text(
                                  '${controller.totalItems}', // Nilai reaktif total item dalam keranjang
                                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    )),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // PERBAIKAN 1: Mengubah Bilah Pencarian Menjadi TextField Aktif yang Responsif & Dapat Diketik
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
                    ]
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Colors.grey, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: controller.searchController,
                          onChanged: (value) {
                            controller.searchQuery.value = value; // Memperbarui kata kunci pencarian secara langsung
                          },
                          style: const TextStyle(fontSize: 14, color: Colors.black87),
                          decoration: InputDecoration(
                            hintText: 'Cari telor asin masir...',
                            hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                            // Menampilkan tombol "Silang (X)" untuk membersihkan teks pencarian secara instan jika ada teks
                            suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                                ? GestureDetector(
                                    onTap: () {
                                      controller.searchController.clear();
                                      controller.searchQuery.value = '';
                                    },
                                    child: const Icon(Icons.clear, color: Colors.grey, size: 18),
                                  )
                                : const SizedBox.shrink()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Konten Scrollable Home
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pilih telor asin favoritmu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor)),
                const SizedBox(height: 4),
                const Text('Kualitas premium dari peternakan pilihan', style: TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 20),
                
                // 1. LIMA BUAH TAB FILTER KATEGORI HORIZONTAL REAKTIF (.obs)
                const Text('Kategori Pilihan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor)),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(controller.categories.length, (index) {
                      final category = controller.categories[index];
                      return Obx(() {
                        bool isActive = controller.selectedCategory.value == category;
                        return _buildCategoryChip(
                          category, 
                          _getCategoryIcon(category), 
                          isActive,
                          () => controller.changeCategory(category), 
                        );
                      });
                    }),
                  ),
                ),

                const SizedBox(height: 24),

                // 2. KATALOG DENGAN DESAIN GRID 2 KOLOM (Dinamis & Terfilter)
                const Text('Katalog Produk Premium', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor)),
                const SizedBox(height: 12),
                Obx(() {
                  final filteredProducts = controller.filteredProducts; 
                  
                  if (filteredProducts.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Column(
                          children: const [
                            Icon(Icons.egg_alt_outlined, size: 48, color: Colors.grey),
                            SizedBox(height: 12),
                            Text(
                              'Produk kategori ini sedang kosong',
                              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(), 
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.70, 
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      final String imgUrl = product['imageUrl'] ?? '';
                      
                      final int s6 = int.parse(product['stock_6'] ?? '0');
                      final int s10 = int.parse(product['stock_10'] ?? '0');
                      final int s15 = int.parse(product['stock_15'] ?? '0');
                      final int totalStock = s6 + s10 + s15;

                      return GestureDetector(
                        onTap: () => Get.toNamed(Routes.DETAIL, arguments: product),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4)),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 6,
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                                  child: imgUrl.startsWith('http')
                                      ? Image.network(imgUrl, width: double.infinity, fit: BoxFit.cover)
                                      : Image.file(File(imgUrl), width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: Colors.grey.shade100, child: const Icon(Icons.image, color: Colors.grey))),
                                ),
                              ),
                              Expanded(
                                flex: 5,
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(product['name']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                                      Text(product['desc']!, style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                                      Text(product['price']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: goldColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                                      // Lencana Informasi Stok di Baris Bawah
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: totalStock > 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          totalStock > 0 ? 'Stok: $totalStock' : 'Stok Habis',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: totalStock > 0 ? Colors.green.shade800 : Colors.red.shade800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
                
                const SizedBox(height: 24),

                // 3. SPANDUK GARANSI MASIR ASLI
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(16)),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Garansi Masir', 
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Jika telur tidak masir atau berminyak, kami ganti baru!', 
                            style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.4),
                          ),
                        ],
                      ),
                      Positioned(right: -10, bottom: -10, child: Opacity(opacity: 0.1, child: const Icon(Icons.verified_outlined, color: Colors.white, size: 70))),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 2: KERANJANG 
  // ==========================================
  Widget _buildCartTab() {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF8),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: primaryColor), onPressed: () => controller.changeTab(0)),
        title: const Text('Keranjang Saya', style: TextStyle(color: primaryColor, fontSize: 22, fontWeight: FontWeight.bold)),
      ),
      body: Obx(() {
        if (controller.cartItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Keranjang belanja Anda kosong', style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                itemCount: controller.cartItems.length,
                itemBuilder: (context, index) {
                  final item = controller.cartItems[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: item.imageUrl.startsWith('http')
                              ? Image.network(item.imageUrl, width: 80, height: 80, fit: BoxFit.cover)
                              : Image.file(File(item.imageUrl), width: 80, height: 80, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor)),
                              const SizedBox(height: 4),
                              Text(item.package, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              const SizedBox(height: 12),
                              Text('Rp${_formatCurrency(item.price)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: goldColor)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            GestureDetector(onTap: () => controller.removeCartItem(index), child: const Icon(Icons.delete_outline, color: Colors.red, size: 22)),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () => controller.decrementCartItem(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
                                      child: const Icon(Icons.remove, size: 14, color: Colors.black87),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Obx(() => Text('${item.quantity.value}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87))),
                                  const SizedBox(width: 12),
                                  GestureDetector(
                                    onTap: () => controller.incrementCartItem(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(color: primaryColor, shape: BoxShape.circle),
                                      child: const Icon(Icons.add, size: 14, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Item', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      Obx(() => Text('${controller.totalItems} paket', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: primaryColor))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: Colors.grey.shade200, thickness: 1),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Harga', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      Obx(() => Text('Rp${_formatCurrency(controller.totalCartPrice)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: primaryColor))),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.checkout,
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
                  child: const Text('Checkout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // ==========================================
  // TAB 3: PROFIL SAYA (MODIFIKASI: MENUA MENU MASUK MODE ADMIN DIHAPUS SEPENUHNYA)
  // ==========================================
  Widget _buildProfileTab() {
    return Column(
      children: [
        Container(
          color: primaryColor,
          padding: const EdgeInsets.only(top: 16, bottom: 20, left: 16, right: 16),
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Text('Profil Saya', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                Obx(() {
                  final String path = controller.selectedProfilePath.value;
                  return Container(
                    padding: const EdgeInsets.all(1.5),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: path.isNotEmpty
                          ? FileImage(File(path)) as ImageProvider
                          : (controller.userProfileUrl.value.isNotEmpty ? NetworkImage(controller.userProfileUrl.value) : null),
                      child: path.isEmpty && controller.userProfileUrl.value.isEmpty
                          ? const Icon(Icons.person, size: 16, color: Colors.grey)
                          : null,
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Obx(() {
                      final String path = controller.selectedProfilePath.value;
                      return Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.shade200, 
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
                          ],
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(70),
                          child: path.isNotEmpty
                              ? Image.file(File(path), fit: BoxFit.cover)
                              : (controller.userProfileUrl.value.isNotEmpty
                                  ? Image.network(controller.userProfileUrl.value, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, size: 60, color: Colors.grey))
                                  : const Icon(Icons.person, size: 70, color: Colors.grey)), 
                        ),
                      );
                    }),
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: controller.changeProfilePhoto,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(color: Color(0xFF8B6B1B), shape: BoxShape.circle),
                          child: const Icon(Icons.edit, color: Colors.white, size: 16),
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                Obx(() => Text(controller.userName.value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor))),
                const SizedBox(height: 4),
                Obx(() => Text(controller.userEmail.value, style: const TextStyle(fontSize: 14, color: Colors.grey))),
                const SizedBox(height: 32),
                
                // DAFTAR PILIHAN MENU PROFIL USER (Tanpa Tombol Masuk Mode Admin)
                _buildProfileItem(Icons.history, 'Riwayat Pesanan', onTap: () => Get.toNamed(Routes.HISTORY)),
                _buildProfileItem(Icons.person_outline, 'Ubah Data Diri', onTap: () => Get.toNamed(Routes.EDIT_PROFILE)),
                _buildProfileItem(Icons.location_on_outlined, 'Alamat Tersimpan', onTap: () => Get.toNamed(Routes.ADDRESS)),
                
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: controller.logout,
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.logout, color: Colors.red, size: 18),
                        SizedBox(width: 8),
                        Text('Keluar', style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileItem(IconData icon, String title, {VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFFE3EDF7), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: const Color(0xFF0F3D69), size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87))),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String text, IconData icon, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap, 
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? goldColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isActive ? goldColor : Colors.grey.shade300, width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: isActive ? Colors.white : primaryColor, size: 16),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isActive ? Colors.white : primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    return _buildCategoryIconHelper(category);
  }

  IconData _buildCategoryIconHelper(String category) {
    switch (category) {
      case 'Semua':
        return Icons.grid_view_rounded;
      case 'Rebus':
        return Icons.egg_outlined;
      case 'Bakar':
        return Icons.local_fire_department_outlined;
      case 'Panggang':
        return Icons.outdoor_grill_outlined;
      case 'Pindang':
        return Icons.restaurant_menu;
      default:
        return Icons.grid_view_rounded;
    }
  }
}