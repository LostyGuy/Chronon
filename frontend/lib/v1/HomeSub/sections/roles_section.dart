import 'package:chronon/v1/Shared/l10n/lang.dart';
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
            tr('Wszyscy czytają. Właściciele edytują.', 'Everyone reads. Owners edit.'),
            style: ChrononTypography.headlineFor(context),
          ),
          const SizedBox(height: ChrononSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              tr('Dostęp zależy od roli w grupie. Właścicielem jest zwykle starosta.', 'Access follows the role you hold in a group. The group owner is usually the class representative, the starosta.'),
              style: ChrononTypography.body,
            ),
          ),
          const SizedBox(height: ChrononSpacing.lg),
          ChrononTable(
            columns: [
              ChrononTableColumn(label: tr('Co możesz robić', 'What you can do'), flex: 6),
              ChrononTableColumn(
                label: tr('Członek', 'Member'),
                flex: 2,
                alignment: Alignment.center,
              ),
              ChrononTableColumn(
                label: tr('Właściciel grupy', 'Group owner'),
                flex: 2,
                alignment: Alignment.center,
              ),
            ],
            rows: [
              [
                Text(tr('Przeglądanie planu grupy', 'View the group timetable')),
                _Mark(allowed: true),
                _Mark(allowed: true),
              ],
              [
                Text(tr('Powiadomienia o zmianach', 'Receive change notifications')),
                _Mark(allowed: true),
                _Mark(allowed: true),
              ],
              [
                Text(tr('Dodawanie, edycja i odwoływanie zajęć', 'Add, edit and cancel events')),
                _Mark(allowed: false),
                _Mark(allowed: true),
              ],
              [
                Text(tr('Zapraszanie do grupy', 'Invite people to the group')),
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
      semanticLabel: allowed ? tr('Tak', 'Yes') : tr('Nie', 'No'),
    );
  }
}
