import 'package:flutter/material.dart';

/// Route factory shared by all three sites.
///
/// Routes are instant: tab switches in the app and page loads on the public
/// sites should not animate. The route *name* is what the browser shows in
/// the address bar, so callers pass the normalised path.
class ChrononRoute {
  ChrononRoute._();

  static Route<T> page<T>(RouteSettings settings, WidgetBuilder builder) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, _, _) => builder(context),
    );
  }
}
