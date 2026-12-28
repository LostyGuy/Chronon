import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/navigation/chronon_links.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_backdrop.dart';
import 'package:chronon/v1/Shared/widgets/chronon_button.dart';
import 'package:chronon/v1/Shared/widgets/chronon_card.dart';
import 'package:chronon/v1/Shared/widgets/chronon_logo.dart';
import 'package:chronon/v1/Shared/widgets/chronon_notice.dart';
import 'package:chronon/v1/AppSub/auth/auth_controller.dart';

/// Email + password sign-in against `POST /api/v1/auth/session/login`.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.auth});

  final AuthController auth;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.auth.isBusy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await widget.auth.login(_email.text.trim(), _password.text);
    if (ok) TextInput.finishAutofillContext();
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return tr('Podaj adres e-mail', 'Enter your email address');
    if (!text.contains('@')) return tr('Podaj poprawny adres e-mail', 'Enter a valid email address');
    return null;
  }

  String? _validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return tr('Podaj hasło', 'Enter your password');
    if (text.length < 5) return tr('Hasło jest za krótkie', 'Password is too short');
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChrononBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(ChrononSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ListenableBuilder(
                  listenable: widget.auth,
                  builder: (context, _) => _buildContent(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final auth = widget.auth;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: ChrononLogo(size: 44)),
        const SizedBox(height: ChrononSpacing.xl),
        const Center(child: LanguageButton()),
        ChrononCard(
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr('Zaloguj się', 'Sign in'),
                    textAlign: TextAlign.center,
                    style: ChrononTypography.title,
                  ),
                  const SizedBox(height: ChrononSpacing.sm),
                  Text(
                    tr('Użyj konta, na które otrzymałeś zaproszenie.', 'Use the account you were invited with.'),
                    textAlign: TextAlign.center,
                    style: ChrononTypography.caption,
                  ),
                  const SizedBox(height: ChrononSpacing.lg),
                  if (auth.error != null) ...[
                    ChrononNotice(message: auth.error!),
                    const SizedBox(height: ChrononSpacing.md),
                  ],
                  TextFormField(
                    controller: _email,
                    enabled: !auth.isBusy,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: tr('E-mail', 'Email'),
                      hintText: 'you@student.put.poznan.pl',
                    ),
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: ChrononSpacing.md),
                  TextFormField(
                    controller: _password,
                    enabled: !auth.isBusy,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: tr('Hasło', 'Password'),
                      suffixIcon: IconButton(
                        tooltip: _obscure ? tr('Pokaż hasło', 'Show password') : tr('Ukryj hasło', 'Hide password'),
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: _validatePassword,
                  ),
                  const SizedBox(height: ChrononSpacing.lg),
                  ChrononButton(
                    label: tr('Zaloguj się', 'Sign in'),
                    expand: true,
                    loading: auth.isBusy,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: ChrononSpacing.md),
        Text(
          tr('Nie masz konta? Poproś właściciela grupy o zaproszenie.', 'No account yet? Ask your group owner for an invite.'),
          textAlign: TextAlign.center,
          style: ChrononTypography.caption,
        ),
        const SizedBox(height: ChrononSpacing.sm),
        Center(
          child: ChrononButton(
            label: tr('Wróć do chronon.com.pl', 'Back to chronon.com.pl'),
            variant: ChrononButtonVariant.ghost,
            dense: true,
            onPressed: () => ChrononLinks.open(ChrononConfig.wwwUrl),
          ),
        ),
      ],
    );
  }
}
