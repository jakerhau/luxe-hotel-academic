import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/booking.dart';
import '../../services/booking_service.dart';
import '../../services/p2p_service.dart';
import '../../services/card_service.dart';

class CheckOutScreen extends StatefulWidget {
  final Booking booking;

  const CheckOutScreen({super.key, required this.booking});

  @override
  State<CheckOutScreen> createState() => _CheckOutScreenState();
}

class _CheckOutScreenState extends State<CheckOutScreen> {
  final BookingService _bookingService = BookingService();
  final P2PService _p2pService = P2PService();
  final CardService _cardService = CardService();

  Map<String, dynamic>? _folioData;
  List<Map<String, dynamic>> _assignedRooms = [];
  bool _isLoadingFolio = false;
  bool _isCheckingOut = false;
  bool _cardReturned = true;
  String? _cardReadStatus;

  @override
  void initState() {
    super.initState();
    _loadFolio();
    _loadAssignedRooms();
  }

  Future<void> _loadAssignedRooms() async {
    try {
      // Get rooms assigned to this booking
      final rooms = await _bookingService.getBookingRooms(widget.booking.id);
      setState(() {
        _assignedRooms = rooms;
      });
    } catch (e) {
      // Silently fail, not critical for UI
      debugPrint('Error loading assigned rooms: $e');
    }
  }

  Future<void> _loadFolio() async {
    setState(() {
      _isLoadingFolio = true;
    });

    try {
      // Use booking code directly instead of booking ID
      final folioData = await _bookingService.getFolioByCode(
        widget.booking.code,
      );
      setState(() {
        _folioData = folioData;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠ Lỗi tải folio: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoadingFolio = false;
      });
    }
  }

  Future<void> _readCard() async {
    try {
      setState(() {
        _cardReadStatus = 'Đang đọc thẻ...';
      });

      // Read card code from card
      final cardCodeFromCard = await _p2pService.readMagneticCard();

      if (mounted) {
        setState(() {
          _cardReadStatus = '✓ Đã đọc thẻ';
        });

        // Try to find the card in database by card code
        final card = await _cardService.getCardByCode(
          widget.booking.hotelId ?? 1, // Default hotel ID if not available
          cardCodeFromCard,
        );

        if (card == null) {
          // Card not found - show setup required dialog
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Thẻ chưa được thiết lập')),
                ],
              ),
              content: const Text(
                'Thẻ này chưa được thiết lập trên hệ thống.\n\n'
                'Vui lòng sử dụng thẻ khác hoặc thiết lập thẻ này từ màn hình Check-in.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Đóng'),
                ),
              ],
            ),
          );
          return;
        }

        // Card found - verify entry code
        final cardEntryCode = card['entryCode'] as String?;
        bool isMatch = false;
        String? matchedRoomNumber;

        // Check if card entry code matches any assigned room
        for (var room in _assignedRooms) {
          final roomEntryCode = room['entryCode'] as String?;
          if (roomEntryCode != null &&
              roomEntryCode == cardEntryCode &&
              cardEntryCode != null &&
              cardEntryCode.isNotEmpty) {
            isMatch = true;
            matchedRoomNumber = room['number'] as String?;
            break;
          }
        }

        // Show verification result dialog
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  isMatch ? Icons.check_circle : Icons.cancel,
                  color: isMatch ? Colors.green : Colors.red,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(isMatch ? 'Thẻ hợp lệ' : 'Thẻ không khớp'),
              ],
            ),
            content: Text(
              isMatch
                  ? 'Entry code trên thẻ khớp với phòng $matchedRoomNumber'
                  : 'Entry code trên thẻ không khớp với bất kỳ phòng nào của booking này.\n\n'
                        'Entry code trên thẻ: ${cardEntryCode ?? "Trống"}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đóng'),
              ),
            ],
          ),
        );

        if (isMatch) {
          setState(() {
            _cardReturned = true;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cardReadStatus = '⚠ Lỗi đọc thẻ: $e';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠ Lỗi đọc thẻ: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _performCheckOut() async {
    // Confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận Check-out'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booking: ${widget.booking.code}'),
            Text('Khách: ${widget.booking.guestName ?? "N/A"}'),
            const SizedBox(height: 16),
            if (_folioData != null) ...[
              Text(
                'Tổng cộng: ${_formatCurrency(_getTotalAmount())}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Đã trả: ${_formatCurrency(_getTotalPaid())}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Cần trả thêm: ${_formatCurrency(_getTotalUnpaid())}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: _getTotalUnpaid() > 0 ? Colors.orange : Colors.green,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text('Trả thẻ: ${_cardReturned ? "Có" : "Không"}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Check-out'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isCheckingOut = true;
    });

    try {
      await _bookingService.checkOut(
        widget.booking.code,
        cardReturned: _cardReturned,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Check-out thành công!'),
            backgroundColor: Colors.green,
          ),
        );

        // Return to booking list
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠ Lỗi check-out: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingOut = false;
        });
      }
    }
  }

  double _getTotalAmount() {
    if (_folioData == null) return 0.0;
    final lines = _folioData!['lines'] as List<dynamic>? ?? [];
    double total = 0.0;
    for (var line in lines) {
      final unitPrice = line['unitPrice'] as num? ?? 0;
      final quantity = line['quantity'] as num? ?? 1;
      total += unitPrice.toDouble() * quantity.toDouble();
    }
    return total;
  }

  double _getTotalPaid() {
    if (_folioData == null) return 0.0;
    final lines = _folioData!['lines'] as List<dynamic>? ?? [];
    double totalPaid = 0.0;
    for (var line in lines) {
      final amount = line['amount'] as num? ?? 0;
      totalPaid += amount.toDouble();
    }
    return totalPaid;
  }

  double _getTotalUnpaid() {
    return _getTotalAmount() - _getTotalPaid();
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Check-out - ${widget.booking.code}'),
        backgroundColor: Colors.orange,
      ),
      body: _isLoadingFolio
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBookingInfo(),
                  const SizedBox(height: 16),
                  _buildFolioSection(),
                  const SizedBox(height: 16),
                  _buildCardSection(),
                  const SizedBox(height: 24),
                  _buildCheckOutButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildBookingInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thông tin Booking',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            _buildInfoRow('Mã booking:', widget.booking.code),
            _buildInfoRow('Khách hàng:', widget.booking.guestName ?? 'N/A'),
            _buildInfoRow('Điện thoại:', widget.booking.guestPhone ?? 'N/A'),
            _buildInfoRow('Email:', widget.booking.guestEmail ?? 'N/A'),
            _buildInfoRow('Loại phòng:', widget.booking.roomTypeName ?? 'N/A'),
            _buildInfoRow(
              'Check-in:',
              DateFormat('dd/MM/yyyy').format(widget.booking.checkinDate),
            ),
            _buildInfoRow(
              'Check-out:',
              DateFormat('dd/MM/yyyy').format(widget.booking.checkoutDate),
            ),
            _buildInfoRow('Người lớn:', '${widget.booking.adults ?? 0}'),
            _buildInfoRow('Trẻ em:', '${widget.booking.children ?? 0}'),
          ],
        ),
      ),
    );
  }

  Widget _buildFolioSection() {
    if (_folioData == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Khách hàng không có sử dụng dịch vụ nào trong thời gian lưu trú.',
          ),
        ),
      );
    }

    final lines = _folioData!['lines'] as List<dynamic>? ?? [];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Folio - Chi tiết thanh toán',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadFolio,
                  tooltip: 'Làm mới',
                ),
              ],
            ),
            const Divider(),
            if (lines.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Chưa có giao dịch nào'),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: lines.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final line = lines[index];
                  final description = line['description'] as String? ?? 'N/A';
                  final unitPrice = line['unitPrice'] as num? ?? 0;
                  final quantity = line['quantity'] as num? ?? 1;
                  final amount = line['amount'] as num? ?? 0;
                  final date = line['date'] as String?;

                  final totalPrice = unitPrice.toDouble() * quantity.toDouble();
                  final isPaid = amount.toDouble() > 0;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    description,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (date != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      date,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _formatCurrency(totalPrice),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.blue,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isPaid
                                        ? Colors.green.withOpacity(0.1)
                                        : Colors.orange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: isPaid
                                          ? Colors.green
                                          : Colors.orange,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    isPaid
                                        ? 'Đã trả: ${_formatCurrency(amount.toDouble())}'
                                        : 'Chưa trả',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isPaid
                                          ? Colors.green[800]
                                          : Colors.orange[800],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (quantity > 1) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Số lượng: $quantity x ${_formatCurrency(unitPrice.toDouble())}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            const Divider(thickness: 2),
            const SizedBox(height: 8),
            // Summary section
            _buildSummaryRow('Tổng cộng:', _getTotalAmount(), Colors.blue),
            const SizedBox(height: 8),
            _buildSummaryRow('Đã trả:', _getTotalPaid(), Colors.green),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Cần trả thêm:',
              _getTotalUnpaid(),
              Colors.orange,
              isLarge: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount,
    Color color, {
    bool isLarge = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isLarge ? 18 : 16,
            fontWeight: isLarge ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        Text(
          _formatCurrency(amount),
          style: TextStyle(
            fontSize: isLarge ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCardSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quản lý thẻ từ (P2P)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: SwitchListTile(
                    title: const Text('Khách đã trả thẻ'),
                    value: _cardReturned,
                    onChanged: (value) {
                      setState(() {
                        _cardReturned = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _readCard,
              icon: const Icon(Icons.credit_card),
              label: const Text('Đọc thẻ để xác minh'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
              ),
            ),
            if (_cardReadStatus != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _cardReadStatus!.contains('✓')
                      ? Colors.green.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _cardReadStatus!.contains('✓')
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
                child: Text(
                  _cardReadStatus!,
                  style: TextStyle(
                    color: _cardReadStatus!.contains('✓')
                        ? Colors.green[800]
                        : Colors.orange[800],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCheckOutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isCheckingOut ? null : _performCheckOut,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey,
        ),
        child: _isCheckingOut
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text('Đang check-out...'),
                ],
              )
            : const Text(
                'XÁC NHẬN CHECK-OUT',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
