import 'dart:io';
import 'dart:convert';
import 'dart:async';

/// Service quản lý giao tiếp P2P giữa thiết bị chính và thiết bị hỗ trợ
class P2PService {
  static final P2PService _instance = P2PService._internal();
  factory P2PService() => _instance;
  P2PService._internal();

  ServerSocket? _server;
  Socket? _clientSocket;
  Socket? _connectedPeer;

  // Buffers để lưu trữ dữ liệu từng phần
  List<int> _clientBuffer = [];
  List<int> _peerBuffer = [];

  // Heartbeat timer để duy trì connection
  Timer? _heartbeatTimer;
  DateTime? _lastHeartbeatReceived;

  final StreamController<P2PMessage> _messageController =
      StreamController<P2PMessage>.broadcast();
  final StreamController<P2PConnectionStatus> _statusController =
      StreamController<P2PConnectionStatus>.broadcast();

  Stream<P2PMessage> get messageStream => _messageController.stream;
  Stream<P2PConnectionStatus> get statusStream => _statusController.stream;

  bool get isConnected => _connectedPeer != null || _clientSocket != null;
  bool get isServerMode => _server != null;

  // Thiết bị hỗ trợ: Mở port và chờ kết nối
  Future<void> startSupportDevice(int port) async {
    try {
      if (_server != null) {
        await stopServer();
      }

      _server = await ServerSocket.bind(InternetAddress.anyIPv4, port);
      final localIP = await _getLocalIP();

      _statusController.add(
        P2PConnectionStatus(
          isConnected: false,
          message: 'Đang chờ ghép nối tại $localIP:$port',
          localIP: localIP,
          port: port,
        ),
      );

      _server!.listen((Socket client) {
        _handlePeerConnection(client);
      });
    } catch (e) {
      _statusController.add(
        P2PConnectionStatus(
          isConnected: false,
          message: 'Lỗi khởi động: $e',
          hasError: true,
        ),
      );
    }
  }

  // Thiết bị chính: Kết nối đến thiết bị hỗ trợ
  Future<void> connectToSupportDevice(String ip, int port) async {
    try {
      // Close existing connection if any
      if (_clientSocket != null) {
        print('DEBUG P2P: Closing old client socket before reconnect');
        await _clientSocket!.close();
        _clientSocket = null;
        // Clear buffers
        _clientBuffer.clear();
      }

      print('DEBUG P2P: Connecting to $ip:$port');
      _clientSocket = await Socket.connect(
        ip,
        port,
        timeout: const Duration(seconds: 5),
      );

      // Enable TCP keepalive
      _clientSocket!.setOption(SocketOption.tcpNoDelay, true);

      _statusController.add(
        P2PConnectionStatus(
          isConnected: true,
          message: 'Đã kết nối đến $ip:$port',
          remoteIP: ip,
          port: port,
        ),
      );
      print('DEBUG P2P: Client connected successfully');

      _clientSocket!.listen(
        (data) => _handleIncomingData(data),
        onDone: () => _handleDisconnection(),
        onError: (error) => _handleError(error),
      );

      // Gửi handshake
      await sendMessage(
        P2PMessage(type: P2PMessageType.connect, data: {'action': 'handshake'}),
      );

      // Start heartbeat to keep connection alive
      _startHeartbeat();
    } catch (e) {
      _statusController.add(
        P2PConnectionStatus(
          isConnected: false,
          message: 'Lỗi kết nối: $e',
          hasError: true,
        ),
      );
      rethrow;
    }
  }

  void _handlePeerConnection(Socket client) {
    try {
      // Nếu đã có peer connected, close peer cũ trước
      if (_connectedPeer != null) {
        print('DEBUG P2P: Already has peer, closing old connection');
        _connectedPeer!.close();
        _connectedPeer = null;
      }

      _connectedPeer = client;

      // Enable TCP keepalive for server connection
      client.setOption(SocketOption.tcpNoDelay, true);

      final remoteIP = client.remoteAddress.address;
      print('DEBUG P2P: Peer connected from $remoteIP');
      _statusController.add(
        P2PConnectionStatus(
          isConnected: true,
          message: 'Đã ghép nối với $remoteIP',
          remoteIP: remoteIP,
        ),
      );
      print('DEBUG P2P: Status emitted - isConnected=true');

      client.listen(
        (data) => _handleIncomingData(data, isClient: false),
        onDone: () => _handleDisconnection(),
        onError: (error) => _handleError(error),
      );

      // Start heartbeat for server mode too
      _startHeartbeat();
    } catch (e) {
      print('ERROR in _handlePeerConnection: $e');
      try {
        client.close();
      } catch (_) {}
      _connectedPeer = null;
    }
  }

  void _handleIncomingData(List<int> data, {bool isClient = true}) {
    try {
      final buffer = isClient ? _clientBuffer : _peerBuffer;

      // Decode incoming chunk as UTF-8 string
      String chunk = utf8.decode(data);
      print('DEBUG P2P: Received chunk (${data.length} bytes): $chunk');

      // Append to existing buffer string
      String bufferStr = utf8.decode(buffer);
      bufferStr = bufferStr + chunk;

      // Process all complete messages (separated by \n)
      while (true) {
        final newlineIndex = bufferStr.indexOf('\n');
        if (newlineIndex < 0) {
          // No complete message, keep rest in buffer
          if (isClient) {
            _clientBuffer = utf8.encode(bufferStr);
          } else {
            _peerBuffer = utf8.encode(bufferStr);
          }
          break;
        }

        // Complete message found
        final message = bufferStr.substring(0, newlineIndex).trim();
        if (message.isNotEmpty) {
          print('DEBUG P2P: Processing complete message: $message');
          try {
            _processJsonMessage(message);
          } catch (e) {
            print('ERROR processing message: $e');
            // Don't rethrow - continue processing remaining messages
          }
        }

        // Keep remaining
        bufferStr = bufferStr.substring(newlineIndex + 1);
      }
    } catch (e) {
      print('ERROR handling incoming data: $e');
      // Don't rethrow - this shouldn't disconnect the connection
    }
  }

  void _processJsonMessage(String jsonString) {
    try {
      print('DEBUG _processJsonMessage: Parsing JSON: $jsonString');
      final Map<String, dynamic> json = jsonDecode(jsonString);
      final message = P2PMessage.fromJson(json);

      print(
        'DEBUG _processJsonMessage: Parsed message type=${message.type}, data=${message.data}',
      );

      // Handle heartbeat messages
      if (message.type == P2PMessageType.connect &&
          message.data['action'] == 'heartbeat') {
        _lastHeartbeatReceived = DateTime.now();
        print('DEBUG P2P: Heartbeat received');
        // Don't emit heartbeat to listeners
        return;
      }

      print('DEBUG P2P: Processing message type: ${message.type}');
      print(
        'DEBUG P2P: Message controller has ${_messageController.hasListener ? 'listeners' : 'NO listeners'}',
      );

      try {
        _messageController.add(message);
        print('DEBUG P2P: Message added to controller successfully');
      } catch (controllerError) {
        print('ERROR adding to message controller: $controllerError');
      }
    } catch (e, stack) {
      print('ERROR decoding JSON: $e - $jsonString');
      print('Stack trace: $stack');
    }
  }

  void _handleDisconnection() {
    print(
      'DEBUG P2P: Disconnection triggered - _connectedPeer=${_connectedPeer != null}, _clientSocket=${_clientSocket != null}',
    );

    // Stop heartbeat when disconnected
    _stopHeartbeat();

    _connectedPeer = null;
    _clientSocket = null;
    try {
      _statusController.add(
        P2PConnectionStatus(isConnected: false, message: 'Kết nối đã bị ngắt'),
      );
    } catch (e) {
      print('ERROR adding disconnection status: $e');
    }
    print('DEBUG P2P: Status emitted - isConnected=false');
  }

  void _handleError(dynamic error) {
    print('DEBUG P2P: Socket error occurred - $error');
    _stopHeartbeat();
    try {
      _statusController.add(
        P2PConnectionStatus(
          isConnected: false,
          message: 'Lỗi kết nối: $error',
          hasError: true,
        ),
      );
    } catch (e) {
      print('ERROR adding error status: $e');
    }
  }

  // Heartbeat mechanism để duy trì connection
  void _startHeartbeat() {
    _stopHeartbeat(); // Stop existing timer if any
    _lastHeartbeatReceived = DateTime.now();

    // Send heartbeat every 15 seconds
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 15), (
      timer,
    ) async {
      if (!isConnected) {
        _stopHeartbeat();
        return;
      }

      try {
        await sendMessage(
          P2PMessage(
            type: P2PMessageType.connect,
            data: {'action': 'heartbeat'},
          ),
        );

        // Check if we received heartbeat recently (within 45 seconds)
        if (_lastHeartbeatReceived != null) {
          final timeSinceLastHeartbeat = DateTime.now().difference(
            _lastHeartbeatReceived!,
          );
          if (timeSinceLastHeartbeat.inSeconds > 45) {
            print(
              'DEBUG P2P: No heartbeat received for 45s, connection may be dead',
            );
            _handleDisconnection();
          }
        }
      } catch (e) {
        print('ERROR sending heartbeat: $e');
        _stopHeartbeat();
        _handleDisconnection();
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  // Gửi message
  Future<void> sendMessage(P2PMessage message) async {
    try {
      final socket = _clientSocket ?? _connectedPeer;
      if (socket == null) {
        print(
          'ERROR sendMessage: No active connection (_clientSocket=${_clientSocket != null}, _connectedPeer=${_connectedPeer != null})',
        );
        throw Exception('Không có kết nối');
      }

      final jsonString = jsonEncode(message.toJson());
      print(
        'DEBUG sendMessage: Sending message type=${message.type}, json=$jsonString',
      );

      final bytesToSend = utf8.encode('$jsonString\n');

      // Write bytes directly
      socket.add(bytesToSend);
      await socket.flush();
      print('DEBUG sendMessage: Message sent and flushed successfully');
    } catch (e) {
      print('ERROR sending message: $e');
      _statusController.add(
        P2PConnectionStatus(
          isConnected: false,
          message: 'Lỗi gửi tin nhắn: $e',
          hasError: true,
        ),
      );
      rethrow;
    }
  }

  // === CÁC HÀM TƯƠNG TÁC CHÍNH ===

  // Đọc thẻ từ
  Future<String> readMagneticCard() async {
    final completer = Completer<String>();
    StreamSubscription? subscription;

    print('DEBUG P2P: Starting readMagneticCard');

    // Subscribe TRƯỚC khi gửi request
    subscription = messageStream.listen((message) {
      print(
        'DEBUG P2P: readMagneticCard received message type: ${message.type}',
      );

      if (message.type == P2PMessageType.readCardResult) {
        print('DEBUG P2P: Read card result received: ${message.data}');
        if (!completer.isCompleted) {
          subscription?.cancel();
          completer.complete(message.data['content'] as String);
        }
      } else if (message.type == P2PMessageType.error) {
        print('DEBUG P2P: Error received: ${message.data}');
        if (!completer.isCompleted) {
          subscription?.cancel();
          completer.completeError(message.data['message'] ?? 'Lỗi đọc thẻ');
        }
      }
    });

    // Đợi một chút để subscription ready
    await Future.delayed(const Duration(milliseconds: 100));

    // Gửi yêu cầu đọc thẻ
    try {
      await sendMessage(
        P2PMessage(type: P2PMessageType.readCard, data: {'action': 'read'}),
      );
      print('DEBUG P2P: Read card request sent');
    } catch (e) {
      print('ERROR P2P: Failed to send read card request: $e');
      subscription.cancel();
      rethrow;
    }

    // Timeout sau 60 giây (tăng từ 30 giây)
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        print('ERROR P2P: Read card timeout after 60 seconds');
        subscription?.cancel();
        throw TimeoutException('Timeout đọc thẻ');
      },
    );
  }

  // Ghi thẻ từ
  Future<void> writeMagneticCard(String content) async {
    final completer = Completer<void>();
    StreamSubscription? subscription;

    print('DEBUG P2P: Starting writeMagneticCard with content: $content');

    // Subscribe TRƯỚC khi gửi request
    subscription = messageStream.listen((message) {
      print(
        'DEBUG P2P: writeMagneticCard received message type: ${message.type}',
      );

      if (message.type == P2PMessageType.writeCardResult) {
        print('DEBUG P2P: Write card result received: ${message.data}');
        if (!completer.isCompleted) {
          subscription?.cancel();
          final success = message.data['success'] as bool? ?? false;
          if (success) {
            completer.complete();
          } else {
            completer.completeError('Ghi thẻ thất bại');
          }
        }
      } else if (message.type == P2PMessageType.error) {
        print('DEBUG P2P: Error received: ${message.data}');
        if (!completer.isCompleted) {
          subscription?.cancel();
          completer.completeError(message.data['message'] ?? 'Lỗi ghi thẻ');
        }
      }
    });

    // Đợi một chút để subscription ready
    await Future.delayed(const Duration(milliseconds: 100));

    // Gửi yêu cầu ghi thẻ
    try {
      await sendMessage(
        P2PMessage(type: P2PMessageType.writeCard, data: {'content': content}),
      );
      print('DEBUG P2P: Write card request sent');
    } catch (e) {
      print('ERROR P2P: Failed to send write card request: $e');
      subscription.cancel();
      rethrow;
    }

    // Timeout sau 60 giây (tăng từ 30 giây)
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        print('ERROR P2P: Write card timeout after 60 seconds');
        subscription?.cancel();
        throw TimeoutException('Timeout ghi thẻ');
      },
    );
  }

  // Hiện mã QR
  Future<void> showQRCode(String content) async {
    await sendMessage(
      P2PMessage(type: P2PMessageType.showQR, data: {'content': content}),
    );
  }

  // Quay về màn hình chính
  Future<void> returnToHome() async {
    await sendMessage(
      P2PMessage(type: P2PMessageType.returnHome, data: {'action': 'navigate'}),
    );
  }

  // Dừng server
  Future<void> stopServer() async {
    _stopHeartbeat(); // Stop heartbeat when stopping server
    if (_server != null) {
      await _connectedPeer?.close();
      await _server!.close();
      _server = null;
      _connectedPeer = null;
    }
  }

  // Ngắt kết nối client
  Future<void> disconnect() async {
    _stopHeartbeat(); // Stop heartbeat when disconnecting
    await _clientSocket?.close();
    _clientSocket = null;
  }

  // Cleanup
  Future<void> cleanup() async {
    print('DEBUG P2P: Cleanup called');
    _stopHeartbeat(); // Stop heartbeat during cleanup
    // Emit disconnect status TRƯỚC close socket để listener kip được
    _statusController.add(
      P2PConnectionStatus(isConnected: false, message: 'Đã ngắt kết nối'),
    );
    print('DEBUG P2P: Disconnect status emitted');

    // Sau đó mới close
    await stopServer();
    await disconnect();
    print('DEBUG P2P: Cleanup complete');
  }

  Future<String> _getLocalIP() async {
    try {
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
}

// === MODELS ===

enum P2PMessageType {
  connect,
  readCard,
  readCardResult,
  writeCard,
  writeCardResult,
  showQR,
  returnHome,
  showTickets, // Hiển thị danh sách QR tickets trên màn hỗ trợ
  qrRequest, // Yêu cầu quét QR từ màn chính
  qrResponse, // Trả kết quả QR đã quét từ màn hỗ trợ
  error,
}

class P2PMessage {
  final P2PMessageType type;
  final Map<String, dynamic> data;
  final DateTime timestamp;

  P2PMessage({required this.type, required this.data, DateTime? timestamp})
    : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory P2PMessage.fromJson(Map<String, dynamic> json) {
    return P2PMessage(
      type: P2PMessageType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => P2PMessageType.error,
      ),
      data: json['data'] as Map<String, dynamic>,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

class P2PConnectionStatus {
  final bool isConnected;
  final String message;
  final String? localIP;
  final String? remoteIP;
  final int? port;
  final bool hasError;

  P2PConnectionStatus({
    required this.isConnected,
    required this.message,
    this.localIP,
    this.remoteIP,
    this.port,
    this.hasError = false,
  });
}
