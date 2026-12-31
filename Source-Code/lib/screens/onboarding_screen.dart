import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Three-screen onboarding flow explaining ReadyBox, emergency kits, and disaster safety.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      icon: Icons.inventory_2_rounded,
      eyebrow: 'WELCOME TO READYBOX',
      title: 'Plan ahead with confidence',
      description:
          'ReadyBox keeps your household preparedness plans, essential checklists, and safety guides organized in one offline-ready space.',
      accentColor: AppTheme.teal,
    ),
    _OnboardingSlideData(
      icon: Icons.medical_services_rounded,
      eyebrow: 'EMERGENCY KITS',
      title: 'Build and track your kits',
      description:
          'Organize water, food, first aid supplies, flashlights, and key documents so your emergency kit is complete and ready when you need it.',
      accentColor: AppTheme.tealBright,
    ),
    _OnboardingSlideData(
      icon: Icons.shield_rounded,
      eyebrow: 'DISASTER SAFETY',
      title: 'Know what to do in any crisis',
      description:
          'Follow clear, step-by-step disaster safety guidance for storms, floods, earthquakes, and power outages to help keep everyone safe.',
      accentColor: AppTheme.teal,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppTheme.surfaceTint,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  SizedBox(
                    height: 44,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.inventory_2_rounded,
                              color: AppTheme.navy,
                              size: 22,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'ReadyBox',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.navy,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                        if (!isLastPage)
                          TextButton(
                            key: const ValueKey('onboarding_skip_button'),
                            onPressed: widget.onFinished,
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.textMuted,
                            ),
                            child: const Text(
                              'Skip',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (index) {
                        setState(() => _currentPage = index);
                      },
                      itemBuilder: (context, index) {
                        return _OnboardingSlide(data: _slides[index]);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive ? AppTheme.teal : AppTheme.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: ValueKey(
                        isLastPage
                            ? 'onboarding_get_started_button'
                            : 'onboarding_next_button',
                      ),
                      onPressed: _nextPage,
                      style: FilledButton.styleFrom(
                        backgroundColor: isLastPage ? AppTheme.teal : AppTheme.navy,
                        foregroundColor: AppTheme.white,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isLastPage ? 'Get Started' : 'Next',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isLastPage
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.accentColor,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String description;
  final Color accentColor;
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.data});

  final _OnboardingSlideData data;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppTheme.border),
            boxShadow: [
              BoxShadow(
                color: AppTheme.navy.withValues(alpha: 0.05),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.navy, AppTheme.navyLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(
                  data.icon,
                  color: data.accentColor,
                  size: 48,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                data.eyebrow,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.teal,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                  height: 1.2,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                data.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppTheme.textMuted,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
