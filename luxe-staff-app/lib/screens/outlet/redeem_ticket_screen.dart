import 'package:flutter/material.dart';
import '../../services/ticket_service.dart';
import '../../services/p2p_service.dart';
import 'dart:async';

class RedeemTicketScreen extends StatefulWidget {
  const RedeemTicketScreen({super.key});

  @override
  State<RedeemTicketScreen> createState() => _RedeemTicketScreenState();
}

class _RedeemTicketScreenState extends State<RedeemTicketScreen> {
  final TicketService _ticketService = TicketService();
  final P2PService _p2pService = P2PService();

  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String? _qrToken; // QR token từ máy hỗ trợ
  Map<String, dynamic>? _ticketInfo; // Thông tin ticket đã verify

  bool _isRedeeming = false;
  bool _isWaitingForQR = false;
  bool _isVerifying = false;

  StreamSubscription? _p2pSubscription;

  @override
  void initState() {
    super.initState();
    _listenToP2P();
  }

  @override
  void dispose() {
    _locationController.dispose();
    _noteController.dispose();
    _p2pSubscription?.cancel();
    super.dispose();
  }

  // ==========================================
  // LISTEN TO P2P MESSAGES
  // ==========================================

  void _listenToP2P() {
    _p2pSubscription = _p2pService.messageStream.listen((message) {
      if (message.type == P2PMessageType.qrResponse) {
        // Nhận kết quả quét QR từ máy hỗ trợ
        final qrToken = message.data['qrToken'] as String?;
        final rejected = message.data['rejected'] as bool? ?? false;

        if (rejected) {
          // Máy hỗ trợ từ chối quét
          setState(() => _isWaitingForQR = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('❌ Thiết bị hỗ trợ đã từ chối quét'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        } else if (qrToken != null && qrToken.isNotEmpty) {
          setState(() {
            _qrToken = qrToken;
            _isWaitingForQR = false;
          });
          _verifyQRToken(qrToken);
        } else {
          setState(() => _isWaitingForQR = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Không quét được mã QR'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    });
  }

  // ==========================================
  // REQUEST QR SCAN
  // ==========================================

  Future<void> _requestQRScan() async {
    print(
      'DEBUG: _requestQRScan called, isConnected=${_p2pService.isConnected}',
    );

    if (!_p2pService.isConnected) {
      print('DEBUG: P2P not connected!');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thiết bị hỗ trợ chưa kết nối')),
      );
      return;
    }

    setState(() {
      _isWaitingForQR = true;
      _qrToken = null;
      _ticketInfo = null;
    });

    print('DEBUG: Sending qrRequest message...');
    // Gửi yêu cầu quét QR đến máy hỗ trợ
    await _p2pService.sendMessage(
      P2PMessage(
        type: P2PMessageType.qrRequest,
        data: {'purpose': 'redeem_ticket'},
      ),
    );
    print('DEBUG: qrRequest sent successfully');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng quét mã QR trên thiết bị hỗ trợ...'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  // ==========================================
  // VERIFY QR TOKEN
  // ==========================================

  Future<void> _verifyQRToken(String qrToken) async {
    setState(() => _isVerifying = true);
    try {
      // TODO: Gọi API backend để verify QR token tồn tại
      // Tạm thời mock data
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _ticketInfo = {
          'qrToken': qrToken,
          'serviceName': 'Spa Treatment',
          'remaining': 1,
          'status': 'ACTIVE',
          'validTo': '2025-12-05',
        };
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Mã QR hợp lệ: ${_ticketInfo!['serviceName']}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _ticketInfo = null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mã QR không hợp lệ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isVerifying = false);
    }
  }

  // ==========================================
  // REDEEM TICKET
  // ==========================================

  Future<void> _redeemTicket() async {
    final location = _locationController.text.trim();

    if (_qrToken == null || _ticketInfo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng quét mã QR trước')),
      );
      return;
    }

    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập địa điểm sử dụng')),
      );
      return;
    }

    setState(() => _isRedeeming = true);

    try {
      final response = await _ticketService.redeemTicket(
        qrToken: _qrToken!,
        location: location,
        note: _noteController.text.trim().isNotEmpty
            ? _noteController.text.trim()
            : null,
      );

      if (mounted) {
        // Hiển thị dialog thành công
        await _showRedeemSuccessDialog(response);

        // Reset form
        setState(() {
          _qrToken = null;
          _ticketInfo = null;
          _locationController.clear();
          _noteController.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isRedeeming = false);
    }
  }

  // ==========================================
  // SHOW SUCCESS DIALOG
  // ==========================================

  Future<void> _showRedeemSuccessDialog(Map<String, dynamic> response) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✓ Sử dụng vé thành công'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dịch vụ: ${response['serviceName'] ?? 'N/A'}'),
            Text('Số lần còn lại: ${response['remaining'] ?? 0}'),
            Text('Trạng thái: ${response['status'] ?? 'N/A'}'),
            if (response['message'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  response['message'],
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BUILD UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final canRedeem = _ticketInfo != null && !_isRedeeming;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sử dụng vé'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ========== QR SCAN ==========
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mã QR',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isWaitingForQR || _isVerifying
                                ? null
                                : _requestQRScan,
                            icon: _isWaitingForQR || _isVerifying
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.qr_code_scanner),
                            label: Text(
                              _isWaitingForQR
                                  ? 'Đang chờ quét...'
                                  : _isVerifying
                                  ? 'Đang xác thực...'
                                  : 'Quét mã QR',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        // Nút từ chối khi đang chờ quét
                        if (_isWaitingForQR) ...[
                          const SizedBox(width: 12),
                          SizedBox(
                            height: 56,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                setState(() => _isWaitingForQR = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Đã hủy quét QR'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.close),
                              label: const Text('Hủy'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (_qrToken != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Mã QR đã quét:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _qrToken!,
                              style: const TextStyle(
                                fontSize: 11,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ========== TICKET INFO ==========
            if (_ticketInfo != null) ...[
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text(
                            'Thông tin vé',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        'Dịch vụ:',
                        _ticketInfo!['serviceName'] ?? 'N/A',
                      ),
                      _buildInfoRow(
                        'Số lần còn lại:',
                        '${_ticketInfo!['remaining'] ?? 0}',
                      ),
                      _buildInfoRow(
                        'Trạng thái:',
                        _ticketInfo!['status'] ?? 'N/A',
                      ),
                      _buildInfoRow(
                        'Hạn sử dụng:',
                        _ticketInfo!['validTo'] ?? 'N/A',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ========== LOCATION INPUT ==========
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Địa điểm sử dụng',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Nhập địa điểm *',
                        border: OutlineInputBorder(),
                        hintText: 'VD: Spa, Nhà hàng, Hồ bơi',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ========== NOTE INPUT ==========
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ghi chú (Tùy chọn)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Ghi chú bổ sung',
                        border: OutlineInputBorder(),
                        hintText: 'Thông tin thêm (nếu có)',
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ========== REDEEM BUTTON ==========
            ElevatedButton(
              onPressed: canRedeem ? _redeemTicket : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: _isRedeeming
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      canRedeem ? 'Sử dụng vé' : 'Vui lòng quét mã QR',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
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
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
