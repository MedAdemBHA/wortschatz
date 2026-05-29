import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasStartupError = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() => _hasStartupError = false);

    try {
      await _runBootstrap().timeout(const Duration(seconds: 12));
    } catch (_) {
      if (!mounted) return;
      setState(() => _hasStartupError = true);
    }
  }

  Future<void> _runBootstrap() async {
    final startedAt = DateTime.now();
    await DatabaseHelper.instance.database.timeout(const Duration(seconds: 8));

    final prefs = await SharedPreferences.getInstance()
        .timeout(const Duration(seconds: 5));
    await _scheduleReminderIfEnabled(prefs);

    final elapsed = DateTime.now().difference(startedAt);
    if (elapsed < const Duration(milliseconds: 850)) {
      await Future.delayed(const Duration(milliseconds: 850) - elapsed);
    }

    if (!mounted) return;
    final showOnboarding = !(prefs.getBool('onboarding_done') ?? false);
    if (showOnboarding) {
      context.go('/onboarding');
      return;
    }
    final widgetRoute = await _widgetLaunchRoute();
    context.go(widgetRoute ?? '/');
  }

  Future<String?> _widgetLaunchRoute() async {
    try {
      final uri = await HomeWidget.initiallyLaunchedFromHomeWidget();
      if (uri == null) return null;
      switch (uri.host) {
        case 'review':
          return '/review';
        case 'stats':
          return '/stats';
        case 'add':
          return '/decks';
      }
    } catch (_) {}
    return null;
  }

  Future<void> _scheduleReminderIfEnabled(SharedPreferences prefs) async {
    final notifEnabled = prefs.getBool('settings_notifications') ?? true;
    if (!notifEnabled) return;

    final hour = prefs.getInt('settings_reminder_hour') ?? 20;
    final minute = prefs.getInt('settings_reminder_minute') ?? 0;
    await NotificationService.instance
        .scheduleDailyReminderSafely(hour, minute);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.03).animate(
                CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
              ),
              child: const AppLogo(size: 118),
            ),
            const SizedBox(height: 22),
            Text(
              'Wortschatz',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'تعلّم الألماني على طريقتك',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 28),
            if (_hasStartupError) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'ما نجمناش نفتح التطبيق. عاود جرّب.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _bootstrap,
                child: const Text('إعادة المحاولة'),
              ),
            ] else
              const SizedBox(
                width: 34,
                height: 34,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
          ],
        ),
      ),
    );
  }
}
