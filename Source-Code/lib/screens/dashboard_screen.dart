import 'package:material_ui/material_ui.dart';

import '../services/checklist_store.dart';
import '../services/demo_auth_service.dart';
import '../theme/app_theme.dart';
import 'checklist_screen.dart';
import 'kit_categories_screen.dart';

/// Premium ReadyBox home dashboard with welcome message, preparedness progress, and quick actions.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onCalculate,
    this.onNavigateTab,
  });

  final VoidCallback onCalculate;
  final ValueChanged<int>? onNavigateTab;

  void _navigate(int index) {
    if (onNavigateTab != null) {
      onNavigateTab!(index);
    } else if (index == 1) {
      onCalculate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = DemoAuthService.instance.currentUser?.name;
    final greeting = (userName != null && userName.isNotEmpty)
        ? 'Welcome back, $userName'
        : 'Welcome back';

    return Scaffold(
      backgroundColor: AppTheme.surfaceTint,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                _DashboardHeader(greeting: greeting),
                const SizedBox(height: 22),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ChecklistScreen(),
                    ),
                  ),
                  child: ListenableBuilder(
                    listenable: ChecklistStore.instance,
                    builder: (context, _) {
                      final store = ChecklistStore.instance;
                      return _PreparednessProgressCard(
                        progress: store.progress,
                        completedItems: store.packedCount,
                        totalItems: store.totalCount,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 26),
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth >= 680 ? 4 : 2;
                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: crossAxisCount == 4 ? 1.15 : 1.35,
                      children: [
                        _QuickActionCard(
                          key: const ValueKey('quick_action_kit'),
                          icon: Icons.medical_services_outlined,
                          title: 'Emergency Kit',
                          subtitle: '7 categories',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const KitCategoriesScreen(),
                            ),
                          ),
                        ),
                        _QuickActionCard(
                          key: const ValueKey('quick_action_calculate'),
                          icon: Icons.calculate_outlined,
                          title: 'Calculate Supplies',
                          subtitle: 'Plan capacity',
                          onTap: onCalculate,
                        ),
                        _QuickActionCard(
                          key: const ValueKey('quick_action_history'),
                          icon: Icons.history_outlined,
                          title: 'History Log',
                          subtitle: 'Past checks',
                          onTap: () => _navigate(2),
                        ),
                        _QuickActionCard(
                          key: const ValueKey('quick_action_guide'),
                          icon: Icons.shield_outlined,
                          title: 'Safety Guide',
                          subtitle: 'Step-by-step',
                          onTap: () => _navigate(3),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 22),
                _PreparednessTipCard(onOpenGuide: () => _navigate(3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.teal, AppTheme.tealBright],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.inventory_2_rounded,
            color: AppTheme.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Stay organized and prepared',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreparednessProgressCard extends StatelessWidget {
  const _PreparednessProgressCard({
    required this.progress,
    required this.completedItems,
    required this.totalItems,
  });

  final double progress;
  final int completedItems;
  final int totalItems;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();

    return Container(
      key: const ValueKey('preparedness_progress_card'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.navy, AppTheme.navyLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Preparedness Progress',
                      style: TextStyle(
                        color: AppTheme.tealBright,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Household Readiness',
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.teal.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppTheme.tealBright.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  '$percent%',
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppTheme.white.withValues(alpha: 0.16),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.tealBright),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$completedItems of $totalItems essential items ready',
            style: TextStyle(
              color: AppTheme.white.withValues(alpha: 0.82),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          const Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _ProgressPill(label: 'Kit', value: '75%'),
              _ProgressPill(label: 'Water', value: '60%'),
              _ProgressPill(label: 'Plan', value: '70%'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              color: AppTheme.white.withValues(alpha: 0.72),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.tealBright,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.teal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppTheme.teal, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreparednessTipCard extends StatelessWidget {
  const _PreparednessTipCard({required this.onOpenGuide});

  final VoidCallback onOpenGuide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.navy.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.tips_and_updates_outlined, color: AppTheme.navy),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Safety Reminder',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Check flashlight batteries and water expiry dates every 6 months.',
                  style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onOpenGuide,
            style: TextButton.styleFrom(foregroundColor: AppTheme.teal),
            child: const Text(
              'Guide',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
