import 'bundle.dart';

class BundleBreakdownEntry {
  final String id;
  int count;
  int gramsPerBundle;

  BundleBreakdownEntry({
    required this.id,
    this.count = 0,
    this.gramsPerBundle = 0,
  });

  int get totalGrams => count * gramsPerBundle;

  BundleBreakdownEntry copyWith({String? id, int? count, int? gramsPerBundle}) {
    return BundleBreakdownEntry(
      id: id ?? this.id,
      count: count ?? this.count,
      gramsPerBundle: gramsPerBundle ?? this.gramsPerBundle,
    );
  }

  @override
  String toString() =>
      'BundleBreakdownEntry(id: $id, count: $count, gramsPerBundle: $gramsPerBundle, total: ${totalGrams}g)';
}

class Person {
  final String id;
  final String name;
  final List<DigitalBill> bills;

  Person({required this.id, required this.name, required this.bills});

  Person copyWith({String? id, String? name, List<DigitalBill>? bills}) {
    return Person(
      id: id ?? this.id,
      name: name ?? this.name,
      bills: bills ?? this.bills,
    );
  }

  @override
  String toString() => 'Person(id: $id, name: $name, bills: ${bills.length})';
}

class DigitalBill {
  final String id;
  final String personName;
  final DateTime date;
  final int totalGrams;
  final int paisaPerKg;
  final int totalPaisa;
  final List<Bundle> bundles;
  final BillSource source; // Manual or Captured

  DigitalBill({
    required this.id,
    required this.personName,
    required this.date,
    required this.totalGrams,
    required this.paisaPerKg,
    required this.totalPaisa,
    required this.bundles,
    required this.source,
  });

  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }

  String get formattedTotalWeight {
    return Bundle.formatKgFromGrams(totalGrams);
  }

  String get formattedTotalPrice {
    final double totalRupees = totalPaisa / 100.0;
    return '₹${totalRupees.toStringAsFixed(2)}';
  }

  String get formattedPricePerKg {
    final double priceRupees = paisaPerKg / 100.0;
    return '₹${priceRupees.toStringAsFixed(2)}';
  }

  @override
  String toString() =>
      'DigitalBill(id: $id, person: $personName, total: $formattedTotalPrice)';
}

enum BillSource { manual, captured }

class BundleBreakdown {
  final int bundleCount;
  final int gramsPerBundle;
  final String description;

  BundleBreakdown({
    required this.bundleCount,
    required this.gramsPerBundle,
    required this.description,
  });

  int get totalGrams => bundleCount * gramsPerBundle;

  String get formattedWeight => Bundle.formatKgFromGrams(totalGrams);

  @override
  String toString() =>
      '$bundleCount bundles × ${Bundle.formatKgFromGrams(gramsPerBundle)} kg = $formattedWeight kg';
}
