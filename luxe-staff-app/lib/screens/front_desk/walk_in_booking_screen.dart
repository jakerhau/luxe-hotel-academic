import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/booking_service.dart';

class WalkInBookingScreen extends StatefulWidget {
  final int hotelId;

  const WalkInBookingScreen({super.key, required this.hotelId});

  @override
  State<WalkInBookingScreen> createState() => _WalkInBookingScreenState();
}

class _WalkInBookingScreenState extends State<WalkInBookingScreen> {
  final BookingService _bookingService = BookingService();
  final _formKey = GlobalKey<FormState>();

  // Date selection
  DateTime _checkinDate = DateTime.now();
  DateTime _checkoutDate = DateTime.now().add(const Duration(days: 1));

  // Guest info
  final _guestNameController = TextEditingController();
  final _guestPhoneController = TextEditingController();
  final _guestEmailController = TextEditingController();
  final _guestIdCardController = TextEditingController();
  int _adults = 1;
  int _children = 0;

  // Availability check
  bool _isCheckingAvailability = false;
  List<Map<String, dynamic>> _availableRoomTypes = [];
  Map<String, dynamic>? _selectedRoomType;

  // Booking creation
  bool _isCreatingBooking = false;

  @override
  void dispose() {
    _guestNameController.dispose();
    _guestPhoneController.dispose();
    _guestEmailController.dispose();
    _guestIdCardController.dispose();
    super.dispose();
  }

  int get _nights {
    return _checkoutDate.difference(_checkinDate).inDays;
  }

  double get _totalPrice {
    if (_selectedRoomType == null) return 0.0;
    final price = _selectedRoomType!['price'] as num? ?? 0;
    return price.toDouble() * _nights;
  }

  Future<void> _checkAvailability() async {
    setState(() {
      _isCheckingAvailability = true;
      _availableRoomTypes.clear();
      _selectedRoomType = null;
    });

    try {
      final results = await _bookingService.checkAvailability(
        hotelId: widget.hotelId,
        checkinDate: _checkinDate,
        checkoutDate: _checkoutDate,
        adults: _adults,
        children: _children,
      );

      // Debug: Print API response
      print('=== AVAILABILITY API RESPONSE ===');
      print('Total results: ${results.length}');
      for (var room in results) {
        print('Room: ${room['roomTypeName']}');
        print('  - price: ${room['price']}');
        print('  - availableRooms: ${room['availableRooms']}');
        print('  - ratePlan: ${room['ratePlan']}');
      }
      print('================================');

      if (mounted) {
        setState(() {
          _availableRoomTypes = results;
          _isCheckingAvailability = false;
        });

        if (results.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không có phòng trống trong thời gian này'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCheckingAvailability = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi kiểm tra phòng trống: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createWalkInBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedRoomType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn loại phòng'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận đặt phòng Walk-in'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Khách: ${_guestNameController.text}'),
            Text('Loại phòng: ${_selectedRoomType!['roomTypeName']}'),
            Text(
              'Thời gian: ${DateFormat('dd/MM/yyyy').format(_checkinDate)} - ${DateFormat('dd/MM/yyyy').format(_checkoutDate)}',
            ),
            Text('Số đêm: $_nights'),
            Text(
              'Tổng tiền: ${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(_totalPrice)}',
            ),
          ],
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
      _isCreatingBooking = true;
    });

    try {
      // Extract ratePlanId from nested ratePlan object
      final ratePlan = _selectedRoomType!['ratePlan'] as Map<String, dynamic>?;
      final ratePlanId = ratePlan?['id'] as int?;

      if (ratePlanId == null) {
        throw Exception('Rate plan ID not found');
      }

      final booking = await _bookingService.createWalkInBooking(
        hotelId: widget.hotelId,
        roomTypeId: _selectedRoomType!['roomTypeId'] as int,
        ratePlanId: ratePlanId,
        checkinDate: _checkinDate,
        checkoutDate: _checkoutDate,
        adults: _adults,
        children: _children,
        guestName: _guestNameController.text,
        guestPhone: _guestPhoneController.text,
        guestEmail: _guestEmailController.text.isNotEmpty
            ? _guestEmailController.text
            : null,
        // DO NOT send CCCD to backend - privacy protection
        guestCitizenId: null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Tạo booking thành công! Code: ${booking.code}'),
            backgroundColor: Colors.green,
          ),
        );

        // Return booking to trigger reload in BookingListScreen
        Navigator.pop(context, booking);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCreatingBooking = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi tạo booking: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đặt phòng Walk-in')),
      body: _isCreatingBooking
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Đang tạo booking...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildDateSelection(),
                    const SizedBox(height: 24),
                    _buildGuestCount(),
                    const SizedBox(height: 24),
                    _buildAvailabilityCheck(),
                    if (_availableRoomTypes.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _buildRoomTypeSelection(),
                    ],
                    if (_selectedRoomType != null) ...[
                      const SizedBox(height: 24),
                      _buildGuestInfo(),
                      const SizedBox(height: 32),
                      _buildCreateBookingButton(),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDateSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Chọn ngày',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: const Text('Check-in'),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy').format(_checkinDate),
                    ),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _checkinDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() {
                          _checkinDate = date;
                          // Ensure checkout is after checkin
                          if (_checkoutDate.isBefore(_checkinDate) ||
                              _checkoutDate.isAtSameMomentAs(_checkinDate)) {
                            _checkoutDate = _checkinDate.add(
                              const Duration(days: 1),
                            );
                          }
                          // Clear availability when dates change
                          _availableRoomTypes.clear();
                          _selectedRoomType = null;
                        });
                      }
                    },
                  ),
                ),
                Expanded(
                  child: ListTile(
                    title: const Text('Check-out'),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy').format(_checkoutDate),
                    ),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _checkoutDate,
                        firstDate: _checkinDate.add(const Duration(days: 1)),
                        lastDate: DateTime.now().add(const Duration(days: 366)),
                      );
                      if (date != null) {
                        setState(() {
                          _checkoutDate = date;
                          // Clear availability when dates change
                          _availableRoomTypes.clear();
                          _selectedRoomType = null;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Số đêm: $_nights',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestCount() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.people, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Số khách',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Người lớn'),
                      Row(
                        children: [
                          IconButton(
                            onPressed: _adults > 1
                                ? () {
                                    setState(() {
                                      _adults--;
                                      _availableRoomTypes.clear();
                                      _selectedRoomType = null;
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$_adults',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _adults++;
                                _availableRoomTypes.clear();
                                _selectedRoomType = null;
                              });
                            },
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Trẻ em'),
                      Row(
                        children: [
                          IconButton(
                            onPressed: _children > 0
                                ? () {
                                    setState(() {
                                      _children--;
                                      _availableRoomTypes.clear();
                                      _selectedRoomType = null;
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$_children',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _children++;
                                _availableRoomTypes.clear();
                                _selectedRoomType = null;
                              });
                            },
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailabilityCheck() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.search, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Kiểm tra phòng trống',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isCheckingAvailability ? null : _checkAvailability,
              icon: _isCheckingAvailability
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.search),
              label: Text(
                _isCheckingAvailability ? 'Đang kiểm tra...' : 'Kiểm tra',
              ),
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomTypeSelection() {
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
                  'Chọn loại phòng',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            ..._availableRoomTypes.map((roomType) {
              final isSelected =
                  _selectedRoomType?['roomTypeId'] == roomType['roomTypeId'];
              final price = roomType['price'] as num? ?? 0;
              final availableRooms = roomType['availableRooms'] as int? ?? 0;

              return Card(
                color: isSelected ? Colors.blue[50] : null,
                child: ListTile(
                  leading: Icon(
                    Icons.hotel,
                    color: isSelected ? Colors.blue : null,
                  ),
                  title: Text(
                    roomType['roomTypeName'] as String? ?? 'N/A',
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Còn trống: $availableRooms phòng'),
                      Text(
                        'Giá/đêm: ${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(price)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: Colors.blue)
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedRoomType = roomType;
                    });
                  },
                ),
              );
            }).toList(),
            if (_selectedRoomType != null) ...[
              const Divider(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng tiền dự kiến',
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      NumberFormat.currency(
                        locale: 'vi_VN',
                        symbol: '₫',
                      ).format(_totalPrice),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    Text(
                      '($_nights đêm × ${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format((_selectedRoomType!['price'] as num? ?? 0))})',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGuestInfo() {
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
            TextFormField(
              controller: _guestNameController,
              decoration: const InputDecoration(
                labelText: 'Họ tên *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập họ tên';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _guestPhoneController,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập số điện thoại';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _guestEmailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateBookingButton() {
    return FilledButton.icon(
      onPressed: _isCreatingBooking ? null : _createWalkInBooking,
      icon: const Icon(Icons.check_circle),
      label: const Text('Tạo booking'),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.all(16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        backgroundColor: Colors.green,
      ),
    );
  }
}
