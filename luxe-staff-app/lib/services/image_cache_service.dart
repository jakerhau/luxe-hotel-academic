// ============================================
// LUXE STAFF APP - Image Cache Service
// ============================================
// Service for managing image caching and preloading
// Provides automatic image caching for better performance

import 'package:flutter/material.dart';

/// Image Cache Service
/// Manages image caching strategy and preloading
class ImageCacheService {
  static const int maxCacheSize = 50 * 1024 * 1024; // 50 MB
  static const int maxCacheCount = 100;

  /// Initialize image cache
  static void initializeCache() {
    // Configure Flutter's built-in image cache
    imageCache.maximumSize = maxCacheCount;
    imageCache.maximumSizeBytes = maxCacheSize;
  }

  /// Preload image from URL
  static Future<void> preloadImage(
    BuildContext context,
    String imageUrl,
  ) async {
    try {
      final imageProvider = NetworkImage(imageUrl);
      await precacheImage(imageProvider, context);
    } catch (e) {
      debugPrint('Error preloading image: $e');
    }
  }

  /// Preload multiple images
  static Future<void> preloadImages(
    BuildContext context,
    List<String> imageUrls,
  ) async {
    for (final url in imageUrls) {
      await preloadImage(context, url);
    }
  }

  /// Clear image cache
  static void clearCache() {
    imageCache.clear();
    imageCache.clearLiveImages();
  }

  /// Get cache info
  static String getCacheInfo() {
    return 'Cache: ${imageCache.currentSize} images, '
        '${(imageCache.currentSizeBytes / 1024 / 1024).toStringAsFixed(2)} MB';
  }

  /// Build cached network image widget
  /// With automatic caching and error handling
  static Widget buildCachedImage(
    String url, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
    String? semanticLabel,
    VoidCallback? onLoaded,
  }) {
    return Image.network(
      url,
      fit: fit,
      width: width,
      height: height,
      semanticLabel: semanticLabel,
      cacheWidth: (width != null && width.isFinite) ? width.toInt() : null,
      cacheHeight: (height != null && height.isFinite) ? height.toInt() : null,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          onLoaded?.call();
          return child;
        }
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Error loading image: $url, Error: $error');
        return Container(
          width: width,
          height: height,
          color: Colors.grey.shade100,
          child: Center(
            child: Icon(
              Icons.error_outline,
              color: Colors.red.shade300,
              size: 32,
            ),
          ),
        );
      },
    );
  }
}
