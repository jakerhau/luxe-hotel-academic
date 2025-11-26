// ============================================
// LUXE STAFF APP - Hotel Detail Dialog Widget
// ============================================
// Separate widget for hotel detail display
// Follows Single Responsibility Principle

import 'package:flutter/material.dart';
import '../models/hotel.dart';
import '../config/hotel_management_config.dart';
import '../utils/app_theme.dart';
import '../services/hotel_image_service.dart';
import '../services/image_cache_service.dart';
import 'fullscreen_image_dialog.dart';

/// Hotel Detail Dialog Widget
/// Shows comprehensive hotel information in a modal dialog
/// Follows Single Responsibility: only displays hotel details
class HotelDetailDialog extends StatefulWidget {
  final Hotel hotel;

  const HotelDetailDialog({super.key, required this.hotel});

  @override
  State<HotelDetailDialog> createState() => _HotelDetailDialogState();
}

class _HotelDetailDialogState extends State<HotelDetailDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: DialogConfig.getMaxWidth(MediaQuery.of(context).size.width),
          maxHeight: DialogConfig.getMaxHeight(
            MediaQuery.of(context).size.height,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(
                  HotelManagementConfig.paddingMedium,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImage(),
                    const SizedBox(height: HotelManagementConfig.paddingMedium),
                    _buildBasicInfo(),
                    _buildDescription(),
                    _buildAmenities(),
                    _buildGalleryImages(),
                    _buildTaxConfiguration(),
                  ],
                ),
              ),
            ),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  /// Build header with title and close button
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(HotelManagementConfig.paddingMedium),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(HotelManagementConfig.borderRadius),
          topRight: Radius.circular(HotelManagementConfig.borderRadius),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.business, color: AppTheme.primaryColor),
          const SizedBox(width: HotelManagementConfig.paddingSmall),
          Expanded(
            child: Text(
              widget.hotel.name,
              style: AppTheme.headingMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  /// Build hotel image section
  Widget _buildImage() {
    if (widget.hotel.coverImage == null) {
      return const SizedBox.shrink();
    }
    return GestureDetector(
      onTap: () => _showFullscreenImage(widget.hotel.coverImage!),
      child: HotelImageService.loadImage(
        imageUrl: widget.hotel.coverImage,
        height: HotelImageConfig.getImageHeight(),
        width: double.infinity,
        borderRadius: BorderRadius.circular(HotelManagementConfig.borderRadius),
      ),
    );
  }

  /// Build basic information section
  Widget _buildBasicInfo() {
    return Column(
      children: [
        _detailRow('Thành phố', widget.hotel.city),
        if (widget.hotel.address != null)
          _detailRow('Địa chỉ', widget.hotel.address!),
        if (widget.hotel.contactEmail != null)
          _detailRow('Email liên hệ', widget.hotel.contactEmail!),
        if (widget.hotel.contactPhone != null)
          _detailRow('SĐT liên hệ', widget.hotel.contactPhone!),
        _detailRow('Múi giờ', widget.hotel.timezone ?? '-'),
        _detailRow('Tiền tệ', widget.hotel.currency ?? '-'),
        _detailRow(
          'Trạng thái',
          HotelManagementConfig.getStatusLabel(widget.hotel.status),
        ),
      ],
    );
  }

  /// Build description section
  Widget _buildDescription() {
    if (widget.hotel.hotelDescription == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: HotelManagementConfig.paddingSmall),
        Text(
          'Mô tả',
          style: AppTheme.caption.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: HotelManagementConfig.paddingSmall / 2),
        Text(widget.hotel.hotelDescription!),
      ],
    );
  }

  /// Build amenities section
  Widget _buildAmenities() {
    if (widget.hotel.amenities == null || widget.hotel.amenities!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: HotelManagementConfig.paddingSmall),
        Text(
          'Tiện ích',
          style: AppTheme.caption.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: HotelManagementConfig.paddingSmall),
        Wrap(
          spacing: HotelManagementConfig.paddingSmall,
          children: widget.hotel.amenities!
              .map(
                (amenity) => Chip(
                  label: Text(amenity),
                  backgroundColor: Colors.grey.shade100,
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  /// Build gallery images section
  Widget _buildGalleryImages() {
    if (widget.hotel.galleryImages == null ||
        widget.hotel.galleryImages!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: HotelManagementConfig.paddingSmall),
        Text(
          'Ảnh xem trước',
          style: AppTheme.caption.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: HotelManagementConfig.paddingSmall),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: widget.hotel.galleryImages!.map((imageUrl) {
              return Padding(
                padding: const EdgeInsets.only(
                  right: HotelManagementConfig.paddingSmall,
                ),
                child: _buildGalleryThumbnail(imageUrl),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// Build gallery thumbnail with tap to fullscreen
  Widget _buildGalleryThumbnail(String imageUrl) {
    return GestureDetector(
      onTap: () => _showFullscreenImage(imageUrl),
      child: Container(
        width: 80,
        height: 80,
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
            imageUrl,
            fit: BoxFit.cover,
            width: 80,
            height: 80,
          ),
        ),
      ),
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

  /// Build tax configuration section
  Widget _buildTaxConfiguration() {
    if (widget.hotel.taxConfigJson == null ||
        widget.hotel.taxConfigJson!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: HotelManagementConfig.paddingSmall),
        Text(
          'Cấu hình thuế',
          style: AppTheme.caption.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: HotelManagementConfig.paddingSmall),
        ...widget.hotel.taxConfigJson!.entries.map((entry) {
          final label = HotelManagementConfig.getTaxLabel(entry.key);
          final value = entry.value;
          return Padding(
            padding: const EdgeInsets.symmetric(
              vertical: HotelManagementConfig.paddingSmall / 2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label),
                Text(
                  '$value%',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  /// Build footer with close button
  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(HotelManagementConfig.paddingSmall),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  /// Helper widget to display a detail row (label: value)
  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: HotelManagementConfig.paddingSmall / 2,
      ),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.bodyMedium,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

// Removed local fullscreen dialog to keep DRY; using shared FullscreenImageDialog
