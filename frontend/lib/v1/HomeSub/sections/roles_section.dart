import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/theme/chronon_colors.dart';
import 'package:chronon/v1/Shared/theme/chronon_tokens.dart';
import 'package:chronon/v1/Shared/theme/chronon_typography.dart';
import 'package:chronon/v1/Shared/widgets/chronon_section.dart';
import 'package:chronon/v1/Shared/widgets/chronon_table.dart';

/// Role-based access in one table. Mirrors the two seeded roles
/// (`user` and `owner`: can_manage_events, can_invite_members).
class RolesSection extends StatelessWidget {
  const RolesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ChrononSection(
      maxWidth: 860,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Everyone reads. Owners edit.',
            style: ChrononTypography.headlineFor(context),
          ),
          const SizedBox(height: ChrononSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: const Text(
              'Access follows the role you hold in a group. The group owner is '
              'usually the class representative, the starosta.',
              style: ChrononTypography.body,
            ),
          ),
          const SizedBox(height: ChrononSpacing.lg),
          ChrononTable(
            columns: const [
              ChrononTableColumn(label: 'What you can do', flex: 6),
              ChrononTableColumn(
                label: 'Member',
                flex: 2,
                alignment: Alignment.center,
              ),
              ChrononTableColumn(
                label: 'Group owner',
                flex: 2,
                alignment: Alignment.center,
              ),
            ],
            rows: const [
              [
                Text('View the group timetable'),
                _Mark(allowed: true),
                _Mark(allowed: true),
              ],
              [
                Text('Receive change notifications'),
                _Mark(allowed: true),
                _Mark(allowed: true),
              ],
              [
                Text('Add, edit and cancel events'),
                _Mark(allowed: false),
                _Mark(allowed: true),
              ],
              [
                Text('Invite people to the group'),
                _Mark(allowed: false),
                _Mark(allowed: true),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.allowed});

  final bool allowed;

  @override
  Widget build(BuildContext context) {
    return Icon(
      allowed ? Icons.check_rounded : Icons.remove_rounded,
      size: 22,
      color: allowed ? ChrononColors.success : ChrononColors.textDim,
      semanticLabel: allowed ? 'Yes' : 'No',
    );
  }
}
