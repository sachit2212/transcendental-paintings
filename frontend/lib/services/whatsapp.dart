import 'web_bridge.dart';

const String studioWhatsAppNumber = '919930643066';
const String studioWhatsAppDisplay = '+91 9930643066';

void openWhatsAppSupport({String? message}) {
  final text = message ??
      'Namaste Drashti! I would like to inquire about Transcendental Paintings.';
  final encoded = Uri.encodeComponent(text);
  openExternalUrl('https://wa.me/$studioWhatsAppNumber?text=$encoded');
}
