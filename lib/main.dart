import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
import 'services/firebase_service_new.dart';
import 'auth/services/auth_service.dart';
import 'auth/views/login_page.dart';
import 'auth/views/register_page.dart';
import 'views/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Services
  Get.put(FirebaseService());
  Get.put(AuthService());

  runApp(const BillingApp());
}

class BillingApp extends StatelessWidget {
  const BillingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Cloth Billing System',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF239BA7), // Teal blue from color palette
          primary: const Color(0xFF239BA7),
          secondary: const Color(0xFF7ADAA5),
          tertiary: const Color(0xFFE1AA36),
          surface: const Color(0xFFECECBB),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => const LoginPage()),
        GetPage(name: '/register', page: () => const RegisterPage()),
        GetPage(name: '/home', page: () => const HomePage()),
      ],
      debugShowCheckedModeBanner: false,
    );
  }
}

/*
MANUAL TEST VERIFICATION:
Test case: 45.700 kg + 50.000 kg = 95.700 kg at ₹150/kg

Expected calculation:
- Total weight: 95.700 kg = 95,700 grams
- Price per kg: ₹150 = 15,000 paisa per kg
- Total price: (95,700 * 15,000) / 1000 = 1,435,500 paisa = ₹14,355.00

Steps to verify:
1. Set price per kg to 150
2. Add bundle: 45.700 kg
3. Add bundle: 50.000 kg
4. Verify total weight shows: 95.700 kg
5. Verify total price shows: ₹14,355.00

This confirms exact integer math with HALF-UP rounding.
*/
