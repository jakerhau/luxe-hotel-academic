import 'package:flutter/material.dart';
import 'dart:async';
import '../services/p2p_service.dart';
import '../models/user.dart';
import '../utils/logout_helper.dart';
import 'support_device_card_reader_screen.dart';
import 'support_device_qr_screen.dart';
import 'support_device_show_tickets_screen.dart';
import 'support_device_scan_qr_screen.dart';

class SupportDeviceScreen extends StatefulWidget {
  final User? user;
  final int? port;

  const SupportDeviceScreen({super.key, this.user, this.port});

  @override
  State<SupportDeviceScreen> createState() => _SupportDeviceScreenState();
}

class _SupportDeviceScreenState extends State<SupportDeviceScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool _isConnected = false;
  String _statusMessage = 'Đang khởi động...';
  String? _localIP;
  late int _port;

  StreamSubscription? _statusSubscription;
  StreamSubscription? _messageSubscription;

  late P2PService _p2pService;

  @override
  void initState() {
    _port = widget.port ?? 10001;
    _p2pService = P2PService(); // Lấy singleton instance
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);

    _initializeServer();
    _listenToMessages();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _statusSubscription?.cancel();
    _messageSubscription?.cancel();
    // Server vẫn chạy cho đến khi logout
    super.dispose();
  }

  Future<void> _initializeServer() async {
    try {
      // Setup listener TRƯỚC start server để không miss status updates
      _statusSubscription = _p2pService.statusStream.listen((status) {
        print(
          'DEBUG: Status listener received - isConnected=${status.isConnected}, message=${status.message}',
        );
        if (mounted) {
          setState(() {
            _isConnected = status.isConnected;
            _statusMessage = status.message;
            _localIP = status.localIP;
            print('DEBUG: setState called - _isConnected=$_isConnected');
          });
        }
      });

      // Sau đó mới start server
      await _p2pService.startSupportDevice(_port);
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Lỗi: $e';
        });
      }
    }
  }

  void _listenToMessages() {
    _messageSubscription = _p2pService.messageStream.listen((message) {
      print('DEBUG: Support device received message type: ${message.type}');
      if (!mounted) return;

      switch (message.type) {
        case P2PMessageType.connect:
          print('DEBUG: Received CONNECT');
          // Handshake - nothing to do
          break;

        case P2PMessageType.readCard:
          print('DEBUG: Received readCard - navigating to card reader');
          _navigateToCardReader(isWrite: false);
          break;

        case P2PMessageType.writeCard:
          print('DEBUG: Received writeCard');
          final content = message.data['content'] as String;
          _navigateToCardReader(isWrite: true, contentToWrite: content);
          break;

        case P2PMessageType.showQR:
          print('DEBUG: Received showQR');
          final content = message.data['content'] as String;
          _navigateToQRScreen(content);
          break;

        case P2PMessageType.showTickets:
          print('DEBUG: Received showTickets');
          _navigateToShowTickets(message.data);
          break;

        case P2PMessageType.qrRequest:
          print('DEBUG: Received qrRequest - navigating to scan QR screen');
          _navigateToScanQR();
          break;

        case P2PMessageType.returnHome:
          print('DEBUG: Received returnHome');
          _returnToHomeScreen();
          break;

        default:
          print('DEBUG: Unknown message type: ${message.type}');
          break;
      }
    });
  }

  void _navigateToCardReader({required bool isWrite, String? contentToWrite}) {
    print(
      'DEBUG: Navigating to CardReaderScreen (isWrite=$isWrite, content=$contentToWrite)',
    );
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => SupportDeviceCardReaderScreen(
              isWrite: isWrite,
              contentToWrite: contentToWrite,
            ),
          ),
        )
        .then((value) {
          print('DEBUG: Returned from CardReaderScreen');
        });
  }

  void _navigateToQRScreen(String content) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SupportDeviceQRScreen(content: content),
      ),
    );
  }

  void _navigateToShowTickets(Map<String, dynamic> data) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SupportDeviceShowTicketsScreen(data: data),
      ),
    );
  }

  void _navigateToScanQR() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SupportDeviceScanQRScreen(),
      ),
    );
  }

  void _returnToHomeScreen() {
    // Pop tất cả màn hình phụ về màn hình chính này
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showConnectionInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.check_circle, color: Colors.green[700], size: 48),
        title: const Text('Kết nối thành công'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.computer, color: Colors.blue[600]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'IP Address:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _localIP ?? 'N/A',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.router, color: Colors.blue[600]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Port:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('$_port', style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[600]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Trạng thái:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        'Sẵn sàng nhận lệnh',
                        style: TextStyle(color: Colors.green),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận đăng xuất'),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất?\n'
          'Kết nối với thiết bị chính sẽ bị ngắt.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await P2PService().cleanup();
      if (mounted) {
        await performLogout(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thiết bị hỗ trợ'),
        automaticallyImplyLeading: false,
        actions: [
          if (_isConnected)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Tooltip(
                message: _statusMessage,
                child: GestureDetector(
                  onTap: _showConnectionInfo,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green[700],
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
            tooltip: 'Đăng xuất',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo khách sạn với animation
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(
                            context,
                          ).primaryColor.withOpacity(0.1),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(
                                context,
                              ).primaryColor.withOpacity(0.2),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.hotel,
                          size: 100,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 48),

                // Title
                Text(
                  'Luxe Hotel',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),

                const SizedBox(height: 16),

                // Subtitle
                Text(
                  'Nơi Sự Sang Trọng Gặp Gỡ Sự Thanh Bình',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 64),

                // Trạng thái kết nối - chỉ hiển thị khi chưa kết nối
                if (!_isConnected) ...[
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.wifi_tethering,
                          size: 48,
                          color: Colors.orange[700],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Đang chờ ghép nối',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[900],
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_localIP != null)
                          Text(
                            'Port: $_port',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.orange[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        const SizedBox(height: 4),
                        if (_localIP != null)
                          Text(
                            'IP: $_localIP',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.orange[700]!,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    _statusMessage,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ] else ...[
                  // Đã kết nối - hiển thị thông báo thành công
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 64,
                          color: Colors.green[600],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Ghép nối thành công',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Sẵn sàng nhận lệnh từ thiết bị chính',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (_localIP != null) ...[
                          const SizedBox(height: 16),
                          Divider(color: Colors.green[200]),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.router,
                                color: Colors.green[700],
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Port: $_port',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.computer,
                                color: Colors.green[700],
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'IP: $_localIP',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
