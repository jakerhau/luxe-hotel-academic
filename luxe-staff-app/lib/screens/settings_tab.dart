import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/tcp_service.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final TextEditingController _portController = TextEditingController();
  final TcpService _tcpService = TcpService();

  @override
  void initState() {
    super.initState();
    _portController.text = _tcpService.port.toString();
  }

  @override
  void dispose() {
    _portController.dispose();
    super.dispose();
  }

  void _updatePort() {
    final port = int.tryParse(_portController.text.trim());

    if (port == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Port không hợp lệ')));
      return;
    }

    if (port < 1024 || port > 65535) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Port phải trong khoảng 1024-65535')),
      );
      return;
    }

    if (_tcpService.isServerRunning) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng dừng server trước khi thay đổi port'),
        ),
      );
      return;
    }

    _tcpService.updatePort(port);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Đã cập nhật port thành $port')));
  }

  void _resetPort() {
    setState(() {
      _portController.text = '8080';
    });
    _tcpService.updatePort(8080);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã reset port về 8080')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cấu hình mạng',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _portController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Port TCP',
                        hintText: 'Nhập port (1024-65535)',
                        border: OutlineInputBorder(),
                        helperText: 'Port để thiết bị khác kết nối đến',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _updatePort,
                            child: const Text('Cập nhật Port'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _resetPort,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Reset'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin hiện tại',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Port hiện tại', '${_tcpService.port}'),
                    _buildInfoRow(
                      'Trạng thái Server',
                      _tcpService.isServerRunning ? 'Đang chạy' : 'Đã dừng',
                    ),
                    _buildInfoRow(
                      'Trạng thái Client',
                      _tcpService.isClientConnected
                          ? 'Đã kết nối'
                          : 'Chưa kết nối',
                    ),
                    if (_tcpService.serverIP != null)
                      _buildInfoRow('IP Server', _tcpService.serverIP!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hướng dẫn sử dụng',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '1. Thiết bị nhận (Server):',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      '   • Vào tab "Nhận" và nhấn "Khởi động Server"',
                    ),
                    const Text('   • Ghi nhớ địa chỉ IP hiển thị'),
                    const SizedBox(height: 8),
                    const Text(
                      '2. Thiết bị gửi (Client):',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Text('   • Vào tab "Gửi"'),
                    const Text('   • Nhập IP của thiết bị server'),
                    const Text('   • Nhấn "Kết nối" và bắt đầu gửi tin nhắn'),
                    const SizedBox(height: 8),
                    const Text(
                      '3. Lưu ý:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Text('   • Cả hai thiết bị phải cùng mạng WiFi'),
                    const Text('   • Port mặc định: 8080'),
                    const Text('   • Có thể thay đổi port ở tab "Cài đặt"'),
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
