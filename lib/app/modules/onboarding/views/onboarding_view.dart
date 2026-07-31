import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart'; // Impor rute aplikasi
import '../controllers/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  Widget _buildImage(String path, double width) {
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF0F3D69)),
          );
        },
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.egg_alt_outlined,
          size: 80,
          color: Color(0xFF0F3D69),
        ),
      );
    } else {
      return Image.asset(
        path,
        fit: BoxFit
            .cover, // Diubah menjadi cover agar foto toko pas & penuh di dalam frame kustom
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.egg_alt_outlined,
          size: 80,
          color: Color(0xFF0F3D69),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Obx(() {
            // Lewati hanya muncul pada halaman pertama (indeks 0) karena hanya ada 2 halaman
            if (controller.currentPage < 1) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0, top: 8.0),
                child: TextButton(
                  onPressed: controller
                      .skipToAuth, // Panggil skipToAuth agar onboarding tersimpan selesai
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF0F3D69),
                    splashFactory: NoSplash.splashFactory,
                  ),
                  child: const Text(
                    'Lewati',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: PageView.builder(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                itemCount: controller.onboardingPages.length,
                itemBuilder: (context, index) {
                  final item = controller.onboardingPages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Menggunakan desain bingkai yang seragam dan elegan untuk kedua halaman sesuai mockup
                        Container(
                          width: screenWidth * 0.8,
                          height: screenWidth * 0.8,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFF9F5E8,
                            ), // Frame krem lembut pembungkus gambar
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: _buildImage(item['image']!, screenWidth),
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          item['title']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F3D69),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item['subtitle']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            color: const Color(0xFF0F3D69).withOpacity(0.7),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Obx(() {
              final isLastPage =
                  controller.currentPage ==
                  1; // Halaman terakhir adalah indeks 1

              if (!isLastPage) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 40.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildDotsIndicator(),
                      const SizedBox(height: 32),
                      _buildActionButton('Lanjutkan', controller.next),
                    ],
                  ),
                );
              } else {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Mengarahkan tombol "Mulai Belanja" ke skipToAuth agar status onboarding selesai
                      _buildActionButton(
                        'Mulai Belanja',
                        controller.skipToAuth,
                      ),
                      const SizedBox(height: 32),
                      _buildDotsIndicator(),
                      const SizedBox(height: 32),
                      const Text(
                        'HIKMAH QUALITY CONTROL',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF9E9A92),
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                );
              }
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDotsIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(controller.onboardingPages.length, (index) {
        final isSelected = controller.currentPage == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 6,
          width: isSelected ? 24 : 6,
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF0F3D69)
                : const Color(0xFFCCCCCC),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }

  Widget _buildActionButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0F3D69),
        foregroundColor: Colors.white,
        elevation: 4,
        shadowColor: const Color(0xFF0F3D69).withOpacity(0.3),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 54, vertical: 18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_rounded, size: 18),
        ],
      ),
    );
  }
}
