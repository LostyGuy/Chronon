import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:chronon/v1/AppSub/data/schedule_models.dart';
import 'package:chronon/v1/AppSub/data/schedule_repository.dart';
import 'package:chronon/v1/AppSub/theme/app_theme.dart';
import 'package:chronon/v1/Shared/l10n/lang.dart';

/// Existing codes of one calendar, plus a form for a new one.
class InviteCodesDialog extends StatefulWidget {
  const InviteCodesDialog({
    super.key,
    required this.repository,
    required this.group,
  });

  final ScheduleRepository repository;
  final ScheduleGroup group;

  @override
  State<InviteCodesDialog> createState() => _InviteCodesDialogState();
}

class _InviteCodesDialogState extends State<InviteCodesDialog> {
  final _maxUses = TextEditingController();
  List<InviteCode>? _codes;
  int _days = 30;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _maxUses.dispose();
    super.dispose();
  }

  /// Runs an optional change, then reloads the list.
  Future<void> _run([Future<void> Function()? change]) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await change?.call();
      final codes = await widget.repository.fetchInvites(widget.group.id);
      if (mounted) setState(() => _codes = codes);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _generate() async {
    final text = _maxUses.text.trim();
    final maxUses = int.tryParse(text);
    if (text.isNotEmpty && (maxUses == null || maxUses < 1 || maxUses > 10000)) {
      setState(() => _error = tr('Podaj liczbę od 1 do 10000.',
          'Enter a number from 1 to 10000.'));
      return;
    }
    await _run(() => widget.repository
        .createInvite(widget.group.id, maxUses: maxUses, days: _days));
  }

  Future<void> _revoke(InviteCode code) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Unieważnić kod ${code.code}?',
            'Revoke code ${code.code}?')),
        content: Text(tr('Nikt więcej nie dołączy za jego pomocą.',
            'Nobody else will be able to join with it.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(tr('Unieważnij', 'Revoke')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() => widget.repository.revokeInvite(widget.group.id, code.id));
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.'
      '${d.month.toString().padLeft(2, '0')}.${d.year}';

  String _details(InviteCode c) {
    final max = c.maxUses;
    final uses = max == null
        ? tr('Użyto ${c.currentUses}, bez limitu',
            'Used ${c.currentUses}, no limit')
        : tr('Użyto ${c.currentUses} z $max, zostało ${max - c.currentUses}',
            'Used ${c.currentUses} of $max, ${max - c.currentUses} left');
    final expired = c.expiresAt.isBefore(DateTime.now());
    final date = expired
        ? tr('Wygasł ${_date(c.expiresAt)}', 'Expired ${_date(c.expiresAt)}')
        : tr('Ważny do ${_date(c.expiresAt)}',
            'Expires ${_date(c.expiresAt)}');
    return '$uses\n$date';
  }

  @override
  Widget build(BuildContext context) {
    final codes = _codes;
    return AlertDialog(
      title: Text(tr('Kody zaproszenia: ${widget.group.name}',
          'Invite codes: ${widget.group.name}')),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_busy) const LinearProgressIndicator(),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              if (codes != null && codes.isEmpty)
                Text(tr('Brak kodów.', 'No codes yet.')),
              for (final c in codes ?? const <InviteCode>[])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: SelectableText(
                    c.code,
                    style: AppTheme.tabularTime.copyWith(fontSize: 18),
                  ),
                  subtitle: Text(_details(c)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: tr('Kopiuj', 'Copy'),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        onPressed: () =>
                            Clipboard.setData(ClipboardData(text: c.code)),
                      ),
                      IconButton(
                        tooltip: tr('Unieważnij', 'Revoke'),
                        icon: const Icon(Icons.block_rounded,
                            size: 18, color: AppColors.danger),
                        onPressed: _busy ? null : () => _revoke(c),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 32),
              TextField(
                controller: _maxUses,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: tr('Limit użyć (puste = bez limitu)',
                      'Max uses (empty = unlimited)'),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _days,
                decoration: InputDecoration(
                  labelText: tr('Ważność', 'Valid for'),
                ),
                items: [
                  for (final d in const [1, 7, 30, 90, 365])
                    DropdownMenuItem(
                      value: d,
                      child: Text(tr('$d dni', d == 1 ? '1 day' : '$d days')),
                    ),
                ],
                onChanged: (v) => setState(() => _days = v ?? 30),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _generate,
                child: Text(tr('Wygeneruj kod', 'Generate code')),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}
