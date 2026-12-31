import 'package:material_ui/material_ui.dart';

import '../models/checklist_item.dart';
import '../services/checklist_store.dart';
import '../theme/app_theme.dart';

/// Live progress tracker showing packed items, pending items, overall %, and category breakdown.
class ProgressTrackerScreen extends StatelessWidget {
  const ProgressTrackerScreen({super.key});

  static const Map<String, IconData> _categoryIcons = {
    'Food': Icons.restaurant_rounded,
    'Water': Icons.water_drop_rounded,
    'First Aid': Icons.medical_services_rounded,
    'Documents': Icons.description_rounded,
    'Communication': Icons.cell_tower_rounded,
    'Clothing': Icons.checkroom_rounded,
    'Hygiene': Icons.clean_hands_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final store = ChecklistStore.instance;

    return Scaffold(
      backgroundColor: AppTheme.surfaceTint,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.navy,
        elevation: 0,
        title: const Text(
          'Progress Tracker',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  _OverviewCard(
                    packedCount: store.packedCount,
                    pendingCount: store.pendingCount,
                    percent: store.percent,
                    progress: store.progress,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Category-wise Progress',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...ChecklistItem.categories.map((category) {
                    final stats = store.categoryStats(category);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _CategoryProgressTile(
                        category: category,
                        icon: _categoryIcons[category] ?? Icons.inventory_2_outlined,
                        packed: stats.packed,
                        total: stats.total,
                        progress: stats.progress,
                        percent: stats.percent,
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.packedCount,
    required this.pendingCount,
    required this.percent,
    required this.progress,
  });

  final int packedCount;
  final int pendingCount;
  final int percent;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.navy, AppTheme.navyLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PREPARATION PERCENTAGE',
                style: TextStyle(
                  color: AppTheme.tealBright,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                '$percent%',
                key: const ValueKey('tracker_percent'),
                style: const TextStyle(
                  color: AppTheme.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppTheme.white.withValues(alpha: 0.16),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.tealBright),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  label: 'Packed Items',
                  value: '$packedCount',
                  valueKey: const ValueKey('tracker_packed_count'),
                  accent: AppTheme.tealBright,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  label: 'Pending Items',
                  value: '$pendingCount',
                  valueKey: const ValueKey('tracker_pending_count'),
                  accent: AppTheme.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    required this.valueKey,
    required this.accent,
  });

  final String label;
  final String value;
  final Key valueKey;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            key: valueKey,
            style: TextStyle(
              color: accent,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.white.withValues(alpha: 0.78),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryProgressTile extends StatelessWidget {
  const _CategoryProgressTile({
    required this.category,
    required this.icon,
    required this.packed,
    required this.total,
    required this.progress,
    required this.percent,
  });

  final String category;
  final IconData icon;
  final int packed;
  final int total;
  final double progress;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.teal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppTheme.teal, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy,
                  ),
                ),
              ),
              Text(
                '$packed/$total ($percent%)',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.teal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppTheme.surfaceTint,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.teal),
            ),
          ),
        ],
      ),
    );
  }
}
