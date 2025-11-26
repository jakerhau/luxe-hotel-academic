import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ho_su_connect/config/inventory_management_config.dart';
import 'package:ho_su_connect/models/inventory.dart';
import 'package:ho_su_connect/models/room_type.dart';
import 'package:intl/intl.dart';

typedef InventorySaveCallback = Future<void> Function(Inventory inventory);

class InventoryFormDialog extends StatefulWidget {
  final int hotelId;
  final Inventory? inventory;
  final List<RoomType> roomTypes;
  final InventorySaveCallback onSave;

  const InventoryFormDialog({
    super.key,
    required this.hotelId,
    this.inventory,
    required this.roomTypes,
    required this.onSave,
  });

  @override
  State<InventoryFormDialog> createState() => _InventoryFormDialogState();
}

class _InventoryFormDialogState extends State<InventoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _allotmentController = TextEditingController();
  final _dateController = TextEditingController();

  int? _selectedRoomTypeId;
  DateTime? _selectedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.inventory != null) {
      _selectedRoomTypeId = widget.inventory!.roomTypeId;
      _selectedDate = widget.inventory!.date;
      _allotmentController.text = widget.inventory!.allotment.toString();
      _dateController.text = DateFormat(
        'dd/MM/yyyy',
      ).format(widget.inventory!.date);
    }
  }

  @override
  void dispose() {
    _allotmentController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRoomTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(InventoryManagementConfig.validationRoomTypeRequired),
        ),
      );
      return;
    }
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(InventoryManagementConfig.validationDateRequired),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final roomType = widget.roomTypes.firstWhere(
        (rt) => rt.id == _selectedRoomTypeId,
      );
      final inventory = Inventory(
        id: widget.inventory?.id ?? 0,
        hotelId: widget.hotelId,
        roomTypeId: _selectedRoomTypeId!,
        roomTypeName: roomType.name,
        date: _selectedDate!,
        allotment: int.parse(_allotmentController.text),
        available:
            widget.inventory?.available ?? int.parse(_allotmentController.text),
        booked: widget.inventory?.booked ?? 0,
      );

      await widget.onSave(inventory);

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.inventory != null;

    return AlertDialog(
      title: Text(
        isEdit
            ? InventoryManagementConfig.dialogEditTitle
            : InventoryManagementConfig.dialogCreateTitle,
      ),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Room Type Dropdown
                DropdownButtonFormField<int>(
                  value: _selectedRoomTypeId,
                  decoration: const InputDecoration(
                    labelText: InventoryManagementConfig.labelRoomType,
                    border: OutlineInputBorder(),
                  ),
                  hint: const Text(
                    InventoryManagementConfig.placeholderRoomType,
                  ),
                  items: widget.roomTypes.map((roomType) {
                    return DropdownMenuItem<int>(
                      value: roomType.id,
                      child: Text(roomType.name),
                    );
                  }).toList(),
                  onChanged: isEdit
                      ? null
                      : (value) {
                          setState(() => _selectedRoomTypeId = value);
                        },
                  validator: (value) {
                    if (value == null) {
                      return InventoryManagementConfig
                          .validationRoomTypeRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Date Picker
                TextFormField(
                  controller: _dateController,
                  decoration: InputDecoration(
                    labelText: InventoryManagementConfig.labelDate,
                    border: const OutlineInputBorder(),
                    suffixIcon: const Icon(Icons.calendar_today),
                    enabled: !isEdit,
                  ),
                  readOnly: true,
                  onTap: isEdit ? null : _selectDate,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return InventoryManagementConfig.validationDateRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Allotment Input
                TextFormField(
                  controller: _allotmentController,
                  decoration: const InputDecoration(
                    labelText: InventoryManagementConfig.labelAllotment,
                    border: OutlineInputBorder(),
                    hintText: InventoryManagementConfig.placeholderAllotment,
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return InventoryManagementConfig
                          .validationAllotmentRequired;
                    }
                    final allotment = int.tryParse(value);
                    if (allotment == null) {
                      return InventoryManagementConfig
                          .validationAllotmentRequired;
                    }
                    if (allotment < 0) {
                      return InventoryManagementConfig.validationAllotmentMin;
                    }
                    if (allotment > 999) {
                      return InventoryManagementConfig.validationAllotmentMax;
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text(InventoryManagementConfig.btnCancel),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _handleSave,
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text(InventoryManagementConfig.btnSave),
        ),
      ],
    );
  }
}
