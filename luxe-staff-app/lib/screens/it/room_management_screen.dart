// ============================================
// HO_SU_CONNECT - Room Management Screen
// ============================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/config/room_management_config.dart';
import 'package:ho_su_connect/models/room.dart';
import 'package:ho_su_connect/models/room_type.dart';
import 'package:ho_su_connect/providers/room_providers.dart';
import 'package:ho_su_connect/providers/room_type_providers.dart';
import 'package:ho_su_connect/widgets/room_detail_dialog.dart';
import 'package:ho_su_connect/widgets/room_form_dialog.dart';
import 'package:ho_su_connect/providers/hotel_providers.dart';

/// Screen quản lý phòng
class RoomManagementScreen extends ConsumerStatefulWidget {
  final int hotelId;

  const RoomManagementScreen({super.key, required this.hotelId});

  @override
  ConsumerState<RoomManagementScreen> createState() =>
      _RoomManagementScreenState();
}

class _RoomManagementScreenState extends ConsumerState<RoomManagementScreen> {
  final TextEditingController _searchCtl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    // Khởi tạo providers với hotelId
    Future.microtask(() async {
      await ref.read(roomsProvider.notifier).initialize(widget.hotelId);
      await ref.read(roomTypesProvider.notifier).initialize(widget.hotelId);
    });
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Responsive helpers no longer needed for table layout

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text(RoomManagementConfig.appTitle),
      //   elevation: 0,
      //   backgroundColor: Colors.white,
      //   foregroundColor: Colors.black,
      //   centerTitle: true,
      // ),
      body: Column(
        children: [
          // Header with refresh & create - synced with RoomType header style
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                bottom: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.meeting_room, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Quản lý phòng',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => ref.read(roomsProvider.notifier).refresh(),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Làm mới'),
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
                  onPressed: () => _showCreateDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(RoomManagementConfig.btnCreate),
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
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtl,
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
              decoration: InputDecoration(
                hintText: 'Tìm theo số phòng, loại phòng, mã vào...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),

          // Room list
          Expanded(
            child: ref
                .watch(roomsProvider)
                .when(
                  data: (rooms) => _buildRoomTable(context, rooms),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(RoomManagementConfig.msgErrorLoadRooms),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => ref.refresh(roomsProvider),
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                ),
          ),
        ],
      ),
    );
  }

  /// Build room table view
  Widget _buildRoomTable(BuildContext context, List<Room> rooms) {
    final filtered = _searchQuery.isEmpty
        ? rooms
        : rooms.where((r) {
            final q = _searchQuery.toLowerCase();
            return r.number.toLowerCase().contains(q) ||
                r.roomTypeName.toLowerCase().contains(q) ||
                (r.entryCode ?? '').toLowerCase().contains(q);
          }).toList();
    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.door_front_door, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(RoomManagementConfig.msgNoRooms),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showCreateDialog(context),
              icon: const Icon(Icons.add),
              label: const Text(RoomManagementConfig.btnCreate),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      // padding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.of(context).size.width - 32,
        ),
        child: DataTable(
          headingRowColor: WidgetStatePropertyAll(Colors.grey.shade100),
          headingRowHeight: 44,
          dataRowMinHeight: 44,
          dataRowMaxHeight: 64,
          columnSpacing: 24,
          columns: const [
            DataColumn(label: Text('Số phòng')),
            DataColumn(label: Text('Tầng')),
            DataColumn(label: Text('Loại phòng')),
            DataColumn(label: Text('Mã vào')),
            DataColumn(label: Text('Trạng thái')),
            DataColumn(label: Text('Hành động')),
          ],
          rows: filtered.map((r) {
            final stateColor = Color(
              RoomManagementConfig.getStateColor(r.state),
            );
            final stateLabel = RoomManagementConfig.getStateLabel(r.state);
            return DataRow(
              cells: [
                DataCell(Text(r.number)),
                DataCell(Text(r.floor)),
                DataCell(Text(r.roomTypeName, overflow: TextOverflow.ellipsis)),
                DataCell(
                  r.entryCode == null || r.entryCode!.isEmpty
                      ? const Text('—')
                      : SelectableText(r.entryCode!),
                ),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: stateColor.withValues(alpha: 0.12),
                      border: Border.all(color: stateColor),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      stateLabel,
                      style: TextStyle(
                        color: stateColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Tooltip(
                        message: 'Xem',
                        child: IconButton(
                          onPressed: () => _showDetailDialog(context, r),
                          icon: const Icon(Icons.visibility_outlined, size: 18),
                          color: Colors.blue,
                        ),
                      ),
                      Tooltip(
                        message: 'Chỉnh sửa',
                        child: IconButton(
                          onPressed: () => _showEditDialog(context, r),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          color: Colors.blue,
                        ),
                      ),
                      Tooltip(
                        message: 'Xóa',
                        child: IconButton(
                          onPressed: () => _showDeleteDialog(context, r),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // Card view removed in favor of table view

  /// Show detail dialog
  void _showDetailDialog(BuildContext context, Room room) {
    showDialog(
      context: context,
      builder: (context) => RoomDetailDialog(room: room),
    );
  }

  /// Show edit dialog
  void _showEditDialog(BuildContext context, Room room) async {
    final roomTypes = ref
        .read(roomTypesProvider)
        .maybeWhen(data: (types) => types, orElse: () => <RoomType>[]);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => RoomFormDialog(
        room: room,
        availableRoomTypes: roomTypes,
        onSave: (updatedRoom) async {
          try {
            await ref
                .read(roomsProvider.notifier)
                .updateRoom(room.id, updatedRoom);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(RoomManagementConfig.msgUpdateSuccess),
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
            }
          }
        },
      ),
    );
  }

  /// Show create dialog
  void _showCreateDialog(BuildContext context) async {
    final roomTypes = ref
        .read(roomTypesProvider)
        .maybeWhen(data: (types) => types, orElse: () => <RoomType>[]);

    if (roomTypes.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng tạo loại phòng trước')),
      );
      return;
    }

    if (!mounted) return;

    // Safely get hotel name for display in dialog
    String hotelName = '';
    final hotelsAsync = ref.read(hotelsProvider);
    hotelsAsync.whenData((hotels) {
      if (hotels.isNotEmpty && widget.hotelId != 0) {
        final found = hotels.firstWhere(
          (h) => h.id == widget.hotelId,
          orElse: () => hotels.first,
        );
        hotelName = found.name;
      } else if (hotels.isNotEmpty) {
        hotelName = hotels.first.name;
      }
    });

    showDialog(
      context: context,
      builder: (context) => RoomFormDialog(
        initialHotelId: widget.hotelId,
        initialHotelName: hotelName,
        availableRoomTypes: roomTypes,
        onSave: (newRoom) async {
          try {
            await ref.read(roomsProvider.notifier).addRoom(newRoom);
            if (mounted) {
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(
                  content: Text(RoomManagementConfig.msgCreateSuccess),
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(
                this.context,
              ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
            }
          }
        },
      ),
    );
  }

  /// Show delete confirmation dialog
  void _showDeleteDialog(BuildContext context, Room room) {
    final confirmCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Colors.red),
            ),
            const SizedBox(width: 12),
            const Text('Xác nhận xóa'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              RoomManagementConfig.msgConfirmDeleteContent.replaceFirst(
                '{roomNumber}',
                room.number,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Nhập số phòng để xác nhận:'),
            const SizedBox(height: 8),
            TextField(
              controller: confirmCtrl,
              decoration: InputDecoration(
                hintText: room.number,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(RoomManagementConfig.btnCancel),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: confirmCtrl,
            builder: (context, value, _) {
              final canDelete = value.text.trim() == room.number.trim();
              return FilledButton(
                onPressed: canDelete
                    ? () async {
                        try {
                          await ref
                              .read(roomsProvider.notifier)
                              .deleteRoom(room.id);
                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  RoomManagementConfig.msgDeleteSuccess,
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(
                              this.context,
                            ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                          }
                        }
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(RoomManagementConfig.btnDelete),
              );
            },
          ),
        ],
      ),
    );
  }
}
