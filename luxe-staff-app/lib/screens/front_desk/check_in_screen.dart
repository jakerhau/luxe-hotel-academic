import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/booking.dart';
import '../../models/room.dart';
import '../../services/booking_service.dart';
import '../../services/card_service.dart';
import '../../services/p2p_service.dart';

class CheckInScreen extends StatefulWidget {
  final Booking booking;

  const CheckInScreen({super.key, required this.booking});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final BookingService _bookingService = BookingService();
  final CardService _cardService = CardService();
  final P2PService _p2pService = P2PService();

  List<Room> _availableRooms = [];
  Room? _selectedRoom;
  String? _cardContent;
  bool _isLoadingRooms = false;
  bool _isCheckingIn = false;
  String? _error;

  // P2P Card Status
  bool _isP2PConnected = false;
  bool _isWaitingForCard = false;
  String _cardStatus = 'Chưa ghi thẻ';

  @override
  void initState() {
    super.initState();
    _checkP2PConnection();
    _loadAvailableRooms();
  }

  void _checkP2PConnection() {
    setState(() {
      _isP2PConnected = _p2pService.isConnected;
    });
  }

  Future<void> _loadAvailableRooms() async {
    if (widget.booking.roomTypeId == null) {
      setState(() {
        _error = 'Booking không có thông tin loại phòng';
      });
      return;
    }

    setState(() {
      _isLoadingRooms = true;
      _error = null;
    });

    try {
      final rooms = await _bookingService.getAvailableRooms(
        roomTypeId: widget.booking.roomTypeId!,
        date: widget.booking.checkinDate,
      );

      if (mounted) {
        setState(() {
          _availableRooms = rooms;
          _isLoadingRooms = false;
          if (rooms.isEmpty) {
            _error = 'Không có phòng trống phù hợp';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoadingRooms = false;
        });
      }
    }
  }

  Future<void> _writeCardUsingP2P() async {
    print('DEBUG CheckIn: _writeCardUsingP2P() called - Start');

    if (!_isP2PConnected) {
      print('DEBUG CheckIn: P2P not connected');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa kết nối với thiết bị hỗ trợ'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedRoom == null) {
      print('DEBUG CheckIn: No room selected');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn phòng trước'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final entryCode = _selectedRoom!.entryCode ?? '';
    if (entryCode.isEmpty) {
      print('DEBUG CheckIn: Room ${_selectedRoom!.number} has no entry code');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Phòng ${_selectedRoom!.number} chưa có Entry Code'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    print(
      'DEBUG CheckIn: Starting card write process for room ${_selectedRoom!.number}, entry code: $entryCode',
    );

    setState(() {
      _isWaitingForCard = true;
      _cardStatus = 'Đang đọc thẻ...';
    });

    try {
      // Step 1: Read existing card content
      print('DEBUG CheckIn: Step 1 - Reading card...');
      final cardCodeFromCard = await _p2pService.readMagneticCard();

      debugPrint('Card code read from card: $cardCodeFromCard');

      // Step 2: Check if card exists in database
      print('DEBUG CheckIn: Step 2 - Checking if card exists in DB...');
      final existingCard = await _cardService.getCardByCode(
        widget.booking.hotelId ?? 1, // Use booking's hotel ID
        cardCodeFromCard,
      );

      if (existingCard == null) {
        print('DEBUG CheckIn: Card NOT found in DB - will setup new card');
        // Card NOT found in database - Show setup dialog
        setState(() {
          _cardStatus = 'Thẻ chưa được thiết lập';
          _isWaitingForCard = false;
        });

        if (mounted) {
          await _showCardSetupDialog(cardCodeFromCard, entryCode);
        }
      } else {
        print('DEBUG CheckIn: Card FOUND in DB - will update entry code');
        // Card FOUND in database - Update entry code
        setState(() {
          _cardStatus = 'Đang cập nhật thẻ...';
        });

        print('DEBUG CheckIn: Updating card entry code in DB...');
        await _cardService.updateCardEntryCode(
          cardId: existingCard['id'] as int,
          entryCode: entryCode,
        );

        // Write entry code to card
        print('DEBUG CheckIn: Writing entry code to physical card...');
        await _p2pService.writeMagneticCard(entryCode);
        print('DEBUG CheckIn: Entry code written successfully');

        setState(() {
          _cardContent = entryCode;
          _cardStatus = 'Đã gắn phòng thành công ✓';
          _isWaitingForCard = false;
        });

        if (mounted) {
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.green, size: 32),
                  SizedBox(width: 12),
                  Text('Gắn phòng thành công'),
                ],
              ),
              content: Text(
                'Thẻ đã được gắn với phòng ${_selectedRoom!.number}\n'
                'Entry Code: $entryCode',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _cardStatus = 'Lỗi: $e';
        _isWaitingForCard = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi xử lý thẻ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showCardSetupDialog(
    String cardCodeFromCard,
    String entryCode,
  ) async {
    final shouldSetup = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.warning, color: Colors.orange, size: 32),
            SizedBox(width: 12),
            Text('Thẻ chưa được thiết lập'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thẻ này chưa có trong hệ thống.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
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
                    'Thông tin thẻ:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('Card Code: $cardCodeFromCard'),
                  Text('Entry Code: $entryCode'),
                  Text('Phòng: ${_selectedRoom!.number}'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Bạn có muốn thiết lập thẻ này không?',
              style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.credit_card),
            label: const Text('Thiết lập card'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );

    if (shouldSetup != true) return;

    // User confirmed setup - Generate new UUID and write to card
    setState(() {
      _cardStatus = 'Đang thiết lập thẻ mới...';
      _isWaitingForCard = true;
    });

    try {
      // Generate new UUID for card
      final uuid = const Uuid().v4();

      debugPrint('Generated UUID for new card: $uuid');

      // Write UUID to card
      await _p2pService.writeMagneticCard(uuid);

      // Create card in database with UUID as card_code and entry_code
      await _cardService.setupCard(
        hotelId: widget.booking.hotelId ?? 1,
        cardCode: uuid,
        entryCode: entryCode,
      );

      setState(() {
        _cardContent = entryCode;
        _cardStatus = 'Đã thiết lập và gắn phòng thành công ✓';
        _isWaitingForCard = false;
      });

      if (mounted) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.green, size: 32),
                SizedBox(width: 12),
                Text('Thành công'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Thiết lập card và gắn phòng thành công!',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('✓ Card Code: $uuid'),
                      Text('✓ Entry Code: $entryCode'),
                      Text('✓ Phòng: ${_selectedRoom!.number}'),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        _cardStatus = 'Lỗi thiết lập thẻ: $e';
        _isWaitingForCard = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi thiết lập thẻ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _performCheckIn() async {
    if (_selectedRoom == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn phòng'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận Check-in'),
        content: Text(
          'Check-in khách "${widget.booking.guestName}" vào phòng ${_selectedRoom!.number}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isCheckingIn = true;
    });

    try {
      await _bookingService.checkIn(
        widget.booking.code,
        roomId: _selectedRoom!.id,
        cardContent: _cardContent,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Check-in thành công!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCheckingIn = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi check-in: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Check-in - ${widget.booking.code}'),
        actions: [
          if (_isP2PConnected)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green[700],
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Đã kết nối P2P',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _isCheckingIn
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Đang thực hiện check-in...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildBookingInfo(),
                  const SizedBox(height: 24),
                  _buildRoomSelection(),
                  const SizedBox(height: 24),
                  _buildCardManagement(),
                  const SizedBox(height: 32),
                  _buildCheckInButton(),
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
            Row(
              children: [
                const Icon(Icons.person, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Thông tin khách',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow('Booking Code', widget.booking.code),
            _buildInfoRow('Tên khách', widget.booking.guestName ?? 'N/A'),
            _buildInfoRow('SĐT', widget.booking.guestPhone ?? 'N/A'),
            _buildInfoRow('Email', widget.booking.guestEmail ?? 'N/A'),
            _buildInfoRow('Loại phòng', widget.booking.roomTypeName ?? 'N/A'),
            _buildInfoRow(
              'Check-in',
              DateFormat('dd/MM/yyyy').format(widget.booking.checkinDate),
            ),
            _buildInfoRow(
              'Check-out',
              DateFormat('dd/MM/yyyy').format(widget.booking.checkoutDate),
            ),
            _buildInfoRow('Số đêm', '${widget.booking.nights}'),
            _buildInfoRow('Người lớn', '${widget.booking.adults ?? 0}'),
            _buildInfoRow('Trẻ em', '${widget.booking.children ?? 0}'),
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
            child: Text('$label:', style: const TextStyle(color: Colors.grey)),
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

  Widget _buildRoomSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.meeting_room, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Chọn phòng',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (!_isLoadingRooms)
                  TextButton.icon(
                    onPressed: _loadAvailableRooms,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Làm mới'),
                  ),
              ],
            ),
            const Divider(height: 24),
            if (_isLoadingRooms)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              Center(
                child: Column(
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                ),
              )
            else if (_availableRooms.isEmpty)
              const Center(child: Text('Không có phòng trống'))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableRooms.map((room) {
                  final isSelected = _selectedRoom?.id == room.id;
                  return ChoiceChip(
                    label: Text('Phòng ${room.number}'),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedRoom = selected ? room : null;
                      });
                    },
                    selectedColor: Colors.blue[100],
                    avatar: isSelected
                        ? const Icon(Icons.check_circle, size: 18)
                        : null,
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardManagement() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.credit_card, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Ghi thẻ từ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            if (!_isP2PConnected)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange[700]),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Chưa kết nối với thiết bị hỗ trợ.\nVui lòng kết nối thiết bị để ghi thẻ.',
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _cardContent != null
                          ? Colors.green[50]
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _cardContent != null
                            ? Colors.green[200]!
                            : Colors.grey[300]!,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _cardContent != null
                              ? Icons.check_circle
                              : Icons.credit_card,
                          color: _cardContent != null
                              ? Colors.green[700]
                              : Colors.grey,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _cardStatus,
                            style: TextStyle(
                              color: _cardContent != null
                                  ? Colors.green[700]
                                  : Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _isWaitingForCard ? null : _writeCardUsingP2P,
                    icon: _isWaitingForCard
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.nfc),
                    label: Text(
                      _isWaitingForCard ? 'Đang ghi thẻ...' : 'Ghi thẻ từ',
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                  if (_selectedRoom == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Vui lòng chọn phòng trước khi ghi thẻ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInButton() {
    final canCheckIn = _selectedRoom != null && !_isCheckingIn;

    return FilledButton.icon(
      onPressed: canCheckIn ? _performCheckIn : null,
      icon: const Icon(Icons.login),
      label: const Text('Xác nhận Check-in'),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.all(16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
