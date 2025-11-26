import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import '../services/tcp_service.dart';
import 'home_screen.dart';

class DeviceWaitingScreen extends StatefulWidget {
  final int port;

  const DeviceWaitingScreen({super.key, required this.port});

  @override
  State<DeviceWaitingScreen> createState() => _DeviceWaitingScreenState();
}

class _DeviceWaitingScreenState extends State<DeviceWaitingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  String _otpCode = '';
  String _status = 'Đang khởi động server...';
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();

    // Tạo animation cho hiệu ứng pulse
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _generateOTP();
    _startServer();
    _startListening();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    // KHÔNG dừng server khi thoát màn hình này nếu đang có kết nối
    // Server sẽ được dừng khi người dùng nhấn nút back hoặc thoát thủ công
    super.dispose();
  }

  void _generateOTP() {
    final random = Random();
    _otpCode = (random.nextInt(900000) + 100000).toString();
  }

  Future<void> _startServer() async {
    TcpService().updatePort(widget.port);
    await TcpService().startServer();
  }

  void _startListening() {
    // Lắng nghe trạng thái kết nối
    TcpService().statusStream.listen((status) {
      if (mounted) {
        setState(() {
          _status = status;
          _isConnected = status.contains('Client đã kết nối');
        });
        print('DEBUG: Status update: $status'); // Debug log
      }
    });

    // Lắng nghe tin nhắn (để xử lý OTP verification và các tin nhắn khác)
    TcpService().messageStream.listen((message) {
      if (mounted) {
        print('DEBUG: Received message: $message'); // Debug log

        if (message.startsWith('OTP_VERIFY:')) {
          final receivedOTP = message.substring(11);
          print(
            'DEBUG: Received OTP: $receivedOTP, Expected: $_otpCode',
          ); // Debug log

          if (receivedOTP.trim() == _otpCode.trim()) {
            // OTP đúng, gửi xác nhận kết nối
            print('DEBUG: OTP correct, sending OTP_VALID');
            TcpService().sendOtpResponse(true);
            // KHÔNG hiển thị dialog ngay mà chờ PAIRING_COMPLETE
          } else {
            // OTP sai, gửi phản hồi sai và hiển thị lỗi
            print('DEBUG: OTP incorrect, sending OTP_INVALID');
            TcpService().sendOtpResponse(false);
            _showOtpError(receivedOTP);
          }
        } else if (message == 'PAIRING_COMPLETE') {
          // Nhân viên đã hoàn thành quá trình ghép nối, giờ mới navigate
          print('DEBUG: Received PAIRING_COMPLETE, showing success dialog');
          _showConnectionSuccess();
        }
      }
    });
  }

  void _showConnectionSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 64),
        title: const Text('Kết nối thành công!'),
        content: const Text(
          'Thiết bị nhân viên đã kết nối thành công.\n'
          'Chuyển đến màn hình nhận tin nhắn...',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate ngay lập tức đến receive screen
              _navigateToReceiveScreen();
            },
            child: const Text('Bắt đầu nhận tin nhắn'),
          ),
        ],
      ),
    );
  }

  void _showOtpError(String receivedOtp) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.error, color: Colors.red, size: 64),
        title: const Text('Mã OTP sai'),
        content: Text(
          'Nhân viên đã nhập mã OTP sai:\n\n'
          'Mã nhập: $receivedOtp\n'
          'Mã đúng: $_otpCode\n\n'
          'Vui lòng kiểm tra lại mã OTP.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _regenerateOTP();
            },
            child: const Text('Tạo mã mới'),
          ),
        ],
      ),
    );
  }

  void _navigateToReceiveScreen() {
    print(
      'DEBUG: Technical device navigating to Receive screen with connection maintained',
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) =>
            const HomeScreen(initialTabIndex: 1), // Start with Receive tab
      ),
    );
  }

  void _regenerateOTP() {
    setState(() {
      _generateOTP();
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã tạo mã OTP mới')));
  }

  void _goBack() {
    // Hiển thị dialog xác nhận trước khi thoát
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận thoát'),
        content: const Text(
          'Bạn có chắc chắn muốn thoát? \n'
          'Server sẽ bị dừng và các kết nối hiện tại sẽ bị ngắt.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Đóng dialog

              // Dừng server và cleanup
              await TcpService().stopServer();

              // Quay về màn hình đăng nhập một cách an toàn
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
            child: const Text('Thoát'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thiết bị kỹ thuật'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBack,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 32),

            // Animation icon
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isConnected ? Colors.green : Colors.blue,
                      boxShadow: [
                        BoxShadow(
                          color: (_isConnected ? Colors.green : Colors.blue)
                              .withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      _isConnected ? Icons.link : Icons.wifi_tethering,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 32),

            Text(
              _isConnected ? 'Đã kết nối!' : 'Đang chờ kết nối...',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            Text(
              _status,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 48),

            // OTP Card
            Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Text(
                      'Mã kết nối OTP',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        _otpCode,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 8,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _regenerateOTP,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tạo mã mới'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Thông tin kết nối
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
                    if (TcpService().serverIP != null) ...[
                      _buildInfoRow('IP Address', TcpService().serverIP!),
                      _buildInfoRow('Port', '${TcpService().port}'),
                    ],
                    _buildInfoRow(
                      'Trạng thái Server',
                      TcpService().isServerRunning ? 'Đang chạy' : 'Đã dừng',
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
                          'Hướng dẫn kết nối',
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
                      '1. Chia sẻ mã OTP với nhân viên\n'
                      '2. Nhân viên nhập mã này khi đăng nhập\n'
                      '3. Hệ thống sẽ tự động kết nối\n'
                      '4. Sau khi kết nối, có thể nhận và gửi tin nhắn',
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
