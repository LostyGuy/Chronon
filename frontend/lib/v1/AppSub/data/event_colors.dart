import 'package:flutter/material.dart';

import 'package:chronon/v1/Shared/l10n/lang.dart';

/// A row of the `colors` table.
class EventColor {
  const EventColor(this.id, this.namePl, this.nameEn, this.color);

  /// `colors.highlight_color_id`
  final int id;
  final String namePl;
  final String nameEn;
  final Color color;
}

/// Copy of the `colors` table. When a row is added there, add it here.
const List<EventColor> eventColors = [
  EventColor(1, 'Czerwony', 'Red', Color(0xFFFF0000)),
  EventColor(2, 'Zielony', 'Green', Color(0xFF22C55E)),
  EventColor(3, 'Niebieski', 'Blue', Color(0xFF3B82F6)),
  EventColor(4, 'Żółty', 'Yellow', Color(0xFFEAB308)),
];

/// Null for "no colour" (0) and for ids this app version doesn't know.
Color? eventColor(int id) {
  for (final c in eventColors) {
    if (c.id == id) return c.color;
  }
  return null;
}

/// Row of swatches; 0 means no colour.
class EventColorPicker extends StatelessWidget {
  const EventColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget swatch(int id, String label, Color? color) => Tooltip(
          message: label,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onChanged(id),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(
                  color: value == id ? Colors.white : Colors.white24,
                  width: value == id ? 3 : 1,
                ),
              ),
              child: color == null ? const Icon(Icons.block, size: 16) : null,
            ),
          ),
        );

    return InputDecorator(
      decoration: InputDecoration(
        labelText: tr('Kolor obramowania', 'Outline colour'),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          swatch(0, tr('Brak', 'None'), null),
          for (final c in eventColors)
            swatch(c.id, tr(c.namePl, c.nameEn), c.color),
        ],
      ),
    );
  }
}
