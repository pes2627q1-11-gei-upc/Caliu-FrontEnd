import 'dart:ui';

/// Languages the chatbot understands (H.U #15).
const chatLocales = ['ca', 'es', 'en'];

/// App language sent to the chatbot (task #147): the first preferred
/// language of the device that the chatbot understands or, if there is none,
/// Catalan. The backend only uses it when it cannot detect the language of the
/// message (e.g. "ok" or "Girona").
///
/// When the app has a language selector, that value will have to be read here.
String appChatLocale([List<Locale>? preferred]) {
  for (final locale in preferred ?? PlatformDispatcher.instance.locales) {
    final code = locale.languageCode.toLowerCase();
    if (chatLocales.contains(code)) return code;
  }
  return chatLocales.first;
}
