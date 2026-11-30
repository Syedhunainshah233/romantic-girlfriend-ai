/// App configuration.
///
/// API key ko code mein mat likhein. Run karte waqt is tarah dein:
///   flutter run --dart-define=GEMINI_API_KEY=aapki_key
///
/// Agar key nahi di gayi to app "Demo mode" mein chalegi (bina AI ke,
/// pehle se likhe jawab) taa ke aap UI test kar sakein.
class AppConfig {
  static const String appName = 'Romantic Girlfriend - AI Chats';

  static const String geminiApiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  /// "gemini-flash-latest" hamesha Google ke sab se naye Flash model par
  /// point karta hai, is liye purana model band hone par app nahi tootegi.
  /// Model badalna ho to: --dart-define=GEMINI_MODEL=model-name
  static const String geminiModel =
      String.fromEnvironment('GEMINI_MODEL', defaultValue: 'gemini-flash-latest');

  static bool get demoMode => geminiApiKey.isEmpty;

  /// Minimum age jo app use kar sakta hai.
  static const int minimumAge = 20;

  /// Kitne purane messages AI ko context ke liye bhejne hain.
  static const int historyForAi = 16;

  /// Har chat ke kitne messages phone mein save rahenge.
  static const int maxSavedMessages = 100;

  /// Pakistan mental health helpline (Umang).
  static const String helpline = 'Umang Helpline: 0311-7786264';
}
