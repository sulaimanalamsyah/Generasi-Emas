import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'common.dart';

/// Shared toggle button bar for Baby Journal filters (`Filter Bulan/Tahun` & `Kalender`).
/// Stacks vertically on large system font scales without clamping TextScaler.
class JournalFilterToggleBar extends StatelessWidget {
  final bool isFilterActive;
  final bool isCalendarActive;
  final bool hasAppliedMonthYearFilter;
  final VoidCallback onToggleFilter;
  final VoidCallback onToggleCalendar;
  final EdgeInsetsGeometry margin;

  const JournalFilterToggleBar({
    super.key,
    required this.isFilterActive,
    required this.isCalendarActive,
    required this.onToggleFilter,
    required this.onToggleCalendar,
    this.hasAppliedMonthYearFilter = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 20),
  });

  Widget _buildToggleButton({
    required IconData icon,
    required String label,
    required bool active,
    required bool showDot,
    required VoidCallback onTap,
  }) {
    final bgColor = active ? const Color(0xFFECFDF5) : Colors.white;
    final borderColor = active ? const Color(0xFF10B981) : const Color(0xFFE2E8F0);
    final fgColor = active ? const Color(0xFF047857) : const Color(0xFF334155);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
                width: active ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: fgColor),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                      color: fgColor,
                    ),
                  ),
                ),
                if (showDot) ...[
                  const SizedBox(width: 6),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stackVertically = MediaQuery.textScalerOf(context).scale(13) > 16.5;

    final filterBtn = _buildToggleButton(
      icon: Icons.tune_rounded,
      label: 'Filter Bulan/Tahun',
      active: isFilterActive,
      showDot: hasAppliedMonthYearFilter,
      onTap: onToggleFilter,
    );
    final calendarBtn = _buildToggleButton(
      icon: Icons.calendar_month_rounded,
      label: 'Kalender',
      active: isCalendarActive,
      showDot: false,
      onTap: onToggleCalendar,
    );

    return Padding(
      padding: margin,
      child: stackVertically
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                filterBtn,
                const SizedBox(height: 8),
                calendarBtn,
              ],
            )
          : Row(
              children: [
                Expanded(child: filterBtn),
                const SizedBox(width: 10),
                Expanded(child: calendarBtn),
              ],
            ),
    );
  }
}

/// Shared collapsible Month & Year picker bar for Baby Journal (Patient & Nurse).
class JournalMonthYearFilterBar extends StatelessWidget {
  final int? filterMonth;
  final int? filterYear;
  final List<int>? availableYears;
  final ValueChanged<int?> onMonthChanged;
  final ValueChanged<int?> onYearChanged;
  final VoidCallback onReset;
  final EdgeInsetsGeometry margin;

  const JournalMonthYearFilterBar({
    super.key,
    required this.filterMonth,
    required this.filterYear,
    required this.onMonthChanged,
    required this.onYearChanged,
    required this.onReset,
    this.availableYears,
    this.margin = const EdgeInsets.symmetric(horizontal: 20),
  });

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final List<int> yearValues;
    if (availableYears != null && availableYears!.isNotEmpty) {
      final sorted = availableYears!.toSet().toList()..sort((a, b) => b.compareTo(a));
      yearValues = sorted;
    } else {
      yearValues = [currentYear, currentYear - 1, currentYear - 2];
    }
    final years = <int?>[null, ...yearValues];
    final months = <int?>[null, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
    final isFiltered = filterMonth != null || filterYear != null;

    const monthNames = [
      'Semua Bulan',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final isLargeText = MediaQuery.textScalerOf(context).scale(12) > 15.5;

    Widget buildMonthDropdown() => EnicarePickerField(
          displayText: filterMonth == null ? 'Semua Bulan' : monthNames[filterMonth!],
          isActive: filterMonth != null,
          leadingIcon: Icons.calendar_view_month_rounded,
          onTap: () => showEnicareOptionSheet<int?>(
            context,
            title: 'Filter Bulan',
            selectedValue: filterMonth,
            options: months
                .map((m) => EnicarePickerOption<int?>(
                      value: m,
                      label: m == null ? 'Semua Bulan' : monthNames[m],
                    ))
                .toList(),
            onSelected: onMonthChanged,
          ),
        );

    Widget buildYearDropdown() => EnicarePickerField(
          displayText: filterYear == null ? 'Semua Tahun' : '$filterYear',
          isActive: filterYear != null,
          leadingIcon: Icons.event_note_rounded,
          onTap: () => showEnicareOptionSheet<int?>(
            context,
            title: 'Filter Tahun',
            selectedValue: filterYear,
            options: years
                .map((y) => EnicarePickerOption<int?>(
                      value: y,
                      label: y == null ? 'Semua Tahun' : '$y',
                    ))
                .toList(),
            onSelected: onYearChanged,
          ),
        );

    Widget buildResetBtn() => Tooltip(
          message: 'Reset Filter',
          child: SizedBox(
            width: 48,
            height: 48,
            child: Material(
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onReset,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFFCA5A5),
                      width: 1,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.restart_alt_rounded,
                      size: 20,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: isLargeText
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buildMonthDropdown(),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: buildYearDropdown()),
                    if (isFiltered) ...[
                      const SizedBox(width: 8),
                      buildResetBtn(),
                    ],
                  ],
                ),
              ],
            )
          : Row(
              children: [
                const SizedBox(
                  width: 28,
                  height: 48,
                  child: Center(
                    child: Icon(Icons.filter_list_rounded, size: 20, color: Color(0xFF64748B)),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(child: buildMonthDropdown()),
                const SizedBox(width: 8),
                Expanded(child: buildYearDropdown()),
                if (isFiltered) ...[
                  const SizedBox(width: 8),
                  buildResetBtn(),
                ],
              ],
            ),
    );
  }
}

/// Shared monthly calendar widget for Baby Journal (Patient & Nurse).
class JournalMonthCalendar extends StatelessWidget {
  final DateTime focusedMonth;
  final Set<String> markedDates;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateTap;
  final ValueChanged<int> onMonthChange;
  final EdgeInsetsGeometry margin;
  final bool dimUnmarkedDates;

  const JournalMonthCalendar({
    super.key,
    required this.focusedMonth,
    required this.markedDates,
    required this.selectedDate,
    required this.onDateTap,
    required this.onMonthChange,
    this.margin = const EdgeInsets.symmetric(horizontal: 20),
    this.dimUnmarkedDates = false,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toLocal();
    final today = DateTime(now.year, now.month, now.day);

    final monthTitle = DateFormat('MMMM yyyy', 'id_ID').format(focusedMonth);
    final firstDayOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final lastDayOfMonth = DateTime(focusedMonth.year, focusedMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;

    final startOffset = firstDayOfMonth.weekday - 1; // Monday=1 -> 0, Sunday=7 -> 6
    final totalCells = ((startOffset + daysInMonth + 6) ~/ 7) * 7;

    const dayHeaders = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final cellExtent = math.max(44.0, MediaQuery.textScalerOf(context).scale(13) * 2.2 + 16.0);

    return Container(
      margin: margin,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
        border: Border.fromBorderSide(BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.chevron_left_rounded, color: Color(0xFF10B981), size: 28),
                onPressed: () => onMonthChange(-1),
                tooltip: 'Bulan Sebelumnya',
              ),
              Expanded(
                child: Text(
                  monthTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              IconButton(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.chevron_right_rounded, color: Color(0xFF10B981), size: 28),
                onPressed: () => onMonthChange(1),
                tooltip: 'Bulan Berikutnya',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: dayHeaders.map((dh) {
              return Expanded(
                child: Center(
                  child: Text(
                    dh,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              mainAxisExtent: cellExtent,
            ),
            itemBuilder: (context, idx) {
              if (idx < startOffset || idx >= startOffset + daysInMonth) {
                return const SizedBox.shrink();
              }

              final dayNum = idx - startOffset + 1;
              final cellDate = DateTime(focusedMonth.year, focusedMonth.month, dayNum);
              final isToday = cellDate.year == today.year &&
                  cellDate.month == today.month &&
                  cellDate.day == today.day;
              final isSelected = selectedDate != null &&
                  cellDate.year == selectedDate!.year &&
                  cellDate.month == selectedDate!.month &&
                  cellDate.day == selectedDate!.day;

              final yStr = cellDate.year.toString().padLeft(4, '0');
              final mStr = cellDate.month.toString().padLeft(2, '0');
              final dStr = cellDate.day.toString().padLeft(2, '0');
              final hasEntry = markedDates.contains('$yStr-$mStr-$dStr');

              Color textColor = const Color(0xFF0F172A);
              if (isSelected) {
                textColor = Colors.white;
              } else if (isToday) {
                textColor = const Color(0xFF10B981);
              } else if (dimUnmarkedDates && !hasEntry) {
                textColor = const Color(0xFF94A3B8);
              }

              return InkWell(
                onTap: () => onDateTap(cellDate),
                borderRadius: BorderRadius.circular(10),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF10B981)
                          : (isToday ? const Color(0xFFD1FAE5) : Colors.transparent),
                      borderRadius: BorderRadius.circular(10),
                      border: isToday && !isSelected
                          ? Border.all(color: const Color(0xFF10B981), width: 1.5)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$dayNum',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: (isSelected || isToday || hasEntry)
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                        if (hasEntry)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white : const Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          )
                        else
                          const SizedBox(height: 5),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
