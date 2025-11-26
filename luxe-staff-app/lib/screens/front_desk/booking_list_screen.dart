import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/booking.dart';
import '../../services/booking_service.dart';
import '../../services/card_service.dart';
import '../../services/p2p_service.dart';
import 'check_in_screen.dart';
import 'check_out_screen.dart';

class BookingListScreen extends StatefulWidget {
  final int hotelId;
  final String filterType; // 'arrivals', 'in-house', 'departures', 'search'

  const BookingListScreen({
    super.key,
    required this.hotelId,
    required this.filterType,
  });

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final BookingService _bookingService = BookingService();

  DateTime _selectedDate = DateTime.now();
  DateTime? _searchStartDate;
  DateTime? _searchEndDate;
  List<Booking> _bookings = [];
  List<Booking> _filteredBookings = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _screenTitle {
    switch (widget.filterType) {
      case 'arrivals':
        return 'Sắp đến (Arrivals)';
      case 'in-house':
        return 'Đang ở (In-House)';
      case 'departures':
        return 'Sắp đi (Departures)';
      case 'search':
        return 'Tìm kiếm Booking';
      default:
        return 'Bookings';
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      List<Booking> bookings;

      switch (widget.filterType) {
        case 'arrivals':
          bookings = await _bookingService.getArrivals(_selectedDate);
          break;
        case 'in-house':
          bookings = await _bookingService.getInHouse();
          break;
        case 'departures':
          bookings = await _bookingService.getDepartures(_selectedDate);
          break;
        case 'search':
          // Load all bookings or search by keyword
          final keyword = _searchController.text.trim();
          bookings = await _bookingService.searchBookings(keyword);
          break;
        default:
          bookings = [];
      }

      if (mounted) {
        setState(() {
          _bookings = bookings;
          _filteredBookings = _applyFilters(bookings);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  List<Booking> _applyFilters(List<Booking> bookings) {
    if (widget.filterType != 'search') {
      return bookings;
    }

    List<Booking> filtered = bookings;

    // Apply date range filter for search mode
    if (_searchStartDate != null) {
      filtered = filtered.where((b) {
        return b.checkinDate.isAfter(_searchStartDate!) ||
            b.checkinDate.isAtSameMomentAs(_searchStartDate!) ||
            (b.checkoutDate.isAfter(_searchStartDate!) &&
                b.checkinDate.isBefore(_searchStartDate!));
      }).toList();
    }

    if (_searchEndDate != null) {
      filtered = filtered.where((b) {
        return b.checkinDate.isBefore(_searchEndDate!) ||
            b.checkinDate.isAtSameMomentAs(_searchEndDate!);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTopBar(),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _screenTitle,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (widget.filterType != 'search')
                OutlinedButton.icon(
                  onPressed: _selectDate,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadData,
                tooltip: 'Làm mới',
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Search input
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo mã booking, tên khách, SĐT...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: widget.filterType == 'search'
                  ? IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: _loadData,
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onSubmitted: (_) {
              if (widget.filterType == 'search') {
                _loadData();
              }
            },
          ),
          // Date range filter for search mode
          if (widget.filterType == 'search') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectSearchStartDate,
                    icon: const Icon(Icons.date_range, size: 18),
                    label: Text(
                      _searchStartDate != null
                          ? 'Từ: ${DateFormat('dd/MM/yyyy').format(_searchStartDate!)}'
                          : 'Từ ngày',
                    ),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectSearchEndDate,
                    icon: const Icon(Icons.date_range, size: 18),
                    label: Text(
                      _searchEndDate != null
                          ? 'Đến: ${DateFormat('dd/MM/yyyy').format(_searchEndDate!)}'
                          : 'Đến ngày',
                    ),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                if (_searchStartDate != null || _searchEndDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: _clearDateFilter,
                    tooltip: 'Xóa lọc ngày',
                  ),
              ],
            ),
            if (_searchStartDate != null || _searchEndDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Hiển thị ${_filteredBookings.length}/${_bookings.length} booking',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Lỗi tải dữ liệu',
              style: TextStyle(fontSize: 18, color: Colors.grey[800]),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (_bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Không có booking nào',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    // Use filtered bookings for search mode
    final displayBookings = widget.filterType == 'search'
        ? _filteredBookings
        : _bookings;

    if (displayBookings.isEmpty && widget.filterType == 'search') {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.filter_list_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Không có booking nào phù hợp với bộ lọc',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _clearDateFilter,
              icon: const Icon(Icons.clear),
              label: const Text('Xóa bộ lọc ngày'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: displayBookings.length,
      itemBuilder: (context, index) {
        return _buildBookingCard(displayBookings[index]);
      },
    );
  }

  Widget _buildBookingCard(Booking booking) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showBookingDetails(booking),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStateColor(booking.state),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      booking.stateLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    booking.code,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  _buildActionButton(booking),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(booking.guestName ?? 'N/A'),
                  const SizedBox(width: 16),
                  const Icon(Icons.phone, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(booking.guestPhone ?? 'N/A'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.hotel, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(booking.roomTypeName ?? 'N/A'),
                  const SizedBox(width: 16),
                  const Icon(Icons.meeting_room, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(booking.ratePlanName ?? 'Standard'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${DateFormat('dd/MM').format(booking.checkinDate)} - ${DateFormat('dd/MM/yyyy').format(booking.checkoutDate)}',
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '(${booking.nights} đêm)',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const Spacer(),
                  Text(
                    '${NumberFormat('#,###').format(booking.totalPrice)} ${booking.currency}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(Booking booking) {
    // Arrivals: Show check-in button for RESERVED or CONFIRMED bookings
    if (widget.filterType == 'arrivals' &&
        (booking.state == 'RESERVED' || booking.state == 'CONFIRMED')) {
      return ElevatedButton.icon(
        onPressed: () => _checkIn(booking),
        icon: const Icon(Icons.login, size: 16),
        label: const Text('Check-in'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      );
    }

    // In-house: Show check-out button for CHECKED_IN bookings
    if (widget.filterType == 'in-house' && booking.state == 'CHECKED_IN') {
      return ElevatedButton.icon(
        onPressed: () => _checkOut(booking),
        icon: const Icon(Icons.logout, size: 16),
        label: const Text('Check-out'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
      );
    }

    // Search mode: Show room info button for CHECKED_IN bookings
    if (widget.filterType == 'search' && booking.state == 'CHECKED_IN') {
      return ElevatedButton.icon(
        onPressed: () => _showRoomInfo(booking),
        icon: const Icon(Icons.meeting_room, size: 16),
        label: const Text('Xem phòng'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
        ),
      );
    }

    // Departures: Show info button
    if (widget.filterType == 'departures') {
      return IconButton(
        icon: const Icon(Icons.info_outline),
        onPressed: () => _showBookingDetails(booking),
      );
    }

    return const SizedBox.shrink();
  }

  Color _getStateColor(String state) {
    switch (state) {
      case 'RESERVED':
        return Colors.blue;
      case 'CONFIRMED':
        return Colors.blue;
      case 'CHECKED_IN':
        return Colors.green;
      case 'CHECKED_OUT':
        return Colors.grey;
      case 'CANCELLED':
        return Colors.red;
      case 'PENDING':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _loadData();
    }
  }

  void _selectSearchStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _searchStartDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: _searchEndDate ?? DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _searchStartDate = picked;
        _filteredBookings = _applyFilters(_bookings);
      });
    }
  }

  void _selectSearchEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _searchEndDate ?? DateTime.now(),
      firstDate:
          _searchStartDate ??
          DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _searchEndDate = picked;
        _filteredBookings = _applyFilters(_bookings);
      });
    }
  }

  void _clearDateFilter() {
    setState(() {
      _searchStartDate = null;
      _searchEndDate = null;
      _filteredBookings = _applyFilters(_bookings);
    });
  }

  void _showBookingDetails(Booking booking) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: 600,
          constraints: const BoxConstraints(maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getStateColor(booking.state),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.receipt_long, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Booking ${booking.code}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            booking.stateLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Guest Information
                      _buildDetailSection(
                        'Thông tin khách hàng',
                        Icons.person,
                        [
                          _buildDetailRow('Họ tên', booking.guestName ?? 'N/A'),
                          _buildDetailRow('SĐT', booking.guestPhone ?? 'N/A'),
                          _buildDetailRow('Email', booking.guestEmail ?? 'N/A'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Booking Information
                      _buildDetailSection('Thông tin đặt phòng', Icons.hotel, [
                        _buildDetailRow(
                          'Loại phòng',
                          booking.roomTypeName ?? 'N/A',
                        ),
                        _buildDetailRow(
                          'Rate Plan',
                          booking.ratePlanName ?? 'Standard',
                        ),
                        _buildDetailRow(
                          'Check-in',
                          DateFormat(
                            'dd/MM/yyyy HH:mm',
                          ).format(booking.checkinDate),
                        ),
                        _buildDetailRow(
                          'Check-out',
                          DateFormat(
                            'dd/MM/yyyy HH:mm',
                          ).format(booking.checkoutDate),
                        ),
                        _buildDetailRow('Số đêm', '${booking.nights} đêm'),
                        _buildDetailRow('Người lớn', '${booking.adults ?? 0}'),
                        _buildDetailRow('Trẻ em', '${booking.children ?? 0}'),
                      ]),
                      const SizedBox(height: 16),
                      // Payment Information
                      _buildDetailSection('Thông tin thanh toán', Icons.payment, [
                        _buildDetailRow(
                          'Tổng tiền',
                          '${NumberFormat('#,###').format(booking.totalPrice)} ${booking.currency}',
                          isBold: true,
                          valueColor: Colors.green,
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
              // Action Buttons
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border(top: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Đóng'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (booking.state == 'RESERVED' ||
                        booking.state == 'CONFIRMED')
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _checkIn(booking);
                          },
                          icon: const Icon(Icons.login, size: 18),
                          label: const Text('Check-in'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    if (booking.state == 'CHECKED_IN')
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _checkOut(booking);
                          },
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('Check-out'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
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
    );
  }

  Widget _buildDetailSection(
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.blue),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _checkIn(Booking booking) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (context) => CheckInScreen(booking: booking)),
    );

    if (result == true) {
      _loadData(); // Reload data after successful check-in
    }
  }

  void _checkOut(Booking booking) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (context) => CheckOutScreen(booking: booking)),
    );

    if (result == true) {
      _loadData(); // Reload data after successful check-out
    }
  }

  void _showRoomInfo(Booking booking) async {
    final bookingService = BookingService();
    final cardService = CardService();
    final p2pService = P2PService();

    // Load assigned rooms
    List<Map<String, dynamic>> rooms = [];
    try {
      rooms = await bookingService.getBookingRooms(booking.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi tải thông tin phòng: $e')));
      }
      return;
    }

    if (rooms.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking chưa được gán phòng')),
        );
      }
      return;
    }

    // Show room info dialog with card management
    if (mounted) {
      await showDialog(
        context: context,
        builder: (context) => _RoomInfoDialog(
          booking: booking,
          rooms: rooms,
          cardService: cardService,
          p2pService: p2pService,
          onCardRevoked: () {
            // Reload booking list after card changes
            _loadData();
          },
        ),
      );
    }
  }
}

// Room Info Dialog Widget
class _RoomInfoDialog extends StatefulWidget {
  final Booking booking;
  final List<Map<String, dynamic>> rooms;
  final CardService cardService;
  final P2PService p2pService;
  final VoidCallback onCardRevoked;

  const _RoomInfoDialog({
    required this.booking,
    required this.rooms,
    required this.cardService,
    required this.p2pService,
    required this.onCardRevoked,
  });

  @override
  State<_RoomInfoDialog> createState() => _RoomInfoDialogState();
}

class _RoomInfoDialogState extends State<_RoomInfoDialog> {
  List<Map<String, dynamic>> _cards = [];
  bool _isLoadingCards = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    setState(() {
      _isLoadingCards = true;
    });

    try {
      List<Map<String, dynamic>> allCards = [];

      // Load cards for each room's entry code
      for (var room in widget.rooms) {
        final entryCode = room['entryCode'] as String?;
        if (entryCode != null && entryCode.isNotEmpty) {
          final cards = await widget.cardService.getCardsByEntryCode(
            hotelId: widget.booking.hotelId ?? 1,
            entryCode: entryCode,
          );
          allCards.addAll(cards);
        }
      }

      if (mounted) {
        setState(() {
          _cards = allCards;
          _isLoadingCards = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCards = false;
          _statusMessage = 'Lỗi tải cards: $e';
        });
      }
    }
  }

  Future<void> _revokeCard(Map<String, dynamic> card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận thu hồi thẻ'),
        content: Text(
          'Bạn có chắc muốn thu hồi thẻ này?\n\n'
          'Entry code: ${card['entryCode']}\n'
          'Trạng thái: ${card['state']}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Thu hồi'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      setState(() {
        _statusMessage = 'Đang thu hồi thẻ...';
      });

      await widget.cardService.revokeCard(card['id'] as int);

      if (mounted) {
        setState(() {
          _statusMessage = '✓ Đã thu hồi thẻ thành công';
        });

        // Reload cards
        await _loadCards();

        widget.onCardRevoked();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Đã thu hồi thẻ thành công'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = '⚠ Lỗi thu hồi thẻ: $e';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠ Lỗi thu hồi thẻ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addNewCard() async {
    // Select room to assign card to
    final selectedRoom = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chọn phòng để gắn thẻ'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: widget.rooms.map((room) {
              return ListTile(
                leading: const Icon(Icons.meeting_room),
                title: Text('Phòng ${room['number']}'),
                subtitle: Text('Entry Code: ${room['entryCode']}'),
                onTap: () => Navigator.pop(ctx, room),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );

    if (selectedRoom == null) return;

    final entryCode = selectedRoom['entryCode'] as String?;
    if (entryCode == null || entryCode.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Phòng chưa có Entry Code')));
      return;
    }

    // Now read card and setup
    try {
      setState(() {
        _statusMessage = 'Đang đọc thẻ...';
      });

      // Read card code from P2P device
      final cardCodeFromCard = await widget.p2pService.readMagneticCard();

      if (mounted) {
        setState(() {
          _statusMessage = '✓ Đã đọc thẻ, đang kiểm tra...';
        });
      }

      // Check if card exists
      final existingCard = await widget.cardService.getCardByCode(
        widget.booking.hotelId ?? 1,
        cardCodeFromCard,
      );

      if (existingCard != null) {
        // Card already exists - update entry code
        await widget.cardService.updateCardEntryCode(
          cardId: existingCard['id'] as int,
          entryCode: entryCode,
        );

        if (mounted) {
          setState(() {
            _statusMessage = '✓ Đã gắn thẻ vào phòng ${selectedRoom['number']}';
          });

          await _loadCards();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✓ Đã gắn thẻ vào phòng ${selectedRoom['number']}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Card doesn't exist - need to setup
        final shouldSetup = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                  size: 32,
                ),
                const SizedBox(width: 12),
                const Expanded(child: Text('Thiết lập thẻ mới')),
              ],
            ),
            content: const Text(
              'Thẻ chưa được thiết lập trên hệ thống.\n\n'
              'Bạn có muốn thiết lập thẻ này ngay không?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: const Text('Thiết lập'),
              ),
            ],
          ),
        );

        if (shouldSetup != true) return;

        if (mounted) {
          setState(() {
            _statusMessage = 'Đang thiết lập thẻ mới...';
          });
        }

        // Generate UUID for new card
        const uuid = Uuid();
        final newCardCode = uuid.v4();

        // Write card code to physical card
        await widget.p2pService.writeMagneticCard(newCardCode);

        // Create card in database
        await widget.cardService.setupCard(
          hotelId: widget.booking.hotelId ?? 1,
          cardCode: newCardCode,
          entryCode: entryCode,
        );

        if (mounted) {
          setState(() {
            _statusMessage = '✓ Thiết lập thẻ và gắn phòng thành công';
          });

          await _loadCards();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Thiết lập thẻ và gắn phòng thành công'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = '⚠ Lỗi: $e';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('⚠ Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.meeting_room, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Thông tin phòng - ${widget.booking.code}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Khách: ${widget.booking.guestName ?? "N/A"}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rooms section
                    const Text(
                      'Phòng đang lưu trú',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.rooms.map(
                      (room) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(
                            Icons.hotel,
                            color: Colors.purple,
                          ),
                          title: Text('Phòng ${room['number']}'),
                          subtitle: Text('Entry Code: ${room['entryCode']}'),
                        ),
                      ),
                    ),
                    const Divider(height: 32),
                    // Cards section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Thẻ từ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _addNewCard,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Thêm thẻ'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_isLoadingCards)
                      const Center(child: CircularProgressIndicator())
                    else if (_cards.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: Text('Chưa có thẻ nào được gắn'),
                          ),
                        ),
                      )
                    else
                      ..._cards.map(
                        (card) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              Icons.credit_card,
                              color: card['state'] == 'ACTIVE'
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                            title: Text('Entry Code: ${card['entryCode']}'),
                            subtitle: Text(
                              'Trạng thái: ${card['state']}\n'
                              'Card Code: ${card['cardCode']}',
                            ),
                            trailing: card['state'] == 'ACTIVE'
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.block,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _revokeCard(card),
                                    tooltip: 'Thu hồi thẻ',
                                  )
                                : null,
                          ),
                        ),
                      ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _statusMessage!.contains('✓')
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _statusMessage!.contains('✓')
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                        child: Text(_statusMessage!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Đóng'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
