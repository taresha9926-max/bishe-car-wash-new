import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/widgets/motion.dart';

/// Building blocks of the Admin "at a glance" home.
/// Pure display widgets: every number is passed in by the dashboard,
/// so nothing here reads Supabase or adds network traffic.

const Color _kCard = Color(0xFF111827);
const Color _kInner = Color(0xFF1E293B);
const Color _kMuted = Color(0xFF94A3B8);

bool _reduceMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// Section heading with an optional count pill.
class GlanceHeading extends StatelessWidget {
  final String title;
  final int? count;
  final Color countColor;

  const GlanceHeading({super.key, required this.title, this.count, this.countColor = const Color(0xFFFCD34D)});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Flexible(
            child: Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(color: countColor, borderRadius: BorderRadius.circular(999)),
              child: Text(
                '$count',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF090D14)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact "needs your action" row that opens the place where it is handled.
class GlanceActionRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String buttonLabel;
  final VoidCallback onTap;
  final Key? buttonKey;

  /// Optional "Noted" (✓): hides the row until something new comes in.
  final VoidCallback? onNoted;
  final String? notedTooltip;

  /// Optional lines under the title (e.g. one per item), each with its own tap and Noted.
  final List<Widget> children;

  const GlanceActionRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.buttonLabel,
    required this.onTap,
    this.buttonKey,
    this.onNoted,
    this.notedTooltip,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
      Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
          PressScale(
            child: ElevatedButton(
              key: buttonKey,
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
              ),
              child: Text(buttonLabel, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            ),
          ),
          if (onNoted != null) GlanceNotedButton(onPressed: onNoted!, tooltip: notedTooltip, key: buttonKey == null ? null : ValueKey('${(buttonKey as ValueKey).value}_noted')),
        ],
      ),
          if (children.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...children,
          ],
        ],
      ),
    );
  }
}

/// The "Noted" (✓) button of a needs-your-action row or line.
class GlanceNotedButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String? tooltip;
  const GlanceNotedButton({super.key, required this.onPressed, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.12),
          side: BorderSide(color: const Color(0xFF34D399).withValues(alpha: 0.6)),
        ),
        icon: const Icon(PhosphorIconsRegular.check, size: 18, color: Color(0xFF34D399)),
      ),
    );
  }
}

/// One line inside a needs-your-action row (e.g. an item below its minimum): tap opens the
/// place to handle it; ✓ notes it.
class GlanceActionLine extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback? onNoted;
  final String? notedTooltip;
  final Key? lineKey;
  const GlanceActionLine({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.onNoted,
    this.notedTooltip,
    this.lineKey,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 48, top: 2, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: lineKey,
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
                          if (subtitle.isNotEmpty)
                            Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    const Icon(PhosphorIconsRegular.arrowRight, size: 16, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
          if (onNoted != null)
            GlanceNotedButton(
              onPressed: onNoted!,
              tooltip: notedTooltip,
              key: lineKey == null ? null : ValueKey('${(lineKey as ValueKey).value}_noted'),
            ),
        ],
      ),
    );
  }
}

class GlanceAllClear extends StatelessWidget {
  final String label;
  const GlanceAllClear({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(PhosphorIconsFill.checkCircle, color: Color(0xFF34D399), size: 22),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF6EE7B7)),
            ),
          ),
        ],
      ),
    );
  }
}

class GlanceSplitPart {
  final String label;
  final double value;
  final Color color;
  const GlanceSplitPart(this.label, this.value, this.color);
}

/// Large revenue card: total, coloured split bar, and cash / digital / commission.
class GlanceRevenueCard extends StatelessWidget {
  final String title;
  final double total;
  final List<GlanceSplitPart> parts;
  final List<(String, double, Color)> boxes;
  final bool isMobile;

  const GlanceRevenueCard({
    super.key,
    required this.title,
    required this.total,
    required this.parts,
    required this.boxes,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final sum = parts.fold<double>(0, (s, p) => s + p.value);
    final reduce = _reduceMotion(context);
    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F2A3A), _kCard],
          stops: [0, 0.6],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.liquidCyanNeon.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.liquidCyanNeon.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(PhosphorIconsRegular.chartLineUp, color: AppColors.liquidCyanNeon, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFFCBD5E1)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CountUpText(
              value: total,
              format: CurrencyFormatter.format,
              style: TextStyle(
                fontSize: isMobile ? 30 : 40,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: SizedBox(
              height: 12,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduce ? 1 : 0, end: 1),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) {
                  if (sum <= 0) {
                    return Container(color: _kInner);
                  }
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: t,
                      child: Row(
                        children: [
                          for (final p in parts)
                            if (p.value > 0)
                              Expanded(
                                flex: ((p.value / sum) * 1000).round().clamp(1, 1000),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 2),
                                  color: p.color,
                                ),
                              ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth < 300 ? 1 : 2;
              final w = (c.maxWidth - (cols - 1) * 16) / cols;
              return Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  for (final p in parts)
                    SizedBox(
                      width: w,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(color: p.color, borderRadius: BorderRadius.circular(3)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              p.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13.5, color: _kMuted),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                CurrencyFormatter.format(p.value),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth < 330 ? 1 : boxes.length;
              final w = (c.maxWidth - (cols - 1) * 10) / cols;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final b in boxes)
                    Container(
                      width: w,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF090D14).withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: _kMuted)),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: CountUpText(
                              value: b.$2,
                              format: CurrencyFormatter.format,
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: b.$3),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Small number tile (count-up) with a coloured icon.
class GlanceStatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final double? value;
  final String Function(double)? format;
  final String? textValue;
  final String? sub;

  const GlanceStatTile({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    this.value,
    this.format,
    this.textValue,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    const valueStyle = TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white, height: 1.15);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _kMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: value != null
                ? CountUpText(value: value!, format: format ?? ((v) => v.round().toString()), style: valueStyle)
                : Text(textValue ?? '', style: valueStyle),
          ),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(
              sub!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Station now": live queue counts plus the cash in each desk.
class GlanceStationNow extends StatelessWidget {
  final String title;
  final List<(String, int, Color)> queue;
  final List<(String, double)> desks;

  const GlanceStationNow({super.key, required this.title, required this.queue, required this.desks});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PulseGlow(
                color: Color(0xFF10B981),
                radius: 6,
                pulses: 3,
                child: SizedBox(
                  width: 10,
                  height: 10,
                  child: DecoratedBox(decoration: BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (int i = 0; i < queue.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      color: _kInner,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 3, color: queue[i].$3),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(queue[i].$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: _kMuted, fontWeight: FontWeight.w600)),
                                CountUpText(
                                  value: queue[i].$2.toDouble(),
                                  format: (v) => v.round().toString(),
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          for (final d in desks)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  const Icon(PhosphorIconsRegular.cashRegister, size: 18, color: _kMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(d.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: CountUpText(
                        value: d.$2,
                        format: CurrencyFormatter.format,
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Big tile that opens one of the detail sections (replaces the old tabs).
class GlanceSectionTile extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String fact1;
  final String fact2;
  final VoidCallback onTap;

  const GlanceSectionTile({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.fact1,
    required this.fact2,
    required this.onTap,
  });

  @override
  State<GlanceSectionTile> createState() => _GlanceSectionTileState();
}

class _GlanceSectionTileState extends State<GlanceSectionTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedSlide(
        offset: _hover ? const Offset(0, -0.02) : Offset.zero,
        duration: const Duration(milliseconds: 160),
        child: PressScale(
          child: Material(
            color: _kCard,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _hover ? AppColors.liquidCyanNeon.withValues(alpha: 0.45) : AppColors.cardBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                          child: PhosphorIcon(widget.icon, color: c, size: 22),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                        const Icon(PhosphorIconsRegular.caretRight, size: 18, color: Color(0xFF64748B)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(widget.fact1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, color: Color(0xFFCBD5E1))),
                    const SizedBox(height: 3),
                    Text(widget.fact2, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays children out in [columns] equal columns, wrapping onto new rows.
class GlanceGrid extends StatelessWidget {
  final int columns;
  final double gap;
  final List<Widget> children;

  const GlanceGrid({super.key, required this.columns, required this.children, this.gap = 12});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (int i = 0; i < children.length; i++)
              SizedBox(width: w, child: FadeSlideIn(index: i, child: children[i])),
          ],
        );
      },
    );
  }
}

/// Top bar of an opened detail section: "Back to overview" + icon + title.
class GlanceSectionBar extends StatelessWidget {
  final String backLabel;
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onBack;
  final Key? backKey;

  const GlanceSectionBar({
    super.key,
    required this.backLabel,
    required this.title,
    required this.icon,
    required this.color,
    required this.onBack,
    this.backKey,
  });

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.fromLTRB(isNarrow ? 12 : 20, 10, isNarrow ? 12 : 20, 10),
      decoration: BoxDecoration(
        color: _kCard,
        border: Border(bottom: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Row(
        children: [
          PressScale(
            child: OutlinedButton.icon(
              key: backKey,
              onPressed: onBack,
              icon: const Icon(PhosphorIconsRegular.arrowLeft, size: 18),
              label: Text(isNarrow ? '' : backLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: AppColors.cardBorder),
                padding: EdgeInsets.symmetric(horizontal: isNarrow ? 10 : 14, vertical: 10),
                minimumSize: const Size(44, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
            child: PhosphorIcon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

/// Money of the period split by who collected it (Cashier, Operational Manager)
/// with the station total: Revenue · Cash · Digital · Cars · Carpets · Shower users · Retail items.
class GlanceDeskRow {
  final String label;
  final double revenue;
  final double cash;
  final double digital;
  final int cars;
  final int carpets;
  final int showerUsers;
  final int retailItems;

  const GlanceDeskRow({
    required this.label,
    required this.revenue,
    required this.cash,
    required this.digital,
    required this.cars,
    this.carpets = 0,
    this.showerUsers = 0,
    this.retailItems = 0,
  });
}

class GlanceByDeskCard extends StatelessWidget {
  final String title;
  /// desk, revenue, cash, digital, cars, carpets, shower users, retail items
  final List<String> headers;
  final List<GlanceDeskRow> rows;
  final String totalLabel;

  const GlanceByDeskCard({
    super.key,
    required this.title,
    required this.headers,
    required this.rows,
    required this.totalLabel,
  });

  @override
  Widget build(BuildContext context) {
    final total = GlanceDeskRow(
      label: totalLabel,
      revenue: rows.fold(0.0, (s, r) => s + r.revenue),
      cash: rows.fold(0.0, (s, r) => s + r.cash),
      digital: rows.fold(0.0, (s, r) => s + r.digital),
      cars: rows.fold(0, (s, r) => s + r.cars),
      carpets: rows.fold(0, (s, r) => s + r.carpets),
      showerUsers: rows.fold(0, (s, r) => s + r.showerUsers),
      retailItems: rows.fold(0, (s, r) => s + r.retailItems),
    );
    Widget cell(String t, {bool end = false, Color color = Colors.white, FontWeight w = FontWeight.w600}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Text(t, textAlign: end ? TextAlign.right : TextAlign.left, style: TextStyle(fontSize: 12.5, color: color, fontWeight: w)),
        );
    TableRow line(GlanceDeskRow r, {bool strong = false}) {
      final color = strong ? AppColors.cashGreen : Colors.white;
      final w = strong ? FontWeight.w900 : FontWeight.w700;
      return TableRow(
        decoration: strong ? const BoxDecoration(border: Border(top: BorderSide(color: AppColors.cardBorder))) : null,
        children: [
          cell(r.label, color: color, w: w),
          cell(CurrencyFormatter.format(r.revenue), end: true, color: color, w: w),
          cell(CurrencyFormatter.format(r.cash), end: true, color: color, w: w),
          cell(CurrencyFormatter.format(r.digital), end: true, color: color, w: w),
          cell('${r.cars}', end: true, color: color, w: w),
          cell('${r.carpets}', end: true, color: color, w: w),
          cell('${r.showerUsers}', end: true, color: color, w: w),
          cell('${r.retailItems}', end: true, color: color, w: w),
        ],
      );
    }

    return Container(
      key: const Key('glance_by_desk_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 720),
              child: Table(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                children: [
                  TableRow(
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
                    children: [
                      for (var i = 0; i < headers.length; i++)
                        cell(headers[i], end: i > 0, color: _kMuted, w: FontWeight.w800),
                    ],
                  ),
                  for (final r in rows) line(r),
                  line(total, strong: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
