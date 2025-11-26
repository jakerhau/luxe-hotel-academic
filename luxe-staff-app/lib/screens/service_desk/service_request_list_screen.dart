import 'package:flutter/material.dart';

class ServiceRequestListScreen extends StatelessWidget {
  final int hotelId;
  final String filterType;

  const ServiceRequestListScreen({
    super.key,
    required this.hotelId,
    required this.filterType,
  });

  @override
  Widget build(BuildContext context) {
    String title = 'Yêu cầu dịch vụ';
    switch (filterType) {
      case 'open':
        title = 'Yêu cầu Mới';
        break;
      case 'in-progress':
        title = 'Đang xử lý';
        break;
      case 'resolved':
        title = 'Đã hoàn thành';
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            '$title\n(Coming soon)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
