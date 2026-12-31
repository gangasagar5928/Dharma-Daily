import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/deity_backdrops.dart';
import '../data/prefs_service.dart';
import '../theme.dart';
import 'glass_components.dart';

/// Opens interactive Liquid Glass Deity Backdrop chooser modal sheet.
void showBackdropPickerSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _BackdropPickerSheet(),
  );
}

/// Shared horizontal Deity Backdrop thumbnail strip for Profile & Onboarding.
class DeityBackdropStrip extends StatelessWidget {
  final String activeId;
  final ValueChanged<String> onSelected;
  final double height;

  const DeityBackdropStrip({
    super.key,
    required this.activeId,
    required this.onSelected,
    this.height = 84,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final choices = SacredBackdrops.allChoices;

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: choices.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final opt = choices[idx];
          final selected = opt.id == activeId;
          final preview = opt.id == SacredBackdrops.dailyId
              ? SacredBackdrops.resolve(SacredBackdrops.dailyId)
              : opt;

          return GestureDetector(
            onTap: () => onSelected(opt.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 66,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? palette.accentGold : palette.glassBorder,
                  width: selected ? 2.2 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (preview.assetPath != null)
                      Image.asset(
                        preview.assetPath!,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.30),
                        errorBuilder: (_, __, ___) =>
                            Icon(opt.icon, color: opt.accentColor),
                      )
                    else
                      Container(
                        color: opt.accentColor.withValues(alpha: 0.24),
                        child: Icon(opt.icon, color: palette.accentGold),
                      ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 3,
                        ),
                        color: Colors.black.withValues(alpha: 0.68),
                        child: Text(
                          opt.name.split(' ').last,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BackdropPickerSheet extends StatefulWidget {
  const _BackdropPickerSheet();

  @override
  State<_BackdropPickerSheet> createState() => _BackdropPickerSheetState();
}

class _BackdropPickerSheetState extends State<_BackdropPickerSheet> {
  late String _selectedId;
  late double _dim;

  @override
  void initState() {
    super.initState();
    _selectedId = PrefsService.selectedBackdropId;
    _dim = PrefsService.backdropDim;
  }

  Future<void> _pick(SacredBackdropOption opt) async {
    HapticFeedback.selectionClick();
    setState(() => _selectedId = opt.id);
    await PrefsService.setSelectedBackdropId(opt.id);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.glassPalette(context);
    final resolved = SacredBackdrops.resolve(_selectedId);
    final choices = SacredBackdrops.allChoices;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: RepaintBoundary(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.84,
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(32)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  palette.lensBase
                      .withValues(alpha: palette.isDark ? 0.90 : 0.93),
                  palette.backgroundGradient.first
                      .withValues(alpha: palette.isDark ? 0.96 : 0.97),
                ],
              ),
              border: Border(
                top: BorderSide(
                  color: palette.specularHighlight.withValues(alpha: 0.72),
                  width: 1.5,
                ),
              ),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 48,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: palette.specularHighlight.withValues(alpha: 0.50),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 14, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sacred Deity Backdrop',
                              style: GoogleFonts.cinzel(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: palette.accentGold,
                              ),
                            ),
                            Text(
                              '${resolved.name} • ${resolved.mantra}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(
                                fontSize: 12.5,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded,
                            color: palette.textSecondary),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.68,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: choices.length,
                    itemBuilder: (context, idx) {
                      final opt = choices[idx];
                      final isSelected = opt.id == _selectedId;
                      final previewOpt = opt.id == SacredBackdrops.dailyId
                          ? SacredBackdrops.resolve(SacredBackdrops.dailyId)
                          : opt;

                      return GestureDetector(
                        onTap: () => _pick(opt),
                        child: GlassCard(
                          padding: EdgeInsets.zero,
                          borderRadius: 24,
                          tintColor: isSelected ? opt.accentColor : null,
                          borderColor: isSelected
                              ? opt.accentColor
                              : palette.glassBorder,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (previewOpt.assetPath != null)
                                Image.asset(
                                  previewOpt.assetPath!,
                                  fit: BoxFit.cover,
                                  alignment: const Alignment(0, -0.25),
                                  errorBuilder: (_, __, ___) => DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: palette.backgroundGradient,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        opt.accentColor.withValues(alpha: 0.45),
                                        palette.backgroundGradient[1],
                                        palette.backgroundGradient.first,
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      opt.icon,
                                      size: 46,
                                      color: palette.accentGold,
                                    ),
                                  ),
                                ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    stops: const [0.35, 1.0],
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.84),
                                    ],
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: GlassPill(
                                    label: 'Active',
                                    icon: Icons.check_circle_rounded,
                                    accentColor: opt.accentColor,
                                  ),
                                ),
                              Positioned(
                                left: 12,
                                right: 12,
                                bottom: 12,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (opt.id == SacredBackdrops.dailyId) ...[
                                      GlassPill(
                                        label: 'Auto Vara',
                                        icon: Icons.auto_mode_rounded,
                                        accentColor: palette.accentGold,
                                      ),
                                      const SizedBox(height: 6),
                                    ],
                                    Text(
                                      opt.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cinzel(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      opt.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.outfit(
                                        fontSize: 11,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Backdrop Glass Overlay Contrast',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${((1 - _dim) * 100).round()}% Vivid',
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: palette.accentGold,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _dim,
                          min: 0.15,
                          max: 0.78,
                          activeColor: palette.accentGold,
                          onChanged: (v) {
                            setState(() => _dim = v);
                            PrefsService.setBackdropDim(v);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
