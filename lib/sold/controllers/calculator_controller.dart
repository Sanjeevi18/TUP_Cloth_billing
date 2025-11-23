import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/bundle.dart';
import '../models/person.dart';
import '../../services/firebase_service_new.dart';

class CalculatorController extends GetxController {
  final RxList<Bundle> _bundles = <Bundle>[].obs;
  final RxInt _paisaPerKg = 0.obs;
  final RxString _personName = ''.obs;
  final RxList<Person> _persons = <Person>[].obs;
  final RxList<DigitalBill> _recentBills = <DigitalBill>[].obs;

  // Dynamic bundle breakdown fields
  final RxList<BundleBreakdownEntry> _breakdownEntries =
      <BundleBreakdownEntry>[].obs;
  final RxBool _useBundleBreakdown = false.obs;

  int _nextId = 1;
  int _nextBillId = 1;

  // Getters
  List<Bundle> get bundles => _bundles;
  int get paisaPerKg => _paisaPerKg.value;
  String get personName => _personName.value;
  List<Person> get persons => _persons;
  List<DigitalBill> get recentBills => _recentBills.take(2).toList();
  bool get useBundleBreakdown => _useBundleBreakdown.value;

  // Dynamic bundle breakdown getters
  List<BundleBreakdownEntry> get breakdownEntries => _breakdownEntries;

  /// Set person name
  void setPersonName(String name) {
    _personName.value = name.trim();
  }

  /// Toggle bundle breakdown mode
  void toggleBundleBreakdown(bool value) {
    _useBundleBreakdown.value = value;
    if (value && _breakdownEntries.isEmpty) {
      // Add initial breakdown entry
      addBreakdownEntry();
    }
    if (value) {
      _calculateBundleBreakdown();
    }
  }

  /// Add a new breakdown entry
  void addBreakdownEntry() {
    final id = 'breakdown_${DateTime.now().millisecondsSinceEpoch}';
    _breakdownEntries.add(BundleBreakdownEntry(id: id));
  }

  /// Remove a breakdown entry
  void removeBreakdownEntry(String id) {
    _breakdownEntries.removeWhere((entry) => entry.id == id);
    if (_useBundleBreakdown.value) {
      _calculateBundleBreakdown();
    }
  }

  /// Update breakdown entry values
  void updateBreakdownEntry(String id, {int? count, int? gramsPerBundle}) {
    final index = _breakdownEntries.indexWhere((entry) => entry.id == id);
    if (index != -1) {
      final entry = _breakdownEntries[index];
      if (count != null) entry.count = count;
      if (gramsPerBundle != null) entry.gramsPerBundle = gramsPerBundle;
      _breakdownEntries[index] = entry; // Trigger reactivity
      if (_useBundleBreakdown.value) {
        _calculateBundleBreakdown();
      }
    }
  }

  /// Set bundle breakdown values (deprecated - kept for compatibility)
  void setBundleBreakdown({
    int? count1,
    int? grams1,
    int? count2,
    int? grams2,
    int? count3,
    int? grams3,
  }) {
    // Convert to new dynamic system
    _breakdownEntries.clear();

    if ((count1 ?? 0) > 0 || (grams1 ?? 0) > 0) {
      final entry1 = BundleBreakdownEntry(
        id: 'breakdown_1',
        count: count1 ?? 0,
        gramsPerBundle: grams1 ?? 0,
      );
      _breakdownEntries.add(entry1);
    }

    if ((count2 ?? 0) > 0 || (grams2 ?? 0) > 0) {
      final entry2 = BundleBreakdownEntry(
        id: 'breakdown_2',
        count: count2 ?? 0,
        gramsPerBundle: grams2 ?? 0,
      );
      _breakdownEntries.add(entry2);
    }

    if ((count3 ?? 0) > 0 || (grams3 ?? 0) > 0) {
      final entry3 = BundleBreakdownEntry(
        id: 'breakdown_3',
        count: count3 ?? 0,
        gramsPerBundle: grams3 ?? 0,
      );
      _breakdownEntries.add(entry3);
    }

    if (_useBundleBreakdown.value) {
      _calculateBundleBreakdown();
    }
  }

  /// Calculate total from bundle breakdown and auto-fill bundles
  void _calculateBundleBreakdown() {
    _bundles.clear();

    for (final entry in _breakdownEntries) {
      if (entry.count > 0 && entry.gramsPerBundle > 0) {
        final totalGrams = entry.totalGrams;
        _bundles.add(Bundle(grams: totalGrams, id: _nextId++));
      }
    }
  }

  /// Create digital bill and save to person
  void saveDigitalBill({required BillSource source}) {
    if (_personName.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter person name',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE1AA36).withValues(alpha: 0.2),
        colorText: const Color(0xFF239BA7),
      );
      return;
    }

    if (_bundles.isEmpty || _paisaPerKg.value == 0) {
      Get.snackbar(
        'Error',
        'Please add bundles and set price',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE1AA36).withValues(alpha: 0.2),
        colorText: const Color(0xFF239BA7),
      );
      return;
    }

    final bill = DigitalBill(
      id: 'bill_${_nextBillId++}',
      personName: _personName.value,
      date: DateTime.now(),
      totalGrams: totalGrams,
      paisaPerKg: _paisaPerKg.value,
      totalPaisa: totalPaisa,
      bundles: List.from(_bundles),
      source: source,
    );

    // Add to recent bills
    _recentBills.insert(0, bill);

    // Find or create person
    final existingPersonIndex = _persons.indexWhere(
      (person) => person.name.toLowerCase() == _personName.value.toLowerCase(),
    );

    if (existingPersonIndex != -1) {
      // Update existing person
      final existingPerson = _persons[existingPersonIndex];
      final updatedBills = List<DigitalBill>.from(existingPerson.bills)
        ..add(bill);
      _persons[existingPersonIndex] = existingPerson.copyWith(
        bills: updatedBills,
      );
    } else {
      // Create new person
      final newPerson = Person(
        id: 'person_${DateTime.now().millisecondsSinceEpoch}',
        name: _personName.value,
        bills: [bill],
      );
      _persons.add(newPerson);
    }

    // Clear current bill
    clearBundles();
    _personName.value = '';
    _resetBundleBreakdown();

    Get.snackbar(
      'Success',
      'Digital bill saved for ${bill.personName}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF7ADAA5).withValues(alpha: 0.2),
      colorText: const Color(0xFF239BA7),
    );
  }

  /// Reset bundle breakdown
  void _resetBundleBreakdown() {
    _breakdownEntries.clear();
    _useBundleBreakdown.value = false;
  }

  /// Get bills for a specific person
  List<DigitalBill> getBillsForPerson(String personName) {
    final person = _persons.firstWhereOrNull(
      (p) => p.name.toLowerCase() == personName.toLowerCase(),
    );
    return person?.bills ?? [];
  }

  /// Parse price per kg string to paisa (allows up to 2 decimal places)
  /// Returns null if invalid format
  static int? parsePriceTopaisaPerKg(String priceText) {
    final regex = RegExp(r'^\d+(\.\d{1,2})?$');
    if (!regex.hasMatch(priceText)) return null;

    final double price = double.parse(priceText);
    return (price * 100).round();
  }

  /// Format paisa per kg to rupees string with exactly 2 decimal places
  static String formatPriceFromPaisa(int paisaPerKg) {
    final double price = paisaPerKg / 100.0;
    return price.toStringAsFixed(2);
  }

  /// Set price per kg in paisa
  void setPricePerKg(int paisa) {
    _paisaPerKg.value = paisa;
  }

  /// Add a bundle
  void addBundle(int grams) {
    final bundle = Bundle(grams: grams, id: _nextId++);
    _bundles.add(bundle);
  }

  /// Remove a bundle by ID
  void removeBundle(int id) {
    _bundles.removeWhere((bundle) => bundle.id == id);
  }

  /// Clear all bundles
  void clearBundles() {
    _bundles.clear();
  }

  /// Get total weight in grams
  int get totalGrams {
    return _bundles.fold(0, (sum, bundle) => sum + bundle.grams);
  }

  /// Calculate total price in paisa with HALF-UP rounding
  int get totalPaisa {
    if (_paisaPerKg.value == 0 || _bundles.isEmpty) return 0;

    // Calculate: (totalGrams * paisaPerKg) / 1000
    final int numerator = totalGrams * _paisaPerKg.value;
    final double exact = numerator / 1000.0;

    // HALF-UP rounding: add 0.5 and truncate
    return (exact + 0.5).floor();
  }

  /// Get formatted total weight as kg string
  String get formattedTotalWeight {
    return Bundle.formatKgFromGrams(totalGrams);
  }

  /// Get formatted total price as Indian currency
  String get formattedTotalPrice {
    final NumberFormat currencyFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );
    final double totalRupees = totalPaisa / 100.0;
    return currencyFormat.format(totalRupees);
  }

  /// Get formatted price per kg as Indian currency
  String get formattedPricePerKg {
    final NumberFormat currencyFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );
    final double priceRupees = _paisaPerKg.value / 100.0;
    return currencyFormat.format(priceRupees);
  }

  // Firebase integration methods
  FirebaseService get _firebaseService => FirebaseService.instance;

  /// Save current calculation session to Firebase
  Future<void> saveCalculationToFirebase() async {
    try {
      final sessionData = {
        'bundles': _bundles
            .map((bundle) => {'id': bundle.id, 'grams': bundle.grams})
            .toList(),
        'paisaPerKg': _paisaPerKg.value,
        'personName': _personName.value,
        'useBundleBreakdown': _useBundleBreakdown.value,
        'breakdownEntries': _breakdownEntries
            .map(
              (entry) => {
                'id': entry.id,
                'count': entry.count,
                'gramsPerBundle': entry.gramsPerBundle,
              },
            )
            .toList(),
        'totalGrams': totalGrams,
        'totalPaisa': totalPaisa,
        'timestamp': DateTime.now().toIso8601String(),
      };

      final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
      await _firebaseService.saveCalculatorSession(
        sessionId: sessionId,
        calculatorData: sessionData,
      );

      Get.snackbar(
        'Success',
        'Calculation saved to cloud!',
        backgroundColor: const Color(0xFF7ADAA5),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save calculation: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Sync all persons to Firebase
  Future<void> syncPersonsToFirebase() async {
    try {
      await _firebaseService.syncLocalDataToFirebase(persons: _persons);
      Get.snackbar(
        'Success',
        'All persons synced to cloud!',
        backgroundColor: const Color(0xFF7ADAA5),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to sync persons: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Load persons from Firebase
  Future<void> loadPersonsFromFirebase() async {
    try {
      final persons = await _firebaseService.getPersonsFromFirebase();
      _persons.assignAll(persons);
      Get.snackbar(
        'Success',
        'Loaded ${persons.length} persons from cloud!',
        backgroundColor: const Color(0xFF7ADAA5),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load persons: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }
}
