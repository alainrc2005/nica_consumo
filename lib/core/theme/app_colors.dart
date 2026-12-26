import 'package:flutter/material.dart';

/// Paleta cromática de NicaConsumo.
///
/// Azul marino profundo para lectura nocturna, azul y cian para acciones,
/// aqua como acento de éxito en modo oscuro y esmeralda en modo claro.
abstract final class AppColors {
  // Fondos y superficies
  static const navy = Color(0xFF0B192C);
  static const navySurface = Color(0xFF0F2942);
  static const navyElevated = Color(0xFF132F4C);
  static const cream = Color(0xFFF9F7F2);
  static const sand = Color(0xFFF1EEE6);
  static const paper = Color(0xFFFFFDF9);

  // Acentos
  static const blue = Color(0xFF3B82F6);
  static const blueSoft = Color(0xFF60A5FA);
  static const cyan = Color(0xFF06B6D4);
  static const cyanBright = Color(0xFF00D2FF);
  static const aqua = Color(0xFF00F5D4);
  static const emerald = Color(0xFF059669);
  static const emeraldSoft = Color(0xFF34D399);
  static const amber = Color(0xFFF59E0B);
  static const amberLight = Color(0xFFFBBF24);
  static const whatsapp = Color(0xFF25D366);

  // Colores de resaltado
  static const highlightBlue = Color(0xFF3B82F6);
  static const highlightAmber = Color(0xFFF59E0B);
  static const highlightSage = Color(0xFF84A98C);

  // Texto
  static const ink = Color(0xFF0B192C);
  static const inkMuted = Color(0xFF4B5B70);
  static const darkText = Color(0xFFE8EEF7);
  static const darkTextMuted = Color(0xFF9FB3CC);

  static const error = Color(0xFFDC2626);

  /// Color de éxito según el brillo activo.
  static Color success(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? aqua : emerald;

  /// Devuelve el color asociado a una clave de resaltado guardada en SQLite.
  static Color? highlightFor(String? key) {
    switch (key) {
      case 'blue':
        return highlightBlue;
      case 'amber':
        return highlightAmber;
      case 'sage':
        return highlightSage;
      default:
        return null;
    }
  }

  /// Etiqueta legible en español para una clave de resaltado.
  static String highlightLabel(String key) {
    switch (key) {
      case 'blue':
        return 'Azul';
      case 'amber':
        return 'Ámbar';
      case 'sage':
        return 'Salvia';
      default:
        return 'Sin resaltado';
    }
  }
}
