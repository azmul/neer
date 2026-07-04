import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../models/models.dart';
import '../../providers/data_providers.dart';
import '../../widgets/widgets.dart';

/// Daily symptom/mood check-in — the app's first real "write" surface.
/// Records a [DailyLog] for today and shows recent history.
class CheckinScreen extends ConsumerStatefulWidget {
  const CheckinScreen({super.key});

  @override
  ConsumerState<CheckinScreen> createState() => _CheckinScreenState();
}

const _moods = <(String, String)>[
  ('hopeful', 'আশাবাদী 🌱'),
  ('calm', 'শান্ত 🤍'),
  ('anxious', 'চিন্তিত 😟'),
  ('low', 'মনখারাপ 🌧'),
];

const _symptoms = <String>[
  'ক্লান্তি',
  'পেটে ব্যথা',
  'মাথাব্যথা',
  'বমিভাব',
  'ঘুমের সমস্যা',
  'মানসিক চাপ',
];

class _CheckinScreenState extends ConsumerState<CheckinScreen> {
  String _mood = 'hopeful';
  final Set<String> _selected = {};
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String get _today {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await ref.read(repositoryProvider).createDailyLog(
            date: _today,
            mood: _mood,
            symptoms: _selected.toList(),
            note: _note.text.trim(),
          );
      ref.invalidate(dailyLogsProvider);
      if (!mounted) return;
      _note.clear();
      setState(() => _selected.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('আজকের চেক-ইন সেভ হয়েছে 🤍')),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('সেভ করা যায়নি। আবার চেষ্টা করুন।')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(dailyLogsProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('দৈনিক চেক-ইন'),
              const SizedBox(height: 6),
              const ScreenTitle('আজ কেমন আছেন?'),
              const SizedBox(height: 4),
              const MutedText('প্রতিদিনের ছোট নোট আপনার যত্নের অংশ — সবটুকু গোপন।'),
              const SizedBox(height: 16),

              _Label('মন'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (key, label) in _moods)
                    _Chip(
                      label: label,
                      selected: _mood == key,
                      onTap: () => setState(() => _mood = key),
                    ),
                ],
              ),
              const SizedBox(height: 18),

              _Label('উপসর্গ (যদি থাকে)'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in _symptoms)
                    _Chip(
                      label: s,
                      selected: _selected.contains(s),
                      onTap: () => setState(() {
                        _selected.contains(s)
                            ? _selected.remove(s)
                            : _selected.add(s);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 18),

              _Label('নোট'),
              TextField(
                controller: _note,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'আজকের অনুভূতি লিখুন…',
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: const BorderSide(color: AppColors.line, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: const BorderSide(color: AppColors.pine, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              NeerButton(
                label: _busy ? 'সেভ হচ্ছে…' : 'চেক-ইন সেভ করুন',
                onPressed: _busy ? null : _save,
              ),

              const SizedBox(height: 24),
              _Label('আগের চেক-ইন'),
              const SizedBox(height: 4),
              AsyncValueView<List<DailyLog>>(
                value: logs,
                onRetry: () => ref.invalidate(dailyLogsProvider),
                data: (items) => items.isEmpty
                    ? const MutedText('এখনো কোনো চেক-ইন নেই।')
                    : Column(
                        children: [
                          for (final l in items) _LogCard(log: l),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: AppTypography.body(
            size: 13,
            weight: FontWeight.w600,
            color: AppColors.pineDeep,
          ),
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF2F7F4) : AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? AppColors.pine : AppColors.line,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.body(
            size: 13,
            weight: FontWeight.w500,
            color: selected ? AppColors.pineDeep : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  const _LogCard({required this.log});
  final DailyLog log;

  String get _moodLabel =>
      _moods.firstWhere((m) => m.$1 == log.mood, orElse: () => (log.mood, log.mood)).$2;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(log.date, style: AppTypography.muted),
              Text(_moodLabel,
                  style: AppTypography.body(size: 13, weight: FontWeight.w600),),
            ],
          ),
          if (log.symptoms.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(log.symptoms.join(' · '),
                style: AppTypography.body(size: 12.5, color: AppColors.inkSoft),),
          ],
          if (log.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(log.note, style: AppTypography.body(size: 13, color: AppColors.ink)),
          ],
        ],
      ),
    );
  }
}
