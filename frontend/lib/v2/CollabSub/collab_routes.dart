import 'package:flutter/material.dart';

import 'package:chronon/v2/Shared/routing/chronon_route.dart';
import 'package:chronon/v2/CollabSub/pages/collab_page.dart';

/// collab.chronon.com.pl is a single holding page; every path shows it.
class CollabRoutes {
  CollabRoutes._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return ChrononRoute.page(
      const RouteSettings(name: '/'),
      (_) => const CollabPage(),
    );
  }
}
