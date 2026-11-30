import 'package:flutter/material.dart';
import '../models/character.dart';

/// Gradient avatar with first letter. (Asli tasveer baad mein lagani ho to
/// sirf AI-generated / licensed images lagayein, kisi asli larki ki nahi.)
class CharacterAvatar extends StatelessWidget {
  final Character character;
  final double size;
  const CharacterAvatar({super.key, required this.character, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: character.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        character.name[0],
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.45,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
