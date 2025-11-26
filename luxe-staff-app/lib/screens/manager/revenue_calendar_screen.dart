import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ho_su_connect/config/revenue_management_config.dart';
import 'package:ho_su_connect/models/revenue_calendar_day.dart';
import 'package:ho_su_connect/models/revenue_room_data.dart';
import 'package:ho_su_connect/providers/revenue_providers.dart';

class RevenueCalendarScreen extends ConsumerStatefulWidget {
  final int hotelId;

  const RevenueCalendarScreen({super.key, required this.hotelId});

  @override
  ConsumerState<RevenueCalendarScreen> createState() =>
      _RevenueCalendarScreenState();
}

class _RevenueCalendarScreenState extends ConsumerState<RevenueCalendarScreen> {
  DateTime? _startDate;
  DateTime? _endDate;

  // Synchronized scroll controllers
  final ScrollController _revVertBodyCtrl = ScrollController();
  final ScrollController _revVertLeftCtrl = ScrollController();
  final ScrollController _revHorizBodyCtrl = ScrollController();
  final ScrollController _revHorizHeaderCtrl = ScrollController();

  bool _isSyncingVert = false;
  bool _isSyncingHoriz = false;

  @override
  void initState() {
    super.initState();
    // Initialize Vietnamese locale for day names
    Intl.defaultLocale = 'vi';
    initializeDateFormatting('vi');
    _initializeDates();

    // Sync vertical: drive left column from body
    _revVertBodyCtrl.addListener(() {
      if (_isSyncingVert) return;
      if (_revVertLeftCtrl.hasClients &&
          _revVertLeftCtrl.offset != _revVertBodyCtrl.offset) {
        _isSyncingVert = true;
        _revVertLeftCtrl.jumpTo(_revVertBodyCtrl.offset);
        _isSyncingVert = false;
      }
    });
    // Also mirror if user somehow scrolls the left column (e.g., via keyboard)
    _revVertLeftCtrl.addListener(() {
      if (_isSyncingVert) return;
      if (_revVertBodyCtrl.hasClients &&
          _revVertBodyCtrl.offset != _revVertLeftCtrl.offset) {
        _isSyncingVert = true;
        _revVertBodyCtrl.jumpTo(_revVertLeftCtrl.offset);
        _isSyncingVert = false;
      }
    });

    // Sync horizontal: drive top header from body
    _revHorizBodyCtrl.addListener(() {
      if (_isSyncingHoriz) return;
      if (_revHorizHeaderCtrl.hasClients &&
          _revHorizHeaderCtrl.offset != _revHorizBodyCtrl.offset) {
        _isSyncingHoriz = true;
        _revHorizHeaderCtrl.jumpTo(_revHorizBodyCtrl.offset);
        _isSyncingHoriz = false;
      }
    });
    // Mirror header -> body (in case header receives trackpad/keyboard scrolls on some platforms)
    _revHorizHeaderCtrl.addListener(() {
      if (_isSyncingHoriz) return;
      if (_revHorizBodyCtrl.hasClients &&
          _revHorizBodyCtrl.offset != _revHorizHeaderCtrl.offset) {
        _isSyncingHoriz = true;
        _revHorizBodyCtrl.jumpTo(_revHorizHeaderCtrl.offset);
        _isSyncingHoriz = false;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRevenueData();
    });
  }

  @override
  void dispose() {
    _revVertBodyCtrl.dispose();
    _revVertLeftCtrl.dispose();
    _revHorizBodyCtrl.dispose();
    _revHorizHeaderCtrl.dispose();
    super.dispose();
  }

  void _initializeDates() {
    // Default to current week
    final now = DateTime.now();
    _startDate = now.subtract(Duration(days: now.weekday - 1));
    _endDate = _startDate!.add(const Duration(days: 6));
  }

  Future<void> _loadRevenueData() async {
    if (_startDate == null || _endDate == null) return;

    final startDateStr = DateFormat('yyyy-MM-dd').format(_startDate!);
    final endDateStr = DateFormat('yyyy-MM-dd').format(_endDate!);

    await ref
        .read(revenueCalendarProvider.notifier)
        .loadCalendar(widget.hotelId, startDateStr, endDateStr);
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
      builder: (ctx, child) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.of(ctx).size.height * 0.9,
          ),
          child: Material(
            color: Colors.white,
            elevation: 12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadRevenueData();
    }
  }

  // Hotel selector is provided by a reusable widget `HotelSelector`.

  @override
  Widget build(BuildContext context) {
    final revenueAsync = ref.watch(revenueCalendarProvider);

    return Column(
      children: [
        _buildTopBar(),
        const Divider(height: 1),
        Expanded(
          child: revenueAsync.when(
            data: (calendar) {
              if (calendar.isEmpty) {
                return _buildEmptyState();
              }
              return _buildRevenueTable(calendar);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Lỗi: $error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadRevenueData,
                    child: const Text(RevenueManagementConfig.btnRefresh),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.calendar_month, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              RevenueManagementConfig.title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: _selectDateRange,
            icon: const Icon(Icons.date_range, size: 18),
            label: Text(
              _startDate != null && _endDate != null
                  ? '${DateFormat('dd/MM/yyyy').format(_startDate!)} - ${DateFormat('dd/MM/yyyy').format(_endDate!)}'
                  : RevenueManagementConfig.btnSelectDates,
            ),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _loadRevenueData,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text(RevenueManagementConfig.btnRefresh),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_month_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            RevenueManagementConfig.msgNoData,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.date_range),
            label: const Text(RevenueManagementConfig.btnSelectDates),
            onPressed: _selectDateRange,
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueTable(List<RevenueCalendarDay> calendar) {
    // Get all unique room types
    final Set<int> roomTypeIds = {};
    final Map<int, String> roomTypeNames = {};

    for (final day in calendar) {
      for (final room in day.rooms) {
        roomTypeIds.add(room.roomTypeId);
        roomTypeNames[room.roomTypeId] = room.roomTypeName;
      }
    }

    final sortedRoomTypeIds = roomTypeIds.toList()..sort();

    const double headerHeight = 56;
    const double dateColWidth = 100;
    const double roomColWidth = 200;
    const double horizontalMargin = 0;

    final ScrollController horizontalCtrl = _revHorizBodyCtrl;
    final ScrollController verticalCtrl = _revVertBodyCtrl;

    Widget buildHeaderRight() {
      return Material(
        elevation: 1,
        child: Container(
          height: headerHeight,
          padding: const EdgeInsets.symmetric(horizontal: horizontalMargin),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            border: Border(
              bottom: BorderSide(
                color: Colors.grey[400]!,
                width: 2,
              ), // bold horizontal divider
            ),
          ),
          child: Row(
            children: [
              ...sortedRoomTypeIds.map(
                (roomTypeId) => Container(
                  width: roomColWidth,
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(
                        color: Colors.grey[300]!,
                        width: 1,
                      ), // column separator
                    ),
                  ),
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      roomTypeNames[roomTypeId] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildHeaderLeft() {
      return Material(
        elevation: 1,
        child: Container(
          height: headerHeight,
          width: dateColWidth,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            border: Border(
              bottom: BorderSide(
                color: Colors.grey[400]!,
                width: 2,
              ), // bold horizontal divider
              right: BorderSide(
                color: Colors.grey[400]!,
                width: 2,
              ), // bold vertical divider between left and right
            ),
          ),
          child: const Text(
            RevenueManagementConfig.colDate,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    Widget buildBodyRight() {
      return SingleChildScrollView(
        controller: verticalCtrl,
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          controller: horizontalCtrl,
          scrollDirection: Axis.horizontal,
          child: Padding(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const SizedBox(height: headerHeight),
                ...calendar.map((day) {
                  return Container(
                    padding: EdgeInsets.zero,
                    height: 80,
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[200]!),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ...sortedRoomTypeIds.map((roomTypeId) {
                          final roomData = day.rooms.firstWhere(
                            (r) => r.roomTypeId == roomTypeId,
                            orElse: () => RevenueRoomData(
                              roomTypeId: roomTypeId,
                              roomTypeName: roomTypeNames[roomTypeId] ?? '',
                            ),
                          );
                          return Container(
                            width: roomColWidth,
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(
                                  color: Colors.grey[300]!,
                                  width: 1,
                                ), // column separator
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: _buildRoomDataCell(day.date, roomData),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildBodyLeft() {
      return ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          controller: _revVertLeftCtrl,
          physics: const NeverScrollableScrollPhysics(),
          scrollDirection: Axis.vertical,
          child: Column(
            children: [
              const SizedBox(height: headerHeight),
              ...calendar.map((day) {
                return Container(
                  height: 80,
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      right: BorderSide(
                        color: Colors.grey[400]!,
                        width: 2,
                      ), // bold vertical divider between left and right
                      bottom: BorderSide(color: Colors.grey[200]!),
                    ),
                  ),
                  child: SizedBox(
                    width: dateColWidth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        DateFormat('dd/MM/yyyy\nEEE', 'vi').format(day.date),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: Alignment.topLeft,
        child: Stack(
          children: [
            // Scrollable right-side body (rooms)
            Padding(
              padding: EdgeInsets.only(left: dateColWidth, right: 0),
              child: buildBodyRight(),
            ),
            // Pinned left-side dates column
            Positioned.fill(
              left: 0,
              right: null,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(width: dateColWidth, child: buildBodyLeft()),
              ),
            ),
            // Sticky header right (room names)
            Positioned(
              top: 0,
              left: dateColWidth,
              right: 0,
              child: SingleChildScrollView(
                controller: _revHorizHeaderCtrl,
                physics: const NeverScrollableScrollPhysics(),
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: roomColWidth * sortedRoomTypeIds.length,
                  child: buildHeaderRight(),
                ),
              ),
            ),
            // Sticky header left (date title)
            Positioned(
              top: 0,
              left: 0,
              child: SizedBox(width: dateColWidth, child: buildHeaderLeft()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomDataCell(DateTime date, RevenueRoomData roomData) {
    return Container(
      width: 200,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (roomData.rate != null)
            Text(
              'Giá: ${NumberFormat.decimalPattern('vi').format(roomData.rate)} ${roomData.currency ?? 'VND'}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.green[700],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          if (roomData.inventory != null)
            Text(
              'Tồn kho: ${roomData.inventory}',
              style: TextStyle(fontSize: 11, color: Colors.grey[800]),
            ),
          if (roomData.available != null)
            Text(
              'Có sẵn: ${roomData.available}',
              style: TextStyle(fontSize: 11, color: Colors.grey[800]),
            ),
          if (roomData.booked != null)
            Text(
              'Đã đặt: ${roomData.booked}',
              style: TextStyle(fontSize: 11, color: Colors.grey[800]),
            ),
          if (roomData.minLos != null)
            Text(
              'Lưu trú tối thiểu: ${roomData.minLos}',
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          if (roomData.maxLos != null)
            Text(
              'Lưu trú tối đa: ${roomData.maxLos}',
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          if (roomData.cta == true)
            Text(
              'Chặn đến (CTA)',
              style: TextStyle(fontSize: 10, color: Colors.orange[900]),
            ),
          if (roomData.ctd == true)
            Text(
              'Chặn đi (CTD)',
              style: TextStyle(fontSize: 10, color: Colors.purple[900]),
            ),
        ],
      ),
    );
  }
}
