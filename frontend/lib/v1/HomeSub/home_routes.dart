import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/routing/chronon_route.dart';
import 'package:chronon/v1/HomeSub/pages/home_page.dart';

/// www.chronon.com.pl has one page; every path normalises to "/".
class WwwRoutes {
  WwwRoutes._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return ChrononRoute.page(
      const RouteSettings(name: '/'),
      (_) => const HomePage(),
    );
  }
}
