import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AdminEmailPage extends StatefulWidget {
  const AdminEmailPage({
    super.key,
    required this.apiUrl, // e.g. https://your-api/api/v1/admin
    required this.accessToken,
  });

  final String apiUrl;
  final String accessToken;

  @override
  State<AdminEmailPage> createState() => _AdminEmailPageState();
}

class _AdminEmailPageState extends State<AdminEmailPage> {
  final _subject = TextEditingController();
  final _message = TextEditingController();
  final _selected = <int>{};
  List<Map<String, dynamic>> _users = [];
  String _search = '';
  bool _sendToAll = false;
  bool _busy = false;

  Map<String, String> get _headers => {
        'Authorization': 'Bearer ${widget.accessToken}',
        'Content-Type': 'application/json',
      };

  Map<String, dynamic> get _email => {
        'subject': _subject.text.trim(),
        // Escape the text so it is sent exactly as typed.
        'html':
            '<p>${const HtmlEscape().convert(_message.text).replaceAll('\n', '<br>')}</p>',
      };

  bool get _hasText =>
      _subject.text.trim().isNotEmpty && _message.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  void _notify(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _loadUsers() async {
    try {
      final res = await http.get(
        Uri.parse('${widget.apiUrl}/users'),
        headers: _headers,
      );
      if (res.statusCode != 200) {
        _notify('Could not load users (${res.statusCode}).');
        return;
      }
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as List;
      if (mounted) setState(() => _users = data.cast<Map<String, dynamic>>());
    } catch (e) {
      _notify('Could not load users: $e');
    }
  }

  Future<void> _post(String path, Map<String, dynamic> body, String done) async {
    setState(() => _busy = true);
    try {
      final res = await http.post(
        Uri.parse('${widget.apiUrl}$path'),
        headers: _headers,
        body: jsonEncode(body),
      );
      final ok = res.statusCode >= 200 && res.statusCode < 300;
      _notify(ok ? done : 'Sending failed (${res.statusCode}).');
    } catch (e) {
      _notify('No response from the server. Check the logs before retrying.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmAndSend() async {
    final count = _sendToAll ? _users.length : _selected.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Send to $count people?'),
        content: Text(_subject.text.trim()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send email'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _post(
      '/emails/send',
      {
        ..._email,
        'send_to_all': _sendToAll,
        'user_ids': _sendToAll ? <int>[] : _selected.toList(),
      },
      'Email queued for $count people.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _users
        .where((u) => (u['email'] as String)
            .toLowerCase()
            .contains(_search.toLowerCase()))
        .toList();
    final hasRecipients =
        _sendToAll ? _users.isNotEmpty : _selected.isNotEmpty;
    final ready = !_busy && _hasText;

    return Scaffold(
      appBar: AppBar(title: const Text('Send an email')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextField(
                controller: _subject,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Subject'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _message,
                onChanged: (_) => setState(() {}),
                minLines: 6,
                maxLines: 12,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              SegmentedButton<bool>(
                segments: [
                  const ButtonSegment(
                      value: false, label: Text('Selected people')),
                  ButtonSegment(
                      value: true, label: Text('Everyone (${_users.length})')),
                ],
                selected: {_sendToAll},
                onSelectionChanged: (value) =>
                    setState(() => _sendToAll = value.first),
              ),
              if (!_sendToAll) ...[
                const SizedBox(height: 16),
                TextField(
                  onChanged: (value) => setState(() => _search = value),
                  decoration: InputDecoration(
                    labelText: 'Search by email',
                    helperText: '${_selected.length} selected',
                  ),
                ),
                SizedBox(
                  height: 280,
                  child: ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final id = visible[i]['id'] as int;
                      return CheckboxListTile(
                        title: Text(visible[i]['email'] as String),
                        value: _selected.contains(id),
                        onChanged: (checked) => setState(() => checked == true
                            ? _selected.add(id)
                            : _selected.remove(id)),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton(
                    onPressed: ready
                        ? () => _post(
                            '/emails/test', _email, 'Test email sent to you.')
                        : null,
                    child: const Text('Send test to me'),
                  ),
                  FilledButton(
                    onPressed:
                        ready && hasRecipients ? _confirmAndSend : null,
                    child: const Text('Send email'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
