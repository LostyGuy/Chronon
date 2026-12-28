import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/network/api_client.dart';

class AdminInvitePage extends StatefulWidget {
  const AdminInvitePage({super.key, required this.api});

  final ApiClient api;

  @override
  State<AdminInvitePage> createState() => _AdminInvitePageState();
}

class _AdminInvitePageState extends State<AdminInvitePage> {
  final _emails = TextEditingController();
  bool _busy = false;

  List<String> get _list => _emails.text
      .split(RegExp(r'[\s,;]+'))
      .where((e) => e.isNotEmpty)
      .toList();

  @override
  void dispose() {
    _emails.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    String text;
    try {
      final data = await widget.api.post('/admin/invites', body: {'emails': _list});
      text = 'Invited ${data['invited']}, skipped ${data['skipped']}.';
      _emails.clear();
    } on ApiException catch (e) {
      text = e.statusCode == 422
          ? 'Check the addresses (100 at most).'
          : e.message;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invite people')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextField(
                controller: _emails,
                onChanged: (_) => setState(() {}),
                minLines: 5,
                maxLines: 12,
                decoration: const InputDecoration(
                  labelText: 'Email addresses, one per line',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy || _list.isEmpty ? null : _send,
                child: Text('Send ${_list.length} invitations'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
