import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProfileCard(c: c),
              const SizedBox(height: 24),
              _sectionLabel('Appearance', c),
              _SettingsCard(c: c, children: [
                _ThemeSelector(settings: settings, c: c),
              ]),
              const SizedBox(height: 16),
              _sectionLabel('Language', c),
              _SettingsCard(c: c, children: [
                _LanguageTile(settings: settings, c: c),
              ]),
              const SizedBox(height: 16),
              _sectionLabel('Notifications', c),
              _SettingsCard(c: c, children: [
                _NotificationTile(settings: settings, c: c),
              ]),
              const SizedBox(height: 16),
              _sectionLabel('About', c),
              _SettingsCard(c: c, children: [
                _AboutRow(icon: Icons.info_outline, label: 'Version', value: '1.0.0', c: c),
                Divider(height: 1, color: c.divider),
                _AboutRow(
                  icon: Icons.mosque_outlined,
                  label: 'Prayer App',
                  value: 'Islamic companion',
                  c: c,
                ),
              ]),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text, AppColors c) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          text.toUpperCase(),
          style: TextStyle(
            color: AppColors.primaryGreen,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      );
}

// ── Profile card ──────────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final AppColors c;
  const _ProfileCard({required this.c});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final isAuth = authState is AuthAuthenticated;
    final name  = (isAuth ? authState.user.displayName : null) ?? 'Guest';
    final email = (isAuth ? authState.user.email : null) ?? '';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase()
        : 'G';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: AppColors.primaryGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    )),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(email,
                      style: TextStyle(color: c.textSecondary, fontSize: 13),
                      overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Settings card wrapper ─────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  final AppColors c;
  final List<Widget> children;
  const _SettingsCard({required this.c, required this.children});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.divider),
        ),
        child: Column(children: children),
      );
}

// ── Theme selector ────────────────────────────────────────────────────────────

class _ThemeSelector extends StatelessWidget {
  final SettingsState settings;
  final AppColors c;
  const _ThemeSelector({required this.settings, required this.c});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.palette_outlined,
                    color: AppColors.primaryGreen, size: 18),
              ),
              const SizedBox(width: 12),
              Text('App Theme',
                  style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 14),
          SegmentedButton<ThemeMode>(
            expandedInsets: EdgeInsets.zero,
            segments: const [
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.wb_sunny_outlined, size: 16),
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.contrast, size: 16),
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.nights_stay_outlined, size: 16),
                label: Text('Dark'),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) =>
                context.read<SettingsCubit>().setThemeMode(s.first),
          ),
        ],
      ),
    );
  }
}

// ── Language tile ─────────────────────────────────────────────────────────────

class _LanguageTile extends StatelessWidget {
  final SettingsState settings;
  final AppColors c;
  const _LanguageTile({required this.settings, required this.c});

  static const _languages = [
    ('en', '🇺🇸', 'English',  'English'),
    ('ar', '🇸🇦', 'العربية',  'Arabic'),
    ('ur', '🇵🇰', 'اردو',     'Urdu'),
    ('fr', '🇫🇷', 'Français', 'French'),
    ('tr', '🇹🇷', 'Türkçe',   'Turkish'),
  ];

  String get _currentLabel {
    final match = _languages.firstWhere(
      (l) => l.$1 == settings.languageCode,
      orElse: () => _languages.first,
    );
    return '${match.$2} ${match.$3}';
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.language, color: AppColors.gold, size: 18),
      ),
      title: Text('Language',
          style: TextStyle(
              color: c.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_currentLabel,
              style: TextStyle(color: c.textSecondary, fontSize: 13)),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, color: c.textHint, size: 18),
        ],
      ),
      onTap: () => _showPicker(context),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => BlocProvider.value(
        value: context.read<SettingsCubit>(),
        child: _LanguagePicker(current: settings.languageCode, c: c),
      ),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  final String current;
  final AppColors c;
  const _LanguagePicker({required this.current, required this.c});

  static const _languages = _LanguageTile._languages;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Language',
              style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          ..._languages.map((lang) {
            final isSelected = lang.$1 == current;
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: Text(lang.$2, style: const TextStyle(fontSize: 24)),
              title: Text(lang.$3,
                  style: TextStyle(
                      color: isSelected
                          ? AppColors.primaryGreen
                          : c.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal)),
              subtitle: Text(lang.$4,
                  style: TextStyle(color: c.textSecondary, fontSize: 12)),
              trailing: isSelected
                  ? const Icon(Icons.check_circle,
                      color: AppColors.primaryGreen, size: 20)
                  : null,
              onTap: () {
                context.read<SettingsCubit>().setLanguage(lang.$1);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }
}

// ── Notification tile ─────────────────────────────────────────────────────────

class _NotificationTile extends StatelessWidget {
  final SettingsState settings;
  final AppColors c;
  const _NotificationTile({required this.settings, required this.c});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      secondary: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.amber.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.notifications_outlined,
            color: AppColors.amber, size: 18),
      ),
      title: Text('Push Notifications',
          style: TextStyle(
              color: c.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500)),
      subtitle: Text(
        settings.notificationsEnabled ? 'Enabled via OneSignal' : 'Disabled',
        style: TextStyle(color: c.textSecondary, fontSize: 12),
      ),
      value: settings.notificationsEnabled,
      activeThumbColor: AppColors.primaryGreen,
      activeTrackColor: AppColors.primaryGreen.withValues(alpha: 0.4),
      onChanged: (v) =>
          context.read<SettingsCubit>().setNotificationsEnabled(v),
    );
  }
}

// ── About row ─────────────────────────────────────────────────────────────────

class _AboutRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final AppColors c;
  const _AboutRow(
      {required this.icon,
      required this.label,
      required this.value,
      required this.c});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: c.cardLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: c.textSecondary, size: 18),
      ),
      title: Text(label,
          style: TextStyle(
              color: c.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500)),
      trailing:
          Text(value, style: TextStyle(color: c.textSecondary, fontSize: 13)),
    );
  }
}
