import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import 'login_screen.dart';

/// Theme and language — available to every user, logged in or not.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.tr('theme'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.light,
                icon: const Icon(Icons.light_mode),
                label: Text(context.tr('light')),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: const Icon(Icons.dark_mode),
                label: Text(context.tr('dark')),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => settings.setThemeMode(s.first),
          ),
          const SizedBox(height: 24),
          Text(context.tr('language'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'en', label: Text(context.tr('english'))),
              ButtonSegment(value: 'fr', label: Text(context.tr('french'))),
            ],
            selected: {settings.locale.languageCode},
            onSelectionChanged: (s) => settings.setLocale(Locale(s.first)),
          ),
          const SizedBox(height: 24),
          const Divider(),
          Text(context.tr('account'),
              style: Theme.of(context).textTheme.titleMedium),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person),
            title: Text(auth.user?.name ?? context.tr('guest')),
            subtitle: auth.user != null ? Text(auth.user!.email) : null,
            trailing: auth.isAuthenticated
                ? OutlinedButton(
                    onPressed: () => auth.logout(),
                    child: Text(context.tr('logout')),
                  )
                : FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: Text(context.tr('login')),
                  ),
          ),
        ],
      ),
    );
  }
}
