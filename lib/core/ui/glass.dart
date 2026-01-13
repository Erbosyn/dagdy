import 'dart:ui';
import 'package:flutter/material.dart';

class Glass {
  // 🔴 негізгі қызыл түс
  static const Color accentRed = Color(0xFFE53935);

  // 🧊 стеклянный карточка
  static Widget card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.25),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  // 🔴 қызыл тақырып
  static Text title(String text, {double size = 16}) {
    return Text(
      text,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: accentRed,
      ),
    );
  }

  // 🔴 қызыл цифр
  static Text number(String text, {double size = 28}) {
    return Text(
      text,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w900,
        color: accentRed,
      ),
    );
  }
}