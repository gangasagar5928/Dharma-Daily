import 'dart:math' as math;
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

/// Animated celestial frost backdrop with warm saffron, indigo & rose-lotus orbs.
class CelestialBackdrop extends StatefulWidget {
  final Widget child;
  final bool animate;

  const CelestialBackdrop({
    super.key,
    required this.child,
    this.animate = true,
  });

  @override
  State<CelestialBackdrop> createState() => _CelestialBackdropState();
}

class _CelestialBackdropState extends State<CelestialBackdrop>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 22),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);

    Widget buildCanvas(double t) {
      return Stack(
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
            painter: _AuroraOrbPainter(palette: palette, progress: t),
          ),
          widget.child,
        ],
      );
    }

    if (_controller == null) {
      return buildCanvas(0.35);
    }

    return AnimatedBuilder(
      animation: _controller!,
      builder: (_, __) => buildCanvas(_controller!.value),
    );
  }
}

class _AuroraOrbPainter extends CustomPainter {
  final GlassPalette palette;
  final double progress;

  _AuroraOrbPainter({required this.palette, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final dx = math.sin(progress * math.pi * 2) * 28;
    final dy = math.cos(progress * math.pi * 2) * 22;

    void drawOrb(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    drawOrb(
      Offset(size.width * 0.18 + dx, size.height * 0.14 + dy),
      size.width * 0.58,
      palette.orbPrimary,
    );
    drawOrb(
      Offset(size.width * 0.86 - dx, size.height * 0.38 - dy * 0.8),
      size.width * 0.62,
      palette.orbSecondary,
    );
    drawOrb(
      Offset(size.width * 0.35 + dx * 0.6, size.height * 0.86 - dy),
      size.width * 0.55,
      palette.orbTertiary,
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraOrbPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.palette != palette;
}

/// Frosted glass panel with blur, specular rim border, and optional tap ripple.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurSigma;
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
    this.tintColor,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final fillStart = tintColor != null
        ? tintColor!.withValues(alpha: palette.isDark ? 0.24 : 0.20)
        : palette.glassFillStart;
    final fillEnd = tintColor != null
        ? tintColor!.withValues(alpha: palette.isDark ? 0.08 : 0.08)
        : palette.glassFillEnd;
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

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.34 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: inner,
        ),
      ),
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
      blurSigma: 14,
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

/// Floating frosted pill dock navigation bar.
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
          blurSigma: 24,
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
