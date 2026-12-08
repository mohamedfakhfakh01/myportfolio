// Bascule clair ↔ sombre : TOUT l'écran doit changer immédiatement, y compris
// la barre de navigation flottante (Accueil / À propos / Réglages).
//
// Bug réel (8 déc. 2026) : la palette `AppColors` change, mais un widget qui
// la lit sans dépendre du thème n'est pas redessiné ; la pilule du bas gardait
// son ancien fond jusqu'au prochain changement d'onglet.
//
// Méthode : on compare les couleurs dessinées APRÈS une bascule avec celles
// d'un écran ouvert directement dans le thème d'arrivée. Elles doivent être
// identiques.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:myportfolio/app/app_routes.dart';
import 'package:myportfolio/app/locale_controller.dart';
import 'package:myportfolio/app/theme/app_colors.dart';
import 'package:myportfolio/app/theme/app_theme.dart';
import 'package:myportfolio/app/theme/theme_controller.dart';
import 'package:myportfolio/features/portfolio/providers/portfolio_provider.dart';
import 'package:myportfolio/l10n/app_localizations.dart';
import 'package:myportfolio/shared/models/student.dart';

import 'helpers/fake_portfolio_repository.dart';

const Student _alice =
    Student(id: 1, fullName: 'Alice Martin', field: 'Informatique');

/// Couleurs réellement dessinées : fonds et bordures des boîtes décorées,
/// textes, icônes. (Une liste ordonnée : même écran ⇒ même liste.)
List<String> _couleurs(WidgetTester tester) {
  final List<String> out = [];
  for (final DecoratedBox d
      in tester.widgetList<DecoratedBox>(find.byType(DecoratedBox))) {
    final Decoration deco = d.decoration;
    if (deco is BoxDecoration) {
      if (deco.color != null) out.add('fond ${deco.color}');
      final BoxBorder? b = deco.border;
      if (b is Border) out.add('bordure ${b.top.color}');
    }
  }
  for (final RichText r in tester.widgetList<RichText>(find.byType(RichText))) {
    out.add('texte « ${r.text.toPlainText()} » ${r.text.style?.color}');
  }
  for (final Icon i in tester.widgetList<Icon>(find.byType(Icon))) {
    out.add('icône ${i.icon?.codePoint} ${i.color}');
  }
  return out;
}

/// Bascule le thème SANS attendre la fin : `toggle()` change la palette et
/// prévient l'écran tout de suite, puis enregistre le choix dans un fichier.
/// Cette écriture ne se termine jamais dans l'horloge simulée d'un test : un
/// `await` bloquerait le test indéfiniment (vécu).
void _basculer(ThemeController t) => unawaited(t.toggle());

Future<void> _ouvrirOnglet(WidgetTester tester, String onglet) async {
  if (onglet == 'Accueil') return;
  await tester.tap(find.text(onglet).last);
  await tester.pumpAndSettle();
}

void main() {
  for (final onglet in ['Accueil', 'À propos', 'Réglages']) {
    for (final arrivee in Brightness.values) {
      testWidgets('onglet $onglet : bascule vers ${arrivee.name} immédiate',
          (tester) async {
        // Référence : l'écran ouvert directement dans le thème d'arrivée.
        final ThemeController base = await _montageDans(tester, arrivee);
        await _ouvrirOnglet(tester, onglet);
        final List<String> attendu = _couleurs(tester);
        expect(base.brightness, arrivee);

        // Cas réel : on part de l'AUTRE thème, on ouvre l'onglet, on bascule.
        await tester.pumpWidget(const SizedBox());
        final ThemeController t =
            await _montageDans(tester, arrivee == Brightness.dark
                ? Brightness.light
                : Brightness.dark);
        await _ouvrirOnglet(tester, onglet);
        _basculer(t);
        await tester.pumpAndSettle();
        expect(t.brightness, arrivee);

        expect(_couleurs(tester), attendu,
            reason: 'des éléments ont gardé les couleurs de l’ancien thème');
      });
    }
  }
}

/// Monte l'app comme `app.dart` (même Consumer autour du MaterialApp, faux
/// dépôt), directement dans le thème [b] : le contrôleur démarre en clair,
/// donc pour le sombre on bascule AVANT de construire l'arbre.
Future<ThemeController> _montageDans(WidgetTester tester, Brightness b) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  addTearDown(() => AppColors.applyBrightness(Brightness.dark));

  final ThemeController theme = ThemeController();
  if (theme.brightness != b) _basculer(theme);
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider<PortfolioProvider>(
        create: (_) => PortfolioProvider(
            repository: FakePortfolioRepository([_alice])),
      ),
      ChangeNotifierProvider<ThemeController>.value(value: theme),
      ChangeNotifierProvider<LocaleController>(
          create: (_) => LocaleController()),
    ],
    child: Consumer<ThemeController>(
      builder: (context, t, _) {
        AppColors.applyBrightness(t.brightness);
        return MaterialApp(
          theme: AppTheme.themeFor(t.brightness),
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          initialRoute: AppRoutes.accueil,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    ),
  ));
  await tester.pumpAndSettle();
  return theme;
}
