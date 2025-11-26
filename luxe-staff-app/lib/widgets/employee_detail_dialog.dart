// ============================================
// LUXE STAFF APP - Employee Detail Dialog
// ============================================
// Dialog for viewing employee details

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/employee.dart';

class EmployeeDetailDialog extends StatefulWidget {
  final Employee employee;

  const EmployeeDetailDialog({super.key, required this.employee});

  @override
  State<EmployeeDetailDialog> createState() => _EmployeeDetailDialogState();
}

class _EmployeeDetailDialogState extends State<EmployeeDetailDialog> {
  late Employee employee;

  @override
  void initState() {
    super.initState();
    employee = widget.employee;
  }

  Widget _buildInfoSection() {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thông tin chi tiết',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        _buildInfoRow(Icons.badge, 'Mã nhân viên', employee.id.toString()),
        _buildInfoRow(Icons.business, 'Khách sạn', employee.hotelName),
        _buildInfoRow(Icons.credit_card, 'Mã công dân', employee.citizenId),
        _buildInfoRow(Icons.email, 'Email', employee.email),
        _buildInfoRow(Icons.phone, 'Số điện thoại', employee.phone),
        _buildInfoRow(Icons.work, 'Vai trò', employee.roleName),
        _buildInfoRow(Icons.code, 'Mã vai trò', employee.roleCode),
        if (employee.port != null)
          _buildInfoRow(
            Icons.router,
            'Cổng thiết bị hỗ trợ',
            'Port ${employee.port}',
          ),
        _buildInfoRow(
          Icons.calendar_today,
          'Ngày ký hợp đồng',
          dateFormat.format(employee.createdAt),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [_buildInfoSection()],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    // Fields that should have copy button
    final copyableFields = ['Mã công dân', 'Email', 'Số điện thoại'];
    final isCopyable = copyableFields.contains(label);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (isCopyable) ...[
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Copy',
                    child: InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: value));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã copy vào clipboard'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.content_copy,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.person, color: Colors.blue[700], size: 32),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                employee.fullName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                employee.roleName,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        Chip(
          label: Text(employee.isActive ? 'Đang làm' : 'Đã nghỉ'),
          backgroundColor: employee.isActive
              ? Colors.green[50]
              : Colors.red[50],
          labelStyle: TextStyle(
            color: employee.isActive ? Colors.green[900] : Colors.red[900],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
      ],
    );
  }
}
