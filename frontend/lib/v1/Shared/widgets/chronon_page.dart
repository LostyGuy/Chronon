import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/config/chronon_config.dart';
import 'package:chronon/v1/Shared/widgets/chronon_backdrop.dart';
import 'package:chronon/v1/Shared/widgets/chronon_footer.dart';
import 'package:chronon/v1/Shared/widgets/chronon_nav_bar.dart';

/// Layout of every public page: backdrop, [ChrononNavBar], [body], and
/// [ChrononFooter] pinned to the bottom edge when the page is short.
///
/// With [centerBody] the body is centred in the space between nav bar and
/// footer (used by the collab. holding page). Keep that body small.
class ChrononPage extends StatelessWidget {
  const ChrononPage({
    super.key,
    required this.site,
    required this.body,
    this.centerBody = false,
  });

  final ChrononSite site;
  final Widget body;
  final bool centerBody;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChrononBackdrop(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: ChrononNavBar(current: site)),
              if (centerBody)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    children: [
                      Expanded(child: Center(child: body)),
                      const ChrononFooter(),
                    ],
                  ),
                )
              else ...[
                SliverToBoxAdapter(child: body),
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: ChrononFooter(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
