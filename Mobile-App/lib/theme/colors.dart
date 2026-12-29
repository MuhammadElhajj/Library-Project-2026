// الألوان وحالات الأزرار والحقول المشتركة
import 'package:flutter/material.dart';

const bg = Color(0xff0E1422),
    blue = Color(0xff3655F5),
    card = Color(0xff131B3C),
    ink = Color(0xffF1F2F6),
    muted = Color(0xffB9BFCE),
    red = Color(0xffE56B80),
    line = Color(0xff293963);
OutlineInputBorder border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c));
final theme = ThemeData(
    // تلوين الوجهة النشطة دون خلفية
    navigationBarTheme: NavigationBarThemeData(
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? blue : muted)),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            color: states.contains(WidgetState.selected) ? blue : muted,
            fontSize: 13))),
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
        primary: blue, surface: bg, onSurface: ink, error: red),
    appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: bg,
        surfaceTintColor: bg,
        titleTextStyle:
            TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: ink)),
    inputDecorationTheme: InputDecorationTheme(
        enabledBorder: border(line),
        focusedBorder: border(ink),
        border: border(line),
        hintStyle: const TextStyle(color: muted),
        prefixIconColor: blue,
        contentPadding: const EdgeInsets.all(16)),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: ink,
            minimumSize: const Size(0, 52),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            side: const BorderSide(color: line),
            foregroundColor: ink)));
