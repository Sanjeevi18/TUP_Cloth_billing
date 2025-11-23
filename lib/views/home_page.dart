import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../auth/controllers/auth_controller.dart';
import '../sold/controllers/calculator_controller.dart';
import '../sold/views/enhanced_weight_calculator_page_fixed.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.put(AuthController());

    return Scaffold(
      backgroundColor: const Color(0xFFECECBB), // Light background
      appBar: AppBar(
        title: const Text(
          'Cloth Billing System',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        backgroundColor: const Color(0xFF239BA7), // Teal blue
        elevation: 4,
        centerTitle: true,
        actions: [
          // User profile and logout
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.account_circle,
              color: Colors.white,
              size: 28,
            ),
            color: const Color(0xFFECECBB),
            onSelected: (value) {
              if (value == 'logout') {
                authController.logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'logout',
                child: const Row(
                  children: [
                    Icon(Icons.logout, color: Color(0xFF239BA7)),
                    SizedBox(width: 8),
                    Text('Logout', style: TextStyle(color: Color(0xFF239BA7))),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Header section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(Icons.store, size: 60, color: const Color(0xFF239BA7)),
                  const SizedBox(height: 16),
                  const Text(
                    'Welcome to Cloth Billing',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF239BA7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Manage your inventory and sales efficiently',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Cards section
            Row(
              children: [
                // Purchased Card
                Expanded(
                  child: _buildActionCard(
                    title: 'Purchased',
                    subtitle: 'Manage inventory',
                    icon: Icons.shopping_cart,
                    color: const Color(0xFF7ADAA5), // Light green
                    onTap: () {
                      // TODO: Navigate to purchased section
                      Get.snackbar(
                        'Coming Soon',
                        'Purchased section will be available soon',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: const Color(
                          0xFF7ADAA5,
                        ).withValues(alpha: 0.2),
                        colorText: const Color(0xFF239BA7),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 16),

                // Sold Card
                Expanded(
                  child: _buildActionCard(
                    title: 'Sold',
                    subtitle: 'Calculate billing',
                    icon: Icons.point_of_sale,
                    color: const Color(0xFFE1AA36), // Yellow/gold
                    onTap: () {
                      // Initialize the calculator controller before navigation
                      Get.put(CalculatorController());
                      Get.to(() => const EnhancedWeightCalculatorPageFixed());
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // Footer section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF239BA7).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: const Color(0xFF239BA7),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Select an option above to get started',
                    style: TextStyle(
                      color: Color(0xFF239BA7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(color: color.withValues(alpha: 0.2), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: color),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Open',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
