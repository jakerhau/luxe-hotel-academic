import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/image_cache_service.dart';

class FullscreenImageDialog extends StatefulWidget {
  final String imageUrl;
  const FullscreenImageDialog({super.key, required this.imageUrl});

  @override
  State<FullscreenImageDialog> createState() => _FullscreenImageDialogState();
}

class _FullscreenImageDialogState extends State<FullscreenImageDialog> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).pop(),
        },
        child: Focus(
          autofocus: true,
          child: Stack(
            children: [
              // Background overlay (tap to dismiss)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(color: Colors.black.withValues(alpha: 0.7)),
                ),
              ),
              // Image with free zoom/pan, centered
              Positioned.fill(
                child: MouseRegion(
                  cursor: _isDragging
                      ? SystemMouseCursors.grabbing
                      : SystemMouseCursors.grab,
                  child: InteractiveViewer(
                    panEnabled: true,
                    constrained: false,
                    boundaryMargin: const EdgeInsets.all(double.infinity),
                    minScale: 0.5,
                    maxScale: 6,
                    onInteractionStart: (_) => setState(() => _isDragging = true),
                    onInteractionEnd: (_) => setState(() => _isDragging = false),
                    child: Align(
                      alignment: Alignment.center,
                      child: ImageCacheService.buildCachedImage(
                        widget.imageUrl,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              // Close button
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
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
