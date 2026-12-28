import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';

class GlassNavItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;

  const GlassNavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });
}

/// Static RepaintBoundary celestial frost backdrop (zero scroll/GPU flicker).
class CelestialBackdrop extends StatelessWidget {
  final Widget child;
  final bool animate;

  const CelestialBackdrop({
    super.key,
    required this.child,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: palette.backgroundGradient,
                  ),
                ),
              ),
              CustomPaint(
                isComplex: true,
                willChange: false,
                painter: _AuroraOrbPainter(palette: palette),
              ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _AuroraOrbPainter extends CustomPainter {
  final GlassPalette palette;

  const _AuroraOrbPainter({required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    void drawOrb(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    drawOrb(
      Offset(size.width * 0.18, size.height * 0.14),
      size.width * 0.60,
      palette.orbPrimary,
    );
    drawOrb(
      Offset(size.width * 0.86, size.height * 0.36),
      size.width * 0.64,
      palette.orbSecondary,
    );
    drawOrb(
      Offset(size.width * 0.32, size.height * 0.86),
      size.width * 0.56,
      palette.orbTertiary,
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraOrbPainter oldDelegate) =>
      oldDelegate.palette.isDark != palette.isDark;
}

/// Frosted glass panel. Uses flicker-free translucent glass layers in scrollable
/// lists by default, and optional GPU BackdropFilter blur for stationary chrome.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurSigma;
  final bool useBlur;
  final Color? tintColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 22,
    this.blurSigma = 18,
    this.useBlur = false,
    this.tintColor,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final baseSurface =
        palette.isDark ? const Color(0xCC161329) : const Color(0xDCFFFFFF);
    final fillStart = tintColor != null
        ? Color.alphaBlend(
            tintColor!.withValues(alpha: palette.isDark ? 0.16 : 0.11),
            baseSurface,
          )
        : Color.alphaBlend(palette.glassFillStart, baseSurface);
    final fillEnd = tintColor != null
        ? Color.alphaBlend(
            tintColor!.withValues(alpha: palette.isDark ? 0.06 : 0.04),
            baseSurface.withValues(alpha: palette.isDark ? 0.78 : 0.82),
          )
        : Color.alphaBlend(
            palette.glassFillEnd,
            baseSurface.withValues(alpha: palette.isDark ? 0.76 : 0.82),
          );
    final border = borderColor ?? palette.glassBorder;

    Widget inner = Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [fillStart, fillEnd],
        ),
        border: Border.all(color: border, width: 1.15),
      ),
      child: child,
    );

    if (onTap != null) {
      inner = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: inner,
        ),
      );
    }

    Widget surface = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: useBlur
          ? RepaintBoundary(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: inner,
              ),
            )
          : inner,
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.28 : 0.07),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: surface,
    );
  }
}

/// Compact frosted status pill.
class GlassPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? accentColor;
  final VoidCallback? onTap;

  const GlassPill({
    super.key,
    required this.label,
    this.icon,
    this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final accent = accentColor ?? palette.accentGold;

    return GlassCard(
      borderRadius: 999,
      tintColor: accent,
      borderColor: accent.withValues(alpha: 0.45),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: accent),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: palette.isDark ? Colors.white : accent,
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating frosted pill dock navigation bar (stationary RepaintBoundary blur).
class FloatingGlassNavDock extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<GlassNavItem> items;

  const FloatingGlassNavDock({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: GlassCard(
          borderRadius: 28,
          blurSigma: 20,
          useBlur: true,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: List.generate(items.length, (idx) {
              final item = items[idx];
              final isActive = idx == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(idx),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: isActive
                          ? LinearGradient(
                              colors: [
                                palette.accentSaffron.withValues(alpha: 0.34),
                                palette.accentGold.withValues(alpha: 0.16),
                              ],
                            )
                          : null,
                      border: isActive
                          ? Border.all(
                              color: palette.accentGold.withValues(alpha: 0.45),
                              width: 1,
                            )
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive ? (item.activeIcon ?? item.icon) : item.icon,
                          size: 22,
                          color: isActive
                              ? palette.accentGold
                              : palette.textSecondary,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            fontWeight:
                                isActive ? FontWeight.w700 : FontWeight.w500,
                            color: isActive
                                ? palette.textPrimary
                                : palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
