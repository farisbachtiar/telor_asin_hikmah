import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/auth_provider.dart'; // Impor AuthProvider
import '../../../routes/app_pages.dart'; // Impor Routes

class OnboardingController extends GetxController {
  // Status halaman aktif saat ini
  var currentPage = 0.obs;

  final PageController pageController = PageController();

  // Data halaman onboarding diperbarui menjadi 2 halaman dengan foto toko fisik asli Anda
  final List<Map<String, String>> onboardingPages = [
    {
      'title': 'Selamat Datang di Telor Asin Hikmah!',
      'subtitle': 'Langsung dari toko fisik kami di Brebes! Menyediakan Telor Rebus, Panggang, dan Bakar yang siap memanjakan lidah Anda.',
      'image': 'assets/images/onboarding_toko1.jpg', // Pastikan nama & ekstensi file gambar sesuai (.jpg atau .png)
    },
    {
      'title': 'Kualitas Terjamin & Fresh Setiap Hari',
      'subtitle': 'Diproses higienis dengan rasa gurih & masir sempurna. Dikemas rapi dan aman, siap dikirim langsung ke rumah Anda!',
      'image': 'assets/images/onboarding_toko2.jpg', // Pastikan nama & ekstensi file gambar sesuai (.jpg atau .png)
    },
  ];

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void next() {
    if (currentPage.value < onboardingPages.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      skipToAuth();
    }
  }

  void skipToAuth() {
    // Menyimpan status onboarding selesai dan langsung mengarah ke halaman LOGIN secara permanen
    Get.find<AuthProvider>().completeOnboarding(); 
    Get.offAllNamed(Routes.LOGIN);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}