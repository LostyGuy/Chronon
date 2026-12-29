import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:chronon/v1/Shared/network/api_client.dart';

/// Public page opened from the invitation email.
class SetPasswordPage extends StatefulWidget {
  const SetPasswordPage({
    super.key,
    required this.api,
    required this.token,
    required this.onCreated,
  });

  final ApiClient api;
  final String token;

  /// Ends any session already open in this browser.
  final Future<void> Function() onCreated;

  @override
  State<SetPasswordPage> createState() => _SetPasswordPageState();
}

class _SetPasswordPageState extends State<SetPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _surname = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _agreed = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _surname, _username, _password, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.post(
        '/auth/invites/account',
        authenticated: false,
        body: {
          'token': widget.token,
          'name': _name.text.trim(),
          'surname': _surname.text.trim(),
          'username': _username.text.trim(),
          'password': _password.text.trim(),
          'policy_agreement': _agreed,
        },
      );
      if (!mounted) return;
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      await widget.onCreated();
      messenger.showSnackBar(SnackBar(
        content: Text(tr('Konto jest gotowe. Zaloguj się.',
            'Your account is ready. Sign in.')),
      ));
      navigator.pushNamedAndRemoveUntil('/', (_) => false);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool secret = false,
    String? Function(String)? check,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: secret,
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          final text = (value ?? '').trim();
          if (text.isEmpty) return tr('Wymagane', 'Required');
          return check?.call(text);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _formView(context),
          ),
        ),
      ),
    );
  }

  Widget _formView(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr('Ustaw hasło', 'Set your password'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          _field(_name, tr('Imię', 'First name')),
          _field(_surname, tr('Nazwisko', 'Surname')),
          _field(_username, tr('Nazwa użytkownika', 'Username')),
          _field(
            _password,
            tr('Hasło', 'Password'),
            secret: true,
            check: (v) => v.length < 8
                ? tr('Co najmniej 8 znaków', 'At least 8 characters')
                : null,
          ),
          _field(
            _repeat,
            tr('Powtórz hasło', 'Repeat password'),
            secret: true,
            check: (v) => v != _password.text.trim()
                ? tr('Hasła się różnią', 'Passwords don’t match')
                : null,
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _agreed,
            onChanged: (v) => setState(() => _agreed = v ?? false),
            title: GestureDetector(
              onTap: () => launchUrl(
                Uri.parse(
                    'https://www.chronon.com.pl/public/downloads/Regulamin_polityka_prywatnosci.pdf'),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(
                tr('Akceptuję regulamin i politykę prywatności',
                    'I accept the terms and privacy policy'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton(
            onPressed: _busy || !_agreed ? null : _submit,
            child: Text(tr('Utwórz konto', 'Create account')),
          ),
        ],
      ),
    );
  }
}
