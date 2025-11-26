import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/hotel.dart';
import '../../providers/hotel_providers.dart';
import '../../utils/app_theme.dart';
import '../../widgets/hotel_detail_dialog.dart';
import '../../widgets/hotel_form_dialog.dart';
import '../../widgets/fullscreen_image_dialog.dart';

class HotelManagementScreen extends ConsumerWidget {
  const HotelManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hotelsAsync = ref.watch(hotelsProvider);

    return Scaffold(
      body: Column(
        children: [
          // Header
          _buildHeader(context, ref),
          // Content
          Expanded(
            child: hotelsAsync.when(
              data: (hotels) {
                if (hotels.isEmpty) {
                  return _buildEmptyState(context);
                }
                return _buildCardGrid(context, ref, hotels);
              },
              error: (e, st) => _buildErrorState(context, e),
              loading: () => _buildLoadingState(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: AppTheme.borderColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.business, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Quản lý Khách sạn',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => ref.read(hotelsProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Làm mới'),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () async {
              final created = await showDialog<Hotel>(
                context: context,
                builder: (_) => const HotelFormDialog(),
              );
              if (created != null) {
                await ref.read(hotelsProvider.notifier).addHotel(created);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✓ Khách sạn được tạo thành công'),
                      backgroundColor: AppTheme.successColor,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Tạo khách sạn'),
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

  Widget _buildCardGrid(
    BuildContext context,
    WidgetRef ref,
    List<Hotel> hotels,
  ) {
    const spacing = 24.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth =
            constraints.maxWidth - spacing * 2; // padding L+R
        int columns;
        if (availableWidth < 600) {
          columns = 1;
        } else if (availableWidth < 1200) {
          columns = 2;
        } else {
          columns = 3;
        }
        final itemWidth = (availableWidth - spacing * (columns - 1)) / columns;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(spacing),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: hotels
                .map(
                  (h) => SizedBox(
                    width: itemWidth,
                    child: _buildHotelCard(context, ref, h),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  Widget _buildHotelCard(BuildContext context, WidgetRef ref, Hotel hotel) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image section (fixed height, centered, cover)
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: _buildCardImage(context, hotel.coverImage),
            ),
          ),
          // Content section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        hotel.name,
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.getStatusColor(
                          hotel.status,
                        ).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        AppTheme.getStatusLabel(hotel.status),
                        style: AppTheme.caption.copyWith(
                          color: AppTheme.getStatusColor(hotel.status),
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // City
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(hotel.city, style: AppTheme.caption),
                  ],
                ),
                const SizedBox(height: 8),
                // Description preview
                if (hotel.hotelDescription != null &&
                    hotel.hotelDescription!.isNotEmpty)
                  Text(
                    hotel.hotelDescription!,
                    style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                // Amenities chips (limited)
                if (hotel.amenities != null && hotel.amenities!.isNotEmpty)
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: hotel.amenities!
                        .take(2)
                        .map(
                          (a) => Chip(
                            label: Text(
                              a,
                              style: AppTheme.caption.copyWith(fontSize: 10),
                            ),
                            backgroundColor: Colors.grey.shade100,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
          // Action buttons
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Tooltip(
                  message: 'Xem chi tiết',
                  child: IconButton(
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    color: Colors.blue,
                    onPressed: () => _showDetailDialog(context, hotel),
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
                Tooltip(
                  message: 'Chỉnh sửa',
                  child: IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    color: Colors.blue,
                    onPressed: () async {
                      final updated = await showDialog<Hotel>(
                        context: context,
                        builder: (_) => HotelFormDialog(hotel: hotel),
                      );
                      if (updated != null) {
                        await ref
                            .read(hotelsProvider.notifier)
                            .updateHotel(updated);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✓ Cập nhật thành công'),
                              backgroundColor: AppTheme.successColor,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    },
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
                Tooltip(
                  message: 'Xóa',
                  child: IconButton(
                    icon: const Icon(Icons.delete_outlined, size: 18),
                    color: AppTheme.errorColor,
                    onPressed: () => _showDeleteConfirm(context, ref, hotel),
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardImage(BuildContext context, String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 8),
            Text(
              'Không có ảnh',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => showDialog(
        context: context,
        barrierColor: Colors.transparent,
        barrierDismissible: false,
        builder: (_) => FullscreenImageDialog(imageUrl: imageUrl),
      ),
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.broken_image_outlined,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 8),
                Text(
                  'Lỗi tải ảnh',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: 30,
              height: 30,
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
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.business_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Chưa có khách sạn nào',
            style: AppTheme.headingSmall.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text('Tạo khách sạn đầu tiên để bắt đầu', style: AppTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: SizedBox(
        width: 40,
        height: 40,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: AppTheme.errorColor.withOpacity(0.6),
          ),
          const SizedBox(height: 16),
          Text('Lỗi khi tải dữ liệu', style: AppTheme.headingSmall),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: AppTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, WidgetRef ref, Hotel hotel) {
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.errorColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.warning_rounded,
                        color: AppTheme.errorColor,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Xóa khách sạn', style: AppTheme.headingMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Hành động này không thể hoàn tác',
                            style: AppTheme.bodyMedium.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Content
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.errorColor.withOpacity(0.1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bạn sắp xóa khách sạn:',
                        style: AppTheme.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hotel.name,
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.errorColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Confirmation input
                Text(
                  'Để xác nhận, hãy nhập tên khách sạn:',
                  style: AppTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmCtrl,
                  decoration: InputDecoration(
                    hintText: hotel.name,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        confirmCtrl.dispose();
                        Navigator.pop(context);
                      },
                      child: const Text('Hủy'),
                    ),
                    const SizedBox(width: 12),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: confirmCtrl,
                      builder: (context, value, child) {
                        final isEnabled =
                            value.text.trim() == hotel.name.trim();
                        return FilledButton(
                          onPressed: isEnabled
                              ? () async {
                                  Navigator.pop(context);
                                  confirmCtrl.dispose();
                                  await ref
                                      .read(hotelsProvider.notifier)
                                      .deleteHotel(hotel.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('✓ Xóa thành công'),
                                        backgroundColor: AppTheme.successColor,
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                }
                              : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.errorColor,
                            disabledBackgroundColor: Colors.grey.shade300,
                          ),
                          child: const Text('Xóa'),
                        );
                      },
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

  void _showDetailDialog(BuildContext context, Hotel hotel) {
    showDialog(
      context: context,
      builder: (context) => HotelDetailDialog(hotel: hotel),
    );
  }
}
