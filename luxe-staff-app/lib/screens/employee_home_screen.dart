import 'package:flutter/material.dart';
import '../services/tcp_service.dart';

class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({super.key});

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  final TextEditingController _messageController = TextEditingController();
  final TcpService _tcpService = TcpService();
  final List<String> _messages = [];
  String _status = 'Đã kết nối';

  @override
  void initState() {
    super.initState();

    // Lắng nghe tin nhắn nhận được
    _tcpService.messageStream.listen((message) {
      if (mounted && !message.startsWith('OTP_')) {
        setState(() {
          _messages.insert(
            0,
            'Nhận: ${DateTime.now().toString().substring(11, 19)} - $message',
          );
        });
      }
    });

    // Lắng nghe trạng thái
    _tcpService.statusStream.listen((status) {
      if (mounted) {
        setState(() {
          _status = status;
        });
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng nhập tin nhắn')));
      return;
    }

    final message = _messageController.text.trim();
    await _tcpService.sendMessage(message);

    setState(() {
      _messages.insert(
        0,
        'Gửi: ${DateTime.now().toString().substring(11, 19)} - $message',
      );
    });

    _messageController.clear();
  }

  void _clearMessages() {
    setState(() {
      _messages.clear();
    });
  }

  void _disconnect() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận ngắt kết nối'),
        content: const Text(
          'Bạn có chắc chắn muốn ngắt kết nối và quay về màn hình đăng nhập?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Đóng dialog

              // Ngắt kết nối
              await _tcpService.disconnectClient();

              // Quay về màn hình đăng nhập
              if (mounted) {
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ngắt kết nối'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ho Su Connect - Nhân viên'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: _clearMessages,
            tooltip: 'Xóa tin nhắn',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _disconnect,
            tooltip: 'Ngắt kết nối',
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh trạng thái
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12.0),
            color: _tcpService.isClientConnected
                ? Colors.green[100]
                : Colors.orange[100],
            child: Row(
              children: [
                Icon(
                  _tcpService.isClientConnected ? Icons.link : Icons.link_off,
                  color: _tcpService.isClientConnected
                      ? Colors.green
                      : Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _status,
                    style: TextStyle(
                      color: _tcpService.isClientConnected
                          ? Colors.green[800]
                          : Colors.orange[800],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Danh sách tin nhắn
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Chưa có tin nhắn nào',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Bắt đầu cuộc trò chuyện bằng cách\ngửi tin nhắn đầu tiên',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final isReceived = message.startsWith('Nhận:');

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: isReceived
                              ? MainAxisAlignment.start
                              : MainAxisAlignment.end,
                          children: [
                            Container(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.75,
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                                horizontal: 12.0,
                              ),
                              decoration: BoxDecoration(
                                color: isReceived
                                    ? Colors.grey[300]
                                    : Colors.blue[500],
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: Text(
                                message,
                                style: TextStyle(
                                  color: isReceived
                                      ? Colors.black87
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // Ô nhập tin nhắn
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Nhập tin nhắn...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 12.0,
                        horizontal: 16.0,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  mini: true,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
