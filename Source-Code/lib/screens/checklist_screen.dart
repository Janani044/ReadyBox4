import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/checklist_item.dart';
import '../theme/app_theme.dart';

/// Interactive emergency checklist with checkboxes, packed status, and local persistence.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  static const String storageKey = 'readybox_checklist_packed_ids';

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  List<ChecklistItem> _items = ChecklistItem.defaults;
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _loadPackedState();
  }

  Future<void> _loadPackedState() async {
    final prefs = await SharedPreferences.getInstance();
    final packedIds = (prefs.getStringList(ChecklistScreen.storageKey) ?? []).toSet();
    if (!mounted) return;
    setState(() {
      _items = ChecklistItem.defaults
          .map((item) => item.copyWith(isPacked: packedIds.contains(item.id)))
          .toList();
    });
  }

  Future<void> _toggleItem(String id, bool isPacked) async {
    setState(() {
      _items = _items
          .map((item) => item.id == id ? item.copyWith(isPacked: isPacked) : item)
          .toList();
    });

    final prefs = await SharedPreferences.getInstance();
    final packedIds = _items
        .where((item) => item.isPacked)
        .map((item) => item.id)
        .toList();
    await prefs.setStringList(ChecklistScreen.storageKey, packedIds);
  }

  @override
  Widget build(BuildContext context) {
    final packedCount = _items.where((item) => item.isPacked).length;
    final totalCount = _items.length;
    final progress = totalCount == 0 ? 0.0 : packedCount / totalCount;

    final visibleItems = _items.where((item) {
      if (_filter == 'Packed') return item.isPacked;
      if (_filter == 'Needed') return !item.isPacked;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.surfaceTint,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.navy,
        elevation: 0,
        title: const Text(
          'Emergency Checklist',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              _ChecklistProgressCard(
                packedCount: packedCount,
                totalCount: totalCount,
                progress: progress,
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'Packed', 'Needed'].map((label) {
                  final selected = _filter == label;
                  return ChoiceChip(
                    key: ValueKey('checklist_filter_${label.toLowerCase()}'),
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = label),
                    selectedColor: AppTheme.teal.withValues(alpha: 0.16),
                    backgroundColor: AppTheme.white,
                    labelStyle: TextStyle(
                      color: selected ? AppTheme.navy : AppTheme.textMuted,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected ? AppTheme.teal : AppTheme.border,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              if (visibleItems.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: const Text(
                    'No supplies match this filter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textMuted),
                  ),
                )
              else
                ...visibleItems.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ChecklistTile(
                      item: item,
                      onChanged: (value) => _toggleItem(item.id, value ?? false),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistProgressCard extends StatelessWidget {
  const _ChecklistProgressCard({
    required this.packedCount,
    required this.totalCount,
    required this.progress,
  });

  final int packedCount;
  final int totalCount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.navy, AppTheme.navyLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PACKED STATUS',
                      style: TextStyle(
                        color: AppTheme.tealBright,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$packedCount of $totalCount supplies packed',
                      style: const TextStyle(
                        color: AppTheme.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: AppTheme.tealBright,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.white.withValues(alpha: 0.16),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.tealBright),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  const _ChecklistTile({
    required this.item,
    required this.onChanged,
  });

  final ChecklistItem item;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: item.isPacked
              ? AppTheme.teal.withValues(alpha: 0.45)
              : AppTheme.border,
        ),
      ),
      child: CheckboxListTile(
        key: ValueKey('checklist_item_${item.id}'),
        value: item.isPacked,
        onChanged: onChanged,
        activeColor: AppTheme.teal,
        checkColor: AppTheme.white,
        controlAffinity: ListTileControlAffinity.leading,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          item.title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: item.isPacked ? AppTheme.textMuted : AppTheme.navy,
            decoration: item.isPacked ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          item.category,
          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
        ),
        secondary: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: item.isPacked
                ? AppTheme.teal.withValues(alpha: 0.12)
                : AppTheme.surfaceTint,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            item.isPacked ? 'Packed' : 'Needed',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: item.isPacked ? AppTheme.teal : AppTheme.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
