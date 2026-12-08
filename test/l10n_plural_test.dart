// Accords singulier / pluriel des textes qui affichent un nombre.
//
// Bug réel (8 déc. 2026, vu en répétition de la démo) : un profil avec une
// seule information affichait « 1 éléments sur 11 renseignés », et un compte
// GitHub d'un seul dépôt aurait affiché « 1 dépôts » (« 1 repos » en anglais).
//
// Règle du français (CLDR) : 0 et 1 sont au singulier (« 0 étoile »,
// « 1 dépôt ») ; l'anglais met 0 au pluriel (« 0 stars ») et 1 au singulier.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myportfolio/l10n/app_localizations.dart';

void main() {
  final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

  group('complétion du profil', () {
    test('français', () {
      expect(fr.profileCompletionSubtitle(0, 11),
          '0 élément sur 11 renseigné');
      expect(fr.profileCompletionSubtitle(1, 11),
          '1 élément sur 11 renseigné');
      expect(fr.profileCompletionSubtitle(9, 11),
          '9 éléments sur 11 renseignés');
    });

    test('anglais', () {
      expect(en.profileCompletionSubtitle(1, 11), '1 of 11 items filled');
      expect(en.profileCompletionSubtitle(9, 11), '9 of 11 items filled');
    });
  });

  group('résumé GitHub', () {
    test('français', () {
      expect(fr.githubSummary(1, 0), '1 dépôt · 0 étoile');
      expect(fr.githubSummary(1, 1), '1 dépôt · 1 étoile');
      expect(fr.githubSummary(19, 2), '19 dépôts · 2 étoiles');
      expect(fr.githubSummaryPartial(500, 1),
          'Plus de 500 dépôts · au moins 1 étoile');
      expect(fr.githubSummaryPartial(500, 7),
          'Plus de 500 dépôts · au moins 7 étoiles');
    });

    test('anglais', () {
      expect(en.githubSummary(1, 0), '1 repo · 0 stars');
      expect(en.githubSummary(1, 1), '1 repo · 1 star');
      expect(en.githubSummary(19, 2), '19 repos · 2 stars');
      expect(en.githubSummaryPartial(500, 1),
          'More than 500 repos · at least 1 star');
    });
  });
}
