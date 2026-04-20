import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';

class GlassPrimaryButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final Future<void> Function()? onSlide;
  final BaseAppColors colors;
  final bool enableSlide;

  const GlassPrimaryButton({
    Key? key,
    required this.text,
    required this.colors,
    this.onTap,
    this.onSlide,
    this.enableSlide = false,
  }) : super(key: key);

  @override
  State<GlassPrimaryButton> createState() => _GlassPrimaryButtonState();
}

class _GlassPrimaryButtonState extends State<GlassPrimaryButton>
    with SingleTickerProviderStateMixin {
  double _dragValue = 0.0;
  double _maxWidth = 0.0;
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _maxWidth = constraints.maxWidth;
        return Container(
          height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: widget.colors.accent.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  // Semi-transparent darker gradient
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1B5E20)
                          .withValues(alpha: 0.85), // Dark Green
                      widget.colors.accent.withValues(alpha: 0.85), // Accent
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1.0,
                  ),
                ),
                child: widget.enableSlide
                    ? _buildSlideContent()
                    : _buildButtonContent(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildButtonContent() {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 64,
        alignment: Alignment.center,
        child: Text(
          widget.text,
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSlideContent() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Text Label
        AnimatedOpacity(
          opacity: _dragValue > 0.5 ? 0.0 : 1.0 - _dragValue * 2,
          duration: const Duration(milliseconds: 200),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.arrow_back_ios_rounded,
                  color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text(
                widget.text,
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),

        // Progress Background (Optional, reveals as you slide)
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: _maxWidth * _dragValue + 64, // +64 for handle width
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(32),
            ),
          ),
        ),

        // Slider Handle
        Positioned(
          right: (_maxWidth - 64) * _dragValue,
          child: GestureDetector(
            onHorizontalDragUpdate: (details) {
              if (_submitted) return;
              setState(() {
                double delta = -details.primaryDelta! / (_maxWidth - 64);
                _dragValue += delta;
                _dragValue = _dragValue.clamp(0.0, 1.0);
              });
            },
            onHorizontalDragEnd: (details) async {
              if (_submitted) return;
              if (_dragValue > 0.7) {
                setState(() {
                  _dragValue = 1.0;
                  _submitted = true;
                });

                // Await the navigation, then reset
                if (widget.onSlide != null) {
                  await widget.onSlide!();
                }

                // Reset state after returning
                if (mounted) {
                  setState(() {
                    _submitted = false;
                    _dragValue = 0.0;
                  });
                }
              } else {
                setState(() {
                  _dragValue = 0.0;
                });
              }
            },
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: widget.colors.accent,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
