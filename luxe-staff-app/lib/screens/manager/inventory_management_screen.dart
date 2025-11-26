import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/config/inventory_management_config.dart';
import 'package:ho_su_connect/models/inventory.dart';
import 'package:ho_su_connect/providers/inventory_providers.dart';
import 'package:ho_su_connect/providers/room_type_providers.dart';
import 'package:ho_su_connect/widgets/inventory_form_dialog.dart';
import 'package:intl/intl.dart';

class InventoryManagementScreen extends ConsumerStatefulWidget {
  final int hotelId;

  const InventoryManagementScreen({super.key, required this.hotelId});

  @override
  ConsumerState<InventoryManagementScreen> createState() =>
      _InventoryManagementScreenState();
}

class _InventoryManagementScreenState
    extends ConsumerState<InventoryManagementScreen> {
  final _searchCtl = TextEditingController();
  String _searchQuery = '';
  bool _useCompactView = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(inventoriesProvider.notifier).setHotelId(widget.hotelId);
      ref.read(roomTypesProvider.notifier).setHotelId(widget.hotelId);
    });
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  List<Inventory> _filterInventories(List<Inventory> inventories) {
    if (_searchQuery.isEmpty) return inventories;

    return inventories.where((inv) {
      final query = _searchQuery.toLowerCase();
      final roomTypeName = inv.roomTypeName.toLowerCase();
      final dateStr = DateFormat('dd/MM/yyyy').format(inv.date);

      return roomTypeName.contains(query) || dateStr.contains(query);
    }).toList();
  }

  /// Group inventories by date
  Map<DateTime, List<Inventory>> _groupByDate(List<Inventory> inventories) {
    final grouped = <DateTime, List<Inventory>>{};
    for (final inv in inventories) {
      final dateOnly = DateTime(inv.date.year, inv.date.month, inv.date.day);
      grouped.putIfAbsent(dateOnly, () => []).add(inv);
    }
    // Sort by date descending (newest first)
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (var date in sortedKeys) date: grouped[date]!};
  }

  @override
  Widget build(BuildContext context) {
    final inventoriesAsync = ref.watch(inventoriesProvider);

    return Scaffold(
      body: Column(
        children: [
          _buildTopBar(),
          const SizedBox(height: 16),
          _buildSearchBar(),
          const SizedBox(height: 16),
          Expanded(
            child: inventoriesAsync.when(
              data: (inventories) {
                final filtered = _filterInventories(inventories);
                if (filtered.isEmpty) {
                  return _buildEmptyState();
                }
                return _useCompactView
                    ? _buildCompactListView(filtered)
                    : _buildTable(filtered);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Lỗi: $error')),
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
              const Icon(Icons.inventory_2, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  InventoryManagementConfig.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // Toggle view button
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.table_chart, size: 18),
                    label: Text('Bảng'),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.list, size: 18),
                    label: Text('Danh sách'),
                  ),
                ],
                selected: {_useCompactView},
                onSelectionChanged: (Set<bool> newSelection) {
                  setState(() {
                    _useCompactView = newSelection.first;
                  });
                },
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  ref.read(inventoriesProvider.notifier).refresh();
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text(InventoryManagementConfig.btnRefresh),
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
                icon: const Icon(Icons.add, size: 18),
                label: const Text(InventoryManagementConfig.btnCreate),
                onPressed: _showCreateDialog,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _searchCtl,
        decoration: InputDecoration(
          hintText: InventoryManagementConfig.searchHint,
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
      ),
    );
  }

  /// Build compact list view grouped by date
  Widget _buildCompactListView(List<Inventory> inventories) {
    final grouped = _groupByDate(inventories);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            ...grouped.entries.map((entry) {
              final date = entry.key;
              final items = entry.value;
              final dateStr = DateFormat(
                'EEEE, dd/MM/yyyy',
                'vi_VN',
              ).format(date);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date header
                  Container(
                    margin: const EdgeInsets.only(top: 16, bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.blue[200]!, width: 1),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: Colors.blue[700],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          dateStr,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[700],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue[600],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${items.length} phòng',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Items for this date
                  ...items.map((inv) => _buildCompactCard(inv)),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  /// Build individual inventory card for compact view
  Widget _buildCompactCard(Inventory inv) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Room type name
          Text(
            inv.roomTypeName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          // Stats row
          Row(
            children: [
              // Allotment
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tổng số',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      inv.allotment.toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
              // Available
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Còn trống',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      inv.available.toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              // Booked
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Đã đặt',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      inv.booked.toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showEditDialog(inv),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Sửa'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _handleDelete(inv),
                icon: const Icon(Icons.delete, size: 16),
                label: const Text('Xóa'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  side: BorderSide(color: Colors.red[300]!),
                  foregroundColor: Colors.red,
                ),
              ),
            ],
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
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            InventoryManagementConfig.msgNoData,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(List<Inventory> inventories) {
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
                  InventoryManagementConfig.colRoomType,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  InventoryManagementConfig.colDate,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              DataColumn(
                label: SizedBox(
                  width: 60,
                  child: Text(
                    InventoryManagementConfig.colAllotment,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              DataColumn(
                label: SizedBox(
                  width: 60,
                  child: Text(
                    InventoryManagementConfig.colAvailable,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              DataColumn(
                label: SizedBox(
                  width: 60,
                  child: Text(
                    InventoryManagementConfig.colBooked,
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
                    InventoryManagementConfig.colActions,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
            rows: List.generate(
              inventories.length,
              (index) => _buildTableRow(inventories[index], index % 2 == 0),
            ),
          ),
        ),
      ),
    );
  }

  DataRow _buildTableRow(Inventory inventory, bool isAlternate) {
    final backgroundColor = isAlternate ? Colors.white : Colors.grey[50];

    return DataRow(
      color: WidgetStateProperty.all(backgroundColor),
      cells: [
        DataCell(
          Text(
            inventory.roomTypeName,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DataCell(
          Text(
            DateFormat('dd/MM/yyyy').format(inventory.date),
            style: const TextStyle(fontSize: 13),
          ),
        ),
        DataCell(
          Text(
            inventory.allotment.toString(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.blue,
            ),
          ),
        ),
        DataCell(
          Text(
            inventory.available.toString(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.green,
            ),
          ),
        ),
        DataCell(
          Text(
            inventory.booked.toString(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.orange,
            ),
          ),
        ),
        DataCell(
          Row(
            children: [
              Tooltip(
                message: InventoryManagementConfig.btnEdit,
                child: IconButton(
                  icon: Icon(Icons.edit, color: Colors.orange[600]),
                  onPressed: () => _showEditDialog(inventory),
                  iconSize: 18,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                ),
              ),
              Tooltip(
                message: InventoryManagementConfig.btnDelete,
                child: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red[600]),
                  onPressed: () => _handleDelete(inventory),
                  iconSize: 18,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showCreateDialog() {
    _showInventoryFormDialog();
  }

  void _showEditDialog(Inventory inventory) {
    _showInventoryFormDialog(inventory: inventory);
  }

  Future<void> _showInventoryFormDialog({Inventory? inventory}) async {
    final roomTypesAsync = ref.read(roomTypesProvider);

    final roomTypes = roomTypesAsync.whenOrNull(data: (data) => data) ?? [];

    if (roomTypes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Không có loại phòng nào. Vui lòng tạo loại phòng trước.',
            ),
          ),
        );
      }
      return;
    }

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => InventoryFormDialog(
        hotelId: widget.hotelId,
        inventory: inventory,
        roomTypes: roomTypes,
        onSave: (newInventory) async {
          if (inventory == null) {
            await ref
                .read(inventoriesProvider.notifier)
                .addInventory(newInventory);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(InventoryManagementConfig.msgCreateSuccess),
                ),
              );
            }
          } else {
            await ref
                .read(inventoriesProvider.notifier)
                .updateInventory(inventory.id, newInventory);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(InventoryManagementConfig.msgUpdateSuccess),
                ),
              );
            }
          }
        },
      ),
    );
  }

  Future<void> _handleDelete(Inventory inventory) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc muốn xóa inventory của "${inventory.roomTypeName}" '
          'vào ${DateFormat('dd/MM/yyyy').format(inventory.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(InventoryManagementConfig.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              InventoryManagementConfig.btnDelete,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref
            .read(inventoriesProvider.notifier)
            .deleteInventory(inventory.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(InventoryManagementConfig.msgDeleteSuccess),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Lỗi khi xóa: $e')));
        }
      }
    }
  }
}
