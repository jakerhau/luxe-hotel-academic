// ============================================
// LUXE STAFF APP - Hotel Form Dialog
// ============================================
// Dialog widget for creating/editing hotels
// Follows Single Responsibility Principle

import 'package:flutter/material.dart';
import '../models/hotel.dart';
import '../config/hotel_management_config.dart';
import '../utils/app_theme.dart';
import '../services/image_cache_service.dart';
import 'fullscreen_image_dialog.dart';

/// Hotel Form Dialog
/// Handles hotel creation and editing
class HotelFormDialog extends StatefulWidget {
  final Hotel? hotel;

  const HotelFormDialog({Key? key, this.hotel}) : super(key: key);

  @override
  State<HotelFormDialog> createState() => _HotelFormDialogState();
}

class _HotelFormDialogState extends State<HotelFormDialog> {
  late TextEditingController _nameCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _contactPhoneCtrl;
  late TextEditingController _contactEmailCtrl;
  late TextEditingController _timezoneCtrl;
  late TextEditingController _currencyCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _coverImageCtrl;
  late TextEditingController _amenitiesCtrl;
  late TextEditingController _galleryImageCtrl;
  late Map<String, TextEditingController> _taxControllers;

  String _status = 'ACTIVE';
  String? _previewCoverImageUrl;
  int _galleryRefreshCounter = 0;

  @override
  void initState() {
    super.initState();
    // Initialize image cache
    ImageCacheService.initializeCache();
    _initializeControllers();
  }

  /// Initialize all text controllers
  void _initializeControllers() {
    _nameCtrl = TextEditingController(text: widget.hotel?.name ?? '');
    _cityCtrl = TextEditingController(text: widget.hotel?.city ?? '');
    _addressCtrl = TextEditingController(text: widget.hotel?.address ?? '');
    _contactPhoneCtrl = TextEditingController(
      text: widget.hotel?.contactPhone ?? '',
    );
    _contactEmailCtrl = TextEditingController(
      text: widget.hotel?.contactEmail ?? '',
    );
    _timezoneCtrl = TextEditingController(
      text: widget.hotel?.timezone ?? 'Asia/Ho_Chi_Minh',
    );
    _currencyCtrl = TextEditingController(
      text: widget.hotel?.currency ?? 'VND',
    );
    _descCtrl = TextEditingController(
      text: widget.hotel?.hotelDescription ?? '',
    );
    _coverImageCtrl = TextEditingController(
      text: widget.hotel?.coverImage ?? '',
    );
    _amenitiesCtrl = TextEditingController(
      text: widget.hotel?.amenities?.join('\n') ?? '',
    );
    _galleryImageCtrl = TextEditingController(
      text: widget.hotel?.galleryImages?.join('\n') ?? '',
    );
    _previewCoverImageUrl = widget.hotel?.coverImage;
    _status = widget.hotel?.status ?? 'ACTIVE';

    // Initialize tax controllers - only VAT and Service Tax now
    _taxControllers = {};
    final taxConfig = widget.hotel?.taxConfigJson ?? {};

    // Only two taxes: VAT and Service Tax
    _taxControllers['vat'] = TextEditingController(
      text: taxConfig['vat']?.toString() ?? '10',
    );
    _taxControllers['serviceTax'] = TextEditingController(
      text: taxConfig['serviceTax']?.toString() ?? '5',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _contactEmailCtrl.dispose();
    _timezoneCtrl.dispose();
    _currencyCtrl.dispose();
    _descCtrl.dispose();
    _coverImageCtrl.dispose();
    _amenitiesCtrl.dispose();
    _galleryImageCtrl.dispose();

    // Dispose tax controllers
    _taxControllers.forEach((_, controller) => controller.dispose());

    super.dispose();
  }

  /// Validate form data
  bool _validateForm() {
    if (!HotelManagementConfig.isValidHotelName(_nameCtrl.text)) {
      _showError(HotelManagementConfig.getHotelNameErrorMessage());
      return false;
    }
    if (!HotelManagementConfig.isValidCity(_cityCtrl.text)) {
      _showError(HotelManagementConfig.getCityErrorMessage());
      return false;
    }
    return true;
  }

  /// Show error message
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppTheme.errorColor),
    );
  }

  /// Save hotel data
  void _save() {
    if (!_validateForm()) return;

    // Validate contact email
    if (_contactEmailCtrl.text.isNotEmpty &&
        !_contactEmailCtrl.text.contains('@')) {
      _showError('Email liên hệ không hợp lệ');
      return;
    }

    // Parse amenities (mỗi dòng 1 tiện ích)
    final amenities = _amenitiesCtrl.text.isEmpty
        ? null
        : _amenitiesCtrl.text
              .split('\n')
              .map((a) => a.trim())
              .where((a) => a.isNotEmpty)
              .toList();

    // Parse gallery images (from textarea: mỗi dòng 1 URL)
    final galleryImages = _galleryImageCtrl.text.isEmpty
        ? null
        : _galleryImageCtrl.text
              .split('\n')
              .map((img) => img.trim())
              .where((img) => img.isNotEmpty)
              .toList();

    // Build tax config from controllers (only VAT and Service Tax)
    final taxConfig = <String, double>{};
    _taxControllers.forEach((key, controller) {
      taxConfig[key] = double.tryParse(controller.text) ?? 0.0;
    });

    // Create or update hotel
    final base =
        widget.hotel ??
        Hotel(id: 0, name: _nameCtrl.text, city: _cityCtrl.text);
    final result = base.copyWith(
      name: _nameCtrl.text,
      city: _cityCtrl.text,
      address: _addressCtrl.text.isEmpty ? null : _addressCtrl.text,
      contactPhone: _contactPhoneCtrl.text.isEmpty
          ? null
          : _contactPhoneCtrl.text,
      contactEmail: _contactEmailCtrl.text.isEmpty
          ? null
          : _contactEmailCtrl.text,
      timezone: _timezoneCtrl.text.isEmpty ? null : _timezoneCtrl.text,
      currency: _currencyCtrl.text.isEmpty ? null : _currencyCtrl.text,
      hotelDescription: _descCtrl.text.isEmpty ? null : _descCtrl.text,
      coverImage: _coverImageCtrl.text.isEmpty ? null : _coverImageCtrl.text,
      galleryImages: galleryImages,
      amenities: amenities,
      status: _status,
      taxConfigJson: taxConfig,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.hotel != null;
    final isMobile =
        MediaQuery.of(context).size.width <
        HotelManagementConfig.mobileBreakpoint;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 8,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(HotelManagementConfig.paddingLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(isEdit),
              const SizedBox(height: HotelManagementConfig.paddingSmall),
              const Divider(height: 1),
              const SizedBox(height: HotelManagementConfig.paddingLarge),

              // Basic Info Section
              _buildBasicInfoSection(isMobile),
              const SizedBox(height: HotelManagementConfig.paddingLarge),

              // Contact Info Section
              _buildContactInfoSection(isMobile),
              const SizedBox(height: HotelManagementConfig.paddingLarge),

              // Description & Image Section
              _buildDescriptionAndImageSection(),
              const SizedBox(height: HotelManagementConfig.paddingLarge),

              // Amenities & Gallery Section
              _buildAmenitiesAndGallerySection(),
              const SizedBox(height: HotelManagementConfig.paddingLarge),

              // Gallery Preview Section
              _buildGalleryPreviewSection(),
              const SizedBox(height: HotelManagementConfig.paddingLarge),

              // Tax Configuration Section
              _buildTaxSection(),
              const SizedBox(height: HotelManagementConfig.paddingLarge),

              // Action Buttons
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  /// Build header
  Widget _buildHeader(bool isEdit) {
    return Row(
      children: [
        Icon(Icons.business, color: AppTheme.primaryColor, size: 24),
        const SizedBox(width: HotelManagementConfig.paddingSmall),
        Expanded(
          child: Text(
            isEdit ? 'Chỉnh sửa khách sạn' : 'Tạo khách sạn mới',
            style: AppTheme.headingMedium,
          ),
        ),
        IconButton(
          splashRadius: 20,
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  /// Build basic information section
  Widget _buildBasicInfoSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thông tin cơ bản',
          style: AppTheme.headingSmall.copyWith(fontSize: 16),
        ),
        const SizedBox(height: HotelManagementConfig.paddingMedium),
        if (isMobile)
          Column(
            children: [
              _buildTextField(_nameCtrl, 'Tên khách sạn *', Icons.business),
              const SizedBox(height: HotelManagementConfig.paddingMedium),
              _buildTextField(_cityCtrl, 'Thành phố *', Icons.location_on),
              const SizedBox(height: HotelManagementConfig.paddingMedium),
              _buildTextField(_addressCtrl, 'Địa chỉ *', Icons.place),
              const SizedBox(height: HotelManagementConfig.paddingMedium),
              _buildTextField(_timezoneCtrl, 'Múi giờ', Icons.schedule),
              const SizedBox(height: HotelManagementConfig.paddingMedium),
              _buildTextField(_currencyCtrl, 'Tiền tệ', Icons.attach_money),
              const SizedBox(height: HotelManagementConfig.paddingMedium),
              _buildStatusDropdown(),
            ],
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      _nameCtrl,
                      'Tên khách sạn *',
                      Icons.business,
                    ),
                  ),
                  const SizedBox(width: HotelManagementConfig.paddingMedium),
                  Expanded(
                    child: _buildTextField(
                      _cityCtrl,
                      'Thành phố *',
                      Icons.location_on,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HotelManagementConfig.paddingMedium),
              // Full width Address field
              _buildTextField(_addressCtrl, 'Địa chỉ *', Icons.place),
              const SizedBox(height: HotelManagementConfig.paddingMedium),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      _timezoneCtrl,
                      'Múi giờ',
                      Icons.schedule,
                    ),
                  ),
                  const SizedBox(width: HotelManagementConfig.paddingMedium),
                  Expanded(
                    child: _buildTextField(
                      _currencyCtrl,
                      'Tiền tệ',
                      Icons.attach_money,
                    ),
                  ),
                  const SizedBox(width: HotelManagementConfig.paddingMedium),
                  Expanded(child: _buildStatusDropdown()),
                ],
              ),
            ],
          ),
      ],
    );
  }

  /// Build contact information section
  Widget _buildContactInfoSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thông tin liên hệ',
          style: AppTheme.headingSmall.copyWith(fontSize: 16),
        ),
        const SizedBox(height: HotelManagementConfig.paddingMedium),
        if (isMobile)
          Column(
            children: [
              _buildTextField(
                _contactEmailCtrl,
                'Email liên hệ *',
                Icons.email,
              ),
              const SizedBox(height: HotelManagementConfig.paddingMedium),
              _buildTextField(
                _contactPhoneCtrl,
                'Số điện thoại liên hệ *',
                Icons.phone,
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  _contactEmailCtrl,
                  'Email liên hệ *',
                  Icons.email,
                ),
              ),
              const SizedBox(width: HotelManagementConfig.paddingMedium),
              Expanded(
                child: _buildTextField(
                  _contactPhoneCtrl,
                  'Số điện thoại liên hệ *',
                  Icons.phone,
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// Build description and cover image preview section
  Widget _buildDescriptionAndImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mô tả & Ảnh bìa',
          style: AppTheme.headingSmall.copyWith(fontSize: 16),
        ),
        const SizedBox(height: HotelManagementConfig.paddingMedium),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left side: 2/3 width - Description & Cover Image URL
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTextField(
                    _descCtrl,
                    'Mô tả khách sạn',
                    Icons.description,
                    maxLines: 10,
                  ),
                  const SizedBox(height: HotelManagementConfig.paddingMedium),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          _coverImageCtrl,
                          'URL ảnh bìa',
                          Icons.image,
                        ),
                      ),
                      const SizedBox(width: HotelManagementConfig.paddingSmall),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _previewCoverImageUrl = _coverImageCtrl.text.trim();
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        label: const Text('Tải'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: HotelManagementConfig.paddingLarge),
            // Right side: 1/3 width - Image preview
            Expanded(flex: 1, child: _buildCoverImagePreview()),
          ],
        ),
      ],
    );
  }

  /// Build amenities and gallery input section (1/1 split)
  Widget _buildAmenitiesAndGallerySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tiện ích & Ảnh xem trước',
          style: AppTheme.headingSmall.copyWith(fontSize: 16),
        ),
        const SizedBox(height: HotelManagementConfig.paddingMedium),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left side: Amenities (1/2)
            Expanded(
              child: _buildTextField(
                _amenitiesCtrl,
                'Tiện ích (mỗi dòng 1 tiện ích)',
                Icons.star,
                maxLines: 10,
              ),
            ),
            const SizedBox(width: HotelManagementConfig.paddingLarge),
            // Right side: Gallery images (1/2)
            Expanded(
              child: _buildTextField(
                _galleryImageCtrl,
                'Ảnh xem trước (mỗi dòng 1 URL)',
                Icons.collections,
                maxLines: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build gallery preview thumbnails
  Widget _buildGalleryPreviewSection() {
    final List<String> images = _galleryImageCtrl.text.isEmpty
        ? []
        : _galleryImageCtrl.text
              .split('\n')
              .map((img) => img.trim())
              .where((img) => img.isNotEmpty)
              .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Xem trước ảnh (${images.length} ảnh)',
              style: AppTheme.headingSmall.copyWith(fontSize: 14),
            ),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _galleryRefreshCounter++;
                });
              },
              icon: const Icon(Icons.refresh, size: 16),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              label: const Text('Tải lại'),
            ),
          ],
        ),
        const SizedBox(height: HotelManagementConfig.paddingMedium),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: images.asMap().entries.map((entry) {
              final url = entry.value;
              return Padding(
                padding: const EdgeInsets.only(
                  right: HotelManagementConfig.paddingMedium,
                ),
                child: _buildGalleryThumbnail(url),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// Build cover image preview widget
  Widget _buildCoverImagePreview() {
    if (_previewCoverImageUrl == null || _previewCoverImageUrl!.isEmpty) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(
            HotelManagementConfig.borderRadius,
          ),
          color: Colors.grey.shade100,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_not_supported, size: 32, color: Colors.grey),
              const SizedBox(height: HotelManagementConfig.paddingSmall),
              const Text('Không có ảnh', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => _showFullscreenImage(_previewCoverImageUrl!),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          height: 300,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(
              HotelManagementConfig.borderRadius,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              HotelManagementConfig.borderRadius,
            ),
            child: ImageCacheService.buildCachedImage(
              _previewCoverImageUrl!,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  /// Build gallery thumbnail
  Widget _buildGalleryThumbnail(String url) {
    return GestureDetector(
      onTap: () => _showFullscreenImage(url),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 100,
          height: 100,
          key: ValueKey('$url-$_galleryRefreshCounter'),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(
              HotelManagementConfig.borderRadius,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              HotelManagementConfig.borderRadius,
            ),
            child: _buildCachedNetworkImage(url),
          ),
        ),
      ),
    );
  }

  /// Build cached network image with fallback
  Widget _buildCachedNetworkImage(String url) {
    return ImageCacheService.buildCachedImage(
      url,
      fit: BoxFit.cover,
      width: 100,
      height: 100,
    );
  }

  /// Build tax configuration section (1/3 width each)
  Widget _buildTaxSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cấu hình thuế',
          style: AppTheme.headingSmall.copyWith(fontSize: 16),
        ),
        const SizedBox(height: HotelManagementConfig.paddingMedium),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                _taxControllers['vat']!,
                'Thuế VAT',
                Icons.percent,
                suffixText: '%',
              ),
            ),
            const SizedBox(width: HotelManagementConfig.paddingMedium),
            Expanded(
              child: _buildTextField(
                _taxControllers['serviceTax']!,
                'Thuế dịch vụ',
                Icons.percent,
                suffixText: '%',
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build action buttons
  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        const SizedBox(height: HotelManagementConfig.paddingSmall),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            const SizedBox(width: HotelManagementConfig.paddingSmall),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Lưu'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build text field widget
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
    String? suffixText,
    String? helperText,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      minLines: maxLines == 1 ? 1 : null,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        prefixIcon: Icon(icon),
        suffixText: suffixText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            HotelManagementConfig.borderRadius,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: HotelManagementConfig.paddingMedium,
          vertical: HotelManagementConfig.paddingSmall,
        ),
      ),
    );
  }

  /// Build status dropdown
  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<String>(
      value: _status,
      decoration: InputDecoration(
        labelText: 'Trạng thái',
        prefixIcon: const Icon(Icons.info),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            HotelManagementConfig.borderRadius,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: HotelManagementConfig.paddingMedium,
          vertical: HotelManagementConfig.paddingSmall,
        ),
      ),
      items: HotelManagementConfig.statusLabels.entries
          .map(
            (entry) =>
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
          )
          .toList(),
      onChanged: (value) => setState(() => _status = value ?? 'ACTIVE'),
    );
  }

  /// Show fullscreen image viewer
  void _showFullscreenImage(String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: false,
      builder: (context) => FullscreenImageDialog(imageUrl: imageUrl),
    );
  }
}
