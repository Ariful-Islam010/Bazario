import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// An authentic speech bubble icon with three dots matching the user's design.
class MessengerIcon extends StatelessWidget {
  final double size;
  final Color? color;
  final bool useGradient;
  final int badgeCount;
  final Color? badgeColor;

  const MessengerIcon({
    super.key,
    this.size = 24.0,
    this.color,
    this.useGradient = false,
    this.badgeCount = 0,
    this.badgeColor,
  });

  static const String _svgSpeechDots = '''
<svg viewBox="0 0 24 24" width="24" height="24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M12 2.5C6.75 2.5 2.5 6.4 2.5 11.2c0 2.05.75 3.92 2.03 5.38L3.5 20.8c-.16.55.36 1.05.9.87l4.45-1.52c1.02.32 2.06.45 3.15.45 5.25 0 9.5-3.9 9.5-8.7S17.25 2.5 12 2.5z" 
        stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
  <circle cx="8" cy="11.2" r="1.3" fill="currentColor"/>
  <circle cx="12" cy="11.2" r="1.3" fill="currentColor"/>
  <circle cx="16" cy="11.2" r="1.3" fill="currentColor"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? IconTheme.of(context).color ?? Colors.black87;

    final iconWidget = SvgPicture.string(
      _svgSpeechDots,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
    );

    if (badgeCount <= 0) {
      return iconWidget;
    }

    // Vibrant pink badge matching user's design
    final effectiveBadgeColor = badgeColor ?? const Color(0xFFE91E63);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        iconWidget,
        Positioned(
          right: -5,
          top: -5,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1.5),
            decoration: BoxDecoration(
              color: effectiveBadgeColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Theme.of(context).scaffoldBackgroundColor,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: effectiveBadgeColor.withValues(alpha: 0.4),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text(
              badgeCount > 99 ? '99+' : '$badgeCount',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
