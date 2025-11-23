import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import '../sold/models/bundle.dart';
import '../sold/models/person.dart';

class FirebaseService extends GetxService {
  static FirebaseService get instance => Get.find<FirebaseService>();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collections
  CollectionReference get _bundlesCollection =>
      _firestore.collection('bundles');
  CollectionReference get _personsCollection =>
      _firestore.collection('persons');

  @override
  void onInit() {
    super.onInit();
    print('Firebase Service initialized');
  }

  // Bundle operations
  Future<void> saveBundleToFirebase(Bundle bundle) async {
    try {
      final data = {
        'id': bundle.id,
        'grams': bundle.grams,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _bundlesCollection
          .doc(bundle.id.toString())
          .set(data, SetOptions(merge: true));
      print('Bundle saved to Firebase: ${bundle.id}');
    } catch (e) {
      print('Error saving bundle to Firebase: $e');
      rethrow;
    }
  }

  Future<List<Bundle>> getBundlesFromFirebase() async {
    try {
      final querySnapshot = await _bundlesCollection
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Bundle(id: data['id'] ?? 0, grams: data['grams'] ?? 0);
      }).toList();
    } catch (e) {
      print('Error getting bundles from Firebase: $e');
      return [];
    }
  }

  // Person operations
  Future<void> savePersonToFirebase(Person person) async {
    try {
      final data = {
        'name': person.name,
        'bills': person.bills
            .map(
              (bill) => {
                'id': bill.id,
                'personName': bill.personName,
                'date': Timestamp.fromDate(bill.date),
                'totalGrams': bill.totalGrams,
                'paisaPerKg': bill.paisaPerKg,
                'totalPaisa': bill.totalPaisa,
                'source': bill.source.toString(),
                'bundles': bill.bundles
                    .map((bundle) => {'id': bundle.id, 'grams': bundle.grams})
                    .toList(),
              },
            )
            .toList(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _personsCollection
          .doc(person.id)
          .set(data, SetOptions(merge: true));
      print('Person saved to Firebase: ${person.name}');
    } catch (e) {
      print('Error saving person to Firebase: $e');
      rethrow;
    }
  }

  Future<List<Person>> getPersonsFromFirebase() async {
    try {
      final querySnapshot = await _personsCollection
          .orderBy('updatedAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;

        // Parse bills
        final billsList =
            (data['bills'] as List<dynamic>?)?.map((billData) {
              final bill = billData as Map<String, dynamic>;

              // Parse bundles
              final bundlesList =
                  (bill['bundles'] as List<dynamic>?)?.map((bundleData) {
                    final bundle = bundleData as Map<String, dynamic>;
                    return Bundle(
                      id: bundle['id'] ?? 0,
                      grams: bundle['grams'] ?? 0,
                    );
                  }).toList() ??
                  <Bundle>[];

              return DigitalBill(
                id: bill['id'] ?? '',
                personName: bill['personName'] ?? '',
                date: (bill['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
                totalGrams: bill['totalGrams'] ?? 0,
                paisaPerKg: bill['paisaPerKg'] ?? 0,
                totalPaisa: bill['totalPaisa'] ?? 0,
                bundles: bundlesList,
                source: BillSource.values.firstWhere(
                  (e) => e.toString() == bill['source'],
                  orElse: () => BillSource.manual,
                ),
              );
            }).toList() ??
            <DigitalBill>[];

        return Person(id: doc.id, name: data['name'] ?? '', bills: billsList);
      }).toList();
    } catch (e) {
      print('Error getting persons from Firebase: $e');
      return [];
    }
  }

  // Sync operations
  Future<void> syncLocalDataToFirebase({
    List<Bundle>? bundles,
    List<Person>? persons,
  }) async {
    try {
      // Sync bundles
      if (bundles != null) {
        for (final bundle in bundles) {
          await saveBundleToFirebase(bundle);
        }
      }

      // Sync persons
      if (persons != null) {
        for (final person in persons) {
          await savePersonToFirebase(person);
        }
      }

      print('Local data synced to Firebase successfully');
    } catch (e) {
      print('Error syncing local data to Firebase: $e');
      rethrow;
    }
  }

  // Real-time listeners
  Stream<List<Bundle>> getBundlesStream() {
    return _bundlesCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Bundle(id: data['id'] ?? 0, grams: data['grams'] ?? 0);
          }).toList();
        });
  }

  Stream<List<Person>> getPersonsStream() {
    return _personsCollection
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;

            // Parse bills
            final billsList =
                (data['bills'] as List<dynamic>?)?.map((billData) {
                  final bill = billData as Map<String, dynamic>;

                  // Parse bundles
                  final bundlesList =
                      (bill['bundles'] as List<dynamic>?)?.map((bundleData) {
                        final bundle = bundleData as Map<String, dynamic>;
                        return Bundle(
                          id: bundle['id'] ?? 0,
                          grams: bundle['grams'] ?? 0,
                        );
                      }).toList() ??
                      <Bundle>[];

                  return DigitalBill(
                    id: bill['id'] ?? '',
                    personName: bill['personName'] ?? '',
                    date:
                        (bill['date'] as Timestamp?)?.toDate() ??
                        DateTime.now(),
                    totalGrams: bill['totalGrams'] ?? 0,
                    paisaPerKg: bill['paisaPerKg'] ?? 0,
                    totalPaisa: bill['totalPaisa'] ?? 0,
                    bundles: bundlesList,
                    source: BillSource.values.firstWhere(
                      (e) => e.toString() == bill['source'],
                      orElse: () => BillSource.manual,
                    ),
                  );
                }).toList() ??
                <DigitalBill>[];

            return Person(
              id: doc.id,
              name: data['name'] ?? '',
              bills: billsList,
            );
          }).toList();
        });
  }

  // Simple calculator data operations
  Future<void> saveCalculatorSession({
    required String sessionId,
    required Map<String, dynamic> calculatorData,
  }) async {
    try {
      final data = {
        'sessionId': sessionId,
        'calculatorData': calculatorData,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('calculator_sessions')
          .doc(sessionId)
          .set(data);
      print('Calculator session saved to Firebase: $sessionId');
    } catch (e) {
      print('Error saving calculator session: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getCalculatorSession(String sessionId) async {
    try {
      final doc = await _firestore
          .collection('calculator_sessions')
          .doc(sessionId)
          .get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['calculatorData'] as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      print('Error getting calculator session: $e');
      return null;
    }
  }
}
