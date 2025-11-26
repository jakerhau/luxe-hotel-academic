import 'package:flutter/material.dart';
import 'package:luxe_guest_app/config/app_config.dart';
import 'dart:math' as math;

/// Draggable debug button widget
class DebugButton extends StatefulWidget {
  final VoidCallback onPressed;

  const DebugButton({
    super.key,
    required this.onPressed,
  });

  @override
  State<DebugButton> createState() => _DebugButtonState();
}

class _DebugButtonState extends State<DebugButton> {
  double _xPosition = 0;
  double _yPosition = 0;
  bool _isInitialized = false;

  @override
  Widget build(BuildContext context) {
    // Only show in development mode
    if (!AppConfig().isDevelopment) {
      return const SizedBox.shrink();
    }

    if (!_isInitialized) {
      // Initialize position at bottom right
      _xPosition = MediaQuery.of(context).size.width - 80;
      _yPosition = MediaQuery.of(context).size.height - 150;
      _isInitialized = true;
    }

    return Positioned(
      left: _xPosition,
      top: _yPosition,
      child: Draggable(
        feedback: _buildButton(isDragging: true),
        childWhenDragging: const SizedBox.shrink(),
        onDragEnd: (details) {
          setState(() {
            final screenWidth = MediaQuery.of(context).size.width;
            final screenHeight = MediaQuery.of(context).size.height;

            // Calculate new position
            double newX = details.offset.dx;
            double newY = details.offset.dy;

            // Constrain within screen bounds
            newX = math.max(0, math.min(newX, screenWidth - 60));
            newY = math.max(0, math.min(newY, screenHeight - 60));

            _xPosition = newX;
            _yPosition = newY;
          });
        },
        child: _buildButton(),
      ),
    );
  }

  Widget _buildButton({bool isDragging = false}) {
    return GestureDetector(
      onTap: isDragging ? null : widget.onPressed,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2196F3),
              Color(0xFF1976D2),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.bug_report,
            color: Colors.white,
            size: 30,
          ),
        ),
      ),
    );
  }
}
