import 'dart:io';
import 'dart:convert';
import 'dart:async';

class TcpService {
  static final TcpService _instance = TcpService._internal();
  factory TcpService() => _instance;
  TcpService._internal();

  ServerSocket? _server;
  Socket? _clientSocket;
  Socket? _connectedClient; // Client đã kết nối đến server
  int _port = 8080;
  String? _serverIP;

  final StreamController<String> _messageController =
      StreamController<String>.broadcast();
  final StreamController<String> _statusController =
      StreamController<String>.broadcast();

  Stream<String> get messageStream => _messageController.stream;
  Stream<String> get statusStream => _statusController.stream;

  int get port => _port;
  String? get serverIP => _serverIP;
  bool get isServerRunning => _server != null;
  bool get isClientConnected => _clientSocket != null;

  void updatePort(int newPort) {
    _port = newPort;
  }

  Future<void> startServer() async {
    try {
      if (_server != null) {
        await stopServer();
      }

      _server = await ServerSocket.bind(InternetAddress.anyIPv4, _port);
      _serverIP = await _getLocalIP();

      _statusController.add('Server đang chạy trên $_serverIP:$_port');

      _server!.listen((Socket client) {
        _statusController.add(
          'Client đã kết nối: ${client.remoteAddress.address}',
        );
        _handleClient(client);
      });
    } catch (e) {
      _statusController.add('Lỗi khởi động server: $e');
    }
  }

  Future<void> connectToServer(String ip) async {
    try {
      if (_clientSocket != null) {
        await _clientSocket!.close();
      }

      _statusController.add('Đang kết nối đến $ip:$_port...');
      _clientSocket = await Socket.connect(
        ip,
        _port,
        timeout: const Duration(seconds: 10),
      );
      _statusController.add('Đã kết nối đến server $ip:$_port');

      _clientSocket!.listen(
        (data) {
          String message = utf8.decode(data);

          // Xử lý các loại tin nhắn đặc biệt
          if (message.startsWith('OTP_VERIFY:')) {
            String receivedOtp = message.substring(11);
            _messageController.add('OTP_VERIFY:$receivedOtp');
          } else if (message == 'OTP_VALID') {
            _messageController.add('OTP_VALID');
            _statusController.add('OTP xác thực thành công');
          } else if (message == 'OTP_INVALID') {
            _messageController.add('OTP_INVALID');
            _statusController.add('OTP xác thực thất bại');
          } else if (message.startsWith('OTP_AVAILABLE:')) {
            _messageController.add(message);
          } else {
            _messageController.add(message);
          }
        },
        onDone: () {
          _statusController.add('Kết nối đã bị đóng');
          _clientSocket = null;
        },
        onError: (error) {
          _statusController.add('Lỗi kết nối: $error');
          _clientSocket = null;
        },
      );
    } catch (e) {
      _statusController.add('Lỗi kết nối: $e');
      rethrow;
    }
  }

  void _handleClient(Socket client) {
    _connectedClient = client;
    _statusController.add('Client đã kết nối: ${client.remoteAddress.address}');
    print('DEBUG: Client connected: ${client.remoteAddress.address}');

    client.listen(
      (data) {
        String message = utf8.decode(data);
        print('DEBUG: Server received message: $message');

        // Xử lý các loại tin nhắn đặc biệt
        if (message.startsWith('OTP_VERIFY:')) {
          String receivedOtp = message.substring(11);
          print('DEBUG: Processing OTP verification: $receivedOtp');
          _messageController.add('OTP_VERIFY:$receivedOtp');
        } else if (message == 'OTP_VALID') {
          _messageController.add('OTP_VALID');
          _statusController.add('OTP xác thực thành công');
          print('DEBUG: OTP_VALID received');
        } else if (message == 'OTP_INVALID') {
          _messageController.add('OTP_INVALID');
          _statusController.add('OTP xác thực thất bại');
          print('DEBUG: OTP_INVALID received');
        } else if (message == 'PAIRING_COMPLETE') {
          _messageController.add('PAIRING_COMPLETE');
          _statusController.add('Ghép nối hoàn thành');
          print('DEBUG: PAIRING_COMPLETE received');
        } else {
          // Tin nhắn thông thường
          print('DEBUG: Regular message received: $message');
          _messageController.add(message);
        }
      },
      onDone: () {
        _statusController.add('Client đã ngắt kết nối');
        print('DEBUG: Client disconnected');
        _connectedClient = null;
      },
      onError: (error) {
        _statusController.add('Lỗi client: $error');
        print('DEBUG: Client error: $error');
        _connectedClient = null;
      },
    );
  }

  Future<void> sendMessage(String message) async {
    try {
      print('DEBUG: Attempting to send message: $message'); // Debug log

      if (_clientSocket != null && _clientSocket!.port != 0) {
        // Gửi từ client đến server
        _clientSocket!.write(utf8.encode(message));
        await _clientSocket!.flush();
        _statusController.add('Tin nhắn đã gửi: $message');
        print('DEBUG: Message sent from client to server: $message');
      } else if (_connectedClient != null) {
        // Gửi từ server đến client đã kết nối
        _connectedClient!.write(utf8.encode(message));
        await _connectedClient!.flush();
        _statusController.add('Tin nhắn đã gửi: $message');
        print('DEBUG: Message sent from server to client: $message');
      } else {
        _statusController.add('Không có kết nối nào để gửi tin nhắn');
        print('DEBUG: No connection available to send message');
        throw Exception('Không có kết nối');
      }
    } catch (e) {
      _statusController.add('Lỗi gửi tin nhắn: $e');
      print('DEBUG: Error sending message: $e');
      rethrow;
    }
  }

  Future<void> stopServer() async {
    if (_server != null) {
      if (_connectedClient != null) {
        await _connectedClient!.close();
        _connectedClient = null;
      }
      await _server!.close();
      _server = null;
      _statusController.add('Server đã dừng');
    }
  }

  Future<void> disconnectClient() async {
    if (_clientSocket != null) {
      await _clientSocket!.close();
      _clientSocket = null;
      _statusController.add('Đã ngắt kết nối client');
    }
  }

  Future<String> _getLocalIP() async {
    try {
      // Lấy địa chỉ IP của thiết bị trong mạng LAN
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            return addr.address;
          }
        }
      }
      return 'localhost';
    } catch (e) {
      return 'localhost';
    }
  }

  void dispose() {
    stopServer();
    disconnectClient();
    _messageController.close();
    _statusController.close();
  }

  // Phương thức để gửi OTP verification request
  Future<void> sendOtpVerification(String otp) async {
    await sendMessage('OTP_VERIFY:$otp');
  }

  // Phương thức để gửi OTP verification response
  Future<void> sendOtpResponse(bool isValid) async {
    if (isValid) {
      await sendMessage('OTP_VALID');
    } else {
      await sendMessage('OTP_INVALID');
    }
  }

  // Phương thức để quét tìm thiết bị trong mạng LAN
  Future<List<String>> scanLocalNetwork(int port) async {
    List<String> availableIPs = [];
    String localIP = await _getLocalIP();
    String subnet = localIP.substring(0, localIP.lastIndexOf('.'));

    List<Future<void>> scanTasks = [];

    for (int i = 1; i <= 254; i++) {
      String targetIP = '$subnet.$i';
      if (targetIP != localIP) {
        scanTasks.add(_checkHost(targetIP, port, availableIPs));
      }
    }

    await Future.wait(scanTasks);
    return availableIPs;
  }

  Future<void> _checkHost(
    String ip,
    int port,
    List<String> availableIPs,
  ) async {
    try {
      Socket socket = await Socket.connect(
        ip,
        port,
        timeout: const Duration(milliseconds: 500),
      );
      availableIPs.add(ip);
      await socket.close();
    } catch (e) {
      // Host không khả dụng
    }
  }

  // Phương thức để kiểm tra trạng thái kết nối
  bool get hasActiveConnection =>
      _clientSocket != null || _connectedClient != null;

  // Phương thức để lấy thông tin kết nối
  String getConnectionInfo() {
    if (_clientSocket != null) {
      return 'Client kết nối đến ${_clientSocket!.remoteAddress.address}:${_clientSocket!.remotePort}';
    } else if (_connectedClient != null) {
      return 'Server có client: ${_connectedClient!.remoteAddress.address}';
    } else {
      return 'Không có kết nối';
    }
  }

  // Phương thức để cleanup toàn bộ
  Future<void> cleanup() async {
    await stopServer();
    await disconnectClient();
  }
}
