import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/services/data_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../decks/presentation/providers/decks_provider.dart';
import '../../../review/presentation/providers/review_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final settings = ref.watch(settingsProvider);

    String themeLabel() {
      switch (settings.themeMode) {
        case AppThemeMode.light:
          return s.themeLight;
        case AppThemeMode.dark:
          return s.themeDark;
        case AppThemeMode.system:
          return s.themeSystem;
      }
    }

    String langLabel() {
      switch (settings.language) {
        case AppLanguage.derja:
          return '🇹🇳 عربي تونسي';
        case AppLanguage.arabic:
          return 'العربية';
        case AppLanguage.english:
          return '🇬🇧 English';
        case AppLanguage.deutsch:
          return '🇩🇪 Deutsch';
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile card
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary.withOpacity(0.15),
                    child: Text(
                      'W',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.defaultUsername,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.defaultUserBio,
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          _SectionTitle(s.appearance),
          _SettingTile(
            icon: Icons.palette_outlined,
            title: s.theme,
            subtitle: themeLabel(),
            onTap: () => _showThemePicker(context, ref, s),
          ),
          _SettingTile(
            icon: Icons.language,
            title: s.language,
            subtitle: langLabel(),
            onTap: () => _showLanguagePicker(context, ref, s),
          ),
          const SizedBox(height: 24),

          _SectionTitle(s.notifications),
          // Notifications toggle
          Card(
            margin: const EdgeInsets.only(bottom: 6),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: SwitchListTile(
              secondary: Icon(
                settings.notificationsEnabled
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                color: settings.notificationsEnabled
                    ? AppColors.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              title: Text(s.notifications,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                settings.reminderTimeLabel,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              value: settings.notificationsEnabled,
              activeColor: AppColors.primary,
              onChanged: (v) => _onToggleNotifications(v, settings),
            ),
          ),
          // Reminder time picker
          _SettingTile(
            icon: Icons.access_time,
            title: s.reminderTime,
            subtitle: settings.reminderTimeLabel,
            onTap: () => _pickReminderTime(settings),
          ),
          _SettingTile(
            icon: Icons.notification_add_outlined,
            title: s.testNotification,
            subtitle: s.testNotificationDesc,
            onTap: _sendTestNotification,
          ),
          const SizedBox(height: 24),

          _SectionTitle(s.data),
          _SettingTile(
            icon: Icons.upload_outlined,
            title: s.exportData,
            onTap: _onExport,
          ),
          _SettingTile(
            icon: Icons.download_outlined,
            title: s.importData,
            onTap: _onImport,
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 6),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: SwitchListTile(
              secondary: Icon(
                Icons.backup_outlined,
                color: settings.backupReminderEnabled
                    ? AppColors.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              title: Text(s.backupReminder,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                s.backupReminderDesc,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              value: settings.backupReminderEnabled,
              activeColor: AppColors.primary,
              onChanged: _onToggleBackupReminder,
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 6),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              onTap: _onResetData,
              leading:
                  Icon(Icons.warning_amber_rounded, color: Colors.red.shade400),
              title: Text(
                s.resetData,
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: Colors.red.shade400),
              ),
              subtitle: Text(s.resetDataDesc),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 24),

          _SectionTitle(s.about),
          _SettingTile(
            icon: Icons.info_outline,
            title: s.version,
            subtitle: '1.0.0',
            onTap: () => _showAbout(context, s),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              s.madeBy,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ── Actions ──────────────────────────────────────────────────────

  Future<void> _onToggleNotifications(bool value, SettingsState st) async {
    final s = context.strings;
    final notifier = ref.read(settingsProvider.notifier);
    try {
      if (value) {
        await NotificationService.instance.init();
        final enabled =
            await NotificationService.instance.areNotificationsEnabled();
        if (!enabled) {
          final granted =
              await NotificationService.instance.requestPermissions();
          if (!granted) {
            await notifier.setNotificationsEnabled(false);
            if (!mounted) return;
            final openSettings = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(s.notificationsBlocked),
                content: Text(s.notificationsBlockedMsg),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(s.cancel),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(s.openSettings),
                  ),
                ],
              ),
            );
            if (openSettings == true) {
              await NotificationService.instance.openNotificationSettings();
            }
            return;
          }
        }
        await notifier.setNotificationsEnabled(true);
        await NotificationService.instance
            .scheduleDailyReminder(st.reminderHour, st.reminderMinute);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.notificationsOnMsg)),
        );
      } else {
        await notifier.setNotificationsEnabled(false);
        await NotificationService.instance.cancelAll();
      }
    } catch (e) {
      await notifier.setNotificationsEnabled(false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${s.notificationsFailed}: $e')),
      );
    }
  }

  Future<void> _pickReminderTime(SettingsState st) async {
    final s = context.strings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: st.reminderHour, minute: st.reminderMinute),
    );
    if (picked == null) return;
    await ref
        .read(settingsProvider.notifier)
        .setReminderTime(picked.hour, picked.minute);
    if (st.notificationsEnabled) {
      try {
        await NotificationService.instance
            .scheduleDailyReminder(picked.hour, picked.minute);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.reminderChanged)),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${s.reminderChangeFailed}: $e')),
        );
      }
    }
  }

  Future<void> _sendTestNotification() async {
    final s = context.strings;
    try {
      await NotificationService.instance.init();
      final enabled =
          await NotificationService.instance.areNotificationsEnabled();
      if (!enabled) {
        final granted =
            await NotificationService.instance.requestPermissions();
        if (!granted) {
          if (!mounted) return;
          final openSettings = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(s.notificationsBlocked),
              content: Text(s.notificationsBlockedMsg),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(s.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(s.openSettings),
                ),
              ],
            ),
          );
          if (openSettings == true) {
            await NotificationService.instance.openNotificationSettings();
          }
          return;
        }
      }
      await NotificationService.instance.showTestNotification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.testNotificationSent)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${s.notificationsFailed}: $e')),
      );
    }
  }

  Future<void> _onExport() async {
    final s = context.strings;
    try {
      await DataService.instance.exportData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${s.exportFailed}: $e')),
      );
    }
  }

  Future<void> _onImport() async {
    final s = context.strings;
    try {
      final ok = await DataService.instance.importData();
      if (!mounted) return;
      if (ok) {
        ref.invalidate(decksNotifierProvider);
        ref.invalidate(statsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.importDone)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.importInvalidFile)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${s.importFailed}: $e')),
      );
    }
  }

  Future<void> _onToggleBackupReminder(bool value) async {
    final s = context.strings;
    final notifier = ref.read(settingsProvider.notifier);
    if (!value) {
      await notifier.setBackupReminderEnabled(false);
      await NotificationService.instance.cancelBackupReminder();
      return;
    }
    try {
      await NotificationService.instance.init();
      final enabled =
          await NotificationService.instance.areNotificationsEnabled();
      if (!enabled) {
        final granted =
            await NotificationService.instance.requestPermissions();
        if (!granted) {
          await notifier.setBackupReminderEnabled(false);
          return;
        }
      }
      await NotificationService.instance.scheduleWeeklyBackupReminder(
        s.backupReminderTitle,
        s.backupReminderBody,
      );
      await notifier.setBackupReminderEnabled(true);
    } catch (e) {
      await notifier.setBackupReminderEnabled(false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${s.notificationsFailed}: $e')),
      );
    }
  }

  Future<void> _onResetData() async {
    final s = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('⚠️ ${s.resetData}'),
        content: Text(s.resetDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(s.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await DatabaseHelper.instance.clearAllData();
      if (!mounted) return;
      ref.invalidate(decksNotifierProvider);
      ref.invalidate(statsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.resetDone)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${s.resetFailed}: $e')),
      );
    }
  }

  // ── Dialogs ──────────────────────────────────────────────────────

  void _showAbout(BuildContext context, AppStrings s) {
    showAboutDialog(
      context: context,
      applicationName: 'Wortschatz',
      applicationVersion: '1.0.0',
      applicationLegalese: s.madeBy,
      applicationIcon: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Center(
          child: Text('📚', style: TextStyle(fontSize: 30)),
        ),
      ),
      children: [
        const SizedBox(height: 8),
        Text(
          s.aboutDescription,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          s.madeBy,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref, AppStrings s) {
    final notifier = ref.read(settingsProvider.notifier);
    final current = ref.read(settingsProvider).language;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(s.language,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final lang in const [
              AppLanguage.derja,
              AppLanguage.arabic,
              AppLanguage.english,
              AppLanguage.deutsch,
            ])
              ListTile(
                leading: Text(
                  lang == AppLanguage.derja
                      ? '🇹🇳'
                      : lang == AppLanguage.arabic
                          ? 'AR'
                          : lang == AppLanguage.english
                              ? '🇬🇧'
                              : '🇩🇪',
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(lang == AppLanguage.derja
                    ? 'عربي تونسي'
                    : lang == AppLanguage.arabic
                        ? 'العربية'
                        : lang == AppLanguage.english
                            ? 'English'
                            : 'Deutsch'),
                trailing: lang == current
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
                onTap: () {
                  notifier.setLanguage(lang);
                  Navigator.pop(context);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showThemePicker(BuildContext context, WidgetRef ref, AppStrings s) {
    final notifier = ref.read(settingsProvider.notifier);
    final current = ref.read(settingsProvider).themeMode;

    final options = [
      (AppThemeMode.light, s.themeLight, Icons.light_mode_outlined),
      (AppThemeMode.dark, s.themeDark, Icons.dark_mode_outlined),
      (AppThemeMode.system, s.themeSystem, Icons.brightness_auto_outlined),
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(s.theme,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final opt in options)
              ListTile(
                leading: Icon(opt.$3),
                title: Text(opt.$2),
                trailing: opt.$1 == current
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
                onTap: () {
                  notifier.setThemeMode(opt.$1);
                  Navigator.pop(context);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

