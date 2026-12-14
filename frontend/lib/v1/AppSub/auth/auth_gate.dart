import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/widgets/chronon_backdrop.dart';
import 'package:chronon/v1/Shared/widgets/chronon_logo.dart';
import 'package:chronon/v1/AppSub/auth/auth_controller.dart';
import 'package:chronon/v1/AppSub/auth/login_page.dart';

/// Shows a splash while the session loads, the login form when signed out,
/// and [authenticatedBuilder] when signed in.
///
/// The login form appears *in place*, so a deep link such as /updates keeps
/// its URL and opens the right tab as soon as the user signs in.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.auth,
    required this.authenticatedBuilder,
  });

  final AuthController auth;
  final WidgetBuilder authenticatedBuilder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) => switch (auth.status) {
        AuthStatus.unknown => const _Splash(),
        AuthStatus.unauthenticated => LoginPage(auth: auth),
        AuthStatus.authenticated => authenticatedBuilder(context),
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: ChrononBackdrop(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChrononLogo(size: 48),
              SizedBox(height: ChrononSpacing.lg),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
