import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import '../../services/p2p_service.dart';

class DeviceDebugScreen extends StatefulWidget {
  const DeviceDebugScreen({super.key});

  @override
  State<DeviceDebugScreen> createState() => _DeviceDebugScreenState();
}

class _DeviceDebugScreenState extends State<DeviceDebugScreen> {
  final TextEditingController _ipController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  bool _isConnected = false;
  String _statusMessage = 'Chưa kết nối';
  bool _isConnecting = false;
  bool _isScanning = false;
  int _scannedCount = 0;
  int _totalScan = 0;
  bool _isWaitingForCardResult = false;

  StreamSubscription? _statusSubscription;
  StreamSubscription? _messageSubscription;

  @override
  void initState() {
    super.initState();
    _listenToStatus();
    _listenToMessages();
  }

  @override
  void dispose() {
    _ipController.dispose();
    _contentController.dispose();
    _statusSubscription?.cancel();
    _messageSubscription?.cancel();
    super.dispose();
  }

  void _listenToStatus() {
    _statusSubscription = P2PService().statusStream.listen((status) {
      if (mounted) {
        setState(() {
          _isConnected = status.isConnected;
          _statusMessage = status.message;
          _isConnecting = false;
        });
      }
    });
  }

  void _listenToMessages() {
    _messageSubscription = P2PService().messageStream.listen((message) {
      if (!mounted) return;

      switch (message.type) {
        case P2PMessageType.readCardResult:
          final content = message.data['content'] as String;
          // Close loading dialog nếu có
          if (_isWaitingForCardResult && mounted && Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }
          _isWaitingForCardResult = false;
          _showResultDialog('Đọc thẻ thành công', 'Nội dung thẻ:\n\n$content');
          break;

        case P2PMessageType.writeCardResult:
          final success = message.data['success'] as bool? ?? false;
          // Close loading dialog nếu có
          if (_isWaitingForCardResult && mounted && Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }
          _isWaitingForCardResult = false;
          if (success) {
            _showResultDialog(
              'Ghi thẻ thành công',
              'Đã ghi nội dung vào thẻ từ.',
            );
          } else {
            _showErrorDialog(
              'Ghi thẻ thất bại',
              'Không thể ghi nội dung vào thẻ.',
            );
          }
          break;

        case P2PMessageType.error:
          final errorMsg =
              message.data['message'] as String? ?? 'Lỗi không xác định';
          _showErrorDialog('Lỗi', errorMsg);
          break;

        default:
          break;
      }
    });
  }

  Future<void> _connectToDevice() async {
    final ip = _ipController.text.trim();
    if (ip.isEmpty) {
      _showErrorDialog(
        'Lỗi',
        'Vui lòng nhập địa chỉ IP hoặc sử dụng Auto Scan',
      );
      return;
    }

    setState(() {
      _isConnecting = true;
      _statusMessage = 'Đang kết nối...';
    });

    try {
      await P2PService().connectToSupportDevice(ip, 10001);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _statusMessage = 'Lỗi kết nối: $e';
        });
        _showErrorDialog('Lỗi kết nối', e.toString());
      }
    }
  }

  Future<void> _autoScanNetwork() async {
    setState(() {
      _isScanning = true;
      _scannedCount = 0;
      _totalScan = 254;
      _statusMessage = 'Đang quét mạng cục bộ...';
    });

    try {
      // Lấy local IP để xác định subnet
      String? localIP = await _getLocalIP();
      if (localIP == null) {
        if (mounted) {
          setState(() {
            _isScanning = false;
            _statusMessage = 'Không tìm thấy mạng cục bộ';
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

      if (mounted) {
        setState(() {
          _statusMessage = 'Đang quét $subnet.1-254...';
        });
      }

      // Quét song song tất cả IP
      final List<Future<bool>> scanTasks = [];
      for (int i = 1; i <= 254; i++) {
        final ip = '$subnet.$i';
        if (ip != localIP) {
          scanTasks.add(_checkAndConnectToDevice(ip));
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
              _statusMessage = 'Đã tìm thấy và kết nối thiết bị!';
            });
          }
          break;
        }
      }

      if (!deviceFound && mounted) {
        setState(() {
          _isScanning = false;
          _statusMessage = 'Không tìm thấy thiết bị hỗ trợ';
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
    } catch (e) {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _statusMessage = 'Lỗi quét mạng: $e';
        });
        _showErrorDialog('Lỗi quét mạng', e.toString());
      }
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

  Future<bool> _checkAndConnectToDevice(String ip) async {
    try {
      // Thử kết nối với timeout ngắn
      final socket = await Socket.connect(
        ip,
        10001,
        timeout: const Duration(milliseconds: 500),
      );

      // Tìm thấy thiết bị, đóng socket test và kết nối chính thức
      await socket.close();

      // Kết nối chính thức qua P2PService
      await P2PService().connectToSupportDevice(ip, 10001);

      if (mounted) {
        setState(() {
          _ipController.text = ip; // Cập nhật IP vào textfield
        });
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> _readMagneticCard() async {
    if (!_isConnected) {
      _showErrorDialog('Lỗi', 'Chưa kết nối với thiết bị hỗ trợ');
      return;
    }

    try {
      _isWaitingForCardResult = true;
      _showLoadingDialog('Đang yêu cầu đọc thẻ...');
      final content = await P2PService().readMagneticCard();
      if (mounted) {
        Navigator.of(context).pop(); // Close loading
        _isWaitingForCardResult = false;
        _showResultDialog('Đọc thẻ thành công', 'Nội dung:\n\n$content');
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading
        _isWaitingForCardResult = false;
        _showErrorDialog('Lỗi đọc thẻ', e.toString());
      }
    }
  }

  Future<void> _writeMagneticCard() async {
    if (!_isConnected) {
      _showErrorDialog('Lỗi', 'Chưa kết nối với thiết bị hỗ trợ');
      return;
    }

    final content = _contentController.text.trim();
    if (content.isEmpty) {
      _showErrorDialog('Lỗi', 'Vui lòng nhập nội dung cần ghi');
      return;
    }

    try {
      _isWaitingForCardResult = true;
      _showLoadingDialog('Đang ghi thẻ...');
      await P2PService().writeMagneticCard(content);
      if (mounted) {
        Navigator.of(context).pop(); // Close loading
        _isWaitingForCardResult = false;
        _showResultDialog('Ghi thẻ thành công', 'Đã ghi nội dung vào thẻ từ.');
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading
        _isWaitingForCardResult = false;
        _showErrorDialog('Lỗi ghi thẻ', e.toString());
      }
    }
  }

  Future<void> _showQRCode() async {
    if (!_isConnected) {
      _showErrorDialog('Lỗi', 'Chưa kết nối với thiết bị hỗ trợ');
      return;
    }

    final content = _contentController.text.trim();
    if (content.isEmpty) {
      _showErrorDialog('Lỗi', 'Vui lòng nhập nội dung để tạo mã QR');
      return;
    }

    try {
      await P2PService().showQRCode(content);
      _showResultDialog('Thành công', 'Đã gửi lệnh hiển thị mã QR');
    } catch (e) {
      _showErrorDialog('Lỗi', e.toString());
    }
  }

  Future<void> _returnToHome() async {
    if (!_isConnected) {
      _showErrorDialog('Lỗi', 'Chưa kết nối với thiết bị hỗ trợ');
      return;
    }

    try {
      await P2PService().returnToHome();
      _showResultDialog('Thành công', 'Đã gửi lệnh quay về màn hình chính');
    } catch (e) {
      _showErrorDialog('Lỗi', e.toString());
    }
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(message),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Gửi tín hiệu quay về màn hình chính cho máy phụ trợ
              try {
                await P2PService().returnToHome();
              } catch (e) {
                print('Error sending returnHome: $e');
              }
              // Đóng dialog
              if (mounted) {
                Navigator.of(context).pop();
                _isWaitingForCardResult = false;
              }
            },
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
  }

  void _showResultDialog(String title, String message) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Debug'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Trạng thái kết nối
            Card(
              color: _isConnected
                  ? Colors.green[50]
                  : _isScanning
                  ? Colors.blue[50]
                  : Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      _isConnected
                          ? Icons.check_circle
                          : _isScanning
                          ? Icons.radar
                          : Icons.info_outline,
                      size: 48,
                      color: _isConnected
                          ? Colors.green
                          : _isScanning
                          ? Colors.blue
                          : Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _statusMessage,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _isConnected
                            ? Colors.green[900]
                            : _isScanning
                            ? Colors.blue[900]
                            : Colors.orange[900],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_isScanning) ...[
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _totalScan > 0 ? _scannedCount / _totalScan : 0,
                        backgroundColor: Colors.blue[100],
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Đã quét: $_scannedCount/$_totalScan',
                        style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Kết nối đến port 10001
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.link, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        const Text(
                          'Kết nối đến thiết bị hỗ trợ',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _ipController,
                      decoration: const InputDecoration(
                        labelText: 'Địa chỉ IP thiết bị hỗ trợ',
                        hintText: '192.168.1.xxx',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.computer),
                      ),
                      enabled: !_isConnected && !_isConnecting && !_isScanning,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed:
                                _isConnected || _isConnecting || _isScanning
                                ? null
                                : _connectToDevice,
                            icon: _isConnecting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.link),
                            label: Text(
                              _isConnected
                                  ? 'Đã kết nối'
                                  : _isConnecting
                                  ? 'Đang kết nối...'
                                  : 'Kết nối',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed:
                                _isConnected || _isConnecting || _isScanning
                                ? null
                                : _autoScanNetwork,
                            icon: _isScanning
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.radar),
                            label: Text(
                              _isScanning ? 'Đang quét...' : 'Auto Scan',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.blue[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Các chức năng debug
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.construction,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Chức năng Debug',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Đọc thẻ từ
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isConnected ? _readMagneticCard : null,
                        icon: const Icon(Icons.credit_card_outlined),
                        label: const Text('Đọc thẻ từ'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Content input
                    TextField(
                      controller: _contentController,
                      decoration: const InputDecoration(
                        labelText: 'Nội dung (cho ghi thẻ / QR)',
                        border: OutlineInputBorder(),
                        hintText: 'Nhập nội dung...',
                      ),
                      maxLines: 3,
                    ),

                    const SizedBox(height: 12),

                    // Ghi thẻ từ
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isConnected ? _writeMagneticCard : null,
                        icon: const Icon(Icons.edit),
                        label: const Text('Ghi thẻ từ [Kèm nội dung]'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Hiện mã QR
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isConnected ? _showQRCode : null,
                        icon: const Icon(Icons.qr_code),
                        label: const Text('Hiện mã QR [Kèm nội dung]'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Quay về màn hình chính
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isConnected ? _returnToHome : null,
                        icon: const Icon(Icons.home),
                        label: const Text('Quay lại màn hình chính'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Hướng dẫn
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Hướng dẫn sử dụng',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[900],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '1. Nhập địa chỉ IP của thiết bị hỗ trợ và nhấn "Kết nối"\n'
                      '   HOẶC nhấn "Auto Scan" để tự động quét mạng\n'
                      '2. Auto Scan sẽ quét tất cả IP trong mạng cục bộ (192.168.x.x)\n'
                      '3. Sử dụng các chức năng debug sau khi kết nối:\n'
                      '   • Đọc thẻ từ: Yêu cầu thiết bị đọc thẻ\n'
                      '   • Ghi thẻ từ: Nhập nội dung và ghi vào thẻ\n'
                      '   • Hiện QR: Nhập nội dung và hiện mã QR\n'
                      '   • Quay về: Đưa thiết bị về màn hình chính',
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
}
