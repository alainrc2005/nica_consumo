import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Icono y color de acento de una guía o plantilla de carta.
class GuideVisual {
  const GuideVisual({required this.icon, required this.color});

  final IconData icon;
  final Color color;
}

const GuideVisual _energia = GuideVisual(icon: Icons.bolt_rounded, color: AppColors.amber);
const GuideVisual _agua = GuideVisual(icon: Icons.water_drop_rounded, color: AppColors.cyan);
const GuideVisual _telecom = GuideVisual(icon: Icons.cell_tower_rounded, color: AppColors.blue);
const GuideVisual _producto = GuideVisual(icon: Icons.fact_check_rounded, color: AppColors.emerald);
const GuideVisual _financiero = GuideVisual(icon: Icons.account_balance_rounded, color: Color(0xFF8B5CF6));
const GuideVisual _general = GuideVisual(icon: Icons.storefront_rounded, color: Color(0xFFE11D48));

GuideVisual guideVisualFor(String guideId) {
  switch (guideId) {
    case 'energia':
      return _energia;
    case 'agua':
      return _agua;
    case 'telecom':
      return _telecom;
    case 'garantia':
      return _producto;
    case 'financiero':
      return _financiero;
    case 'comercio':
      return _general;
    default:
      return _general;
  }
}

GuideVisual templateVisualFor(String templateId) {
  switch (templateId) {
    case 'energia':
      return _energia;
    case 'agua':
      return _agua;
    case 'telecom':
      return _telecom;
    case 'producto':
      return _producto;
    case 'financiero':
      return _financiero;
    default:
      return _general;
  }
}

/// Icono para la plantilla de carta (reutiliza el estilo de guías).
IconData iconForTemplate(String templateId) {
  switch (templateId) {
    case 'producto':
      return Icons.inventory_2_rounded;
    case 'financiero':
      return Icons.credit_card_rounded;
    default:
      return templateVisualFor(templateId).icon;
  }
}
