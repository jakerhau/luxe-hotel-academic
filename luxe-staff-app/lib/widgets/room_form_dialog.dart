// ============================================
// HO_SU_CONNECT - Room Form Dialog
// ============================================

import 'package:flutter/material.dart';
import 'package:ho_su_connect/config/room_management_config.dart';
import 'package:ho_su_connect/models/room.dart';
import 'package:ho_su_connect/models/room_type.dart';

/// Dialog tạo/chỉnh sửa phòng
class RoomFormDialog extends StatefulWidget {
  final Room? room; // null = create mode, non-null = edit mode
  final List<RoomType> availableRoomTypes;
  final Function(Room) onSave;
  final int? initialHotelId;
  final String? initialHotelName;

  const RoomFormDialog({
    Key? key,
    this.room,
    required this.availableRoomTypes,
    required this.onSave,
    this.initialHotelId,
    this.initialHotelName,
  }) : super(key: key);

  @override
  State<RoomFormDialog> createState() => _RoomFormDialogState();
}

class _RoomFormDialogState extends State<RoomFormDialog> {
  late TextEditingController _numberController;
  late TextEditingController _floorController;
  late TextEditingController _entryCodeController;

  late int _selectedRoomTypeId;
  late String _selectedState;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // Khởi tạo controllers
    _numberController = TextEditingController(text: widget.room?.number ?? '');
    _floorController = TextEditingController(text: widget.room?.floor ?? '');
    _entryCodeController = TextEditingController(
      text: widget.room?.entryCode ?? '',
    );

    _selectedRoomTypeId =
        widget.room?.roomTypeId ??
        (widget.availableRoomTypes.isNotEmpty
            ? widget.availableRoomTypes.first.id
            : 0);
    _selectedState = widget.room?.state ?? RoomManagementConfig.defaultState;
  }

  @override
  void dispose() {
    _numberController.dispose();
    _floorController.dispose();
    _entryCodeController.dispose();
    super.dispose();
  }

  /// Validate form
  bool _validateForm() {
    setState(() => _errorMessage = null);

    // Kiểm tra số phòng
    if (!RoomManagementConfig.isValidRoomNumber(_numberController.text)) {
      setState(() => _errorMessage = RoomManagementConfig.msgInvalidRoomNumber);
      return false;
    }

    // Kiểm tra tầng
    if (!RoomManagementConfig.isValidFloor(_floorController.text)) {
      setState(() => _errorMessage = RoomManagementConfig.msgInvalidFloor);
      return false;
    }

    // Kiểm tra Entry Code
    if (!RoomManagementConfig.isValidEntryCode(_entryCodeController.text)) {
      setState(() => _errorMessage = 'Mã vào không hợp lệ');
      return false;
    }

    return true;
  }

  /// Handle save
  void _handleSave() {
    if (!_validateForm()) return;

    final room = Room(
      id: widget.room?.id ?? 0,
      number: _numberController.text,
      state: _selectedState,
      floor: _floorController.text,
      entryCode: _entryCodeController.text.isEmpty
          ? null
          : _entryCodeController.text,
      hotelId: widget.room?.hotelId ?? widget.initialHotelId ?? 0,
      hotelName: widget.room?.hotelName ?? widget.initialHotelName ?? '',
      roomTypeId: _selectedRoomTypeId,
      roomTypeName: widget.availableRoomTypes
          .firstWhere((rt) => rt.id == _selectedRoomTypeId)
          .name,
      roomTypeCode: widget.availableRoomTypes
          .firstWhere((rt) => rt.id == _selectedRoomTypeId)
          .code,
      createdAt: widget.room?.createdAt,
      updatedAt: widget.room?.updatedAt,
    );

    widget.onSave(room);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.room != null;
    final title = isEditMode ? 'Chỉnh sửa phòng' : 'Tạo phòng mới';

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
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: RoomManagementConfig.fieldSpacing),
                const Divider(),
                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Error message
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      border: Border.all(color: Colors.red[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red[700]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: RoomManagementConfig.fieldSpacing),
                ],

                // Hotel (show when creating or editing)
                TextFormField(
                  initialValue:
                      widget.room?.hotelName ?? widget.initialHotelName ?? '—',
                  enabled: false,
                  decoration: InputDecoration(
                    labelText: 'Khách sạn',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.business),
                  ),
                ),
                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Room Type (Read-only in edit mode)
                if (isEditMode)
                  TextFormField(
                    initialValue: widget.room!.roomTypeName,
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: RoomManagementConfig.labelRoomType,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.category),
                    ),
                  )
                else
                  DropdownButtonFormField<int>(
                    value: _selectedRoomTypeId,
                    decoration: InputDecoration(
                      labelText: RoomManagementConfig.labelRoomType,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.category),
                    ),
                    items: widget.availableRoomTypes
                        .map(
                          (rt) => DropdownMenuItem(
                            value: rt.id,
                            child: Text(rt.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedRoomTypeId = value);
                      }
                    },
                  ),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Number
                TextFormField(
                  controller: _numberController,
                  decoration: InputDecoration(
                    labelText: RoomManagementConfig.labelRoomNumber,
                    hintText: 'e.g., 101',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.door_front_door),
                  ),
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Floor
                TextFormField(
                  controller: _floorController,
                  decoration: InputDecoration(
                    labelText: RoomManagementConfig.labelFloor,
                    hintText: 'e.g., 1',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.layers),
                  ),
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Entry Code
                TextFormField(
                  controller: _entryCodeController,
                  decoration: InputDecoration(
                    labelText: RoomManagementConfig.labelEntryCode,
                    hintText: 'Mã vào phòng (tuỳ chọn)',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.vpn_key),
                  ),
                ),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // State (only in edit mode)
                if (isEditMode)
                  DropdownButtonFormField<String>(
                    value: _selectedState,
                    decoration: InputDecoration(
                      labelText: RoomManagementConfig.labelState,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.info_outline),
                    ),
                    items: RoomManagementConfig.stateOptions
                        .map(
                          (state) => DropdownMenuItem(
                            value: state,
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: Color(
                                      RoomManagementConfig.getStateColor(state),
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(RoomManagementConfig.getStateLabel(state)),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedState = value);
                      }
                    },
                  ),

                const SizedBox(height: RoomManagementConfig.fieldSpacing),
                const Divider(),
                const SizedBox(height: RoomManagementConfig.fieldSpacing),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(RoomManagementConfig.btnCancel),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _handleSave,
                      child: const Text(RoomManagementConfig.btnSave),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
