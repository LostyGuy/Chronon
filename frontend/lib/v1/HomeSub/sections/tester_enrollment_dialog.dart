import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:chronon/v1/Shared/config/api_config.dart';
import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_button.dart';

Future<void> showTesterEnrollmentDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _TesterEnrollmentDialog(),
  );
}

class _TesterEnrollmentDialog extends StatefulWidget {
  const _TesterEnrollmentDialog();

  @override
  State<_TesterEnrollmentDialog> createState() =>
      _TesterEnrollmentDialogState();
}

class _TesterEnrollmentDialogState extends State<_TesterEnrollmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _universityController = TextEditingController();

  bool _marketingOptIn = false;
  bool _isSubmitting = false;
  bool _submitted = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _universityController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/entrollment/form'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'university': _universityController.text.trim().isEmpty
              ? null
              : _universityController.text.trim(),
          'marketing_box': _marketingOptIn,
        }),
      );

      final responseBody = _decodeResponse(response.body);
      if (response.statusCode == 201) {
        if (responseBody?['message'] is! String) {
          throw FormatException(
            tr('Serwer zwrócił błędną odpowiedź.', 'The server returned an invalid response.'),
          );
        }
        if (mounted) setState(() => _submitted = true);
      } else {
        final detail = responseBody?['detail'];
        if (mounted) {
          setState(() {
            _errorMessage = detail is String
                ? detail
                : tr('Nie udało się wysłać formularza (HTTP ${response.statusCode}).', 'Could not submit the form (HTTP ${response.statusCode}).');
          });
        }
      }
    } on http.ClientException {
      if (mounted) {
        setState(
          () => _errorMessage = tr('Brak połączenia z serwerem. Spróbuj ponownie.', 'Could not reach the server. Please try again.'),
        );
      }
    } on FormatException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Map<String, dynamic>? _decodeResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: size.height * 0.92,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ChrononColors.navySurface,
            border: Border.all(color: ChrononColors.navyBorder),
            borderRadius: BorderRadius.circular(ChrononRadius.lg),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(ChrononSpacing.lg),
            child: _submitted ? _buildSuccess() : _buildForm(),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('Dołącz do testerów', 'Join the tester program'),
                  style: ChrononTypography.title,
                ),
              ),
              IconButton(
                tooltip: tr('Zamknij', 'Close'),
                onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: ChrononSpacing.xs),
          Text(
            tr('Pomóż stworzyć prostszy sposób śledzenia planu zajęć.', 'Help shape a clearer, more reliable way to keep up with your university schedule.'),
            style: ChrononTypography.body,
          ),
          const SizedBox(height: ChrononSpacing.lg),
          _textField(
            controller: _nameController,
            label: tr('Imię', 'Name'),
            icon: Icons.person_outline_rounded,
            maxLength: 120,
            validator: (value) => value == null || value.trim().isEmpty
                ? tr('Podaj imię.', 'Enter your name.')
                : null,
          ),
          const SizedBox(height: ChrononSpacing.md),
          _textField(
            controller: _emailController,
            label: tr('E-mail', 'E-mail'),
            icon: Icons.email_outlined,
            maxLength: 254,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) return tr('Podaj adres e-mail.', 'Enter your e-mail address.');
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                return tr('Podaj poprawny adres e-mail.', 'Enter a valid e-mail address.');
              }
              return null;
            },
          ),
          const SizedBox(height: ChrononSpacing.md),
          _textField(
            controller: _universityController,
            label: tr('Uczelnia (opcjonalnie)', 'University (optional)'),
            icon: Icons.school_outlined,
            maxLength: 160,
          ),
          const SizedBox(height: ChrononSpacing.sm),
          CheckboxListTile(
            value: _marketingOptIn,
            onChanged: _isSubmitting
                ? null
                : (value) => setState(() => _marketingOptIn = value ?? false),
            activeColor: ChrononColors.cyanAccent,
            checkColor: ChrononColors.onAccent,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              tr('Zgadzam się na okazjonalne e-maile marketingowe.', 'I agree to receive occasional marketing e-mails.'),
              style: ChrononTypography.label,
            ),
            subtitle: Text(
              tr('Opcjonalne. Możesz nie zaznaczać.', 'Optional. You can leave this unchecked.'),
              style: ChrononTypography.caption,
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: ChrononSpacing.sm),
            Text(
              _errorMessage!,
              style: const TextStyle(color: ChrononColors.alert),
            ),
          ],
          const SizedBox(height: ChrononSpacing.md),
          ChrononButton(
            label: tr('Wyślij zgłoszenie', 'Submit registration'),
            icon: Icons.how_to_reg_rounded,
            loading: _isSubmitting,
            expand: true,
            onPressed: _isSubmitting ? null : _submitForm,
          ),
          const SizedBox(height: ChrononSpacing.sm),
          Center(
            child: Text(
              tr('Dane służą do obsługi rejestracji testerów.', 'Your details are used to manage tester registrations.'),
              textAlign: TextAlign.center,
              style: ChrononTypography.caption,
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required int maxLength,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLength: maxLength,
      decoration: InputDecoration(
        counterText: '',
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: ChrononColors.abyss.withValues(alpha: 0.55),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ChrononRadius.sm),
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_outline_rounded,
          color: ChrononColors.success,
          size: 48,
        ),
        const SizedBox(height: ChrononSpacing.md),
        Text(tr('Jesteś na liście!', 'You’re on the list!'), style: ChrononTypography.title),
        const SizedBox(height: ChrononSpacing.sm),
        Text(
          tr('Dziękujemy za zgłoszenie do testów Chronon. Rejestracja została zapisana.', 'Thanks for signing up to test Chronon. Your registration has been saved.'),
          textAlign: TextAlign.center,
          style: ChrononTypography.body,
        ),
        const SizedBox(height: ChrononSpacing.lg),
        ChrononButton(
          label: tr('Zamknij', 'Close'),
          variant: ChrononButtonVariant.secondary,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
