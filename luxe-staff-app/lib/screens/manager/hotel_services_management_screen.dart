import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/hotel_service.dart';
import '../../services/hotel_service_api.dart';
import '../../providers/hotel_providers.dart';

// Extension for safe list operations
extension ListExtension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    try {
      return firstWhere(test);
    } catch (_) {
      return null;
    }
  }
}

class HotelServicesManagementScreen extends StatefulWidget {
  final int? hotelId; // Optional, will be retrieved from context if null

  const HotelServicesManagementScreen({super.key, this.hotelId});

  @override
  State<HotelServicesManagementScreen> createState() =>
      _HotelServicesManagementScreenState();
}

class _HotelServicesManagementScreenState
    extends State<HotelServicesManagementScreen> {
  List<HotelService> _services = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _statusFilter = 'ALL';
  int? _currentHotelId;

  @override
  void initState() {
    super.initState();
    _currentHotelId = widget.hotelId;
    if (_currentHotelId != null) {
      _loadServices();
    }
  }

  @override
  void didUpdateWidget(HotelServicesManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hotelId != oldWidget.hotelId) {
      _currentHotelId = widget.hotelId;
      if (_currentHotelId != null) {
        _loadServices();
      }
    }
  }

  Future<void> _loadServices() async {
    if (_currentHotelId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng chọn khách sạn')));
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final services = await HotelServiceApi.getAllServices(_currentHotelId!);
      if (mounted) {
        setState(() {
          _services = services;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: ${e.toString()}')));
      }
    }
  }

  List<HotelService> get _filteredServices {
    return _services.where((service) {
      final matchesSearch = service.name.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesStatus =
          _statusFilter == 'ALL' || service.status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  Future<void> _showServiceDialog({HotelService? service}) async {
    if (_currentHotelId == null) return;

    final result = await showDialog<HotelService>(
      context: context,
      builder: (context) =>
          _ServiceDialog(service: service, hotelId: _currentHotelId!),
    );

    if (result != null) {
      _loadServices();
    }
  }

  Future<void> _deleteService(HotelService service) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa dịch vụ "${service.name}"?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      setState(() => _isLoading = true);
      try {
        await HotelServiceApi.deleteService(service.id!);
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã xóa dịch vụ thành công')),
          );
          _loadServices();
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi khi xóa: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Stack(
        children: [
          Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.room_service,
                            color: Colors.blue.shade700,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Quản lý Dịch vụ Khách sạn',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: () => _showServiceDialog(),
                          icon: const Icon(Icons.add),
                          label: const Text('Tạo mới'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                            backgroundColor: Colors.blue.shade700,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Tìm kiếm theo tên dịch vụ...',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: const Color(0xFFF5F7FA),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() => _searchQuery = value);
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7FA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<String>(
                            value: _statusFilter,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(
                                value: 'ALL',
                                child: Text('Tất cả trạng thái'),
                              ),
                              DropdownMenuItem(
                                value: 'AVAILABLE',
                                child: Text('Có sẵn'),
                              ),
                              DropdownMenuItem(
                                value: 'FULL',
                                child: Text('Hết chỗ'),
                              ),
                              DropdownMenuItem(
                                value: 'DISABLED',
                                child: Text('Tắt'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() => _statusFilter = value!);
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        IconButton(
                          onPressed: _loadServices,
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Làm mới',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Services Grid/Wrap
              Expanded(
                child: _filteredServices.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.room_service_outlined,
                              size: 80,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Chưa có dịch vụ nào',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          children: _filteredServices
                              .map(
                                (service) => SizedBox(
                                  width: 300,
                                  height: 380,
                                  child: _ServiceCard(
                                    service: service,
                                    onEdit: () =>
                                        _showServiceDialog(service: service),
                                    onDelete: () => _deleteService(service),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final HotelService service;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ServiceCard({
    required this.service,
    required this.onEdit,
    required this.onDelete,
  });

  Color _getStatusColor() {
    switch (service.status) {
      case 'AVAILABLE':
        return Colors.green;
      case 'FULL':
        return Colors.orange;
      case 'DISABLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon() {
    switch (service.status) {
      case 'AVAILABLE':
        return Icons.check_circle;
      case 'FULL':
        return Icons.cancel;
      case 'DISABLED':
        return Icons.block;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image or Icon
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
              image: service.coverImage != null
                  ? DecorationImage(
                      image: NetworkImage(service.coverImage!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: service.coverImage == null
                ? Center(
                    child: Icon(
                      Icons.room_service,
                      size: 60,
                      color: Colors.blue.shade200,
                    ),
                  )
                : null,
          ),

          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          service.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        _getStatusIcon(),
                        color: _getStatusColor(),
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (service.description != null)
                    Text(
                      service.description!,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const Spacer(),
                  const Divider(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.attach_money,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'VND ${service.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      if (service.bookingDiscount != null &&
                          service.bookingDiscount! > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Giảm ${service.bookingDiscount?.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Actions
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Sửa'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Xóa'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Service Dialog for Create/Edit
class _ServiceDialog extends ConsumerStatefulWidget {
  final HotelService? service;
  final int hotelId;

  const _ServiceDialog({this.service, required this.hotelId});

  @override
  ConsumerState<_ServiceDialog> createState() => _ServiceDialogState();
}

class _ServiceDialogState extends ConsumerState<_ServiceDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _coverImageController;
  late TextEditingController _priceController;
  late TextEditingController _maxCapacityController;
  late TextEditingController _discountController;
  late TextEditingController _hotelNameController;

  String _status = 'AVAILABLE';
  String _pricingModel = 'VND';
  bool _isLoading = false;
  String? _currentImageUrl;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.service?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.service?.description ?? '',
    );
    _coverImageController = TextEditingController(
      text: widget.service?.coverImage ?? '',
    );
    _priceController = TextEditingController(
      text: widget.service?.price.toString() ?? '',
    );
    _maxCapacityController = TextEditingController(
      text: widget.service?.maxCapacity?.toString() ?? '',
    );
    _discountController = TextEditingController(
      text: widget.service?.bookingDiscount?.toString() ?? '',
    );
    _hotelNameController = TextEditingController();

    if (widget.service != null) {
      _status = widget.service!.status;
      _pricingModel = widget.service!.pricingModel;
      _currentImageUrl = widget.service!.coverImage;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load hotel name after dependencies are available
    _loadHotelName();
  }

  Future<void> _loadHotelName() async {
    try {
      // Get hotels list from provider
      final hotelsAsync = ref.watch(hotelsProvider);

      hotelsAsync.whenData((hotels) {
        // Find hotel by ID
        final hotel = hotels.firstWhereOrNull((h) => h.id == widget.hotelId);

        if (mounted) {
          setState(() {
            _hotelNameController.text =
                hotel?.name ?? 'Khách sạn không tồn tại';
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _hotelNameController.text = 'Lỗi tải tên khách sạn';
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _coverImageController.dispose();
    _priceController.dispose();
    _maxCapacityController.dispose();
    _discountController.dispose();
    _hotelNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final service = HotelService(
        id: widget.service?.id,
        hotelId: widget.hotelId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        coverImage: _coverImageController.text.trim().isEmpty
            ? null
            : _coverImageController.text.trim(),
        status: _status,
        price: double.parse(_priceController.text),
        pricingModel: _pricingModel,
        maxCapacity: _maxCapacityController.text.trim().isEmpty
            ? null
            : int.parse(_maxCapacityController.text),
        bookingDiscount: _discountController.text.trim().isEmpty
            ? null
            : double.parse(_discountController.text),
      );

      final result = widget.service == null
          ? await HotelServiceApi.createService(service)
          : await HotelServiceApi.updateService(widget.service!.id!, service);

      if (mounted) {
        Navigator.pop(context, result);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.service == null
                  ? 'Đã tạo dịch vụ thành công'
                  : 'Đã cập nhật dịch vụ thành công',
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: ${e.toString()}')));
      }
    }
  }

  void _showImagePreview() {
    if (_currentImageUrl == null || _currentImageUrl!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Chưa có hình ảnh')));
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Xem chi tiết hình ảnh'),
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Image.network(
                  _currentImageUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_not_supported,
                            size: 80,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Không thể tải hình ảnh',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 900),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade700,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.room_service, color: Colors.white),
                  const SizedBox(width: 12),
                  Text(
                    widget.service == null
                        ? 'Tạo dịch vụ mới'
                        : 'Chỉnh sửa dịch vụ',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hotel Name (disabled)
                      TextFormField(
                        controller: _hotelNameController,
                        enabled: false,
                        decoration: InputDecoration(
                          labelText: 'Khách sạn',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Service Name
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Tên dịch vụ *',
                          hintText: 'VD: Spa & Massage, Buffet sáng...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập tên dịch vụ';
                          }
                          if (value.trim().length < 3) {
                            return 'Tên dịch vụ phải có ít nhất 3 ký tự';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Mô tả',
                          hintText: 'Mô tả chi tiết về dịch vụ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      // Image URL with Upload Button
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _coverImageController,
                              decoration: InputDecoration(
                                labelText: 'URL hình ảnh',
                                hintText: 'https://example.com/image.jpg',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() => _currentImageUrl = value.trim());
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _showImagePreview,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade700,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Icon(Icons.image),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Status and Unit
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _status,
                              decoration: InputDecoration(
                                labelText: 'Trạng thái *',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'AVAILABLE',
                                  child: Text('Có sẵn'),
                                ),
                                DropdownMenuItem(
                                  value: 'FULL',
                                  child: Text('Hết chỗ'),
                                ),
                                DropdownMenuItem(
                                  value: 'DISABLED',
                                  child: Text('Tắt'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _status = value!);
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _pricingModel,
                              decoration: InputDecoration(
                                labelText: 'Đơn vị *',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'VND',
                                  child: Text('VND'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _pricingModel = value!);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Price with VND suffix
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceController,
                              decoration: InputDecoration(
                                labelText: 'Giá *',
                                hintText: '500000',
                                suffixText: 'VND',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Vui lòng nhập giá';
                                }
                                final price = double.tryParse(value);
                                if (price == null || price <= 0) {
                                  return 'Giá phải lớn hơn 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _maxCapacityController,
                              decoration: InputDecoration(
                                labelText: 'Sức chứa tối đa',
                                hintText: '20',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  final capacity = int.tryParse(value);
                                  if (capacity == null || capacity <= 0) {
                                    return 'Sức chứa phải lớn hơn 0';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Discount (max 40%)
                      TextFormField(
                        controller: _discountController,
                        decoration: InputDecoration(
                          labelText: 'Giảm giá khi booking (%)',
                          hintText: '10',
                          suffixText: '%',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.trim().isNotEmpty) {
                            final discount = double.tryParse(value);
                            if (discount == null ||
                                discount < 0 ||
                                discount > 40) {
                              return 'Giảm giá phải từ 0-40%';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Image Preview
                      if (_currentImageUrl != null &&
                          _currentImageUrl!.isNotEmpty)
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxHeight: 200),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey.shade100,
                          ),
                          child: InkWell(
                            onTap: _showImagePreview,
                            child: Image.network(
                              _currentImageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.image_not_supported,
                                        size: 60,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Không thể tải hình ảnh',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Hủy'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(widget.service == null ? 'Tạo mới' : 'Cập nhật'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
