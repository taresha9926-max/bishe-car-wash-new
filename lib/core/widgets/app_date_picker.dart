import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/utils/ethiopian_calendar.dart';

/// One date picker for the whole app: the Ethiopian calendar by default (months in words,
/// days in numbers, weekdays), or Flutter's Gregorian picker after the calendar switch.
/// Returns normal (Gregorian) dates, like the Flutter pickers.
class AppDatePicker {
  AppDatePicker._();

  static Future<DateTime?> pickDate(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    if (!DateFormatter.useEthiopian) {
      return showDatePicker(context: context, initialDate: initialDate, firstDate: firstDate, lastDate: lastDate);
    }
    final r = await showDialog<DateTimeRange>(
      context: context,
      builder: (_) => _EthPickerDialog(
        range: false,
        first: firstDate,
        last: lastDate,
        initial: DateTimeRange(start: initialDate, end: initialDate),
      ),
    );
    return r?.start;
  }

  static Future<DateTimeRange?> pickDateRange(
    BuildContext context, {
    required DateTime firstDate,
    required DateTime lastDate,
    DateTimeRange? initialDateRange,
  }) {
    if (!DateFormatter.useEthiopian) {
      return showDateRangePicker(
        context: context,
        firstDate: firstDate,
        lastDate: lastDate,
        initialDateRange: initialDateRange,
      );
    }
    return showDialog<DateTimeRange>(
      context: context,
      builder: (_) => _EthPickerDialog(range: true, first: firstDate, last: lastDate, initial: initialDateRange),
    );
  }
}

class _EthPickerDialog extends StatefulWidget {
  final bool range;
  final DateTime first;
  final DateTime last;
  final DateTimeRange? initial;
  const _EthPickerDialog({required this.range, required this.first, required this.last, this.initial});

  @override
  State<_EthPickerDialog> createState() => _EthPickerDialogState();
}

class _EthPickerDialogState extends State<_EthPickerDialog> {
  late int _year;
  late int _month;
  DateTime? _start;
  DateTime? _end;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    final shown = EthiopianCalendar.fromGregorian(widget.initial?.start ?? DateTime.now());
    _year = shown.year;
    _month = shown.month;
    if (widget.initial != null) {
      _start = _day(widget.initial!.start);
      _end = _day(widget.initial!.end);
    }
  }

  void _move(int delta) {
    var index = _year * 13 + (_month - 1) + delta;
    setState(() {
      _year = index ~/ 13;
      _month = index % 13 + 1;
    });
  }

  bool _enabled(DateTime g) => !g.isBefore(_day(widget.first)) && !g.isAfter(_day(widget.last));

  void _tap(DateTime g) {
    setState(() {
      if (!widget.range) {
        _start = g;
        _end = g;
      } else if (_start == null || _end != null) {
        _start = g;
        _end = null;
      } else if (g.isBefore(_start!)) {
        _end = _start;
        _start = g;
      } else {
        _end = g;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = DateFormatter.lang;
    final days = EthiopianCalendar.daysInMonth(_year, _month);
    final firstG = EthiopianCalendar.toGregorian(EthDate(_year, _month, 1));
    final lead = firstG.weekday - 1; // Monday first
    final cells = <Widget>[
      for (var w = 1; w <= 7; w++)
        Center(
          child: Text(EthiopianCalendar.weekdayShort(w, lang),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white54)),
        ),
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++)
        Builder(builder: (_) {
          final g = EthiopianCalendar.toGregorian(EthDate(_year, _month, d));
          final enabled = _enabled(g);
          final isStart = _start != null && g == _start;
          final isEnd = _end != null && g == _end;
          final inside = _start != null && _end != null && !g.isBefore(_start!) && !g.isAfter(_end!);
          final today = g == _day(DateTime.now());
          return InkWell(
            key: Key('eth_day_$d'),
            borderRadius: BorderRadius.circular(20),
            onTap: enabled ? () => _tap(g) : null,
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: (isStart || isEnd)
                    ? AppColors.primary
                    : (inside ? AppColors.primary.withValues(alpha: 0.25) : Colors.transparent),
                borderRadius: BorderRadius.circular(20),
                border: today ? Border.all(color: const Color(0xFFFCD34D)) : null,
              ),
              alignment: Alignment.center,
              child: Text(
                '$d',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: (isStart || isEnd) ? FontWeight.w900 : FontWeight.w600,
                  color: enabled ? Colors.white : Colors.white24,
                ),
              ),
            ),
          );
        }),
    ];
    final picked = _start == null
        ? '—'
        : (widget.range && _end != null && _end != _start)
            ? DateFormatter.formatRange(_start!, _end!)
            : DateFormatter.formatDate(_start!);
    final canConfirm = _start != null && (!widget.range || _end != null);
    return Dialog(
      backgroundColor: const Color(0xFF1E293B),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(picked,
                  key: const Key('eth_picked'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    key: const Key('eth_prev_month'),
                    icon: const Icon(PhosphorIconsRegular.caretLeft, color: Colors.white70, size: 18),
                    onPressed: () => _move(-1),
                  ),
                  Expanded(
                    child: Text(
                      '${EthiopianCalendar.monthName(_month, lang)} $_year',
                      key: const Key('eth_month_title'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFFFCD34D)),
                    ),
                  ),
                  IconButton(
                    key: const Key('eth_next_month'),
                    icon: const Icon(PhosphorIconsRegular.caretRight, color: Colors.white70, size: 18),
                    onPressed: () => _move(1),
                  ),
                ],
              ),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.15,
                children: cells,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('✕', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const Key('eth_confirm'),
                    onPressed: canConfirm
                        ? () => Navigator.pop(context, DateTimeRange(start: _start!, end: _end ?? _start!))
                        : null,
                    child: const Text('✓', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
