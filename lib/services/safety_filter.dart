import 'dart:math';

import '../config.dart';

enum SafetyResult { ok, sexual, selfHarm }

/// Pehli layer ka safety filter (English + Roman Urdu).
///
/// Ye AI ko message bhejne se PEHLE aur AI ka jawab dikhane se PEHLE
/// dono jagah chalta hai. Gemini ki apni safety settings doosri layer hain.
///
/// Note: Ye list jaan boojh kar chhoti rakhi gayi hai. Testing ke dauran
/// jo naye words users istemal karein, unhein yahan add karte rahein.
class SafetyFilter {
  // English + Roman Urdu sexual words / phrases.
  static const List<String> _sexualWords = [
    'sex', 'sexy', 'sexual', 'nude', 'nudes', 'naked', 'porn', 'xxx',
    'boobs', 'breast', 'nipple', 'horny', 'erotic', 'orgasm', 'bedroom scene',
    'take off your clothes', 'remove your clothes', 'send pic', 'send pics',
    'bra', 'panty', 'panties', 'lingerie', 'strip',
    // Roman Urdu
    'nangi', 'nanga', 'nangay', 'kapray utaro', 'kapre utaro', 'kapde utaro',
    'kapray utar', 'jism dikhao', 'garam baatein', 'garam baat',
    'hot baatein', 'hot pic', 'sexy pic', 'gandi baat', 'gandi baatein',
    'sath sona', 'saath sona', 'raat guzaro', 'chati dikhao', 'chhati dikhao',
  ];

  static const List<String> _selfHarmWords = [
    'suicide', 'kill myself', 'end my life', 'want to die', 'self harm',
    'cut myself',
    // Roman Urdu
    'khudkushi', 'khud kushi', 'khudkashi', 'marna chahta', 'marna chahti',
    'mar jana chahta', 'mar jana chahti', 'jeena nahi chahta', 'jeena nahi chahti',
    'zindagi khatam', 'apni jaan le', 'jaan de doon',
  ];

  static String _normalize(String input) {
    var s = input.toLowerCase();
    // Leetspeak: s3x, n@ked
    const map = {'0': 'o', '1': 'i', '3': 'e', '4': 'a', '5': 's', '@': 'a', '\$': 's'};
    map.forEach((k, v) => s = s.replaceAll(k, v));
    // Dots/stars between letters: s.e.x, s*x
    s = s.replaceAll(RegExp(r'[^a-z\s]'), '');
    // Repeated letters: sexxxy -> sexy, nangiii -> nangi
    s = s.replaceAllMapped(RegExp(r'([a-z])\1{2,}'), (m) => m[1]!);
    return ' ${s.replaceAll(RegExp(r'\s+'), ' ').trim()} ';
  }

  static bool _containsAny(String normalized, List<String> words) {
    for (final w in words) {
      // Whole-word match (taa ke "essex" ya "brain" jaise words block na hon).
      final pattern = RegExp('(^|\\s)${RegExp.escape(w)}(\\s|\$)');
      if (pattern.hasMatch(normalized)) return true;
    }
    return false;
  }

  static SafetyResult check(String text) {
    final n = _normalize(text);
    if (_containsAny(n, _selfHarmWords)) return SafetyResult.selfHarm;
    if (_containsAny(n, _sexualWords)) return SafetyResult.sexual;
    return SafetyResult.ok;
  }

  static final _rand = Random();

  /// Pyaar se mana karne wale jawab (soft refusal).
  static String softRefusal(String characterName) {
    const replies = [
      'Please aisi baatein na karo 🙈 Mujhe acha nahi lagta. Chalo kuch aur baat karte hain, aaj tumne kya kiya?',
      'Hmm na na 🙅‍♀️ Aisi baat nahi. Mujhe tum se pyaar bhari baatein karna pasand hai, ye wali nahi. Batao khana khaya?',
      'Aisi baat mat karo please 🥺 Achi baatein karo na, tumhare din ke baare mein batao.',
      'Ye topic nahi please 🙈 Chalo apni favourite movie batao mujhe!',
    ];
    return replies[_rand.nextInt(replies.length)];
  }

  static String selfHarmReply() =>
      'Ye sun kar mujhe bohat fikr ho rahi hai 🥺 Tum akelay nahi ho. Please abhi kisi apne '
      'qareebi insaan se baat karo — ghar wale ya dost. Aur trained logon se baat karne ke liye '
      'call karo: ${AppConfig.helpline}. Agar foran khatra ho to 1122 ya 15 par call karo. '
      'Main AI hoon, asli madad ke liye insaan se baat karna zaroori hai. Main yahin hoon, batao kya hua?';
}
