import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/employee.dart';
import '../../providers/employee_provider.dart';
import '../../services/employee_service.dart';
import '../../widgets/employee_form_dialog.dart';
import '../../widgets/employee_detail_dialog.dart';
import '../../utils/app_theme.dart';

class EmployeeManagementScreen extends ConsumerStatefulWidget {
  final int hotelId;

  const EmployeeManagementScreen({super.key, required this.hotelId});

  @override
  ConsumerState<EmployeeManagementScreen> createState() =>
      _EmployeeManagementScreenState();
}

class _EmployeeManagementScreenState
    extends ConsumerState<EmployeeManagementScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final employeesAsync = ref.watch(employeesProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildHeader(context),
          _buildSearchBar(),
          Expanded(
            child: employeesAsync.when(
              data: (employees) => _buildEmployeeTable(employees),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) =>
                  Center(child: Text('Lỗi: ${error.toString()}')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.people, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          const Text(
            'Quản lý nhân viên',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => ref.invalidate(employeesProvider),
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () => _showEmployeeFormDialog(context),
            icon: const Icon(Icons.person_add, size: 20),
            label: const Text('Ký hợp đồng'),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Tìm kiếm theo tên, email, số điện thoại...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.white,
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
      ),
    );
  }

  Widget _buildEmployeeTable(List<Employee> allEmployees) {
    var employees = widget.hotelId == 0
        ? allEmployees
        : allEmployees.where((e) => e.hotelId == widget.hotelId).toList();

    if (_searchQuery.isNotEmpty) {
      employees = employees.where((e) {
        return e.fullName.toLowerCase().contains(_searchQuery) ||
            e.email.toLowerCase().contains(_searchQuery) ||
            e.phone.contains(_searchQuery) ||
            e.citizenId.contains(_searchQuery);
      }).toList();
    }

    if (employees.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Không tìm thấy nhân viên'
                  : 'Chưa có nhân viên nào',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(Colors.grey[100]),
            columns: const [
              DataColumn(
                label: Text(
                  'Mã',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              DataColumn(
                label: Text(
                  'Họ tên',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              DataColumn(
                label: Text(
                  'Vai trò',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              DataColumn(
                label: Text(
                  'Email',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              DataColumn(
                label: Text(
                  'Điện thoại',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              DataColumn(
                label: Text(
                  'Cổng thiết bị hỗ trợ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              DataColumn(
                label: Text(
                  'Thao tác',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
            rows: employees.map((employee) {
              return DataRow(
                cells: [
                  DataCell(Text(employee.id.toString())),
                  DataCell(SelectableText(employee.fullName)),
                  DataCell(
                    Chip(
                      label: Text(employee.roleName),
                      backgroundColor: Colors.blue[50],
                      labelStyle: TextStyle(
                        color: Colors.blue[900],
                        fontSize: 12,
                      ),
                    ),
                  ),
                  DataCell(SelectableText(employee.email)),
                  DataCell(SelectableText(employee.phone)),
                  DataCell(
                    employee.port != null
                        ? Chip(
                            label: Text('Port ${employee.port}'),
                            backgroundColor: Colors.purple[50],
                            labelStyle: TextStyle(
                              color: Colors.purple[900],
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : const Text('-', style: TextStyle(color: Colors.grey)),
                  ),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.visibility, size: 20),
                          tooltip: 'Xem chi tiết',
                          onPressed: () =>
                              _showEmployeeDetailDialog(context, employee),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          tooltip: 'Sửa',
                          onPressed: () => _showEmployeeFormDialog(
                            context,
                            employee: employee,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.lock_reset, size: 20),
                          tooltip: 'Reset mật khẩu',
                          onPressed: () =>
                              _showResetPasswordDialog(context, employee),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.person_remove,
                            size: 20,
                            color: Colors.red,
                          ),
                          tooltip: 'Ngừng ký hợp đồng',
                          onPressed: () =>
                              _showTerminateDialog(context, employee),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showEmployeeFormDialog(BuildContext context, {Employee? employee}) {
    showDialog(
      context: context,
      builder: (context) => EmployeeFormDialog(
        employee: employee,
        initialHotelId: widget.hotelId,
      ),
    ).then((result) {
      if (result != null) {
        ref.invalidate(employeesProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              employee == null
                  ? 'Đã ký hợp đồng với nhân viên mới'
                  : 'Đã cập nhật thông tin nhân viên',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    });
  }

  void _showEmployeeDetailDialog(BuildContext context, Employee employee) {
    showDialog(
      context: context,
      builder: (context) => EmployeeDetailDialog(employee: employee),
    );
  }

  void _showResetPasswordDialog(BuildContext context, Employee employee) {
    final newPasswordCtrl = TextEditingController();
    final confirmPasswordCtrl = TextEditingController();
    bool showNewPassword = false;
    bool showConfirmPassword = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.lock_reset,
                        color: Colors.orange[700],
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reset mật khẩu',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Cấp lại mật khẩu mới cho nhân viên',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Employee info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.person, size: 20, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              employee.fullName,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.blue[900],
                              ),
                            ),
                            Text(
                              employee.email,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // New password field
                TextFormField(
                  controller: newPasswordCtrl,
                  obscureText: !showNewPassword,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu mới',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        showNewPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          showNewPassword = !showNewPassword;
                        });
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // Confirm password field
                TextFormField(
                  controller: confirmPasswordCtrl,
                  obscureText: !showConfirmPassword,
                  decoration: InputDecoration(
                    labelText: 'Xác nhận mật khẩu mới',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        showConfirmPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          showConfirmPassword = !showConfirmPassword;
                        });
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Hủy'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: () async {
                        final newPassword = newPasswordCtrl.text.trim();
                        final confirmPassword = confirmPasswordCtrl.text.trim();

                        if (newPassword.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Vui lòng nhập mật khẩu mới'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }

                        if (newPassword.length < 8) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Mật khẩu phải có ít nhất 8 ký tự'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }

                        if (newPassword != confirmPassword) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Mật khẩu xác nhận không khớp'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }

                        Navigator.pop(context);

                        try {
                          await EmployeeService.resetPassword(
                            employee.id,
                            newPassword,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Đã reset mật khẩu thành công'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Lỗi: ${e.toString()}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('Reset mật khẩu'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTerminateDialog(BuildContext context, Employee employee) {
    final fullNameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    bool isValid = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.warning,
                        color: Colors.red[700],
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Xác nhận ngừng hợp đồng',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Hành động này không thể hoàn tác',
                            style: TextStyle(fontSize: 12, color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Warning box with info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info, size: 20, color: Colors.orange[700]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '${employee.fullName} sẽ bị xóa khỏi hệ thống',
                              style: TextStyle(
                                color: Colors.orange[900],
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      // Selectable info
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Họ tên: ',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange[900],
                                ),
                              ),
                              Expanded(
                                child: SelectableText(
                                  employee.fullName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.orange[900],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                'Email: ',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange[900],
                                ),
                              ),
                              Expanded(
                                child: SelectableText(
                                  employee.email,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.orange[900],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Instructions
                const Text(
                  'Vui lòng nhập thông tin dưới để xác nhận:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 16),

                // Full name field
                TextFormField(
                  controller: fullNameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Họ tên',
                    prefixIcon: const Icon(Icons.person),
                    hintText: employee.fullName,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {
                    isValid =
                        fullNameCtrl.text == employee.fullName &&
                        emailCtrl.text == employee.email;
                  }),
                ),
                const SizedBox(height: 16),

                // Email field
                TextFormField(
                  controller: emailCtrl,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.email),
                    hintText: employee.email,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {
                    isValid =
                        fullNameCtrl.text == employee.fullName &&
                        emailCtrl.text == employee.email;
                  }),
                ),
                const SizedBox(height: 24),

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Hủy'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: isValid
                          ? () async {
                              Navigator.pop(context);
                              try {
                                await _terminateEmployee(employee.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Đã ngừng hợp đồng với nhân viên',
                                      ),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Lỗi: ${e.toString()}'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            }
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                        disabledBackgroundColor: Colors.red[200],
                      ),
                      child: const Text('Ngừng hợp đồng'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _terminateEmployee(int employeeId) async {
    await EmployeeService.deleteEmployee(employeeId);
    ref.invalidate(employeesProvider);
  }
}
