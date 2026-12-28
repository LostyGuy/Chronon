import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';
import 'package:chronon/v1/AppSub/pages/admin_email_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final s = appState.strings;
    final isDark = appState.themeMode == ThemeMode.dark;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          s.settingsTitle,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.profile,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                appState.userEmail,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                'Role: ${appState.role.name}${appState.isDemo ? ' (Demo)' : ''}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.language),
                trailing: OutlinedButton(
                  onPressed: appState.toggleLocale,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(76, 38),
                  ),
                  child: Text(s.isPl ? 'PL' : 'EN'),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.theme),
                subtitle: Text(isDark ? s.darkTheme : s.lightTheme),
                value: isDark,
                onChanged: (v) =>
                    appState.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.pushNotifications),
                value: appState.pushEnabled,
                onChanged: appState.setPushEnabled,
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.emailNotifications),
                value: appState.emailEnabled,
                onChanged: appState.setEmailEnabled,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${s.exportIcs} — chronon.ics')),
            );
          },
          icon: const Icon(Icons.download_rounded),
          label: Text(s.exportIcs),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: () async {
            await appState.signOut();
            if (context.mounted) context.go('/login');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.logout_rounded),
          label: Text(s.signOut),
        ),
        if (user.roleId == 1)
        ListTile(
          leading: const Icon(Icons.mail_outline),
          title: const Text('Send an email'),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdminEmailPage(
                apiUrl: '$baseUrl/api/v1/admin',
                accessToken: accessToken,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
