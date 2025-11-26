import 'package:flutter/material.dart';
import '../../services/ticket_service.dart';
import '../../services/hotel_service_service.dart';
import '../../services/card_service.dart';
import '../../services/booking_service_outlet.dart';
import '../../services/p2p_service.dart';
import 'dart:async';

class SellTicketScreen extends StatefulWidget {
  const SellTicketScreen({super.key});

  @override
  State<SellTicketScreen> createState() => _SellTicketScreenState();
}

class _SellTicketScreenState extends State<SellTicketScreen> {
  final TicketService _ticketService = TicketService();
  final HotelServiceService _hotelServiceService = HotelServiceService();
  final CardService _cardService = CardService();
  final BookingService _bookingService = BookingService();
  final P2PService _p2pService = P2PService();

  List<Map<String, dynamic>> _services = [];
  Map<String, dynamic>? _selectedService;
  int _quantity = 1;
  String _paymentType = 'CASH';

  final TextEditingController _roomNumberController = TextEditingController();

  Map<String, dynamic>? _currentBooking;
  String? _cardCode;

  bool _isLoading = false;
  bool _isSelling = false;
  bool _isQueryingBooking = false;
  bool _isWaitingForCard = false;

  @override
  void initState() {
    super.initState();
    _loadServices();
    _listenToP2P();
  }

  @override
  void dispose() {
    _roomNumberController.dispose();
    super.dispose();
  }

  void _listenToP2P() {
    // Listener P2P đã được xử lý trong readMagneticCard() ở P2PService
    // Không cần lắng nghe ở đây nữa
  }

  Future<void> _loadServices() async {
    setState(() => _isLoading = true);
    try {
      final services = await _hotelServiceService.getServicesByHotel(1);
      setState(() {
        _services = services;
        if (_services.isNotEmpty) {
          _selectedService = _services[0];
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading services: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _queryBookingByRoomNumber() async {
    final roomNumber = _roomNumberController.text.trim();
    if (roomNumber.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng nhập số phòng')));
      return;
    }

    setState(() => _isQueryingBooking = true);
    try {
      final booking = await _bookingService.getActiveBookingByRoomNumber(
        roomNumber,
      );
      setState(() => _currentBooking = booking);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Tìm thấy booking: ${_currentBooking!['code']}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: Không tìm thấy booking cho phòng $roomNumber'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isQueryingBooking = false);
    }
  }

  Future<void> _queryBookingByCard(String cardCode) async {
    setState(() => _isQueryingBooking = true);
    try {
      final booking = await _bookingService.getActiveBookingByCardCode(
        cardCode,
      );
      setState(() => _currentBooking = booking);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Tìm thấy booking: ${_currentBooking!['code']}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: Không tìm thấy booking cho thẻ'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isQueryingBooking = false);
    }
  }

  Future<void> _requestCardScan() async {
    if (!_p2pService.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thiết bị hỗ trợ chưa kết nối')),
      );
      return;
    }

    setState(() => _isWaitingForCard = true);

    try {
      // Gọi hàm readMagneticCard để đợi kết quả từ thiết bị hỗ trợ
      final cardCodeFromCard = await _p2pService.readMagneticCard();

      if (mounted) {
        setState(() {
          _cardCode = cardCodeFromCard;
          _isWaitingForCard = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Đã đọc thẻ'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Query booking theo card code
      await _queryBookingByCard(cardCodeFromCard);
    } catch (e) {
      if (mounted) {
        setState(() => _isWaitingForCard = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi đọc thẻ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _sellTickets() async {
    if (_selectedService == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng chọn dịch vụ')));
      return;
    }

    if (_currentBooking == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng truy vấn booking trước')),
      );
      return;
    }

    setState(() => _isSelling = true);

    try {
      final response = await _ticketService.sellTickets(
        serviceId: _selectedService!['id'] as int,
        quantity: _quantity,
        paymentType: _paymentType,
        roomNumber: _paymentType == 'CASH'
            ? _roomNumberController.text.trim()
            : null,
        bookingId: _currentBooking!['id'] as int,
      );

      if (mounted) {
        if (_p2pService.isConnected) {
          await _p2pService.sendMessage(
            P2PMessage(
              type: P2PMessageType.showTickets,
              data: {
                'serviceName': response['serviceName'],
                'quantity': response['quantity'],
                'totalAmount': response['totalAmount'],
                'paymentType': response['paymentType'],
                'tickets': (response['ticketCodes'] as List)
                    .map((qr) => {'qrToken': qr})
                    .toList(),
              },
            ),
          );
        }

        await _showSuccessDialog(response);

        setState(() {
          _quantity = 1;
          _roomNumberController.clear();
          _currentBooking = null;
          _cardCode = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isSelling = false);
    }
  }

  Future<void> _showSuccessDialog(Map<String, dynamic> response) async {
    final ticketCodes = List<String>.from(response['ticketCodes'] ?? []);
    final serviceName = response['serviceName'] ?? 'Service';
    final totalAmount = response['totalAmount'] ?? 0;
    final paymentType = response['paymentType'] ?? 'CASH';

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✓ Bán vé thành công'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dịch vụ: $serviceName',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Số lượng: ${ticketCodes.length}'),
              Text('Tổng tiền: \$$totalAmount'),
              Text('Thanh toán: $paymentType'),
              const SizedBox(height: 16),
              if (_p2pService.isConnected)
                const Text(
                  '✓ Đã gửi QR codes đến thiết bị hỗ trợ',
                  style: TextStyle(color: Colors.green, fontSize: 12),
                )
              else
                const Text(
                  '⚠ Thiết bị hỗ trợ chưa kết nối',
                  style: TextStyle(color: Colors.orange, fontSize: 12),
                ),
            ],
          ),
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

  @override
  Widget build(BuildContext context) {
    final canSell = _currentBooking != null && !_isSelling;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bán vé'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _services.isEmpty
          ? const Center(child: Text('Không có dịch vụ'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildServiceCard(),
                  const SizedBox(height: 16),
                  _buildQuantityCard(),
                  const SizedBox(height: 16),
                  _buildPaymentTypeCard(),
                  const SizedBox(height: 16),
                  if (_currentBooking != null) _buildBookingInfoCard(),
                  if (_currentBooking != null) const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: canSell ? _sellTickets : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      disabledBackgroundColor: Colors.grey.shade300,
                    ),
                    child: _isSelling
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            canSell ? 'Bán vé' : 'Vui lòng truy vấn booking',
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

  Widget _buildServiceCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chọn dịch vụ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Map<String, dynamic>>(
              value: _selectedService,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: _services.map((service) {
                final name = service['name'] ?? 'Unknown';
                final price = service['price'] ?? 0;
                final pricingModel = service['pricingModel'] ?? 'per_unit';
                return DropdownMenuItem(
                  value: service,
                  child: Text('$name - \$$price/$pricingModel'),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedService = value),
            ),
            if (_selectedService != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Giá: \$${_selectedService!['price']} / ${_selectedService!['pricingModel'] ?? 'unit'}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Số lượng',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  onPressed: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$_quantity',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _quantity < 10
                      ? () => setState(() => _quantity++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
                const Spacer(),
                if (_selectedService != null)
                  Text(
                    'Tổng: \$${(_selectedService!['price'] as num) * _quantity}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentTypeCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hình thức thanh toán',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Tiền mặt'),
                    value: 'CASH',
                    groupValue: _paymentType,
                    onChanged: (value) {
                      setState(() {
                        _paymentType = value!;
                        _currentBooking = null;
                        _cardCode = null;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Ghi nợ phòng'),
                    value: 'FOLIO',
                    groupValue: _paymentType,
                    onChanged: (value) {
                      setState(() {
                        _paymentType = value!;
                        _currentBooking = null;
                        _roomNumberController.clear();
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_paymentType == 'CASH') ...[
              TextField(
                controller: _roomNumberController,
                decoration: const InputDecoration(
                  labelText: 'Số phòng *',
                  border: OutlineInputBorder(),
                  hintText: 'Nhập số phòng',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _isQueryingBooking
                    ? null
                    : _queryBookingByRoomNumber,
                icon: _isQueryingBooking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: Text(
                  _isQueryingBooking ? 'Đang truy vấn...' : 'Truy vấn Booking',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
            if (_paymentType == 'FOLIO') ...[
              ElevatedButton.icon(
                onPressed: _isWaitingForCard ? null : _requestCardScan,
                icon: _isWaitingForCard
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.credit_card),
                label: Text(
                  _isWaitingForCard ? 'Đang chờ quét thẻ...' : 'Quét thẻ từ',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBookingInfoCard() {
    return Card(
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
                  'Thông tin Booking',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Mã booking:', _currentBooking!['code'] ?? 'N/A'),
            _buildInfoRow('Khách hàng:', _currentBooking!['fullName'] ?? 'N/A'),
            _buildInfoRow('Trạng thái:', _currentBooking!['state'] ?? 'N/A'),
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
            width: 110,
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
