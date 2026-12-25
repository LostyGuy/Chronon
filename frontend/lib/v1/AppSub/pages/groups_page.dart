import 'package:flutter/material.dart';

import 'package:chronon/v1/AppSub/data/app_state.dart';
import 'package:chronon/v1/AppSub/data/schedule_models.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';

class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  final _inviteCtrl = TextEditingController();

  @override
  void dispose() {
    _inviteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState.strings;
    final isAdmin = widget.appState.role == UserRole.admin;

    return FutureBuilder<List<ScheduleGroup>>(
      future: widget.appState.repository.fetchGroups(),
      builder: (context, snapshot) {
        final groups = snapshot.data ?? [];
        final active = groups.isEmpty
            ? null
            : groups.firstWhere(
                (g) => g.id == widget.appState.activeGroupId,
                orElse: () => groups.first,
              );

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              s.navGroups,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 16),
            if (active != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.activeGroup,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      active.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${active.university} • ${active.inviteCode}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.defaultSubgroups,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final sub in active.subgroups)
                          FilterChip(
                            label: Text(sub),
                            selected: widget.appState.selectedSubgroup == sub,
                            onSelected: (_) {
                              widget.appState.setSelectedSubgroup(sub);
                              setState(() {});
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.joinViaCode,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inviteCtrl,
                          decoration: InputDecoration(
                            hintText: s.inviteCodeHint,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          if (_inviteCtrl.text.trim().isEmpty) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${s.join}: ${_inviteCtrl.text.trim()}',
                              ),
                            ),
                          );
                          _inviteCtrl.clear();
                        },
                        child: Text(s.join),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isAdmin) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.membersAndRoles,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FutureBuilder<List<GroupMember>>(
                      future: widget.appState.repository.fetchMembers(
                        widget.appState.activeGroupId,
                      ),
                      builder: (context, mSnap) {
                        final members = mSnap.data ?? [];
                        return Column(
                          children: [
                            for (final m in members)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(m.name),
                                subtitle: Text(m.email),
                                trailing: Chip(label: Text(m.role.name)),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
