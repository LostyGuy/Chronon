import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/utils/chronon_dates.dart';
import 'package:chronon/v1/Shared/widgets/chronon_button.dart';
import 'package:chronon/v1/Shared/widgets/chronon_notice.dart';
import 'package:chronon/v1/AppSub/shell/app_page_header.dart';
import 'package:chronon/v1/AppSub/updates/updates_controller.dart';
import 'package:chronon/v1/AppSub/updates/updates_table.dart';

/// The Updates tab: a log of every change made to the user's schedules.
class UpdatesPage extends StatefulWidget {
  const UpdatesPage({super.key, required this.controller});

  final UpdatesController controller;

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  @override
  void initState() {
    super.initState();
    // After the first frame, so listeners are not notified during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final showTable = controller.items.isNotEmpty ||
            controller.status == UpdatesStatus.loaded;
        final showLoading = !showTable && controller.error == null;
        final lastSynced = controller.lastSyncedAt;

        return ListView(
          children: [
            AppPageHeader(
              title: tr('Aktualizacje', 'Updates'),
              subtitle:
                  tr('Wszystkie zmiany w planach Twoich grup, od najnowszych.', 'Every change made to your groups’ schedules, newest first.'),
              actions: [
                ChrononButton(
                  label: tr('Odśwież', 'Refresh'),
                  icon: Icons.refresh_rounded,
                  variant: ChrononButtonVariant.secondary,
                  dense: true,
                  loading: controller.isLoading,
                  onPressed: controller.refresh,
                ),
              ],
            ),
            if (controller.error != null) ...[
              ChrononNotice(
                message: controller.error!,
                actionLabel: tr('Spróbuj ponownie', 'Retry'),
                onAction: controller.refresh,
              ),
              const SizedBox(height: ChrononSpacing.md),
            ],
            if (showTable) UpdatesTable(updates: controller.items),
            if (showLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: ChrononSpacing.xxl),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (showTable && lastSynced != null)
              Padding(
                padding: const EdgeInsets.only(top: ChrononSpacing.md),
                child: Text(
                  tr('Ostatnia synchronizacja ${ChrononDates.relative(lastSynced).toLowerCase()}', 'Last synced ${ChrononDates.relative(lastSynced).toLowerCase()}'),
                  style: ChrononTypography.caption,
                ),
              ),
          ],
        );
      },
    );
  }
}
