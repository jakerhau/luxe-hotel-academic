// ============================================
// LUXE STAFF APP - Hotel Image Service
// ============================================
// Handles all hotel image loading and display
// Follows Single Responsibility Principle

import 'package:flutter/material.dart';
import '../config/hotel_management_config.dart';

/// Service class for handling hotel images
/// Follows Single Responsibility Principle: only handles image operations
class HotelImageService {
  /// Private constructor - use static methods only
  HotelImageService._();

  /// Load image with fallback support
  /// Returns a widget that displays image with proper error handling
  static Widget loadImage({
    required String? imageUrl,
    required double height,
    required double width,
    BoxFit fit = BoxFit.cover,
    BorderRadiusGeometry? borderRadius,
  }) {
    final radius =
        borderRadius ??
        BorderRadius.circular(HotelManagementConfig.borderRadius);

    // If no URL provided, show placeholder
    if (imageUrl == null || imageUrl.isEmpty) {
      return _buildPlaceholder(height, width, radius);
    }

    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        imageUrl,
        height: height,
        width: width,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            height: height,
            width: width,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: radius,
            ),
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
        errorBuilder: (_, __, ___) => _buildFallback(height, width, radius),
      ),
    );
  }

  /// Build placeholder when no image URL provided
  static Widget _buildPlaceholder(
    double height,
    double width,
    BorderRadiusGeometry borderRadius,
  ) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: borderRadius,
      ),
      child: Icon(Icons.image, color: Colors.grey.shade400, size: height / 4),
    );
  }

  /// Build fallback image when network image fails
  static Widget _buildFallback(
    double height,
    double width,
    BorderRadiusGeometry borderRadius,
  ) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        ImageConfig.getFallbackImagePath(),
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            _buildErrorPlaceholder(height, width, borderRadius),
      ),
    );
  }

  /// Build error placeholder when both network and asset fail
  static Widget _buildErrorPlaceholder(
    double height,
    double width,
    BorderRadiusGeometry borderRadius,
  ) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: borderRadius,
      ),
      child: Icon(
        Icons.image_not_supported,
        color: Colors.grey.shade400,
        size: height / 4,
      ),
    );
  }

  /// Get optimized image dimensions based on container
  static Size getOptimalImageSize({
    required double containerWidth,
    required double containerHeight,
    double aspectRatio = 16 / 9,
  }) {
    final calculatedHeight = containerWidth / aspectRatio;
    final finalHeight = calculatedHeight.clamp(100.0, containerHeight);
    return Size(containerWidth, finalHeight);
  }
}

/// Image configuration helper
class HotelImageConfig {
  static double getImageHeight() {
    return HotelManagementConfig.imagePreviewHeight.toDouble();
  }

  static String getFallbackImagePath() {
    return HotelManagementConfig.fallbackImagePath;
  }

  static double getImageAspectRatio() {
    return HotelManagementConfig.imageAspectRatio;
  }
}
