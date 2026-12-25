import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';
import 'package:chronon/v1/Shared/widgets/chronon_logo.dart';

class _AuthCardShell extends StatelessWidget {
  const _AuthCardShell({
    required this.appState,
    required this.title,
    required this.child,
  });

  final AppState appState;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isPhone = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isPhone ? 24 : 16,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const ChrononLogo(size: 26),
                        _LocaleToggleButton(appState: appState),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 16),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LocaleToggleButton extends StatelessWidget {
  const _LocaleToggleButton({required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final isPl = appState.strings.isPl;
    return OutlinedButton(
      onPressed: appState.toggleLocale,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 34),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        isPl ? 'PL / EN' : 'EN / PL',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (mounted) context.go('/timetable');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState.strings;
    return _AuthCardShell(
      appState: widget.appState,
      title: s.loginTitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              _BannerMessage(message: _error!, isError: true),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: s.email),
              validator: (v) {
                if (v == null || !v.contains('@')) {
                  return s.isPl
                      ? 'Podaj poprawny adres e-mail'
                      : 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: s.password),
              validator: (v) {
                if (v == null || v.length < 6) {
                  return s.isPl
                      ? 'Hasło musi mieć min. 6 znaków'
                      : 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(s.signIn),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                widget.appState.enterDemoMode();
                context.go('/demo');
              },
              child: Text(s.tryDemo),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => context.go('/reset-password'),
                  child: Text(s.forgotPassword),
                ),
                TextButton(
                  onPressed: () => context.go('/register'),
                  child: Text(s.noAccountRegister),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _university = 'Politechnika Poznańska';
  bool _loading = false;
  String? _banner;
  bool _isError = false;

  static const _universities = <String>[
    'Politechnika Poznańska',
    'Politechnika Warszawska',
    'AGH Kraków',
    'Politechnika Wrocławska',
    'Uniwersytet Warszawski',
    'Uniwersytet Jagielloński',
    'Inna',
  ];

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _banner = null;
      _isError = false;
    });
    try {
      await Supabase.instance.client.auth.signUp(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        data: {'university': _university},
      );
      setState(() {
        _banner = widget.appState.strings.isPl
            ? 'Sprawdź swoją skrzynkę e-mail, aby potwierdzić rejestrację.'
            : 'Check your email inbox to confirm your registration.';
      });
    } catch (e) {
      setState(() {
        _isError = true;
        _banner = e.toString();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState.strings;
    return _AuthCardShell(
      appState: widget.appState,
      title: s.registerTitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_banner != null) ...[
              _BannerMessage(message: _banner!, isError: _isError),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: s.email),
              validator: (v) => (v == null || !v.contains('@'))
                  ? (s.isPl ? 'Podaj poprawny e-mail' : 'Invalid email')
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: s.password),
              validator: (v) => (v == null || v.length < 6)
                  ? (s.isPl ? 'Min. 6 znaków' : 'Min. 6 characters')
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: s.confirmPassword),
              validator: (v) => v != _passwordCtrl.text
                  ? (s.isPl ? 'Hasła nie są zgodne' : 'Passwords do not match')
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _university,
              decoration: InputDecoration(labelText: s.university),
              items: [
                for (final u in _universities)
                  DropdownMenuItem(value: u, child: Text(u)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _university = v);
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: Text(s.signUp),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go('/login'),
              child: Text(s.backToLogin),
            ),
          ],
        ),
      ),
    );
  }
}

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  String? _banner;
  bool _isError = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _banner = null;
      _isError = false;
    });
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        _emailCtrl.text.trim(),
      );
      setState(() {
        _banner = widget.appState.strings.isPl
            ? 'Wysłaliśmy link do resetu hasła na podany adres e-mail.'
            : 'We sent a password reset link to your email.';
      });
    } catch (e) {
      setState(() {
        _isError = true;
        _banner = e.toString();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState.strings;
    return _AuthCardShell(
      appState: widget.appState,
      title: s.resetPasswordTitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_banner != null) ...[
              _BannerMessage(message: _banner!, isError: _isError),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: s.email),
              validator: (v) => (v == null || !v.contains('@'))
                  ? (s.isPl ? 'Podaj poprawny e-mail' : 'Invalid email')
                  : null,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: Text(s.sendResetLink),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go('/login'),
              child: Text(s.backToLogin),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerMessage extends StatelessWidget {
  const _BannerMessage({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.danger : AppColors.success;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Text(
        message,
        style: TextStyle(color: color, fontSize: 13),
      ),
    );
  }
}
