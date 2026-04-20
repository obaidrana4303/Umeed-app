import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../themes/app_colors.dart';
import '../../features/startup/logic.dart';

enum ButtonType { primary, secondary, ghost, danger }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final ButtonType type;
  final String? icon;
  final double? width;
  final double? height;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.icon,
    this.width,
    this.height,
  }) : super(key: key);

  Color _getBackgroundColor() {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    switch (type) {
      case ButtonType.primary:
        return controller.isSwitched.value
            ? darkColors.accent2
            : lightColors.accent2;
      case ButtonType.secondary:
        return controller.isSwitched.value
            ? darkColors.panel
            : lightColors.panel;
      case ButtonType.ghost:
        return Colors.transparent;
      case ButtonType.danger:
        return const Color(0xFFD32F2F); // Material Red 700
    }
  }

  Color _getForegroundColor() {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    switch (type) {
      case ButtonType.primary:
      case ButtonType.danger:
        return Colors.white;
      case ButtonType.secondary:
      case ButtonType.ghost:
        return controller.isSwitched.value
            ? darkColors.accent
            : lightColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    return Obx(() {
      final screenHeight = MediaQuery.of(context).size.height;
      final defaultHeight =
          screenHeight * 0.065; // Approx 52px on typical screens

      // Calculate dynamic padding based on height
      final targetHeight = height ?? defaultHeight;
      final bool isSmallButton = targetHeight < 40;
      final EdgeInsetsGeometry padding = isSmallButton
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 0)
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 14);

      return SizedBox(
        width: width,
        height: targetHeight,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: _getBackgroundColor(),
            foregroundColor: _getForegroundColor(),
            elevation: type == ButtonType.ghost ? 0 : 4,
            shadowColor:
                (type == ButtonType.primary || type == ButtonType.danger)
                    ? (controller.isSwitched.value
                        ? darkColors.accent2.withValues(alpha: 0.4)
                        : lightColors.accent2.withValues(alpha: 0.4))
                    : Colors.black12,
            padding: padding,
            minimumSize: isSmallButton ? const Size(0, 0) : null,
            tapTargetSize: isSmallButton ? MaterialTapTargetSize.shrinkWrap : null,
            visualDensity: isSmallButton ? VisualDensity.compact : null,
            splashFactory: InkRipple.splashFactory,
            overlayColor:
                (type == ButtonType.primary || type == ButtonType.danger)
                    ? Colors.white.withValues(alpha: 0.2)
                    : (controller.isSwitched.value
                        ? darkColors.accent2.withValues(alpha: 0.2)
                        : lightColors.accent2.withValues(alpha: 0.2)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(isSmallButton ? 8 : 14),
              side: type == ButtonType.ghost
                  ? BorderSide(
                      color: controller.isSwitched.value
                          ? darkColors.accent
                          : lightColors.accent,
                      width: 2,
                    )
                  : type == ButtonType.secondary
                      ? BorderSide(
                          color: controller.isSwitched.value
                              ? darkColors.accent
                              : lightColors.accent,
                          width: 2,
                        )
                      : BorderSide.none,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Text(
                    icon!,
                    style: isSmallButton
                        ? const TextStyle(fontSize: 14)
                        : const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    text,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isSmallButton ? 12 : 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: _getForegroundColor(),
                      fontFamily: GoogleFonts.inter().fontFamily,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
