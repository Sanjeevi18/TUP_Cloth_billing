import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/calculator_controller.dart';
import '../models/bundle.dart';
import '../models/person.dart';

class EnhancedWeightCalculatorPageFixed extends StatefulWidget {
  const EnhancedWeightCalculatorPageFixed({super.key});

  @override
  State<EnhancedWeightCalculatorPageFixed> createState() =>
      _EnhancedWeightCalculatorPageFixedState();
}

class _EnhancedWeightCalculatorPageFixedState
    extends State<EnhancedWeightCalculatorPageFixed> {
  final CalculatorController controller = Get.find<CalculatorController>();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  final Map<String, Map<String, TextEditingController>> _breakdownControllers =
      {};

  @override
  void initState() {
    super.initState();
    nameController.text = controller.personName;
    priceController.text = controller.formattedPricePerKg.replaceAll('₹', '');
  }

  @override
  void dispose() {
    weightController.dispose();
    priceController.dispose();
    nameController.dispose();
    _disposeBreakdownControllers();
    super.dispose();
  }

  void _disposeBreakdownControllers() {
    for (final entryControllers in _breakdownControllers.values) {
      for (final controller in entryControllers.values) {
        controller.dispose();
      }
    }
    _breakdownControllers.clear();
  }

  Map<String, TextEditingController> _getControllersForEntry(String entryId) {
    if (!_breakdownControllers.containsKey(entryId)) {
      _breakdownControllers[entryId] = {
        'count': TextEditingController(),
        'weight': TextEditingController(),
      };
    }
    return _breakdownControllers[entryId]!;
  }

  void _updateBundleBreakdownEntry(
    String entryId, {
    int? count,
    int? gramsPerBundle,
  }) {
    controller.updateBreakdownEntry(
      entryId,
      count: count,
      gramsPerBundle: gramsPerBundle,
    );
  }

  void _setPricePerKg() {
    final price = double.tryParse(priceController.text);
    if (price != null && price > 0) {
      final priceInPaisa = (price * 100).round();
      controller.setPricePerKg(priceInPaisa);
    }
  }

  void _addBundle() {
    final kg = double.tryParse(weightController.text);
    if (kg != null && kg > 0) {
      final gramsValue = (kg * 1000).round();
      controller.addBundle(gramsValue);
      weightController.clear();
    }
  }

  void _uploadImage() {
    // Placeholder for image upload functionality
    Get.snackbar('Info', 'Image upload feature coming soon!');
  }

  Widget _buildCompactBreakdownRow(BundleBreakdownEntry entry, int index) {
    final controllers = _getControllersForEntry(entry.id);
    final countController = controllers['count']!;
    final weightController = controllers['weight']!;

    // Set controller values if empty and entry has values
    if (countController.text.isEmpty && entry.count > 0) {
      countController.text = entry.count.toString();
    }
    if (weightController.text.isEmpty && entry.gramsPerBundle > 0) {
      weightController.text = Bundle.formatKgFromGrams(entry.gramsPerBundle);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text(
            'Bundle ${index + 1}:',
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: TextFormField(
              controller: countController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Count',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                isDense: true,
              ),
              onChanged: (value) {
                final count = int.tryParse(value);
                if (count != null && count >= 0) {
                  _updateBundleBreakdownEntry(entry.id, count: count);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Weight/bundle (kg)',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                isDense: true,
              ),
              onChanged: (value) {
                final kg = double.tryParse(value);
                if (kg != null && kg >= 0) {
                  _updateBundleBreakdownEntry(
                    entry.id,
                    gramsPerBundle: Bundle.parseKgToGrams(value),
                  );
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '= ${Bundle.formatKgFromGrams(entry.totalGrams)}kg',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.green,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle, color: Colors.red),
            onPressed: () => controller.removeBreakdownEntry(entry.id),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Weight Calculator'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt),
            onPressed: _uploadImage,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'save':
                  controller.saveCalculationToFirebase();
                  break;
                case 'sync':
                  controller.syncPersonsToFirebase();
                  break;
                case 'load':
                  controller.loadPersonsFromFirebase();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'save', child: Text('Save to Cloud')),
              const PopupMenuItem(value: 'sync', child: Text('Sync to Cloud')),
              const PopupMenuItem(
                value: 'load',
                child: Text('Load from Cloud'),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Person and Price Configuration Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer & Pricing',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Customer Name',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      onChanged: (value) => controller.setPersonName(value),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Price per kg (₹)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.currency_rupee),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _setPricePerKg,
                          child: const Text('Set'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => Text(
                        'Current: ${controller.formattedPricePerKg}/kg',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bundle Breakdown Configuration Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => SwitchListTile(
                        title: const Text('Use Bundle Breakdown'),
                        subtitle: controller.useBundleBreakdown
                            ? Text(
                                '${controller.breakdownEntries.length} bundle(s) configured',
                              )
                            : const Text('Quick weight entry mode'),
                        contentPadding: EdgeInsets.zero,
                        value: controller.useBundleBreakdown,
                        onChanged: (value) =>
                            controller.toggleBundleBreakdown(value),
                      ),
                    ),
                    Obx(
                      () => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: controller.useBundleBreakdown ? null : 0,
                        child: controller.useBundleBreakdown
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: 16),
                                  ExpansionTile(
                                    title: Text(
                                      'Bundle Breakdown (${controller.breakdownEntries.length})',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: const Text(
                                      'Tap to expand and configure bundles',
                                    ),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          children: [
                                            ...controller.breakdownEntries
                                                .asMap()
                                                .entries
                                                .map(
                                                  (entry) =>
                                                      _buildCompactBreakdownRow(
                                                        entry.value,
                                                        entry.key,
                                                      ),
                                                ),
                                            const SizedBox(height: 16),
                                            ElevatedButton.icon(
                                              onPressed:
                                                  controller.addBreakdownEntry,
                                              icon: const Icon(Icons.add),
                                              label: const Text('Add Bundle'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Theme.of(
                                                  context,
                                                ).colorScheme.secondary,
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            if (controller
                                                .breakdownEntries
                                                .isNotEmpty) ...[
                                              Container(
                                                padding: const EdgeInsets.all(
                                                  16,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primaryContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      'Bundle Breakdown Total',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Obx(() {
                                                      final totalGrams = controller
                                                          .breakdownEntries
                                                          .fold<int>(
                                                            0,
                                                            (sum, entry) =>
                                                                sum +
                                                                entry
                                                                    .totalGrams,
                                                          );
                                                      return Text(
                                                        '${Bundle.formatKgFromGrams(totalGrams)} kg',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .headlineSmall
                                                            ?.copyWith(
                                                              color:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .colorScheme
                                                                      .primary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                      );
                                                    }),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quick Weight Entry (when breakdown is disabled)
            Obx(
              () => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: !controller.useBundleBreakdown ? null : 0,
                child: !controller.useBundleBreakdown
                    ? Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              TextField(
                                controller: weightController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Weight (kg)',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.scale),
                                  helperText:
                                      'Enter weight in kilograms (e.g., 45.5)',
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _addBundle,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Weight'),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),

            // Bundles Display
            Obx(
              () => controller.bundles.isNotEmpty
                  ? Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Added Weights',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: controller.bundles.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(),
                              itemBuilder: (context, index) {
                                final bundle = controller.bundles[index];
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.secondary,
                                    child: Text('${index + 1}'),
                                  ),
                                  title: Text(
                                    '${Bundle.formatKgFromGrams(bundle.grams)} kg',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text('ID: ${bundle.id}'),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () =>
                                        controller.removeBundle(index),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),

            // Summary Card
            Obx(
              () => Card(
                elevation: 4,
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Total Summary',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Weight',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              Text(
                                '${Bundle.formatKgFromGrams(controller.totalGrams)} kg',
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Total Price',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              Text(
                                controller.formattedTotalPrice,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (controller.personName.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Customer: ${controller.personName}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Action Buttons
            Obx(
              () => controller.bundles.isNotEmpty
                  ? Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => controller.clearBundles(),
                            icon: const Icon(Icons.clear_all),
                            label: const Text('Clear All'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => controller.saveDigitalBill(
                              source: BillSource.manual,
                            ),
                            icon: const Icon(Icons.save),
                            label: const Text('Save Person'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
