import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The one language of the whole website. Polish by default.
bool isPolish = true;

/// Picks the text for the current language.
String tr(String pl, String en) => isPolish ? pl : en;

const String _key = 'chronon.lang';

/// Call before `runApp`. A `?lang=` in the address wins, so the choice
/// follows links between www., collab. and app.
Future<void> loadLanguage() async {
  final prefs = await SharedPreferences.getInstance();
  final fromUrl = Uri.base.queryParameters['lang'];
  if (fromUrl != null) await prefs.setString(_key, fromUrl);
  isPolish = prefs.getString(_key) != 'en';
}

Future<void> _toggle() async {
  isPolish = !isPolish;
  // Rebuild everything in place, so the current page and its state stay.
  void visit(Element element) {
    element.markNeedsBuild();
    element.visitChildren(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(visit);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_key, isPolish ? 'pl' : 'en');
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    TextStyle style(bool active) => TextStyle(
          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          color: active ? Colors.white : Colors.white54,
        );

    return TextButton(
      onPressed: _toggle,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'PL', style: style(isPolish)),
            TextSpan(text: ' / ', style: style(false)),
            TextSpan(text: 'ENG', style: style(!isPolish)),
          ],
        ),
      ),
    );
  }
}
