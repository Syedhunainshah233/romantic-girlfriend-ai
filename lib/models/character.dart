import 'package:flutter/material.dart';

class Character {
  final String id;
  final String name;
  final int age;
  final String city;
  final String meaning;
  final String tagline;
  final String personality;
  final String speakingStyle;
  final String greeting;
  final List<Color> colors;

  const Character({
    required this.id,
    required this.name,
    required this.age,
    required this.city,
    required this.meaning,
    required this.tagline,
    required this.personality,
    required this.speakingStyle,
    required this.greeting,
    required this.colors,
  });
}

class ChatMessage {
  final String text;
  final bool fromUser;
  final DateTime time;

  ChatMessage({required this.text, required this.fromUser, DateTime? time})
      : time = time ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        't': text,
        'u': fromUser,
        'ts': time.millisecondsSinceEpoch,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        text: j['t'] as String? ?? '',
        fromUser: j['u'] as bool? ?? false,
        time: DateTime.fromMillisecondsSinceEpoch(j['ts'] as int? ?? 0),
      );
}
