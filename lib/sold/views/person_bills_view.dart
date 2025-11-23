import 'package:flutter/material.dart';
import '../models/person.dart';
import '../models/bundle.dart';

class PersonBillsView extends StatelessWidget {
  final Person person;

  const PersonBillsView({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${person.name} - Bills',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF239BA7),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),
      backgroundColor: const Color(0xFFECECBB),
      body: person.bills.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No bills found',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: person.bills.length,
              itemBuilder: (context, index) {
                final bill = person.bills[index];
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.all(16),
                    childrenPadding: const EdgeInsets.all(16),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: bill.source == BillSource.manual
                            ? const Color(0xFF7ADAA5)
                            : const Color(0xFFE1AA36),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        bill.source == BillSource.manual
                            ? Icons.edit_outlined
                            : Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          bill.formattedTotalPrice,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF239BA7),
                          ),
                        ),
                        Text(
                          bill.formattedDate,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          'Weight: ${bill.formattedTotalWeight} kg',
                          style: const TextStyle(
                            color: Color(0xFF7ADAA5),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Rate: ${bill.formattedPricePerKg}/kg',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    children: [const Divider(), _buildBillDetails(bill)],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildBillDetails(DigitalBill bill) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF239BA7).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                bill.source == BillSource.manual
                    ? Icons.keyboard
                    : Icons.camera,
                color: const Color(0xFF239BA7),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                bill.source == BillSource.manual
                    ? 'Manual Entry'
                    : 'Captured from Image',
                style: const TextStyle(
                  color: Color(0xFF239BA7),
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Bundle Details:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF239BA7),
          ),
        ),
        const SizedBox(height: 8),
        ...bill.bundles.asMap().entries.map((entry) {
          final index = entry.key;
          final bundle = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bundle ${index + 1}:',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                Text(
                  '${Bundle.formatKgFromGrams(bundle.grams)} kg',
                  style: const TextStyle(
                    color: Color(0xFF7ADAA5),
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        const Divider(),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total Amount:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF239BA7),
              ),
            ),
            Text(
              bill.formattedTotalPrice,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE1AA36),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
