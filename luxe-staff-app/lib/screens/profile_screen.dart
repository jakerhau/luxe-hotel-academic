// ============================================
// LUXE STAFF APP - Profile Screen
// ============================================

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:ho_su_connect/models/role.dart';
import 'package:ho_su_connect/models/user.dart';
import 'package:ho_su_connect/services/auth_service.dart';
import 'package:ho_su_connect/services/p2p_service.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  final User user;

  const ProfileScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();

  bool _isConnectedToSupportDevice = false;
  bool _isScanning = false;
  int _scanTimeRemaining = 0;
  int _scannedCount = 0;
  int _totalScan = 0;

  StreamSubscription? _statusSubscription;

  @override
  void initState() {
    super.initState();
    _checkSupportDeviceConnection();
    _listenToP2PStatus();
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    super.dispose();
  }

  void _listenToP2PStatus() {
    _statusSubscription = P2PService().statusStream.listen((status) {
      if (mounted) {
        setState(() {
          _isConnectedToSupportDevice = status.isConnected;
        });
      }
    });
  }

  Future<void> _checkSupportDeviceConnection() async {
    // Check if this role needs support device (Outlet or FrontDesk)
    if (_needsSupportDevice) {
      // Check actual P2P connection status
      setState(() {
        _isConnectedToSupportDevice = P2PService().isConnected;
      });
    }
  }

  bool get _needsSupportDevice {
    return widget.user.roleCode == Role.frontDeskRoleCode ||
        widget.user.roleCode == Role.outletRoleCode;
  }

  void _showChangePasswordDialog() {
    final oldPasswordCtl = TextEditingController();
    final newPasswordCtl = TextEditingController();
    final confirmPasswordCtl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Đổi mật khẩu'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: oldPasswordCtl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mật khẩu hiện tại',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: newPasswordCtl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mật khẩu mới',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: confirmPasswordCtl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Xác nhận mật khẩu mới',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (oldPasswordCtl.text.isEmpty ||
                          newPasswordCtl.text.isEmpty ||
                          confirmPasswordCtl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Vui lòng điền đầy đủ thông tin'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }

                      if (newPasswordCtl.text != confirmPasswordCtl.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Mật khẩu mới không khớp'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setDialogState(() {
                        isLoading = true;
                      });

                      try {
                        await _authService.changePassword(
                          userId: widget.user.id,
                          oldPassword: oldPasswordCtl.text,
                          newPassword: newPasswordCtl.text,
                          confirmNewPassword: confirmPasswordCtl.text,
                        );

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Đổi mật khẩu thành công'),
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
                      } finally {
                        if (context.mounted) {
                          setDialogState(() {
                            isLoading = false;
                          });
                        }
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startAutoScan() async {
    setState(() {
      _isScanning = true;
      _scanTimeRemaining = 60; // 1 minute
      _scannedCount = 0;
      _totalScan = 254;
    });

    try {
      // Get local IP để xác định subnet
      String? localIP = await _getLocalIP();
      if (localIP == null) {
        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanTimeRemaining = 0;
          });
          _showErrorDialog(
            'Lỗi mạng',
            'Không thể tìm thấy mạng WiFi cục bộ.\n'
                'Vui lòng kiểm tra kết nối mạng.',
          );
        }
        return;
      }

      // Lấy subnet (192.168.1)
      final subnet = localIP.substring(0, localIP.lastIndexOf('.'));

      // Lấy port từ user, mặc định là 10001 nếu không có
      final port = widget.user.port ?? 10001;

      // Countdown timer và scan song song
      final scanFuture = _performNetworkScan(subnet, localIP, port);
      final timerFuture = _runCountdownTimer();

      // Chờ cả hai hoàn thành
      await Future.wait([scanFuture, timerFuture]);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _scanTimeRemaining = 0;
        });
        _showErrorDialog('Lỗi quét mạng', e.toString());
      }
    }
  }

  Future<void> _runCountdownTimer() async {
    for (int i = 60; i > 0; i--) {
      if (!mounted || !_isScanning) break;
      await Future.delayed(const Duration(seconds: 1));
      if (mounted && _isScanning) {
        setState(() {
          _scanTimeRemaining = i - 1;
        });
      }
    }
  }

  Future<void> _performNetworkScan(
    String subnet,
    String localIP,
    int port,
  ) async {
    // Quét song song tất cả IP
    final List<Future<bool>> scanTasks = [];
    for (int i = 1; i <= 254; i++) {
      final ip = '$subnet.$i';
      if (ip != localIP) {
        scanTasks.add(_checkAndConnectToDevice(ip, port));
      }
    }

    // Sử dụng Stream để hiển thị progress
    bool deviceFound = false;
    await for (final result in Stream.fromFutures(scanTasks)) {
      if (mounted) {
        setState(() {
          _scannedCount++;
        });
      }

      if (result && !deviceFound) {
        deviceFound = true;
        // Tìm thấy thiết bị, dừng scanning
        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanTimeRemaining = 0;
          });
          _showSuccessDialog(
            'Tìm thấy thiết bị',
            'Đã kết nối thành công với thiết bị hỗ trợ!',
          );
        }
        break;
      }
    }

    if (!deviceFound && mounted && _isScanning) {
      setState(() {
        _isScanning = false;
        _scanTimeRemaining = 0;
      });
      _showErrorDialog(
        'Không tìm thấy thiết bị',
        'Không tìm thấy thiết bị hỗ trợ nào trong mạng cục bộ.\n\n'
            'Vui lòng kiểm tra:\n'
            '• Thiết bị hỗ trợ đã bật\n'
            '• Cùng mạng WiFi\n'
            '• Port 10001 đang mở',
      );
    }
  }

  Future<String?> _getLocalIP() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 &&
              !addr.isLoopback &&
              addr.address.startsWith('192.168.')) {
            return addr.address;
          }
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> _checkAndConnectToDevice(String ip, int port) async {
    try {
      // Thử kết nối với timeout ngắn
      final socket = await Socket.connect(
        ip,
        port,
        timeout: const Duration(milliseconds: 500),
      );

      // Tìm thấy thiết bị, đóng socket test và kết nối chính thức
      await socket.close();

      // Kết nối chính thức qua P2PService
      await P2PService().connectToSupportDevice(ip, port);

      return true;
    } catch (e) {
      return false;
    }
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.error, color: Colors.red, size: 48),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _stopAutoScan() {
    setState(() {
      _isScanning = false;
      _scanTimeRemaining = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: _getRoleColor(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Avatar & Name
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: _getRoleColor(),
                    child: Text(
                      widget.user.fullName[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 40,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.user.fullName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getRoleName(),
                    style: TextStyle(
                      fontSize: 16,
                      color: _getRoleColor(),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // User Information Section
            _buildSectionTitle('Thông tin cá nhân'),
            const SizedBox(height: 12),
            _buildInfoCard([
              _buildInfoRow('ID', widget.user.id.toString()),
              _buildInfoRow('Email', widget.user.email ?? 'N/A'),
              _buildInfoRow('Số điện thoại', widget.user.phone ?? 'N/A'),
              _buildInfoRow('CCCD', widget.user.citizenId),
              _buildInfoRow('Mã khách sạn', widget.user.hotelId.toString()),
              _buildInfoRow(
                'Ngày tạo',
                DateFormat('dd/MM/yyyy').format(widget.user.createdAt),
              ),
              _buildInfoRow(
                'Trạng thái',
                widget.user.isActive ? 'Hoạt động' : 'Không hoạt động',
                valueColor: widget.user.isActive ? Colors.green : Colors.red,
              ),
            ]),
            const SizedBox(height: 24),

            // Support Device Connection (for Outlet & FrontDesk)
            if (_needsSupportDevice) ...[
              _buildSectionTitle('Thiết bị hỗ trợ'),
              const SizedBox(height: 12),
              _buildInfoCard([
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    _isConnectedToSupportDevice
                        ? Icons.check_circle
                        : Icons.cancel,
                    color: _isConnectedToSupportDevice
                        ? Colors.green
                        : Colors.red,
                  ),
                  title: const Text('Trạng thái kết nối'),
                  subtitle: Text(
                    _isConnectedToSupportDevice ? 'Đã kết nối' : 'Chưa kết nối',
                    style: TextStyle(
                      color: _isConnectedToSupportDevice
                          ? Colors.green
                          : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto Scan'),
                  subtitle: _isScanning
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Đang quét... ${_scanTimeRemaining}s còn lại',
                              style: const TextStyle(color: Colors.orange),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: _totalScan > 0
                                  ? _scannedCount / _totalScan
                                  : 0,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _getRoleColor(),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Đã quét: $_scannedCount/$_totalScan IP',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        )
                      : const Text('Tự động quét thiết bị hỗ trợ'),
                  trailing: _isScanning
                      ? IconButton(
                          icon: const Icon(Icons.stop, color: Colors.red),
                          onPressed: _stopAutoScan,
                        )
                      : ElevatedButton.icon(
                          icon: const Icon(Icons.search),
                          label: Text(
                            _isConnectedToSupportDevice
                                ? 'Hủy ghép nối'
                                : 'Bắt đầu quét',
                          ),
                          onPressed: _startAutoScan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _getRoleColor(),
                            foregroundColor: Colors.white,
                          ),
                        ),
                ),
              ]),
              const SizedBox(height: 24),
            ],

            // Security Section
            _buildSectionTitle('Bảo mật'),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.lock, color: Colors.orange),
                title: const Text('Đổi mật khẩu'),
                subtitle: const Text('Thay đổi mật khẩu đăng nhập'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showChangePasswordDialog,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontWeight: FontWeight.w500, color: valueColor),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor() {
    switch (widget.user.roleCode) {
      case 'FRONT_DESK':
        return const Color(0xFFE91E63);
      case 'SERVICE_DESK':
        return const Color(0xFF0288D1);
      case 'HOUSEKEEPING':
        return const Color(0xFF388E3C);
      case 'OUTLET':
        return const Color(0xFF00796B);
      case 'IT':
      case 'MANAGER':
        return const Color(0xFF5E35B1);
      default:
        return Colors.grey;
    }
  }

  String _getRoleName() {
    switch (widget.user.roleCode) {
      case 'FRONT_DESK':
        return 'Lễ tân';
      case 'SERVICE_DESK':
        return 'Dịch vụ khách hàng';
      case 'HOUSEKEEPING':
        return 'Buồng phòng';
      case 'OUTLET':
        return 'Cửa hàng';
      case 'IT':
        return 'IT';
      case 'MANAGER':
        return 'Quản lý';
      default:
        return widget.user.roleCode;
    }
  }
}
