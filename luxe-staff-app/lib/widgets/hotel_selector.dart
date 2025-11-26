import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/providers/hotel_providers.dart';
import 'package:ho_su_connect/models/hotel.dart';

/// A small, reusable Hotel selector button used in headers.
///
/// Responsibilities (Single Responsibility):
/// - Display current selected hotel name (or loading state)
/// - Open a dialog to pick a hotel and notify parent via [onChanged]
class HotelSelector extends ConsumerWidget {
  final int? selectedHotelId;
  final ValueChanged<int?> onChanged;
  final EdgeInsetsGeometry? padding;

  const HotelSelector({
    super.key,
    required this.selectedHotelId,
    required this.onChanged,
    this.padding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hotelsAsync = ref.watch(hotelsProvider);

    return hotelsAsync.when(
      data: (List<Hotel> hotels) {
        final name = (selectedHotelId == null)
            ? 'Chọn khách sạn'
            : (hotels.isEmpty
                  ? 'Chọn khách sạn'
                  : hotels
                        .firstWhere(
                          (h) => h.id == selectedHotelId,
                          orElse: () => hotels.first,
                        )
                        .name);

        return Padding(
          padding: padding ?? EdgeInsets.zero,
          child: OutlinedButton.icon(
            onPressed: () => _openSelectorDialog(context, hotels),
            icon: const Icon(Icons.business, size: 18),
            label: Text(name),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        );
      },
      loading: () => Padding(
        padding: padding ?? EdgeInsets.zero,
        child: OutlinedButton.icon(
          onPressed: null,
          icon: const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: const Text('...'),
        ),
      ),
      error: (e, _) => Padding(
        padding: padding ?? EdgeInsets.zero,
        child: OutlinedButton.icon(
          onPressed: () async {
            await ref.read(hotelsProvider.notifier).refresh();
          },
          icon: const Icon(Icons.error_outline, size: 18, color: Colors.red),
          label: const Text('Lỗi khách sạn'),
        ),
      ),
    );
  }

  void _openSelectorDialog(BuildContext context, List hotels) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 8,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with icon
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.business,
                                color: Colors.blue[700],
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Chọn khách sạn',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Lựa chọn khách sạn để quản lý',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.grey[100],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Hotel list
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: hotels.length,
                  separatorBuilder: (context, index) =>
                      Divider(height: 1, indent: 16, endIndent: 16),
                  itemBuilder: (context, index) {
                    final hotel = hotels[index];
                    final isSelected = selectedHotelId == hotel.id;
                    return Material(
                      color: isSelected ? Colors.blue[50] : Colors.white,
                      child: InkWell(
                        onTap: () {
                          onChanged(hotel.id);
                          Navigator.of(context).pop();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              // Hotel icon/indicator
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.blue[700]
                                      : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.hotel,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.grey,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Hotel info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hotel.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? Colors.blue[700]
                                                : Colors.black87,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      hotel.city ?? '—',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Selection indicator
                              if (isSelected)
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[700],
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                )
                              else
                                Icon(
                                  Icons.radio_button_unchecked,
                                  color: Colors.grey[400],
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              // Footer with action button
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Đóng'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
