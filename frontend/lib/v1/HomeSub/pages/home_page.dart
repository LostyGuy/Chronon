import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/widgets/chronon_page.dart';
import 'package:chronon/v1/HomeSub/sections/closing_section.dart';
import 'package:chronon/v1/HomeSub/sections/hero_section.dart';
import 'package:chronon/v1/HomeSub/sections/replaces_section.dart';
import 'package:chronon/v1/HomeSub/sections/roles_section.dart';

/// www.chronon.com.pl entry page.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChrononPage(
      site: ChrononSite.www,
      body: Column(
        children: [
          HeroSection(),
          ReplacesSection(),
          RolesSection(),
          ClosingSection(),
        ],
      ),
    );
  }
}
