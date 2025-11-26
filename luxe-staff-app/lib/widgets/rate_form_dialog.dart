import 'package:flutter/material.dart';
import 'package:ho_su_connect/models/rate.dart';
import 'package:ho_su_connect/models/room_type.dart';
import 'package:ho_su_connect/models/rate_plan.dart';

typedef RateSaveCallback = Future<void> Function(Rate rate);

class RateFormDialog extends StatefulWidget {
  final int hotelId;
  final Rate? rate;
  final List<RoomType> roomTypes;
  final List<RatePlan> ratePlans;
  final RateSaveCallback onSave;

  const RateFormDialog({
    super.key,
    required this.hotelId,
    this.rate,
    required this.roomTypes,
    required this.ratePlans,
    required this.onSave,
  });

  @override
  State<RateFormDialog> createState() => _RateFormDialogState();
}

class _RateFormDialogState extends State<RateFormDialog> {
  late TextEditingController _priceCtl;
  late TextEditingController _dateCtl;
  int? _selectedRoomTypeId;
  int? _selectedRatePlanId;
  String _selectedCurrency = 'VND';
  DateTime? _selectedDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _priceCtl = TextEditingController(
      text: widget.rate?.price.toString() ?? '',
    );
    _dateCtl = TextEditingController();

    if (widget.rate != null) {
      _selectedRoomTypeId = widget.rate!.roomTypeId;
      _selectedRatePlanId = widget.rate!.ratePlanId;
      _selectedCurrency = widget.rate!.currency;
      _selectedDate = widget.rate!.date;
      _dateCtl.text =
          '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}';
    }
  }

  @override
  void dispose() {
    _priceCtl.dispose();
    _dateCtl.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateCtl.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  bool _validateForm() {
    if (_selectedRoomTypeId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng chọn loại phòng')));
      return false;
    }
    if (_selectedRatePlanId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng chọn gói giá')));
      return false;
    }
    if (_selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng chọn ngày')));
      return false;
    }
    if (_priceCtl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng nhập giá')));
      return false;
    }
    final price = double.tryParse(_priceCtl.text);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Giá phải lớn hơn 0')));
      return false;
    }
    return true;
  }

  Future<void> _handleSave() async {
    if (!_validateForm()) return;

    setState(() => _isLoading = true);
    try {
      final price = double.parse(_priceCtl.text);
      final rate = Rate(
        id: widget.rate?.id ?? 0,
        hotelId: widget.hotelId,
        roomTypeId: _selectedRoomTypeId!,
        roomTypeName: widget.roomTypes
            .firstWhere((rt) => rt.id == _selectedRoomTypeId)
            .name,
        ratePlanId: _selectedRatePlanId!,
        ratePlanName: widget.ratePlans
            .firstWhere((rp) => rp.id == _selectedRatePlanId)
            .name,
        date: _selectedDate!,
        price: price,
        currency: _selectedCurrency,
      );

      await widget.onSave(rate);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.rate == null
                  ? 'Tạo rate thành công'
                  : 'Cập nhật rate thành công',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, minWidth: 400),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          elevation: 16,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.rate == null ? 'Tạo Rate mới' : 'Sửa Rate',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                      splashRadius: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Room Type Dropdown
                Text('Loại phòng', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedRoomTypeId,
                  autofocus: true,
                  items: widget.roomTypes
                      .map((rt) => DropdownMenuItem(value: rt.id, child: Text(rt.name)))
                      .toList(),
                  onChanged: _isLoading || widget.rate != null ? null : (value) => setState(() => _selectedRoomTypeId = value),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    hintText: 'Chọn loại phòng',
                  ),
                ),
                const SizedBox(height: 20),

                // Rate Plan Dropdown
                Text('Gói giá', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedRatePlanId,
                  items: widget.ratePlans
                      .map((rp) => DropdownMenuItem(value: rp.id, child: Text(rp.name)))
                      .toList(),
                  onChanged: _isLoading || widget.rate != null ? null : (value) => setState(() => _selectedRatePlanId = value),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    hintText: 'Chọn gói giá',
                  ),
                ),
                const SizedBox(height: 20),

                // Date Picker
                Text('Ngày', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _dateCtl,
                  readOnly: true,
                  onTap: _isLoading || widget.rate != null ? null : _selectDate,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    suffixIcon: const Icon(Icons.calendar_today),
                    hintText: 'Chọn ngày',
                  ),
                ),
                const SizedBox(height: 20),

                // Price Input
                Text('Giá', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _priceCtl,
                  keyboardType: TextInputType.number,
                  enabled: !_isLoading,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    hintText: 'Nhập giá',
                  ),
                  onEditingComplete: _handleSave, // Enter submits khi đứng cuối form
                ),
                const SizedBox(height: 20),

                // Currency Selection
                Text('Tiền tệ', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedCurrency,
                  items: ['VND', 'USD', 'EUR']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: _isLoading ? null : (value) => setState(() => _selectedCurrency = value ?? 'VND'),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  ),
                ),
                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                      child: const Text('Hủy'),
                    ),
                    const SizedBox(width: 16),
                    FilledButton(
                      onPressed: _isLoading ? null : _handleSave,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                        minimumSize: const Size(80, 44),
                        textStyle: const TextStyle(fontSize: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Lưu'),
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
