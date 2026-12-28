import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/network/api_client.dart';
import 'package:chronon/v1/AppSub/pages/admin_email_page.dart';
import 'package:chronon/v1/AppSub/pages/admin_invite_page.dart';
import 'package:chronon/v1/AppSub/shell/app_tab.dart';
import 'package:chronon/v1/AppSub/shell/placeholder_tab_page.dart';

/// Settings tab. The owner (role_id 1) also gets the email panel.
class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key, required this.api, required this.description});

  final ApiClient api;
  final String description;

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  bool _isOwner = false;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    try {
      final data = await widget.api.get('/users/profile');
      if (mounted && data is Map && data['role_id'] == 1) {
        setState(() => _isOwner = true);
      }
    } on ApiException catch (_) {
      // Without a profile the owner entry stays hidden.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_isOwner)
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: const Text('Send an email'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AdminEmailPage(api: widget.api),
              ),
            ),
          ),
        if (_isOwner)
          ListTile(
            leading: const Icon(Icons.person_add_alt),
            title: const Text('Invite people'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AdminInvitePage(api: widget.api),
              ),
            ),
          ),
        Expanded(
          child: PlaceholderTabPage(
            tab: AppTab.settings,
            description: widget.description,
          ),
        ),
      ],
    );
  }
}
