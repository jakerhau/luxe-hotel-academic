import 'package:flutter/material.dart';

class TicketHistoryScreen extends StatefulWidget {
  const TicketHistoryScreen({super.key});

  @override
  State<TicketHistoryScreen> createState() => _TicketHistoryScreenState();
}

class _TicketHistoryScreenState extends State<TicketHistoryScreen> {
  // TODO: Implement actual history loading from backend
  final List<Map<String, dynamic>> _mockHistory = [
    {
      'id': 1,
      'serviceName': 'Spa Treatment',
      'quantity': 2,
      'totalAmount': 200,
      'paymentType': 'CASH',
      'timestamp': '2025-11-05 10:30:00',
    },
    {
      'id': 2,
      'serviceName': 'Buffet Breakfast',
      'quantity': 4,
      'totalAmount': 120,
      'paymentType': 'FOLIO',
      'timestamp': '2025-11-05 09:15:00',
    },
    {
      'id': 3,
      'serviceName': 'Pool Access',
      'quantity': 1,
      'totalAmount': 50,
      'paymentType': 'CASH',
      'timestamp': '2025-11-04 15:45:00',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử - Transaction History'),
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
      ),
      body: _mockHistory.isEmpty
          ? const Center(child: Text('No transactions yet'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _mockHistory.length,
              itemBuilder: (context, index) {
                final transaction = _mockHistory[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: transaction['paymentType'] == 'CASH'
                          ? Colors.green.shade100
                          : Colors.blue.shade100,
                      child: Icon(
                        transaction['paymentType'] == 'CASH'
                            ? Icons.attach_money
                            : Icons.receipt_long,
                        color: transaction['paymentType'] == 'CASH'
                            ? Colors.green
                            : Colors.blue,
                      ),
                    ),
                    title: Text(
                      transaction['serviceName'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Qty: ${transaction['quantity']} | ${transaction['paymentType']}',
                        ),
                        Text(
                          transaction['timestamp'],
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    trailing: Text(
                      '\$${transaction['totalAmount']}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    onTap: () {
                      _showTransactionDetail(transaction);
                    },
                  ),
                );
              },
            ),
    );
  }

  void _showTransactionDetail(Map<String, dynamic> transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Transaction Detail'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Service:', transaction['serviceName']),
            _buildDetailRow('Quantity:', '${transaction['quantity']}'),
            _buildDetailRow('Total Amount:', '\$${transaction['totalAmount']}'),
            _buildDetailRow('Payment Type:', transaction['paymentType']),
            _buildDetailRow('Date/Time:', transaction['timestamp']),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
