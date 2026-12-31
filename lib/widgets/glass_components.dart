import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/deity_backdrops.dart';
import '../data/prefs_service.dart';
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

/// Static RepaintBoundary sacred deity photo + Liquid Glass caustic backdrop
/// (zero scroll/GPU flicker). Listens live to user's deity backdrop preference.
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

    return ValueListenableBuilder<String>(
      valueListenable: PrefsService.backdropNotifier,
      builder: (context, backdropId, _) {
        final resolved = SacredBackdrops.resolve(backdropId);
        return ValueListenableBuilder<double>(
          valueListenable: PrefsService.backdropDimNotifier,
          builder: (context, dim, __) {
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
                        painter: _LiquidCausticPainter(palette: palette),
                      ),
                      if (resolved.assetPath != null)
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 420),
                          switchInCurve: Curves.easeOut,
                          child: SizedBox.expand(
                            key: ValueKey(resolved.assetPath),
                            child: Image.asset(
                              resolved.assetPath!,
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, -0.22),
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      if (resolved.assetPath != null)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.48, 1.0],
                              colors: palette.isDark
                                  ? [
                                      Colors.black.withValues(
                                        alpha: (dim + 0.14).clamp(0.15, 0.88),
                                      ),
                                      Colors.black.withValues(
                                        alpha: (dim * 0.78).clamp(0.10, 0.72),
                                      ),
                                      const Color(0xFF070914).withValues(
                                        alpha: (dim + 0.24).clamp(0.25, 0.92),
                                      ),
                                    ]
                                  : [
                                      const Color(0xFFF9F5EC).withValues(
                                        alpha: (dim + 0.12).clamp(0.15, 0.82),
                                      ),
                                      const Color(0xFFFDF8F0).withValues(
                                        alpha: (dim * 0.72).clamp(0.10, 0.68),
                                      ),
                                      const Color(0xFFEDE8F7).withValues(
                                        alpha: (dim + 0.18).clamp(0.20, 0.86),
                                      ),
                                    ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                child,
              ],
            );
          },
        );
      },
    );
  }
}

class _LiquidCausticPainter extends CustomPainter {
  final GlassPalette palette;

  const _LiquidCausticPainter({required this.palette});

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
      Offset(size.width * 0.16, size.height * 0.12),
      size.width * 0.62,
      palette.orbPrimary,
    );
    drawOrb(
      Offset(size.width * 0.88, size.height * 0.34),
      size.width * 0.68,
      palette.orbSecondary,
    );
    drawOrb(
      Offset(size.width * 0.30, size.height * 0.86),
      size.width * 0.60,
      palette.orbTertiary,
    );

    // Subtle liquid refraction caustic ribbon sweeping across background depth
    final ribbonRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final ribbonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.22
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 42)
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          palette.accentGold.withValues(alpha: palette.isDark ? 0.09 : 0.12),
          palette.orbSecondary.withValues(alpha: palette.isDark ? 0.10 : 0.09),
          Colors.transparent,
        ],
      ).createShader(ribbonRect);

    final path = Path()
      ..moveTo(-size.width * 0.1, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.14,
        size.width * 1.1,
        size.height * 0.48,
      );
    canvas.drawPath(path, ribbonPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidCausticPainter oldDelegate) =>
      oldDelegate.palette.isDark != palette.isDark;
}

/// Optical Fresnel specular rim + upper crystalline dome sheen for Liquid Glass.
class _LiquidSpecularPainter extends CustomPainter {
  final double borderRadius;
  final GlassPalette palette;
  final Color? tintColor;
  final Color? overrideBorderColor;

  const _LiquidSpecularPainter({
    required this.borderRadius,
    required this.palette,
    this.tintColor,
    this.overrideBorderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final maxR = math.min(size.width, size.height) / 2.0;
    final r = math.min(borderRadius, maxR);
    final rect = Offset.zero & size;
    final outer =
        RRect.fromRectAndRadius(rect.deflate(0.7), Radius.circular(r));

    // 1. Directional specular rim lighting (crystalline top-left -> subtle mid -> warm bottom-right)
    final edgeHighlight = overrideBorderColor != null
        ? Color.lerp(overrideBorderColor!, palette.specularHighlight, 0.55)!
        : palette.specularHighlight;
    final edgeWarm = tintColor != null
        ? Color.lerp(tintColor!, palette.specularHighlight, 0.35)!
            .withValues(alpha: palette.isDark ? 0.55 : 0.72)
        : palette.glassBorder;

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.36, 0.68, 1.0],
        colors: [
          edgeHighlight,
          palette.specularEdgeDim,
          palette.specularEdgeDim.withValues(alpha: 0.14),
          edgeWarm,
        ],
      ).createShader(rect);

    canvas.drawRRect(outer, rimPaint);

    // 2. Subtle internal liquid sheen gradient concentrated along the upper lens curve
    canvas.save();
    canvas.clipRRect(outer);
    final sheenHeight = math.min(size.height * 0.44, 48.0);
    final sheenRect = Rect.fromLTWH(0, 0, size.width, sheenHeight);
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          palette.innerSheen,
          palette.innerSheen.withValues(alpha: 0.0),
        ],
      ).createShader(sheenRect);
    canvas.drawRect(sheenRect, sheenPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LiquidSpecularPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.palette.isDark != palette.isDark ||
      oldDelegate.tintColor != tintColor ||
      oldDelegate.overrideBorderColor != overrideBorderColor;
}

/// Shared Liquid Glass capsule indicator decoration for segmented TabBars.
BoxDecoration liquidTabIndicator(GlassPalette palette) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(999),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        palette.accentSaffron.withValues(alpha: palette.isDark ? 0.38 : 0.24),
        palette.accentGold.withValues(alpha: palette.isDark ? 0.22 : 0.14),
      ],
    ),
    border: Border.all(
      color: palette.specularHighlight.withValues(alpha: 0.48),
      width: 1.1,
    ),
    boxShadow: [
      BoxShadow(
        color: palette.accentSaffron
            .withValues(alpha: palette.isDark ? 0.22 : 0.12),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
    ],
  );
}

/// Liquid Glass panel with directional specular Fresnel rim and inner dome sheen.
/// Uses flicker-free translucent lensing inside scrollable lists by default, and
/// GPU BackdropFilter refraction when `useBlur` is enabled on stationary chrome.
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
    this.borderRadius = 26,
    this.blurSigma = 22,
    this.useBlur = false,
    this.tintColor,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final baseSurface = palette.lensBase;
    final fillStart = tintColor != null
        ? Color.alphaBlend(
            tintColor!.withValues(alpha: palette.isDark ? 0.20 : 0.13),
            baseSurface,
          )
        : Color.alphaBlend(palette.glassFillStart, baseSurface);
    final fillEnd = tintColor != null
        ? Color.alphaBlend(
            tintColor!.withValues(alpha: palette.isDark ? 0.06 : 0.04),
            baseSurface.withValues(alpha: palette.isDark ? 0.68 : 0.78),
          )
        : Color.alphaBlend(
            palette.glassFillEnd,
            baseSurface.withValues(alpha: palette.isDark ? 0.66 : 0.78),
          );

    Widget inner = Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.55, 1.0],
          colors: [
            fillStart,
            Color.lerp(fillStart, fillEnd, 0.65)!,
            fillEnd,
          ],
        ),
      ),
      child: child,
    );

    if (onTap != null) {
      inner = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor:
              (tintColor ?? palette.accentGold).withValues(alpha: 0.14),
          highlightColor: palette.innerSheen.withValues(alpha: 0.18),
          child: inner,
        ),
      );
    }

    final bordered = Stack(
      children: [
        inner,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _LiquidSpecularPainter(
                borderRadius: borderRadius,
                palette: palette,
                tintColor: tintColor,
                overrideBorderColor: borderColor,
              ),
            ),
          ),
        ),
      ],
    );

    final surface = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: useBlur
          ? RepaintBoundary(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: bordered,
              ),
            )
          : bordered,
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.30 : 0.08),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
          if (tintColor != null)
            BoxShadow(
              color: tintColor!.withValues(alpha: palette.isDark ? 0.14 : 0.09),
              blurRadius: 18,
              spreadRadius: -4,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: surface,
    );
  }
}

/// Compact Liquid Glass status capsule.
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

    return Center(
      widthFactor: 1.0,
      heightFactor: 1.0,
      child: GlassCard(
        borderRadius: 999,
        tintColor: accent,
        borderColor: accent.withValues(alpha: 0.52),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: accent),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: palette.isDark ? Colors.white : accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stationary Liquid Glass modal shell for alerts and confirmations.
class GlassDialog extends StatelessWidget {
  final Widget title;
  final Widget content;
  final List<Widget> actions;
  final Color? tintColor;

  const GlassDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    this.tintColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: GlassCard(
          borderRadius: 30,
          blurSigma: 28,
          useBlur: true,
          tintColor: tintColor ?? palette.accentSaffron,
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              const SizedBox(height: 10),
              content,
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (int i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    actions[i],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating Liquid Glass capsule dock with animated sliding lens highlight.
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
    final safeIdx = items.isEmpty ? 0 : currentIndex.clamp(0, items.length - 1);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
        child: GlassCard(
          borderRadius: 999,
          blurSigma: 26,
          useBlur: true,
          tintColor: palette.accentGold,
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            height: 54,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = math.max(items.length, 1);
                final slotWidth = constraints.maxWidth / count;

                return Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      left: safeIdx * slotWidth,
                      top: 0,
                      bottom: 0,
                      width: slotWidth,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              palette.accentSaffron.withValues(
                                alpha: palette.isDark ? 0.36 : 0.22,
                              ),
                              palette.accentGold.withValues(
                                alpha: palette.isDark ? 0.18 : 0.12,
                              ),
                            ],
                          ),
                          border: Border.all(
                            color: palette.specularHighlight
                                .withValues(alpha: 0.48),
                            width: 1.1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: palette.accentSaffron.withValues(
                                alpha: palette.isDark ? 0.24 : 0.12,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(items.length, (idx) {
                        final item = items[idx];
                        final isActive = idx == safeIdx;
                        return Expanded(
                          child: InkWell(
                            onTap: () => onTap(idx),
                            borderRadius: BorderRadius.circular(999),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedScale(
                                    scale: isActive ? 1.08 : 1.0,
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeOutBack,
                                    child: Icon(
                                      isActive
                                          ? (item.activeIcon ?? item.icon)
                                          : item.icon,
                                      size: 21,
                                      color: isActive
                                          ? palette.accentGold
                                          : palette.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.outfit(
                                      fontSize: 11,
                                      fontWeight: isActive
                                          ? FontWeight.w700
                                          : FontWeight.w500,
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
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
