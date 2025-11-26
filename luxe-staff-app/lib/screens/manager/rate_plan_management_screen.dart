import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/config/rate_plan_management_config.dart';
import 'package:ho_su_connect/models/rate_plan.dart';
import 'package:ho_su_connect/providers/rate_plan_providers.dart';
import 'package:ho_su_connect/widgets/rate_plan_detail_dialog.dart';
import 'package:ho_su_connect/widgets/rate_plan_form_dialog.dart';
import 'package:ho_su_connect/widgets/confirm_delete_dialog.dart';

class RatePlanManagementScreen extends ConsumerStatefulWidget {
  final int hotelId;

  const RatePlanManagementScreen({super.key, required this.hotelId});

  @override
  ConsumerState<RatePlanManagementScreen> createState() =>
      _RatePlanManagementScreenState();
}

class _RatePlanManagementScreenState
    extends ConsumerState<RatePlanManagementScreen> {
  late TextEditingController _searchCtl;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchCtl = TextEditingController();
    Future.microtask(
      () => ref.read(ratePlansProvider.notifier).setHotelId(widget.hotelId),
    );
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  List<RatePlan> _filterRatePlans(List<RatePlan> plans) {
    if (_searchQuery.isEmpty) return plans;
    final query = _searchQuery.toLowerCase();
    return plans
        .where(
          (rp) =>
              rp.code.toLowerCase().contains(query) ||
              rp.name.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final ratePlansAsync = ref.watch(ratePlansProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildTopBar(),
          _buildSearchBar(),
          Expanded(
            child: ratePlansAsync.when(
              data: (plans) {
                final filtered = _filterRatePlans(plans);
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
          padding: const EdgeInsets.all(
            16,
          ), // match RoomManagementConfig.cardPadding
          child: Row(
            children: [
              const Icon(Icons.receipt_long, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  RatePlanManagementConfig.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => ref.read(ratePlansProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text(RatePlanManagementConfig.btnRefresh),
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
                label: const Text(RatePlanManagementConfig.btnCreate),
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
          hintText: 'Tìm kiếm theo mã hoặc tên gói...',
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
        mainAxisSize: MainAxisSize.max,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Không có Rate Plan nào',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Nhấn "Tạo mới" để thêm Rate Plan đầu tiên',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(List<RatePlan> plans) {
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
                label: SizedBox(
                  width: 80,
                  child: Text(
                    RatePlanManagementConfig.colCode,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              DataColumn(
                label: SizedBox(
                  width: 150,
                  child: Text(
                    RatePlanManagementConfig.colName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  RatePlanManagementConfig.colPolicy,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              DataColumn(
                label: SizedBox(
                  width: 120,
                  child: Text(
                    RatePlanManagementConfig.colActions,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
            rows: List.generate(
              plans.length,
              (index) => _buildTableRow(plans[index], index.isEven),
            ),
          ),
        ),
      ),
    );
  }

  DataRow _buildTableRow(RatePlan plan, bool isAlternate) {
    final backgroundColor = isAlternate ? Colors.white : Colors.grey[50];
    final policies = plan.policyJson?.entries.toList() ?? [];

    return DataRow(
      color: WidgetStateProperty.all(backgroundColor),
      onSelectChanged: (_) => _showDetail(plan),
      cells: [
        DataCell(
          SizedBox(
            width: 80,
            child: Text(
              plan.code,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(
          SizedBox(
            width: 150,
            child: Text(
              plan.name,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ),
        DataCell(
          policies.isEmpty
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Không có chính sách',
                    style: TextStyle(color: Colors.grey[400], fontSize: 13),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: policies
                        .map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                border: Border.all(
                                  color: Colors.blue[200]!,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 60,
                                    child: Text(
                                      e.key,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                        color: Colors.black87,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      e.value.toString(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[700],
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
        ),
        DataCell(
          SizedBox(
            width: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Tooltip(
                  message: 'Xem chi tiết',
                  child: IconButton(
                    icon: Icon(Icons.visibility, color: Colors.blue[600]),
                    onPressed: () => _showDetail(plan),
                    iconSize: 18,
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                  ),
                ),
                Tooltip(
                  message: 'Chỉnh sửa',
                  child: IconButton(
                    icon: Icon(Icons.edit, color: Colors.orange[600]),
                    onPressed: () => _showEdit(plan),
                    iconSize: 18,
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                  ),
                ),
                Tooltip(
                  message: 'Xóa',
                  child: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red[600]),
                    onPressed: () => _confirmDelete(plan),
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
    showDialog(
      context: context,
      builder: (_) => RatePlanFormDialog(
        onSave: (rp) async {
          await ref.read(ratePlansProvider.notifier).addRatePlan(rp);
        },
      ),
    );
  }

  void _showEdit(RatePlan rp) {
    showDialog(
      context: context,
      builder: (_) => RatePlanFormDialog(
        ratePlan: rp,
        onSave: (updated) async {
          await ref
              .read(ratePlansProvider.notifier)
              .updateRatePlan(rp.id, updated);
        },
      ),
    );
  }

  void _showDetail(RatePlan rp) {
    showDialog(
      context: context,
      builder: (_) => RatePlanDetailDialog(ratePlan: rp),
    );
  }

  void _confirmDelete(RatePlan rp) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => ConfirmDeleteDialog(
        title: 'Xác nhận xóa',
        content: 'Bạn có chắc muốn xóa rate plan "${rp.name}"?',
        onCancel: () => Navigator.of(dialogContext).pop(),
        onConfirm: () async {
          await ref.read(ratePlansProvider.notifier).deleteRatePlan(rp.id);
          if (mounted) Navigator.of(dialogContext).pop();
        },
      ),
    );
  }
}
