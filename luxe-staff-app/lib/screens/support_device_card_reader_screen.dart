import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:ndef/ndef.dart' as ndef;
import '../services/p2p_service.dart';

class SupportDeviceCardReaderScreen extends StatefulWidget {
  final bool isWrite;
  final String? contentToWrite;

  const SupportDeviceCardReaderScreen({
    super.key,
    required this.isWrite,
    this.contentToWrite,
  });

  @override
  State<SupportDeviceCardReaderScreen> createState() =>
      _SupportDeviceCardReaderScreenState();
}

class _SupportDeviceCardReaderScreenState
    extends State<SupportDeviceCardReaderScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  String _status = 'Đang chờ...';
  bool _isProcessing = false;
  bool _isCompleted = false;
  bool _nfcAvailable = false;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    _animController.repeat(reverse: true);

    _checkNfcAvailability();
  }

  @override
  void dispose() {
    _animController.dispose();
    FlutterNfcKit.finish();
    super.dispose();
  }

  Future<void> _checkNfcAvailability() async {
    try {
      print('DEBUG NFC: Checking NFC availability...');
      var availability = await FlutterNfcKit.nfcAvailability;
      print('DEBUG NFC: NFC availability = $availability');

      setState(() {
        _nfcAvailable = availability == NFCAvailability.available;
        if (_nfcAvailable) {
          _status = widget.isWrite
              ? 'Vui lòng đưa thẻ NFC vào để ghi dữ liệu'
              : 'Vui lòng đưa thẻ NFC vào để đọc';
          _startNfcSession();
        } else {
          _status = 'Thiết bị không hỗ trợ NFC hoặc NFC chưa được bật';
          print('ERROR NFC: NFC not available, sending error response');
          // Gửi error response ngay lập tức
          _sendNfcNotAvailableError();
        }
      });
    } catch (e) {
      print('ERROR NFC: Exception checking NFC availability: $e');
      setState(() {
        _nfcAvailable = false;
        _status = 'Lỗi kiểm tra NFC: $e';
      });
      // Gửi error response
      _sendNfcNotAvailableError();
    }
  }

  Future<void> _sendNfcNotAvailableError() async {
    if (widget.isWrite) {
      try {
        await P2PService().sendMessage(
          P2PMessage(
            type: P2PMessageType.writeCardResult,
            data: {
              'success': false,
              'error': 'NFC không khả dụng trên thiết bị này',
            },
          ),
        );
        print('DEBUG NFC: Error response sent (NFC not available)');
      } catch (e) {
        print('ERROR: Failed to send NFC not available error: $e');
      }
    } else {
      try {
        await P2PService().sendMessage(
          P2PMessage(
            type: P2PMessageType.error,
            data: {'message': 'NFC không khả dụng trên thiết bị này'},
          ),
        );
        print('DEBUG NFC: Error response sent (NFC not available)');
      } catch (e) {
        print('ERROR: Failed to send NFC not available error: $e');
      }
    }

    // Đợi 2 giây rồi quay về
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _startNfcSession() async {
    if (_isProcessing || _isCompleted) return;

    setState(() {
      _isProcessing = true;
      _status = widget.isWrite ? 'Đang chờ thẻ NFC...' : 'Đang chờ thẻ NFC...';
    });

    print('DEBUG NFC: Starting NFC session (isWrite=${widget.isWrite})');

    try {
      // Poll for NFC tag with 50 second timeout (để còn 10s cho máy chính xử lý)
      print('DEBUG NFC: Polling for NFC tag...');
      var tag = await FlutterNfcKit.poll(timeout: const Duration(seconds: 50));

      print('DEBUG NFC: NFC tag detected: ${tag.id}');

      if (!mounted) return;

      setState(() {
        _status = widget.isWrite ? 'Đang ghi dữ liệu...' : 'Đang đọc thẻ...';
      });

      if (widget.isWrite) {
        await _writeNfcCard(tag);
      } else {
        await _readNfcCard(tag);
      }
    } on TimeoutException catch (e) {
      print('ERROR NFC: Timeout waiting for NFC tag: $e');

      if (mounted) {
        setState(() {
          _status = 'Hết thời gian chờ thẻ NFC';
          _isProcessing = false;
        });
      }

      // Gửi error response về máy chính
      if (widget.isWrite) {
        print('DEBUG NFC: Sending writeCardResult (timeout)');
        try {
          await P2PService().sendMessage(
            P2PMessage(
              type: P2PMessageType.writeCardResult,
              data: {
                'success': false,
                'error': 'Timeout - Không phát hiện thẻ NFC',
              },
            ),
          );
          print('DEBUG NFC: Timeout error sent successfully');
        } catch (sendError) {
          print('ERROR: Failed to send timeout error: $sendError');
        }
      } else {
        print('DEBUG NFC: Sending error for readCard timeout');
        try {
          await P2PService().sendMessage(
            P2PMessage(
              type: P2PMessageType.error,
              data: {'message': 'Timeout - Không phát hiện thẻ NFC'},
            ),
          );
        } catch (sendError) {
          print('ERROR: Failed to send timeout error: $sendError');
        }
      }

      // Đợi 2 giây rồi quay về
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('ERROR NFC: Exception during NFC session: $e');

      if (mounted) {
        setState(() {
          _status = 'Lỗi: $e';
          _isProcessing = false;
        });

        // Gửi error response
        if (widget.isWrite) {
          try {
            await P2PService().sendMessage(
              P2PMessage(
                type: P2PMessageType.writeCardResult,
                data: {'success': false, 'error': e.toString()},
              ),
            );
          } catch (sendError) {
            print('ERROR: Failed to send error: $sendError');
          }
        } else {
          try {
            await P2PService().sendMessage(
              P2PMessage(
                type: P2PMessageType.error,
                data: {'message': e.toString()},
              ),
            );
          } catch (sendError) {
            print('ERROR: Failed to send error: $sendError');
          }
        }

        // Retry sau 2 giây
        await Future.delayed(const Duration(seconds: 2));
        if (mounted && !_isCompleted) {
          Navigator.of(context).pop();
        }
      }
    }
  }

  Future<void> _readNfcCard(dynamic tag) async {
    String cardData = '';

    try {
      // Đọc NDEF records
      var ndefRecords = await FlutterNfcKit.readNDEFRecords();
      if (ndefRecords.isNotEmpty) {
        for (var record in ndefRecords) {
          if (record.payload != null) {
            // Parse NDEF Text Record format
            // Byte 0: Status byte (language code length)
            // Bytes 1-x: Language code (e.g., "en")
            // Bytes x+1-end: Actual text

            var payload = record.payload!;
            if (payload.isNotEmpty) {
              // First byte contains language code length
              int languageCodeLength = payload[0] & 0x3F; // Last 6 bits

              // Skip status byte + language code to get actual text
              int textStartIndex = 1 + languageCodeLength;

              if (payload.length > textStartIndex) {
                cardData += String.fromCharCodes(
                  payload.sublist(textStartIndex),
                );
              }
            }
          }
        }
      }
    } catch (e) {
      // Nếu không đọc được NDEF, dùng tag ID
      cardData = '';
    }

    // Fallback to tag ID
    if (cardData.isEmpty) {
      cardData = tag.id ?? 'CARD_${DateTime.now().millisecondsSinceEpoch}';
    }

    if (mounted) {
      setState(() {
        _status = 'Đã đọc thành công!';
        _isCompleted = true;
        _isProcessing = false;
      });
    }

    // Finish NFC session
    await FlutterNfcKit.finish();

    // Gửi kết quả về FrontDesk
    print('DEBUG: Sending readCardResult with content: $cardData');
    try {
      await P2PService().sendMessage(
        P2PMessage(
          type: P2PMessageType.readCardResult,
          data: {'content': cardData},
        ),
      );
      print('DEBUG: readCardResult sent successfully');
    } catch (e) {
      print('ERROR: Failed to send readCardResult: $e');
    }

    // Pop NGAY LẬP TỨC sau khi gửi response, không delay
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _writeNfcCard(dynamic tag) async {
    if (widget.contentToWrite == null) {
      throw 'Không có nội dung để ghi';
    }

    print('DEBUG: Starting NFC write with content: ${widget.contentToWrite}');

    try {
      // Tạo NDEF text record
      var textRecord = ndef.TextRecord(
        text: widget.contentToWrite!,
        language: 'en',
      );

      print('DEBUG: Writing NDEF record to card...');
      // Write NDEF message
      await FlutterNfcKit.writeNDEFRecords([textRecord]);
      print('DEBUG: NDEF write successful');

      if (mounted) {
        setState(() {
          _status = 'Đã ghi thành công!';
          _isCompleted = true;
          _isProcessing = false;
        });
      }

      // Finish NFC session
      await FlutterNfcKit.finish();
      print('DEBUG: NFC session finished');

      // Gửi kết quả về FrontDesk
      print('DEBUG: Sending writeCardResult to FrontDesk (success=true)');
      try {
        await P2PService().sendMessage(
          P2PMessage(
            type: P2PMessageType.writeCardResult,
            data: {'success': true},
          ),
        );
        print('DEBUG: writeCardResult sent successfully');
      } catch (sendError) {
        print('ERROR: Failed to send writeCardResult: $sendError');
        // Rethrow để trigger error handler bên dưới
        rethrow;
      }

      // Pop NGAY LẬP TỨC sau khi gửi response, không delay
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('ERROR: NFC write failed: $e');

      // Finish session even on error
      try {
        await FlutterNfcKit.finish();
        print('DEBUG: NFC session finished (error case)');
      } catch (finishError) {
        print('ERROR: Failed to finish NFC session: $finishError');
      }

      // Gửi kết quả thất bại
      print('DEBUG: Sending writeCardResult to FrontDesk (success=false)');
      try {
        await P2PService().sendMessage(
          P2PMessage(
            type: P2PMessageType.writeCardResult,
            data: {'success': false, 'error': e.toString()},
          ),
        );
        print('DEBUG: writeCardResult (failure) sent successfully');
      } catch (sendError) {
        print('ERROR: Failed to send writeCardResult (failure): $sendError');
      }

      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isWrite ? 'Ghi thẻ NFC' : 'Đọc thẻ NFC'),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _isCompleted
                  ? Colors.green.withOpacity(0.1)
                  : Colors.blue.withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon animated
                AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isCompleted
                              ? Colors.green.withOpacity(0.2)
                              : Colors.blue.withOpacity(0.1),
                          boxShadow: [
                            BoxShadow(
                              color: (_isCompleted ? Colors.green : Colors.blue)
                                  .withOpacity(0.3),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isCompleted ? Icons.check_circle : Icons.nfc,
                          size: 80,
                          color: _isCompleted ? Colors.green : Colors.blue,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 48),

                // Status
                Text(
                  _status,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _isCompleted ? Colors.green[700] : Colors.blue[900],
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                // Progress indicator
                if (_isProcessing) ...[
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(strokeWidth: 4),
                  ),
                  const SizedBox(height: 24),
                ],

                // Instructions
                if (!_isCompleted && _nfcAvailable)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[700]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.isWrite
                                ? 'Đưa thẻ NFC vào gần thiết bị để ghi dữ liệu'
                                : 'Đưa thẻ NFC vào gần thiết bị để đọc',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue[900],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // NFC not available warning
                if (!_nfcAvailable)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.orange[700]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Thiết bị không hỗ trợ NFC hoặc NFC chưa được bật.\nVui lòng kiểm tra cài đặt.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.orange[900],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
