import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/config/booking_management_config.dart';
import 'package:ho_su_connect/models/booking.dart';
import 'package:ho_su_connect/providers/booking_providers.dart';
import 'package:ho_su_connect/widgets/booking_detail_dialog.dart';
import 'package:intl/intl.dart';

class BookingManagementScreen extends ConsumerStatefulWidget {
  const BookingManagementScreen({super.key});

  @override
  ConsumerState<BookingManagementScreen> createState() =>
      _BookingManagementScreenState();
}

class _BookingManagementScreenState
    extends ConsumerState<BookingManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  void _previousDay() {
    setState(() {
      _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    });
    _refreshCurrentTab();
  }

  void _nextDay() {
    setState(() {
      _selectedDate = _selectedDate.add(const Duration(days: 1));
    });
    _refreshCurrentTab();
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _refreshCurrentTab();
    }
  }

  void _refreshCurrentTab() {
    switch (_tabController.index) {
      case 0: // Arrivals
        ref.read(arrivalsProvider.notifier).refresh();
        break;
      case 1: // In-house
        ref.read(inHouseProvider.notifier).refresh();
        break;
      case 2: // Departures
        ref.read(departuresProvider.notifier).refresh();
        break;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showBookingDetail(Booking booking) {
    showDialog(
      context: context,
      builder: (context) => BookingDetailDialog(booking: booking),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy (EEEE)', 'vi_VN');
    final isToday =
        _selectedDate.year == DateTime.now().year &&
        _selectedDate.month == DateTime.now().month &&
        _selectedDate.day == DateTime.now().day;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(BookingManagementConfig.title),
            Text(
              BookingManagementConfig.subtitle,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          // Previous day button
          IconButton(
            icon: const Icon(Icons.chevron_left),
            tooltip: 'Ngày trước',
            onPressed: _previousDay,
          ),
          // Date picker
          InkWell(
            onTap: _selectDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    dateFormat.format(_selectedDate),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (isToday)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Hôm nay',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
          // Next day button
          IconButton(
            icon: const Icon(Icons.chevron_right),
            tooltip: 'Ngày sau',
            onPressed: _nextDay,
          ),
          const SizedBox(width: 8),
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
            onPressed: _refreshCurrentTab,
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: BookingManagementConfig.tabArrivals),
            Tab(text: BookingManagementConfig.tabInHouse),
            Tab(text: BookingManagementConfig.tabDepartures),
            Tab(text: BookingManagementConfig.tabSearch),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildArrivalsTab(),
          _buildInHouseTab(),
          _buildDeparturesTab(),
          _buildSearchTab(),
        ],
      ),
    );
  }

  Widget _buildArrivalsTab() {
    final arrivalsAsync = ref.watch(arrivalsProvider);

    return arrivalsAsync.when(
      data: (bookings) {
        // Filter bookings for selected date
        final filteredBookings = bookings.where((booking) {
          return booking.checkinDate.year == _selectedDate.year &&
              booking.checkinDate.month == _selectedDate.month &&
              booking.checkinDate.day == _selectedDate.day;
        }).toList();

        return filteredBookings.isEmpty
            ? const Center(child: Text(BookingManagementConfig.msgNoArrivals))
            : _buildBookingDataTable(filteredBookings);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Lỗi: $error')),
    );
  }

  Widget _buildInHouseTab() {
    final inHouseAsync = ref.watch(inHouseProvider);

    return inHouseAsync.when(
      data: (bookings) {
        // Filter bookings that are in-house on selected date
        final filteredBookings = bookings.where((booking) {
          return (booking.checkinDate.isBefore(_selectedDate) ||
                  booking.checkinDate.isAtSameMomentAs(_selectedDate)) &&
              (booking.checkoutDate.isAfter(_selectedDate) ||
                  booking.checkoutDate.isAtSameMomentAs(_selectedDate));
        }).toList();

        return filteredBookings.isEmpty
            ? const Center(child: Text(BookingManagementConfig.msgNoInHouse))
            : _buildBookingDataTable(filteredBookings);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Lỗi: $error')),
    );
  }

  Widget _buildDeparturesTab() {
    final departuresAsync = ref.watch(departuresProvider);

    return departuresAsync.when(
      data: (bookings) {
        // Filter bookings for selected date
        final filteredBookings = bookings.where((booking) {
          return booking.checkoutDate.year == _selectedDate.year &&
              booking.checkoutDate.month == _selectedDate.month &&
              booking.checkoutDate.day == _selectedDate.day;
        }).toList();

        return filteredBookings.isEmpty
            ? const Center(child: Text(BookingManagementConfig.msgNoDepartures))
            : _buildBookingDataTable(filteredBookings);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Lỗi: $error')),
    );
  }

  Widget _buildSearchTab() {
    final searchResultsAsync = ref.watch(searchBookingsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: BookingManagementConfig.msgSearchPlaceholder,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      ref.read(searchBookingsProvider.notifier).search(value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () {
                  if (_searchController.text.trim().isNotEmpty) {
                    ref
                        .read(searchBookingsProvider.notifier)
                        .search(_searchController.text);
                  }
                },
                icon: const Icon(Icons.search),
                label: const Text(BookingManagementConfig.btnSearch),
              ),
            ],
          ),
        ),
        Expanded(
          child: searchResultsAsync.when(
            data: (bookings) => bookings.isEmpty
                ? const Center(
                    child: Text(BookingManagementConfig.msgNoSearchResults),
                  )
                : _buildBookingDataTable(bookings),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Lỗi: $error')),
          ),
        ),
      ],
    );
  }

  Widget _buildBookingDataTable(List<Booking> bookings) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
      decimalDigits: 0,
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: DataTable(
          columnSpacing: 20,
          headingRowColor: WidgetStateProperty.all(Colors.grey[200]),
          columns: const [
            DataColumn(label: Text(BookingManagementConfig.colBookingCode)),
            DataColumn(label: Text(BookingManagementConfig.colHotel)),
            DataColumn(label: Text(BookingManagementConfig.colRoomType)),
            DataColumn(label: Text(BookingManagementConfig.colRatePlan)),
            DataColumn(label: Text(BookingManagementConfig.colQty)),
            DataColumn(label: Text(BookingManagementConfig.colState)),
            DataColumn(label: Text(BookingManagementConfig.colCheckin)),
            DataColumn(label: Text(BookingManagementConfig.colCheckout)),
            DataColumn(label: Text(BookingManagementConfig.colNights)),
            DataColumn(
              label: Text(BookingManagementConfig.colTotalPrice),
              numeric: true,
            ),
            DataColumn(label: Text(BookingManagementConfig.colActions)),
          ],
          rows: bookings.map((booking) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    booking.code,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(Text(booking.hotelName ?? '-')),
                DataCell(Text(booking.roomTypeName ?? '-')),
                DataCell(Text(booking.ratePlanName ?? '-')),
                DataCell(Text(booking.qty?.toString() ?? '1')),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStateColor(booking.state).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      booking.stateLabel,
                      style: TextStyle(
                        color: _getStateColor(booking.state),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                DataCell(Text(dateFormat.format(booking.checkinDate))),
                DataCell(Text(dateFormat.format(booking.checkoutDate))),
                DataCell(Text('${booking.nights}')),
                DataCell(
                  Text(
                    currencyFormat.format(booking.totalPrice),
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.visibility, size: 20),
                    tooltip: BookingManagementConfig.btnViewDetails,
                    onPressed: () => _showBookingDetail(booking),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _getStateColor(String state) {
    switch (state) {
      case 'RESERVED':
        return Colors.blue;
      case 'CHECKED_IN':
        return Colors.green;
      case 'CHECKED_OUT':
        return Colors.grey;
      case 'CANCELLED':
        return Colors.red;
      case 'CONFIRMED':
        return Colors.teal;
      case 'PENDING':
        return Colors.orange;
      default:
        return Colors.black;
    }
  }
}
