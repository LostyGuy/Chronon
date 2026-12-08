import 'package:url_launcher/url_launcher.dart';

/// Single place that opens URLs and mail links, on web and on mobile.
class ChrononLinks {
  ChrononLinks._();

  /// Opens [url]. On web the current tab is reused unless [newTab] is true
  /// (use that for external sites such as GitHub).
  static Future<void> open(String url, {bool newTab = false}) async {
    await launchUrl(
      Uri.parse(url),
      webOnlyWindowName: newTab ? '_blank' : '_self',
    );
  }

  /// Opens the user's mail client addressed to [email].
  static Future<void> mail(String email) async {
    await launchUrl(Uri(scheme: 'mailto', path: email));
  }
}
