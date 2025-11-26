// ============================================
// HO_SU_CONNECT - Room Detail Dialog
// ============================================

import 'package:flutter/material.dart';
import 'package:ho_su_connect/config/room_management_config.dart';
import 'package:ho_su_connect/models/room.dart';

/// Dialog xem chi tiết phòng (read-only)
class RoomDetailDialog extends StatelessWidget {
  final Room room;

  const RoomDetailDialog({Key? key, required this.room}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          RoomManagementConfig.cardBorderRadius,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: RoomManagementConfig.dialogWidth,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(RoomManagementConfig.dialogPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chi tiết phòng',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Phòng số ${room.number}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: RoomManagementConfig.fieldSpacing),
                const Divider(),
                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Basic Information Section
                _buildSection(context, 'Thông tin cơ bản', [
                  _buildDetailRow(
                    label: RoomManagementConfig.labelRoomNumber,
                    value: room.number,
                  ),
                  _buildDetailRow(
                    label: RoomManagementConfig.labelFloor,
                    value: room.floor,
                  ),
                  _buildDetailRow(
                    label: RoomManagementConfig.labelHotel,
                    value: room.hotelName,
                  ),
                ]),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Room Type Section
                _buildSection(context, 'Loại phòng', [
                  _buildDetailRow(
                    label: RoomManagementConfig.labelRoomType,
                    value: room.roomTypeName,
                  ),
                  _buildDetailRow(
                    label: 'Mã loại phòng',
                    value: room.roomTypeCode,
                  ),
                ]),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Status Section
                _buildSection(context, 'Trạng thái', [
                  _buildDetailRow(
                    label: RoomManagementConfig.labelState,
                    value: RoomManagementConfig.getStateLabel(room.state),
                    valueColor: Color(
                      RoomManagementConfig.getStateColor(room.state),
                    ),
                  ),
                ]),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Entry Code Section
                if (room.entryCode != null && room.entryCode!.isNotEmpty)
                  _buildSection(context, 'Mã truy cập', [
                    _buildDetailRow(
                      label: RoomManagementConfig.labelEntryCode,
                      value: room.entryCode ?? '-',
                    ),
                  ]),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Timestamps
                _buildSection(context, 'Thông tin hệ thống', [
                  if (room.createdAt != null)
                    _buildDetailRow(
                      label: 'Tạo lúc',
                      value: _formatDateTime(room.createdAt!),
                      isSmall: true,
                    ),
                  if (room.updatedAt != null)
                    _buildDetailRow(
                      label: 'Cập nhật lúc',
                      value: _formatDateTime(room.updatedAt!),
                      isSmall: true,
                    ),
                ]),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),
                const Divider(),
                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(RoomManagementConfig.btnCancel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build section với tiêu đề
  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  /// Build detail row
  Widget _buildDetailRow({
    required String label,
    required String value,
    Color? valueColor,
    bool isSmall = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isSmall ? 12 : 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: isSmall ? 12 : 14,
                color: valueColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Format DateTime thành chuỗi
  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
