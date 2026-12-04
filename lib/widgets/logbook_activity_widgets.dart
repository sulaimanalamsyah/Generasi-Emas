import 'package:material_ui/material_ui.dart';
import '../core/logbook_options.dart';

/// Displays selected activities as responsive pill chips without overflow at max font scale.
class ActivityChipsWrap extends StatelessWidget {
  final List<String> activities;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;
  final IconData icon;

  const ActivityChipsWrap({
    super.key,
    required this.activities,
    this.bgColor = const Color(0xFFECFDF5),
    this.borderColor = const Color(0xFFA7F3D0),
    this.textColor = const Color(0xFF065F46),
    this.icon = Icons.check_circle_rounded,
  });

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: activities.map((act) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: textColor),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  act,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Shared read-only display box showing Nurse accompaniment actions & optional clinical feedback.
class NurseAccompanimentCard extends StatelessWidget {
  final Map<String, dynamic> entry;
  final bool compact;

  const NurseAccompanimentCard({
    super.key,
    required this.entry,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final acts = parseStringList(entry['nurseActivities']);
    final note = (entry['nurseNote'] ?? '').toString().trim();
    final nurseName = (entry['nurseName'] ?? '').toString().trim();

    if (acts.isEmpty && note.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 10 : 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.medical_services_outlined, size: 15, color: Color(0xFF0284C7)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  nurseName.isNotEmpty
                      ? 'Pendampingan Perawat ($nurseName)'
                      : 'Pendampingan Perawat',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF075985),
                  ),
                ),
              ),
            ],
          ),
          if (acts.isNotEmpty) ...[
            const SizedBox(height: 8),
            ActivityChipsWrap(
              activities: acts,
              bgColor: Colors.white,
              borderColor: const Color(0xFFBAE6FD),
              textColor: const Color(0xFF0369A1),
              icon: Icons.verified_rounded,
            ),
          ],
          if (note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0F2FE)),
              ),
              child: Text(
                note,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  color: Color(0xFF0F172A),
                  height: 1.4,
                ),
                maxLines: compact ? 3 : null,
                overflow: compact ? TextOverflow.ellipsis : TextOverflow.visible,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Interactive multi-select checklist used in both Logbook Ibu and Nurse Accompaniment bottom sheets.
class LogbookChecklistSelector extends StatelessWidget {
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final Color accentColor;
  final Color selectedBgColor;

  const LogbookChecklistSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.accentColor = const Color(0xFF10B981),
    this.selectedBgColor = const Color(0xFFECFDF5),
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return const Text(
        'Belum ada daftar pilihan yang tersedia.',
        style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Color(0xFF64748B)),
      );
    }

    return Column(
      children: options.map((opt) {
        final isChecked = selected.contains(opt);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: isChecked ? selectedBgColor : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onToggle(opt),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isChecked ? accentColor : const Color(0xFFE2E8F0),
                    width: isChecked ? 1.4 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isChecked ? accentColor : Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isChecked ? accentColor : const Color(0xFF94A3B8),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: isChecked
                          ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        opt,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: isChecked ? FontWeight.w600 : FontWeight.w500,
                          color: const Color(0xFF0F172A),
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
