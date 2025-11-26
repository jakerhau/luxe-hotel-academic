// ============================================
// LUXE STAFF APP - Room Type Management Screen
// CRUD management for room types
// ============================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/config/room_type_management_config.dart';
import 'package:ho_su_connect/models/room_type.dart';
import 'package:ho_su_connect/providers/room_type_providers.dart';
import 'package:ho_su_connect/widgets/room_type_detail_dialog.dart';
import 'package:ho_su_connect/widgets/room_type_form_dialog.dart';
import 'package:ho_su_connect/widgets/fullscreen_image_dialog.dart';

class RoomTypeManagementScreen extends ConsumerStatefulWidget {
  final int hotelId;

  const RoomTypeManagementScreen({Key? key, required this.hotelId})
    : super(key: key);

  @override
  ConsumerState<RoomTypeManagementScreen> createState() =>
      _RoomTypeManagementScreenState();
}

class _RoomTypeManagementScreenState
    extends ConsumerState<RoomTypeManagementScreen> {
  @override
  void initState() {
    super.initState();
    // Load room types for this hotel
    Future.microtask(() {
      ref.read(roomTypesProvider.notifier).setHotelId(widget.hotelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final roomTypesState = ref.watch(roomTypesProvider);

    return Scaffold(
      // appBar: AppBar(
      //   elevation: 0,
      //   title: const Text('Quản lý Loại phòng'),
      //   centerTitle: true,
      // ),
      body: roomTypesState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, st) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                RoomTypeManagementConfig.msgError,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(error.toString()),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => ref.read(roomTypesProvider.notifier).refresh(),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
        data: (roomTypes) => roomTypes.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 48,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      RoomTypeManagementConfig.msgEmpty,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _showCreateDialog,
                      child: const Text(RoomTypeManagementConfig.btnCreate),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  _buildHeader(context),
                  Expanded(child: _buildRoomTypeGrid(context, roomTypes)),
                ],
              ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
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
          const Expanded(
            child: Text(
              'Quản lý Loại phòng',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => ref.read(roomTypesProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(RoomTypeManagementConfig.btnRefresh),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: _showCreateDialog,
            icon: const Icon(Icons.add, size: 18),
            label: Text(RoomTypeManagementConfig.btnCreate),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomTypeGrid(BuildContext context, List<RoomType> roomTypes) {
    return Padding(
      padding: const EdgeInsets.all(RoomTypeManagementConfig.defaultPadding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = RoomTypeManagementConfig.getGridColumns(
            constraints.maxWidth,
          );
          final spacing = RoomTypeManagementConfig.defaultPadding;
          final itemWidth =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;

          return SingleChildScrollView(
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: roomTypes
                  .map(
                    (rt) => SizedBox(
                      width: itemWidth,
                      child: _buildRoomTypeCard(context, rt),
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRoomTypeCard(BuildContext context, RoomType roomType) {
    return Card(
      elevation: RoomTypeManagementConfig.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          RoomTypeManagementConfig.borderRadius,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover Image
          if (roomType.coverImage != null && roomType.coverImage!.isNotEmpty)
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) =>
                      FullscreenImageDialog(imageUrl: roomType.coverImage!),
                );
              },
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(RoomTypeManagementConfig.borderRadius),
                ),
                child: Container(
                  height: 150,
                  width: double.infinity,
                  child: Image.network(
                    roomType.coverImage!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image,
                              size: 48,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Lỗi tải ảnh',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          // Header row: Code (left) + Capacity (right)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    roomType.code,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue,
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Icon(
                      Icons.people,
                      size: 16,
                      color: Colors.grey.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${roomType.capacity} người',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Main content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                Text(
                  roomType.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                const SizedBox(height: 4),
                // Description preview
                if (roomType.description != null &&
                    roomType.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    roomType.description!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                // Amenities preview
                if (roomType.amenities != null &&
                    roomType.amenities!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: roomType.amenities!
                        .take(2)
                        .map(
                          (amenity) => Chip(
                            label: Text(
                              amenity,
                              style: const TextStyle(fontSize: 11),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            backgroundColor: Colors.green.withValues(
                              alpha: 0.1,
                            ),
                            labelStyle: const TextStyle(
                              fontSize: 11,
                              color: Colors.green,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  if (roomType.amenities!.length > 2)
                    Text(
                      '+${roomType.amenities!.length - 2} tiện ích khác',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                ],
              ],
            ),
          ),
          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showDetailDialog(roomType),
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text(
                    RoomTypeManagementConfig.btnView,
                    style: TextStyle(fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _showEditDialog(roomType),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text(
                    RoomTypeManagementConfig.btnEdit,
                    style: TextStyle(fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _showDeleteConfirmDialog(roomType),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 16,
                    color: Colors.red,
                  ),
                  label: const Text(
                    RoomTypeManagementConfig.btnDelete,
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(8),
                    side: BorderSide(color: Colors.red.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (_) => RoomTypeFormDialog(
        initialHotelId: widget.hotelId,
        onSave: (roomType) async {
          await ref.read(roomTypesProvider.notifier).addRoomType(roomType);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(RoomTypeManagementConfig.msgCreateSuccess),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      ),
    );
  }

  void _showEditDialog(RoomType roomType) {
    showDialog(
      context: context,
      builder: (_) => RoomTypeFormDialog(
        roomType: roomType,
        initialHotelId: widget.hotelId,
        onSave: (updatedRoomType) async {
          await ref
              .read(roomTypesProvider.notifier)
              .updateRoomType(roomType.id, updatedRoomType);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(RoomTypeManagementConfig.msgUpdateSuccess),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      ),
    );
  }

  void _showDetailDialog(RoomType roomType) {
    showDialog(
      context: context,
      builder: (_) => RoomTypeDetailDialog(roomType: roomType),
    );
  }

  void _showDeleteConfirmDialog(RoomType roomType) {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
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
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                RoomTypeManagementConfig.msgConfirmDelete,
                style: const TextStyle(color: Colors.black87),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bạn sắp xóa loại phòng:'),
                    const SizedBox(height: 6),
                    Text(
                      roomType.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Nhập tên loại phòng để xác nhận:'),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  hintText: roomType.name,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(RoomTypeManagementConfig.btnCancel),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: nameController,
            builder: (context, value, _) {
              final canDelete = value.text.trim() == roomType.name.trim();
              return FilledButton(
                onPressed: canDelete
                    ? () async {
                        Navigator.of(context).pop();
                        await ref
                            .read(roomTypesProvider.notifier)
                            .deleteRoomType(roomType.id);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                RoomTypeManagementConfig.msgDeleteSuccess,
                              ),
                              backgroundColor: Colors.green,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                ),
                child: const Text(RoomTypeManagementConfig.btnDelete),
              );
            },
          ),
        ],
      ),
    );
  }
}
