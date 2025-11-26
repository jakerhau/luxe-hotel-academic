// ============================================
// LUXE STAFF APP - Room Type Form Dialog
// Create and edit room type dialog
// ============================================

import 'package:flutter/material.dart';
import 'package:ho_su_connect/config/room_type_management_config.dart';
import 'package:ho_su_connect/models/room_type.dart';
import '../services/image_cache_service.dart';
import 'fullscreen_image_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hotel_providers.dart';

class RoomTypeFormDialog extends ConsumerStatefulWidget {
  final RoomType? roomType;
  final int? initialHotelId;
  final ValueChanged<RoomType> onSave;
  final VoidCallback? onCancel;

  const RoomTypeFormDialog({
    super.key,
    this.roomType,
    this.initialHotelId,
    required this.onSave,
    this.onCancel,
  });

  @override
  ConsumerState<RoomTypeFormDialog> createState() => _RoomTypeFormDialogState();
}

class _RoomTypeFormDialogState extends ConsumerState<RoomTypeFormDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _amenitiesController;
  late TextEditingController _coverImageController;
  late TextEditingController _galleryImageController;
  late int _selectedCapacity;
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  String? _previewCoverImageUrl;
  int _galleryRefreshCounter = 0;

  @override
  void initState() {
    super.initState();
    // Initialize image cache
    ImageCacheService.initializeCache();
    _nameController = TextEditingController(text: widget.roomType?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.roomType?.description ?? '',
    );
    _amenitiesController = TextEditingController(
      text: RoomTypeManagementConfig.formatAmenities(
        widget.roomType?.amenities,
      ),
    );
    _coverImageController = TextEditingController(
      text: widget.roomType?.coverImage ?? '',
    );
    _galleryImageController = TextEditingController(
      text: widget.roomType?.galleryImages?.join('\n') ?? '',
    );
    _previewCoverImageUrl = widget.roomType?.coverImage;
    _selectedCapacity = widget.roomType?.capacity ?? 2;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _amenitiesController.dispose();
    _coverImageController.dispose();
    _galleryImageController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;

    final amenities = RoomTypeManagementConfig.parseAmenities(
      _amenitiesController.text,
    );

    // Parse gallery images (one per line)
    final galleryText = _galleryImageController.text.trim();
    final galleryImages = galleryText.isEmpty
        ? null
        : galleryText
              .split('\n')
              .map((line) => line.trim())
              .where((line) => line.isNotEmpty)
              .toList();

    final roomType = RoomType(
      id: widget.roomType?.id ?? 0,
      hotelId: widget.roomType?.hotelId ?? widget.initialHotelId ?? 0,
      code:
          widget.roomType?.code ??
          'RT-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      capacity: _selectedCapacity,
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      amenities: amenities.isEmpty ? null : amenities,
      coverImage: _coverImageController.text.trim().isEmpty
          ? null
          : _coverImageController.text.trim(),
      galleryImages: galleryImages,
      createdAt: widget.roomType?.createdAt,
      updatedAt: DateTime.now(),
    );

    widget.onSave(roomType);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.roomType != null;
    final title = isEdit
        ? RoomTypeManagementConfig.titleEdit
        : RoomTypeManagementConfig.titleCreate;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          RoomTypeManagementConfig.borderRadius,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context, title),
              const Divider(height: 1),
              // Form
              Padding(
                padding: const EdgeInsets.all(
                  RoomTypeManagementConfig.defaultPadding,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Hotel (read-only)
                          Expanded(flex: 3, child: _buildHotelField()),
                          const SizedBox(width: 16),
                          // Code (read-only for edit)
                          if (isEdit) ...[
                            Expanded(flex: 1, child: _buildCodeField()),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Name and Capacity
                      _buildNameAndCapacity(),
                      const SizedBox(height: 16),
                      // Description
                      _buildDescriptionField(),
                      const SizedBox(height: 16),
                      // Amenities
                      _buildAmenitiesField(),
                      const SizedBox(height: 16),
                      // Cover Image and Preview
                      _buildCoverImageSection(),
                      const SizedBox(height: 16),
                      // Gallery Images
                      _buildGalleryImagesSection(),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              // Footer
              _buildFooter(context, isEdit),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.all(RoomTypeManagementConfig.defaultPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              widget.onCancel?.call();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCodeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          RoomTypeManagementConfig.labelCode,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            widget.roomType?.code ?? '',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildHotelField() {
    final hotelsAsync = ref.watch(hotelsProvider);
    return hotelsAsync.when(
      data: (hotels) {
        final hotelId = widget.initialHotelId ?? widget.roomType?.hotelId ?? 0;

        dynamic selectedHotel;
        try {
          selectedHotel = hotels.firstWhere((h) => h.id == hotelId);
        } catch (e) {
          selectedHotel = hotels.isNotEmpty ? hotels.first : null;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Khách sạn',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                selectedHotel?.name ?? 'Chưa chọn khách sạn',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Khách sạn',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const SizedBox(
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ],
      ),
      error: (_, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Khách sạn',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'Lỗi tải khách sạn',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameAndCapacity() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: RoomTypeManagementConfig.labelName,
              hintText: RoomTypeManagementConfig.hintName,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return RoomTypeManagementConfig.msgNameRequired;
              }
              if (!RoomTypeManagementConfig.isValidName(value)) {
                return RoomTypeManagementConfig.msgNameTooShort;
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: DropdownButtonFormField<int>(
            value: _selectedCapacity,
            decoration: InputDecoration(
              labelText: RoomTypeManagementConfig.labelCapacity,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            items: RoomTypeManagementConfig.capacityOptions
                .map(
                  (cap) =>
                      DropdownMenuItem(value: cap, child: Text('$cap người')),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedCapacity = value);
              }
            },
            validator: (value) {
              if (value == null ||
                  !RoomTypeManagementConfig.isValidCapacity(value)) {
                return RoomTypeManagementConfig.msgCapacityInvalid;
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: InputDecoration(
        labelText: RoomTypeManagementConfig.labelDescription,
        hintText: RoomTypeManagementConfig.hintDescription,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
      ),
      maxLines: 4,
      validator: (value) {
        if (!RoomTypeManagementConfig.isValidDescription(value)) {
          return RoomTypeManagementConfig.msgDescriptionTooLong;
        }
        return null;
      },
    );
  }

  Widget _buildAmenitiesField() {
    return TextFormField(
      controller: _amenitiesController,
      decoration: InputDecoration(
        labelText: RoomTypeManagementConfig.labelAmenities,
        hintText: RoomTypeManagementConfig.hintAmenities,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        helperText: 'Mỗi dòng một tiện ích',
      ),
      maxLines: 5,
    );
  }

  Widget _buildCoverImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ảnh bìa',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left: URL input
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _coverImageController,
                          decoration: InputDecoration(
                            labelText: 'URL ảnh bìa',
                            hintText: 'https://example.com/image.jpg',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            prefixIcon: const Icon(Icons.image),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _previewCoverImageUrl = _coverImageController.text
                                .trim();
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tải'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Right: Preview
            Expanded(child: _buildCoverImagePreview()),
          ],
        ),
      ],
    );
  }

  Widget _buildCoverImagePreview() {
    final url = _previewCoverImageUrl;
    if (url == null || url.isEmpty) {
      return Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Chưa có ảnh',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => FullscreenImageDialog(imageUrl: url),
        );
      },
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[200],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'Lỗi tải ảnh',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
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
    );
  }

  Widget _buildGalleryImagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Thư viện ảnh',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _galleryRefreshCounter++;
                });
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Tải ảnh'),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _galleryImageController,
          decoration: InputDecoration(
            labelText: 'Danh sách URL ảnh (mỗi dòng 1 ảnh)',
            hintText:
                'https://example.com/image1.jpg\nhttps://example.com/image2.jpg',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
            prefixIcon: const Icon(Icons.photo_library),
          ),
          maxLines: 4,
        ),
        const SizedBox(height: 12),
        // Gallery Preview
        _buildGalleryPreview(),
      ],
    );
  }

  Widget _buildGalleryPreview() {
    final text = _galleryImageController.text.trim();
    if (text.isEmpty) {
      return Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: Text(
            'Chưa có ảnh trong thư viện',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ),
      );
    }

    final urls = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (urls.isEmpty) {
      return Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: Text(
            'Chưa có ảnh trong thư viện',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ),
      );
    }

    return SizedBox(
      key: ValueKey(_galleryRefreshCounter),
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        itemBuilder: (context, index) {
          final url = urls[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => FullscreenImageDialog(imageUrl: url),
                );
              },
              child: Container(
                width: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image,
                              size: 32,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Lỗi',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 10,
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
                            strokeWidth: 2,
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
          );
        },
      ),
    );
  }

  Widget _buildFooter(BuildContext context, bool isEdit) {
    return Padding(
      padding: const EdgeInsets.all(RoomTypeManagementConfig.defaultPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _isLoading
                ? null
                : () {
                    widget.onCancel?.call();
                    Navigator.of(context).pop();
                  },
            child: const Text(RoomTypeManagementConfig.btnCancel),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: _isLoading ? null : _handleSave,
            icon: _isLoading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Icon(isEdit ? Icons.save : Icons.add),
            label: Text(
              isEdit
                  ? RoomTypeManagementConfig.btnUpdate
                  : RoomTypeManagementConfig.btnAdd,
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
