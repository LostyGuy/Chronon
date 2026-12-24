import 'package:flutter/material.dart';

import 'package:chronon/v2/AppSub/timetable/timetable_models.dart';

Future<bool> confirm(BuildContext context, String message) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Anuluj')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Usuń')),
      ],
    ),
  );
  return ok ?? false;
}

Future<String?> askScheduleName(BuildContext context) {
  var name = '';
  return showDialog<String>(
    context: context,
    builder: (context) {
      void submit() {
        if (name.trim().isNotEmpty) Navigator.pop(context, name.trim());
      }

      return AlertDialog(
        title: const Text('Nowy plan'),
        content: TextField(
          autofocus: true,
          maxLength: 255,
          decoration: const InputDecoration(labelText: 'Nazwa'),
          onChanged: (v) => name = v,
          onSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Anuluj')),
          FilledButton(onPressed: submit, child: const Text('Utwórz')),
        ],
      );
    },
  );
}

/// Returns the edited class, or null if the dialog was dismissed.
Future<ClassEvent?> editEvent(BuildContext context,
        {ClassEvent? event, required DateTime day}) =>
    showDialog<ClassEvent>(
      context: context,
      builder: (_) => _EventDialog(event: event, day: day),
    );

class _EventDialog extends StatefulWidget {
  const _EventDialog({this.event, required this.day});

  final ClassEvent? event;
  final DateTime day;

  @override
  State<_EventDialog> createState() => _EventDialogState();
}

class _EventDialogState extends State<_EventDialog> {
  final _form = GlobalKey<FormState>();
  late String _title = widget.event?.title ?? '';
  late String _room = widget.event?.room ?? '';
  late String _lecturer = widget.event?.lecturer ?? '';
  late ClassKind _kind = widget.event?.kind ?? ClassKind.lecture;
  late DateTime _date = widget.event?.start ?? widget.day;
  late TimeOfDay _start = widget.event == null
      ? const TimeOfDay(hour: 8, minute: 15)
      : TimeOfDay.fromDateTime(widget.event!.start);
  late TimeOfDay _end = widget.event == null
      ? const TimeOfDay(hour: 9, minute: 45)
      : TimeOfDay.fromDateTime(widget.event!.end);
  late bool _weekly = widget.event?.weekly ?? true;
  String? _timeError;

  DateTime _at(TimeOfDay t) =>
      DateTime(_date.year, _date.month, _date.day, t.hour, t.minute);

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wymagane' : null;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
        context: context, initialTime: isStart ? _start : _end);
    if (picked != null) {
      setState(() => isStart ? _start = picked : _end = picked);
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (!_at(_end).isAfter(_at(_start))) {
      setState(() => _timeError = 'Koniec musi być po początku');
      return;
    }
    Navigator.pop(
      context,
      ClassEvent(
        id: widget.event?.id,
        title: _title.trim(),
        kind: _kind,
        room: _room.trim().replaceAll('|', '/'),
        lecturer: _lecturer.trim().replaceAll('|', '/'),
        start: _at(_start),
        end: _at(_end),
        weekly: _weekly,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = MaterialLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.event == null ? 'Dodaj zajęcia' : 'Edytuj zajęcia'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  initialValue: _title,
                  maxLength: 255,
                  decoration: const InputDecoration(labelText: 'Nazwa zajęć'),
                  validator: _required,
                  onChanged: (v) => _title = v,
                ),
                DropdownButtonFormField<ClassKind>(
                  initialValue: _kind,
                  decoration: const InputDecoration(labelText: 'Rodzaj'),
                  items: [
                    for (final k in ClassKind.values)
                      DropdownMenuItem(value: k, child: Text(k.label)),
                  ],
                  onChanged: (v) => _kind = v!,
                ),
                TextFormField(
                  initialValue: _room,
                  maxLength: 100,
                  decoration: const InputDecoration(labelText: 'Sala'),
                  validator: _required,
                  onChanged: (v) => _room = v,
                ),
                TextFormField(
                  initialValue: _lecturer,
                  maxLength: 100,
                  decoration: const InputDecoration(labelText: 'Prowadzący'),
                  onChanged: (v) => _lecturer = v,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                        onPressed: _pickDate,
                        child: Text(l10n.formatMediumDate(_date))),
                    OutlinedButton(
                        onPressed: () => _pickTime(true),
                        child: Text('Od ${_start.format(context)}')),
                    OutlinedButton(
                        onPressed: () => _pickTime(false),
                        child: Text('Do ${_end.format(context)}')),
                  ],
                ),
                if (_timeError != null)
                  Text(_timeError!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Co tydzień'),
                  value: _weekly,
                  onChanged: (v) => setState(() => _weekly = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anuluj')),
        FilledButton(onPressed: _save, child: const Text('Zapisz')),
      ],
    );
  }
}
