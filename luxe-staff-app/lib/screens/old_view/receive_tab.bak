import 'package:flutter/material.dart';
import '../services/tcp_service.dart';

class ReceiveTab extends StatefulWidget {
  const ReceiveTab({super.key});

  @override
  State<ReceiveTab> createState() => _ReceiveTabState();
}

class _ReceiveTabState extends State<ReceiveTab> {
  final TcpService _tcpService = TcpService();
  final List<String> _messages = [];
  final TextEditingController _replyController = TextEditingController();
  String _status = 'Server chưa khởi động';

  @override
  void initState() {
    super.initState();

    // Lắng nghe tin nhắn nhận được
    _tcpService.messageStream.listen((message) {
      if (mounted) {
        setState(() {
          _messages.insert(
            0,
            '${DateTime.now().toString().substring(11, 19)}: $message',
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
    _replyController.dispose();
    super.dispose();
  }

  void _startServer() async {
    await _tcpService.startServer();
  }

  void _stopServer() async {
    await _tcpService.stopServer();
  }

  void _clearMessages() {
    setState(() {
      _messages.clear();
    });
  }

  void _sendReply() async {
    if (_replyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tin nhắn phản hồi')),
      );
      return;
    }

    await _tcpService.sendMessage(_replyController.text.trim());
    _replyController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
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
                    'Server TCP',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _startServer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Khởi động Server'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _stopServer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Dừng Server'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thông tin Server:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text('Port: ${_tcpService.port}'),
                        if (_tcpService.serverIP != null)
                          Text('IP: ${_tcpService.serverIP}'),
                        const SizedBox(height: 8),
                        Text(
                          'Trạng thái: $_status',
                          style: TextStyle(
                            color: _tcpService.isServerRunning
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    ),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tin nhắn nhận được',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: _clearMessages,
                        child: const Text('Xóa'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tổng: ${_messages.length} tin nhắn',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_tcpService.isServerRunning)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gửi phản hồi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _replyController,
                            decoration: const InputDecoration(
                              hintText: 'Nhập tin nhắn phản hồi...',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _sendReply,
                          child: const Text('Gửi'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: Card(
              child: _messages.isEmpty
                  ? const Center(
                      child: Text(
                        'Chưa có tin nhắn nào\n\nKhởi động server và chia sẻ địa chỉ IP\nvới thiết bị khác để nhận tin nhắn',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: Colors.blue[50],
                          child: ListTile(
                            leading: Icon(
                              Icons.message,
                              color: Colors.blue[700],
                            ),
                            title: Text(_messages[index]),
                            dense: true,
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
