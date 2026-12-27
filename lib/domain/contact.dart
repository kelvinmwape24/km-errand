import 'package:url_launcher/url_launcher.dart';
class Contact {
  static const phone = '0772662225';
  static const phoneIntl = '260772662225';
  static const email = 'mwapekelvin18@gmail.com';
  static Future<void> callKelvin() async {
    final u = Uri.parse('tel:+$phoneIntl');
    if (await canLaunchUrl(u)) await launchUrl(u);
  }
  static Future<void> whatsapp(String msg) async {
    final u = Uri.parse('https://wa.me/$phoneIntl?text=${Uri.encodeComponent(msg)}');
    if (await canLaunchUrl(u)) await launchUrl(u, mode: LaunchMode.externalApplication);
  }
  static String errandMessage({required String route, required String size, required String list, required String dropoff, required double fee}) {
    return 'KMErrand - New Errand\nRoute: $route\nSize: $size\nList:\n$list\nDeliver to: $dropoff\nDelivery fee: K${fee.toStringAsFixed(0)}\nMain Campus Kabwe';
  }
}
