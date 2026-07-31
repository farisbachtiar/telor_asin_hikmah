import 'package:firebase_core/firebase_core.dart'; // Impor Firebase Core
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:telor_asin_hikmah/app/data/auth_provider.dart';
import 'package:telor_asin_hikmah/app/modules/address/controllers/address_controller.dart'; // Impor AddressController (Wajib ada)
import 'package:telor_asin_hikmah/app/modules/home/controllers/home_controller.dart';
import 'package:telor_asin_hikmah/app/routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Inisialisasi penyimpanan lokal GetStorage
  await GetStorage.init();
  
  // 2. Inisialisasi Firebase secara nyata
  await Firebase.initializeApp(); 

  // Mendaftarkan controller permanen di memori global GetX
  Get.put(AuthProvider(), permanent: true);
  Get.put(HomeController(), permanent: true);
  Get.put(AddressController(), permanent: true); // <--- MENDAFTARKAN ADDRESSCONTROLLER SECARA PERMANEN

  runApp(
    GetMaterialApp(
      title: "Telor Asin Hikmah",
      initialRoute: _determineInitialRoute(),
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
    ),
  );
}

String _determineInitialRoute() {
  final authProvider = Get.find<AuthProvider>();

  if (!authProvider.hasCompletedOnboarding) {
    return Routes.ONBOARDING;
  } else if (!authProvider.isLoggedIn) {
    return Routes.LOGIN;
  } else {
    // Jika admin terdeteksi, langsung masuk ke panel kelola produk admin
    return authProvider.isAdmin ? Routes.ADMIN_PRODUCT : Routes.HOME;
  }
}