import 'package:flutter/material.dart';

/// Palette de couleurs centralisée de MyPortfolio — **indigo/violet**, en
/// thème **clair** (par défaut) et sombre.
///
/// Toutes les couleurs vivent ICI (principe « une seule source de vérité ») :
/// changer l'accent se fait en un seul endroit, toute l'app suit.
class AppColors {
  AppColors._();

  // --- Couleurs d'accent ---
  /// Indigo : couleur principale (boutons, icônes, avatar, début de dégradé).
  static const Color primary = Color(0xFF4F46E5);

  /// Indigo plus foncé : états pressés.
  static const Color primaryDark = Color(0xFF4338CA);

  /// Indigo clair : texte lisible sur les fonds indigo sombres (puces).
  static const Color primaryLight = Color(0xFFA5B4FC);

  /// Violet : accent secondaire du design (fin du dégradé des barres de niveau).
  static const Color violet = Color(0xFF7C3AED);

  /// Cyan : accent secondaire.
  static const Color accent = Color(0xFF22D3EE);

  /// Cyan clair : texte/icône d'accent lisible sur fond sombre.
  static const Color accentDark = Color(0xFF67E8F9);

  // --- Surfaces & textes : VARIENT selon le thème (clair/sombre) ---
  //
  // Ces couleurs ne sont PAS `const` : elles sont remplacées par
  // [applyBrightness] quand l'utilisateur bascule le thème. Les ~25 endroits
  // qui écrivent `AppColors.surface`, `AppColors.textSecondary`, etc. n'ont
  // ainsi rien à changer : ils lisent toujours la bonne valeur du moment.
  // (Choix volontairement simple : une seule palette globale commutable.)
  //
  // Les valeurs de départ ci-dessous (sombres) ne sont jamais affichées :
  // `ThemeController` appelle [applyBrightness] avant le premier rendu, avec
  // le thème clair par défaut ou le thème mémorisé.

  /// Fond général des écrans.
  static Color background = _backgroundDark;

  /// Fond des cartes et surfaces surélevées.
  static Color surface = _surfaceDark;

  /// Texte principal.
  static Color textPrimary = _textPrimaryDark;

  /// Texte secondaire (sous-titres, légendes).
  static Color textSecondary = _textSecondaryDark;

  /// Bordures fines (contour des cartes et champs).
  static Color border = _borderDark;

  /// Fond bleu doux (puces de compétences, icônes douces).
  static Color primarySoft = _primarySoftDark;

  /// Fond cyan doux (puces d'accent).
  static Color accentSoft = _accentSoftDark;

  /// Indigo **lisible comme texte** sur le fond de l'écran : [primary] en
  /// thème clair, [primaryLight] en thème sombre (l'indigo foncé n'y offre
  /// qu'un contraste d'environ 3:1, sous le minimum de 4,5:1).
  static Color primaryText = primaryLight;

  /// Violet **lisible comme texte ou icône** : [violet] en thème clair,
  /// violet clair en thème sombre ([violet] n'y offre que 2,6 à 3,1:1).
  static Color violetText = _violetLight;
  static const Color _violetLight = Color(0xFFC4B5FD);

  // Valeurs du thème SOMBRE.
  static const Color _backgroundDark = Color(0xFF0F172A);
  static const Color _surfaceDark = Color(0xFF1E293B);
  static const Color _textPrimaryDark = Color(0xFFF8FAFC);
  static const Color _textSecondaryDark = Color(0xFF94A3B8);
  static const Color _borderDark = Color(0xFF334155);
  static const Color _primarySoftDark = Color(0xFF1E1B4B);
  static const Color _accentSoftDark = Color(0xFF164E63);

  // Valeurs du thème CLAIR (palette indigo/violet). Publiques car l'export
  // PDF les utilise TOUJOURS : un PDF s'imprime sur papier blanc, quel que
  // soit le thème affiché à l'écran.
  static const Color backgroundLight = Color(0xFFF7F8FC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color primarySoftLight = Color(0xFFE0E7FF);
  static const Color accentSoftLight = Color(0xFFCFFAFE);

  /// Bascule toute la palette des surfaces/textes vers le thème choisi.
  static void applyBrightness(Brightness brightness) {
    final bool dark = brightness == Brightness.dark;
    background = dark ? _backgroundDark : backgroundLight;
    surface = dark ? _surfaceDark : surfaceLight;
    textPrimary = dark ? _textPrimaryDark : textPrimaryLight;
    textSecondary = dark ? _textSecondaryDark : textSecondaryLight;
    border = dark ? _borderDark : borderLight;
    primarySoft = dark ? _primarySoftDark : primarySoftLight;
    accentSoft = dark ? _accentSoftDark : accentSoftLight;
    primaryText = dark ? primaryLight : primary;
    violetText = dark ? _violetLight : violet;
  }
}
