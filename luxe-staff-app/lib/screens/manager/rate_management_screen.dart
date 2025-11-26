import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/config/rate_management_config.dart';
import 'package:ho_su_connect/models/rate.dart';
import 'package:ho_su_connect/providers/rate_providers.dart';
import 'package:ho_su_connect/providers/room_type_providers.dart';
import 'package:ho_su_connect/providers/rate_plan_providers.dart';
import 'package:ho_su_connect/widgets/rate_form_dialog.dart';
import 'package:ho_su_connect/widgets/confirm_delete_dialog.dart';

class RateManagementScreen extends ConsumerStatefulWidget {
  final int hotelId;

  const RateManagementScreen({super.key, required this.hotelId});

  @override
  ConsumerState<RateManagementScreen> createState() =>
      _RateManagementScreenState();
}

class _RateManagementScreenState extends ConsumerState<RateManagementScreen> {
  late TextEditingController _searchCtl;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchCtl = TextEditingController();
    Future.microtask(
      () => ref.read(ratesProvider.notifier).setHotelId(widget.hotelId),
    );
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  List<Rate> _filterRates(List<Rate> rates) {
    if (_searchQuery.isEmpty) return rates;
    final query = _searchQuery.toLowerCase();
    return rates
        .where(
          (rate) =>
              rate.roomTypeName.toLowerCase().contains(query) ||
              rate.ratePlanName.toLowerCase().contains(query) ||
              rate.date.toString().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final ratesAsync = ref.watch(ratesProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildTopBar(),
          _buildSearchBar(),
          Expanded(
            child: ratesAsync.when(
              data: (rates) {
                final filtered = _filterRates(rates);
                return filtered.isEmpty
                    ? _buildEmptyState()
                    : _buildTable(filtered);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Lỗi: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.attach_money, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  RateManagementConfig.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => ref.read(ratesProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text(RateManagementConfig.btnRefresh),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _showCreateDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text(RateManagementConfig.btnCreate),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      color: Colors.white,
      child: TextField(
        controller: _searchCtl,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Tìm kiếm theo loại phòng, gói giá, ngày...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtl.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Không có Rate nào',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Nhấn "Tạo mới" để thêm Rate đầu tiên',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(List<Rate> rates) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: constraints.maxWidth,
          child: DataTable(
            showCheckboxColumn: false,
            headingRowColor: WidgetStateProperty.all(Colors.grey[100]),
            headingRowHeight: 48,
            dataRowMinHeight: kMinInteractiveDimension,
            dataRowMaxHeight: double.infinity,
            columnSpacing: 16,
            horizontalMargin: 16,
            columns: [
              DataColumn(
                label: Text(
                  RateManagementConfig.colRoomType,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  RateManagementConfig.colRatePlan,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              DataColumn(
                label: SizedBox(
                  width: 50,
                  child: Text(
                    RateManagementConfig.colDate,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              DataColumn(
                label: SizedBox(
                  width: 50,
                  child: Text(
                    RateManagementConfig.colPrice,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              DataColumn(
                label: SizedBox(
                  width: 50,
                  child: Text(
                    RateManagementConfig.colCurrency,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              DataColumn(
                label: SizedBox(
                  width: 100,
                  child: Text(
                    RateManagementConfig.colActions,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
            rows: List.generate(
              rates.length,
              (index) => _buildTableRow(rates[index], index.isEven),
            ),
          ),
        ),
      ),
    );
  }

  DataRow _buildTableRow(Rate rate, bool isAlternate) {
    final backgroundColor = isAlternate ? Colors.white : Colors.grey[50];

    return DataRow(
      color: WidgetStateProperty.all(backgroundColor),
      cells: [
        DataCell(
          Text(
            rate.roomTypeName,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DataCell(
          Text(
            rate.ratePlanName,
            style: const TextStyle(fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DataCell(
          SizedBox(
            width: 90,
            child: Text(
              '${rate.date.day}/${rate.date.month}/${rate.date.year}',
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(
          SizedBox(
            width: 90,
            child: Text(
              rate.price.toStringAsFixed(0),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(
          SizedBox(
            width: 70,
            child: Text(
              rate.currency,
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(
          SizedBox(
            width: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Tooltip(
                  message: 'Chỉnh sửa',
                  child: IconButton(
                    icon: Icon(Icons.edit, color: Colors.orange[600]),
                    onPressed: () => _showEditDialog(rate),
                    iconSize: 18,
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                  ),
                ),
                Tooltip(
                  message: 'Xóa',
                  child: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red[600]),
                    onPressed: () {
                      showDialog(
                        context: context,
                        barrierDismissible: true,
                        builder: (dialogContext) => ConfirmDeleteDialog(
                          title: 'Xác nhận xóa',
                          content:
                              'Bạn có chắc muốn xóa rate của "${rate.roomTypeName}" vào ${rate.date.day}/${rate.date.month}/${rate.date.year}?',
                          onCancel: () => Navigator.of(dialogContext).pop(),
                          onConfirm: () async {
                            await ref
                                .read(ratesProvider.notifier)
                                .deleteRate(rate.id);
                            if (mounted) Navigator.of(dialogContext).pop();
                          },
                        ),
                      );
                    },
                    iconSize: 18,
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showCreateDialog() {
    _showRateFormDialog();
  }

  void _showEditDialog(Rate rate) {
    _showRateFormDialog(rate: rate);
  }

  Future<void> _showRateFormDialog({Rate? rate}) async {
    // Fetch room types and rate plans
    final roomTypesAsync = ref.read(roomTypesProvider);
    final ratePlansAsync = ref.read(ratePlansProvider);

    // Ensure we have data
    if (!mounted) return;

    roomTypesAsync.whenData((roomTypes) {
      ratePlansAsync.whenData((ratePlans) {
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (ctx) => RateFormDialog(
            hotelId: widget.hotelId,
            rate: rate,
            roomTypes: roomTypes,
            ratePlans: ratePlans,
            onSave: (newRate) async {
              if (rate == null) {
                await ref.read(ratesProvider.notifier).addRate(newRate);
              } else {
                await ref
                    .read(ratesProvider.notifier)
                    .updateRate(rate.id, newRate);
              }
            },
          ),
        );
      });
    });
  }
}
