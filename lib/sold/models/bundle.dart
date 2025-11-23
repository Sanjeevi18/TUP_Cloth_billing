class Bundle {
  final int grams;
  final int id;

  Bundle({required this.grams, required this.id});

  /// Parse kg string to grams (allows up to 3 decimal places)
  /// Returns null if invalid format
  static int? parseKgToGrams(String kgText) {
    final regex = RegExp(r'^\d+(\.\d{1,3})?$');
    if (!regex.hasMatch(kgText)) return null;

    final double kg = double.parse(kgText);
    return (kg * 1000).round();
  }

  /// Format grams to kg string with exactly 3 decimal places
  static String formatKgFromGrams(int grams) {
    final double kg = grams / 1000.0;
    return kg.toStringAsFixed(3);
  }

  @override
  String toString() => 'Bundle(id: $id, grams: $grams)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Bundle &&
          runtimeType == other.runtimeType &&
          grams == other.grams &&
          id == other.id;

  @override
  int get hashCode => grams.hashCode ^ id.hashCode;
}
