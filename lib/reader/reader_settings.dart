import 'package:flutter/material.dart';

class ReaderSettings {
  const ReaderSettings({
    this.themeMode = ThemeMode.system,
    this.fontSize = 17,
    this.lineHeight = 1.55,
    this.horizontalPadding = 20,
    this.wrapCode = false,
  });

  final ThemeMode themeMode;
  final double fontSize;
  final double lineHeight;
  final double horizontalPadding;
  final bool wrapCode;

  ReaderSettings copyWith({
    ThemeMode? themeMode,
    double? fontSize,
    double? lineHeight,
    double? horizontalPadding,
    bool? wrapCode,
  }) => ReaderSettings(
    themeMode: themeMode ?? this.themeMode,
    fontSize: fontSize ?? this.fontSize,
    lineHeight: lineHeight ?? this.lineHeight,
    horizontalPadding: horizontalPadding ?? this.horizontalPadding,
    wrapCode: wrapCode ?? this.wrapCode,
  );

  Map<String, Object> toJson() => {
    'themeMode': themeMode.name,
    'fontSize': fontSize,
    'lineHeight': lineHeight,
    'horizontalPadding': horizontalPadding,
    'wrapCode': wrapCode,
  };

  static ReaderSettings fromJson(Map<String, Object?> json) => ReaderSettings(
    themeMode: ThemeMode.values.firstWhere(
      (mode) => mode.name == json['themeMode'],
      orElse: () => ThemeMode.system,
    ),
    fontSize: (json['fontSize'] as num?)?.toDouble() ?? 17,
    lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.55,
    horizontalPadding: (json['horizontalPadding'] as num?)?.toDouble() ?? 20,
    wrapCode: json['wrapCode'] as bool? ?? false,
  );
}
