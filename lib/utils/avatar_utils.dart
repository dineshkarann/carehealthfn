import 'package:flutter/material.dart';
import 'theme.dart';

class AvatarUtils {
  AvatarUtils._();

  static String getInitials(String name) {
    if (name.isEmpty) return '';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      final first = parts[0].replaceAll(RegExp(r'[^a-zA-Z]'), '');
      final second = parts[1].replaceAll(RegExp(r'[^a-zA-Z]'), '');
      final fChar = first.isNotEmpty ? first[0] : '';
      final sChar = second.isNotEmpty ? second[0] : '';
      return '$fChar$sChar'.toUpperCase();
    } else if (parts.isNotEmpty) {
      final first = parts[0].replaceAll(RegExp(r'[^a-zA-Z]'), '');
      return (first.isNotEmpty ? first[0] : '').toUpperCase();
    }
    return '';
  }

  static Widget buildInitialsAvatar({
    required String name,
    required double radius,
    Color? bgColor,
    Color? textColor,
    double? fontSize,
  }) {
    final initials = getInitials(name);
    final isDoctor = name.startsWith('Dr.');
    final finalBgColor = bgColor ?? (isDoctor ? AppTheme.secondaryLight : AppTheme.primaryLight);
    final finalTextColor = textColor ?? (isDoctor ? AppTheme.secondary : AppTheme.primary);

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: finalBgColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: finalTextColor,
          fontSize: fontSize ?? (radius * 0.75),
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}
