import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:async';
import '../services/tcp_service.dart';
import 'employee_home_screen.dart';

class DevicePairingScreen extends StatefulWidget {
  final String employeeId;
  final int port;

  const DevicePairingScreen({
    super.key,
    required this.employeeId,
    required this.port,
  });

  @override
  State<DevicePairingScreen> createState() => _DevicePairingScreenState();
}

class _DevicePairingScreenState extends State<DevicePairingScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isScanning = false;
  String _scanStatus = 'Nhập mã OTP rồi nhấn "Quét thiết bị" để bắt đầu';

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _scanForDevices() async {
    setState(() {
      _isScanning = true;
      _scanStatus = 'Đang quét mạng cục bộ...';
    });

    try {
      // Lấy danh sách network interfaces
      final interfaces = await NetworkInterface.list();
      String? localSubnet;

      // Tìm subnet của mạng local
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 &&
              !addr.isLoopback &&
              addr.address.startsWith('192.168.')) {
            final parts = addr.address.split('.');
            localSubnet = '${parts[0]}.${parts[1]}.${parts[2]}';
            break;
          }
        }
        if (localSubnet != null) break;
      }

      if (localSubnet == null) {
        setState(() {
          _scanStatus =
              'Không tìm thấy mạng cục bộ. Vui lòng kiểm tra kết nối WiFi.';
          _isScanning = false;
        });
        _showNetworkError();
        return;
      }

      setState(() {
        _scanStatus = 'Đang quét $localSubnet.1-254...';
      });

      // Quét song song tất cả IP để tối ưu hóa tốc độ
      final List<Future<bool>> scanTasks = [];
      for (int i = 1; i <= 254; i++) {
        final ip = '$localSubnet.$i';
        scanTasks.add(_checkAndPairDevice(ip));
      }

      // Chờ kết quả từ bất kỳ task nào hoàn thành thành công
      bool deviceFound = false;
      try {
        // Sử dụng Stream để xử lý kết quả ngay khi có
        await for (final result in Stream.fromFutures(scanTasks)) {
          if (result && !deviceFound) {
            deviceFound = true;
            break;
          }
        }
      } catch (e) {
        print('DEBUG: Error during parallel scanning: $e');
      }

      if (!deviceFound) {
        setState(() {
          _isScanning = false;
          _scanStatus =
              'Không tìm thấy thiết bị nào. Vui lòng kiểm tra thiết bị kỹ thuật đã sẵn sàng.';
        });
      }
    } catch (e) {
      setState(() {
        _isScanning = false;
        _scanStatus = 'Lỗi quét mạng: $e';
      });
      _showScanError(e.toString());
    }
  }

  void _showNetworkError() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.wifi_off, color: Colors.orange, size: 64),
        title: const Text('Lỗi mạng'),
        content: const Text(
          'Không thể tìm thấy mạng WiFi cục bộ.\n\n'
          'Vui lòng kiểm tra:\n'
          '- Thiết bị đã kết nối WiFi\n'
          '- Cùng mạng với thiết bị kỹ thuật\n'
          '- Địa chỉ IP trong dải 192.168.x.x',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showScanError(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.error, color: Colors.red, size: 64),
        title: const Text('Lỗi quét mạng'),
        content: Text(
          'Không thể quét mạng:\n\n$error\n\n'
          'Vui lòng kiểm tra kết nối mạng và thử lại.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _scanForDevices();
            },
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  Future<bool> _checkAndPairDevice(String ip) async {
    try {
      // Kết nối và gửi OTP ngay lập tức
      final socket = await Socket.connect(
        ip,
        widget.port,
        timeout: const Duration(seconds: 2),
      );

      // Gửi mã OTP kèm trong yêu cầu kiểm tra
      final otpCode = _otpController.text.trim();
      if (otpCode.length != 6) {
        await socket.close();
        return false;
      }

      socket.write('OTP_VERIFY:$otpCode');
      await socket.flush();
      print('DEBUG: Sent OTP_VERIFY:$otpCode to $ip');

      // Lắng nghe phản hồi
      bool isValid = false;
      await for (var data in socket.timeout(const Duration(seconds: 3))) {
        final String jsonString = utf8.decode(data);

        // Bước 2: Phân tích chuỗi JSON thành List<dynamic>
        final List<dynamic> codeList = json.decode(jsonString);

        // Bước 3: Chuyển đổi List<dynamic> thành List<int>
        final List<int> byteList = codeList.cast<int>();

        // Bước 4: Chuyển đổi List<int> thành chuỗi cuối cùng
        final String response = String.fromCharCodes(byteList);

        print('DEBUG: Received response from $ip: $response');

        if (response == 'OTP_VALID') {
          isValid = true;
          if (mounted) {
            setState(() {
              _scanStatus = 'Kết nối thành công với $ip!';
            });
          }

          // Gửi xác nhận hoàn thành ghép nối
          socket.write('PAIRING_COMPLETE');
          await socket.flush();
          print('DEBUG: Sent PAIRING_COMPLETE to $ip');

          await socket.close();

          // Kết nối chính thức với TcpService để duy trì
          await TcpService().connectToServer(ip);

          if (mounted) {
            _showPairingSuccess(ip);
          }
          return true;
        } else if (response == 'OTP_INVALID') {
          print('DEBUG: OTP invalid for $ip');
          break;
        }
      }

      await socket.close();
      return false;
    } catch (e) {
      print('DEBUG: Error checking device $ip: $e');
      return false;
    }
  }

  void _showPairingSuccess(String deviceIP) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 64),
        title: const Text('Ghép nối thành công!'),
        content: Text(
          'Đã kết nối thành công với thiết bị $deviceIP.\n'
          'Kết nối đã được duy trì. Bạn có thể bắt đầu gửi tin nhắn.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              print(
                'DEBUG: Navigating to EmployeeHomeScreen while maintaining connection',
              );
              Navigator.of(context).pop(); // Đóng dialog

              // Navigate với kết nối được duy trì
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const EmployeeHomeScreen(),
                ),
              );
            },
            child: const Text('Bắt đầu gửi tin nhắn'),
          ),
        ],
      ),
    );
  }

  void _showPairingError(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.error, color: Colors.red, size: 64),
        title: const Text('Lỗi ghép nối'),
        content: Text(
          'Không thể kết nối với thiết bị:\n\n$error\n\n'
          'Vui lòng kiểm tra lại mã OTP và thử lại.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Xóa OTP đã nhập để người dùng nhập lại
              _otpController.clear();
            },
            child: const Text('Thử lại'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Quét lại thiết bị
              _scanForDevices();
            },
            child: const Text('Quét lại'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ghép nối thiết bị')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),

            Icon(
              Icons.device_hub,
              size: 80,
              color: Theme.of(context).primaryColor,
            ),

            const SizedBox(height: 24),

            const Text(
              'Kết nối với thiết bị kỹ thuật',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            // Thông tin nhân viên
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin kết nối',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('Mã nhân viên', widget.employeeId),
                    _buildInfoRow('Port', '${widget.port}'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Nhập OTP
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mã OTP từ thiết bị kỹ thuật',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _otpController,
                      decoration: const InputDecoration(
                        labelText: 'Nhập mã OTP 6 số',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.security),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        letterSpacing: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Quét thiết bị
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tìm kiếm thiết bị',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isScanning ? null : _scanForDevices,
                        child: _isScanning
                            ? const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text('Đang quét...'),
                                ],
                              )
                            : const Text('Quét thiết bị'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      _scanStatus,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Hướng dẫn
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Hướng dẫn',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '1. Nhận mã OTP 6 số từ thiết bị kỹ thuật\n'
                      '2. Nhập mã OTP vào ô bên trên\n'
                      '3. Nhấn "Quét thiết bị" để tự động tìm và kết nối',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value,
            style: TextStyle(
              color: Colors.blue[700],
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
