// ============================================
// LUXE STAFF APP - Employee Form Dialog
// ============================================
// Dialog for creating/editing employee contracts

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/employee.dart';
import '../models/role.dart';
import '../providers/employee_provider.dart';
import '../providers/hotel_providers.dart';
import '../services/employee_service.dart';

class EmployeeFormDialog extends ConsumerStatefulWidget {
  final Employee? employee;
  final int initialHotelId;

  const EmployeeFormDialog({super.key, this.employee, this.initialHotelId = 0});

  @override
  ConsumerState<EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends ConsumerState<EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _citizenIdCtrl;
  late TextEditingController _fullNameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailPrefixCtrl;
  late TextEditingController _passwordCtrl;
  late TextEditingController _portCtrl;

  Role? _selectedRole;
  String _generatedEmail = '';
  bool _isSaving = false;
  bool _showPassword = false;
  bool _isPortEnabled = false;

  @override
  void initState() {
    super.initState();
    _citizenIdCtrl = TextEditingController(
      text: widget.employee?.citizenId ?? '',
    );
    _fullNameCtrl = TextEditingController(
      text: widget.employee?.fullName ?? '',
    );
    _phoneCtrl = TextEditingController(text: widget.employee?.phone ?? '');
    _passwordCtrl = TextEditingController();
    _portCtrl = TextEditingController(
      text: widget.employee?.port?.toString() ?? '',
    );

    // Extract email prefix from existing email
    if (widget.employee != null) {
      final email = widget.employee!.email;
      final atIndex = email.indexOf('@');
      _emailPrefixCtrl = TextEditingController(
        text: atIndex > 0 ? email.substring(0, atIndex) : '',
      );
      _generatedEmail = email;
    } else {
      _emailPrefixCtrl = TextEditingController();
    }

    _emailPrefixCtrl.addListener(_updateGeneratedEmail);

    // For editing: check if current role has port, if not, clear port immediately
    if (widget.employee != null) {
      final currentRoleCode = widget.employee!.roleCode;
      _isPortEnabled =
          currentRoleCode == Role.frontDeskRoleCode ||
          currentRoleCode == Role.outletRoleCode;
      if (!_isPortEnabled && widget.employee!.port != null) {
        // Role không support port, clear ngay
        _portCtrl.clear();
        print(
          'DEBUG: Editing employee - role ${currentRoleCode} does not support port, cleared port',
        );
      }
    }
  }

  @override
  void dispose() {
    _citizenIdCtrl.dispose();
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailPrefixCtrl.dispose();
    _passwordCtrl.dispose();
    _portCtrl.dispose();
    super.dispose();
  }

  void _updateGeneratedEmail() {
    if (_selectedRole != null && _emailPrefixCtrl.text.isNotEmpty) {
      setState(() {
        _generatedEmail = Employee.generateEmail(
          _emailPrefixCtrl.text,
          _selectedRole!.code,
        );
      });
    }
  }

  String _generateRandomPassword() {
    const String lowercase = 'abcdefghijklmnopqrstuvwxyz';
    const String uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const String numbers = '0123456789';
    const String allChars = lowercase + uppercase + numbers;

    final random = <String>[];
    final now = DateTime.now();

    // Ensure at least one of each type
    random.add(lowercase[now.microsecond % lowercase.length]);
    random.add(uppercase[(now.microsecond + 1) % uppercase.length]);
    random.add(numbers[(now.microsecond + 2) % numbers.length]);

    // Fill remaining with random characters from all chars
    for (int i = 0; i < 7; i++) {
      final seed = (now.microsecond + i) * (i + 1);
      random.add(allChars[seed % allChars.length]);
    }

    random.shuffle();
    return random.join();
  }

  void _generatePassword() {
    final newPassword = _generateRandomPassword();
    setState(() {
      _passwordCtrl.text = newPassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rolesAsync = ref.watch(rolesProvider);
    final hotelsAsync = ref.watch(hotelsProvider);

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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHotelField(hotelsAsync),
                      const SizedBox(height: 16),
                      _buildRoleField(rolesAsync),
                      const SizedBox(height: 16),
                      _buildTextField(
                        _citizenIdCtrl,
                        'Mã công dân *',
                        Icons.badge,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(_fullNameCtrl, 'Họ tên *', Icons.person),
                      const SizedBox(height: 16),
                      _buildTextField(
                        _phoneCtrl,
                        'Số điện thoại *',
                        Icons.phone,
                      ),
                      const SizedBox(height: 16),
                      _buildPortField(),
                      if (widget.employee == null) ...[
                        const SizedBox(height: 16),
                        _buildPasswordField(),
                      ],
                      const SizedBox(height: 16),
                      _buildEmailSection(),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          widget.employee == null ? Icons.person_add : Icons.edit,
          color: Colors.blue,
        ),
        const SizedBox(width: 12),
        Text(
          widget.employee == null
              ? 'Ký hợp đồng nhân viên mới'
              : 'Cập nhật thông tin nhân viên',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const Spacer(),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  Widget _buildHotelField(AsyncValue<List<dynamic>> hotelsAsync) {
    return hotelsAsync.when(
      data: (hotels) {
        final hotelId = widget.initialHotelId > 0
            ? widget.initialHotelId
            : widget.employee?.hotelId ?? 0;

        dynamic selectedHotel;
        try {
          selectedHotel = hotels.firstWhere((h) => h.id == hotelId);
        } catch (e) {
          selectedHotel = hotels.isNotEmpty ? hotels.first : null;
        }

        return TextFormField(
          initialValue: selectedHotel?.name ?? 'Chưa chọn khách sạn',
          decoration: const InputDecoration(
            labelText: 'Khách sạn',
            prefixIcon: Icon(Icons.business),
            border: OutlineInputBorder(),
          ),
          readOnly: true,
          enabled: false,
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Lỗi tải khách sạn'),
    );
  }

  Widget _buildRoleField(AsyncValue<List<Role>> rolesAsync) {
    return rolesAsync.when(
      data: (roles) {
        // Pre-select role if editing
        if (widget.employee != null && _selectedRole == null) {
          try {
            _selectedRole = roles.firstWhere(
              (r) => r.code == widget.employee!.roleCode,
            );
            // Check if port should be enabled
            _isPortEnabled =
                _selectedRole != null &&
                (_selectedRole!.code == Role.frontDeskRoleCode ||
                    _selectedRole!.code == Role.outletRoleCode);
          } catch (e) {
            // Role not found, keep _selectedRole as null
          }
        }

        return DropdownButtonFormField<Role>(
          value: _selectedRole,
          decoration: const InputDecoration(
            labelText: 'Vai trò *',
            prefixIcon: Icon(Icons.work),
            border: OutlineInputBorder(),
          ),
          items: roles.map((role) {
            return DropdownMenuItem<Role>(value: role, child: Text(role.name));
          }).toList(),
          onChanged: (role) {
            setState(() {
              _selectedRole = role;
              _updateGeneratedEmail();
              // Enable port field only for FRONT_DESK and OUTLET
              _isPortEnabled =
                  role != null &&
                  (role.code == Role.frontDeskRoleCode ||
                      role.code == Role.outletRoleCode);
              if (!_isPortEnabled) {
                _portCtrl.clear(); // Clear port if not applicable
              }
            });
          },
          validator: (value) => value == null ? 'Vui lòng chọn vai trò' : null,
        );
      },
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => const Text('Lỗi tải vai trò'),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Trường này không được để trống';
        }
        return null;
      },
    );
  }

  Widget _buildPortField() {
    return TextFormField(
      controller: _portCtrl,
      enabled: _isPortEnabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Cổng thiết bị hỗ trợ',
        prefixIcon: const Icon(Icons.router),
        border: const OutlineInputBorder(),
        hintText: _isPortEnabled ? 'Ví dụ: 10001' : 'Chỉ cho Frontdesk/Outlet',
        helperText: _isPortEnabled
            ? 'Port >= 10001, để trống để tự động gán'
            : null,
      ),
      validator: (value) {
        if (!_isPortEnabled) return null;
        if (value != null && value.isNotEmpty) {
          final port = int.tryParse(value);
          if (port == null) {
            return 'Port phải là số nguyên';
          }
          if (port < 10001) {
            return 'Port phải >= 10001';
          }
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _passwordCtrl,
            obscureText: !_showPassword,
            decoration: InputDecoration(
              labelText: 'Mật khẩu *',
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(
                  _showPassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() => _showPassword = !_showPassword);
                },
              ),
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Vui lòng nhập hoặc tạo mật khẩu';
              }
              if (value.length < 8) {
                return 'Mật khẩu phải có ít nhất 8 ký tự';
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 12),
        Container(
          height: 48,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black45),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _generatePassword,
              borderRadius: BorderRadius.circular(4),
              child: Tooltip(
                message: 'Tạo mật khẩu ngẫu nhiên (10 ký tự)',
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.refresh, color: Colors.blue[600], size: 24),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _emailPrefixCtrl,
          enabled: widget.employee == null, // Disable when editing
          decoration: const InputDecoration(
            labelText: 'Tiền tố email *',
            prefixIcon: Icon(Icons.alternate_email),
            border: OutlineInputBorder(),
            hintText: 'Ví dụ: nguyenvana',
          ),
          validator: (value) {
            if (widget.employee != null) {
              return null; // Skip validation when editing
            }
            if (value == null || value.trim().isEmpty) {
              return 'Vui lòng nhập tiền tố email';
            }
            if (_selectedRole == null) {
              return 'Vui lòng chọn vai trò trước';
            }
            return null;
          },
        ),
        if (_generatedEmail.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.email, size: 20, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  'Email: $_generatedEmail',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.blue[900],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: _isSaving ? null : _save,
          icon: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save),
          label: Text(widget.employee == null ? 'Ký hợp đồng' : 'Cập nhật'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRole == null) return;

    setState(() => _isSaving = true);

    try {
      final hotelId = widget.initialHotelId > 0
          ? widget.initialHotelId
          : widget.employee?.hotelId ?? 1;

      // Parse port if provided
      int? port;
      if (_isPortEnabled && _portCtrl.text.trim().isNotEmpty) {
        port = int.tryParse(_portCtrl.text.trim());
      } else {
        port = null;
      }

      if (widget.employee == null) {
        // Create new employee
        print('DEBUG: Creating new employee with port = $port');
        final dto = CreateEmployeeDto(
          fullName: _fullNameCtrl.text.trim(),
          email: _generatedEmail,
          password: _passwordCtrl.text.trim(),
          hotelId: hotelId,
          roleName: _selectedRole!.name,
          citizenId: _citizenIdCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          port: port,
        );

        final result = await EmployeeService.createEmployee(dto);

        if (mounted) {
          _showSuccessDialog(result);
        }
      } else {
        // Update existing employee
        bool shouldClearPort = false;
        int? updatePort = port;

        // Check if port should be cleared:
        // 1. Role không support port (Frontdesk/Outlet)
        // 2. Port field đã bị clear (empty)
        if (!_isPortEnabled) {
          if (widget.employee?.port != null) {
            // Role không support port nhưng employee vẫn có port → clear it
            shouldClearPort = true;
            updatePort = null;
            print('DEBUG: Role does not support port, clearing existing port');
          }
        } else {
          // Role support port, parse nếu có
          if (_portCtrl.text.trim().isNotEmpty) {
            updatePort = int.tryParse(_portCtrl.text.trim());
          }
        }

        final dto = UpdateEmployeeDto(
          fullName: _fullNameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          hotelId: hotelId,
          roleName: _selectedRole!.name,
          port: updatePort,
          clearPort: shouldClearPort,
        );

        print(
          'DEBUG: Updating employee - shouldClearPort=$shouldClearPort, updatePort=$updatePort',
        );
        final result = await EmployeeService.updateEmployee(
          widget.employee!.id,
          dto,
        );

        if (mounted) {
          Navigator.pop(context, result);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSuccessDialog(Employee employee) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_outline,
                  size: 48,
                  color: Colors.green[600],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Ký hợp đồng thành công!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[900],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Tên nhân viên', employee.fullName),
                    const SizedBox(height: 12),
                    _buildInfoRow('Email', employee.email),
                    const SizedBox(height: 12),
                    _buildInfoRow('Vai trò', employee.roleName),
                    const SizedBox(height: 12),
                    _buildInfoRow('Số điện thoại', employee.phone),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Thông tin đăng nhập của nhân viên đã được gửi qua email',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context); // Close success dialog
                    Navigator.pop(context, employee); // Close form dialog
                  },
                  icon: const Icon(Icons.done),
                  label: const Text('Hoàn thành'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: Colors.grey[900],
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
