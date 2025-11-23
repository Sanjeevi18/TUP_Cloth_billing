import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/calculator_controller.dart';
import '../models/bundle.dart';

class WeightCalculatorPage extends StatelessWidget {
  WeightCalculatorPage({super.key});

  final CalculatorController controller = Get.put(CalculatorController());
  final TextEditingController weightController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  void _addBundle() {
    final String weightText = weightController.text.trim();
    if (weightText.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter weight',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE1AA36).withValues(alpha: 0.2),
        colorText: const Color(0xFF239BA7),
      );
      return;
    }

    final int? grams = Bundle.parseKgToGrams(weightText);
    if (grams == null) {
      Get.snackbar(
        'Error',
        'Invalid weight format. Use format: 12.345 (max 3 decimals)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE1AA36).withValues(alpha: 0.2),
        colorText: const Color(0xFF239BA7),
      );
      return;
    }

    controller.addBundle(grams);
    weightController.clear();
  }

  void _setPricePerKg() {
    final String priceText = priceController.text.trim();
    if (priceText.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter price per kg',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE1AA36).withValues(alpha: 0.2),
        colorText: const Color(0xFF239BA7),
      );
      return;
    }

    final int? paisa = CalculatorController.parsePriceTopaisaPerKg(priceText);
    if (paisa == null) {
      Get.snackbar(
        'Error',
        'Invalid price format. Use format: 123.45 (max 2 decimals)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE1AA36).withValues(alpha: 0.2),
        colorText: const Color(0xFF239BA7),
      );
      return;
    }

    controller.setPricePerKg(paisa);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sold Items Calculator',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF239BA7),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),
      backgroundColor: const Color(0xFFECECBB),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Price per kg input
            Card(
              elevation: 4,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Price per Kg',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF239BA7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Enter price per kg (e.g., 150.50)',
                              prefixText: '₹ ',
                              border: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Color(0xFF239BA7),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Color(0xFF7ADAA5),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _setPricePerKg,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7ADAA5),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Set Price'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => Text(
                        'Current: ${controller.formattedPricePerKg}/kg',
                        style: const TextStyle(
                          color: Color(0xFF239BA7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bundle weight input
            Card(
              elevation: 4,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add Bundle',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF239BA7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: weightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Enter weight in kg (e.g., 45.700)',
                              suffixText: 'kg',
                              border: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Color(0xFF239BA7),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Color(0xFF7ADAA5),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _addBundle,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7ADAA5),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bundles list
            Expanded(
              child: Card(
                elevation: 4,
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Bundles',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF239BA7),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => controller.clearBundles(),
                            icon: const Icon(
                              Icons.clear_all,
                              color: Color(0xFFE1AA36),
                            ),
                            label: const Text(
                              'Clear All',
                              style: TextStyle(color: Color(0xFFE1AA36)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFF239BA7)),
                    Expanded(
                      child: Obx(() {
                        if (controller.bundles.isEmpty) {
                          return const Center(
                            child: Text(
                              'No bundles added yet',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: controller.bundles.length,
                          itemBuilder: (context, index) {
                            final bundle = controller.bundles[index];
                            return Dismissible(
                              key: Key('bundle_${bundle.id}'),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: const Color(0xFFE1AA36),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 16.0),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed: (direction) {
                                controller.removeBundle(bundle.id);
                              },
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFF7ADAA5),
                                  foregroundColor: Colors.white,
                                  child: Text('${index + 1}'),
                                ),
                                title: Text(
                                  '${Bundle.formatKgFromGrams(bundle.grams)} kg',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  'Bundle ID: ${bundle.id}',
                                  style: const TextStyle(
                                    color: Color(0xFF239BA7),
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Color(0xFFE1AA36),
                                  ),
                                  onPressed: () =>
                                      controller.removeBundle(bundle.id),
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Total summary
            Card(
              elevation: 6,
              color: const Color(0xFF7ADAA5),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Obx(
                  () => Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Weight:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${controller.formattedTotalWeight} kg',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Price:',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            controller.formattedTotalPrice,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE1AA36),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
