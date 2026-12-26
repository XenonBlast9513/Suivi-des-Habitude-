# Suivi d’habitudes

Application Android réalisée avec Flutter pour le TP de Programmation Mobile L3 — sujet 13. Elle permet d’organiser des routines, de suivre leur réalisation et de consulter sa progression.

## Membres du groupe

- LUWANSANGU GRACE — cheffe du groupe
- KWAMBO SYLVIA
- NKIAMBIYAVANGA URSULA

## Fonctionnalités

- Profil local avec prénom ou pseudo et accueil personnalisé
- Création et modification des habitudes avec catégorie, emoji, jours choisis et heure de rappel
- Suivi quotidien, pause/reprise et jour de repos
- Historique dans un calendrier, séries et statistiques hebdomadaires
- Notifications locales quotidiennes
- Thème clair et sombre
- Export et restauration des habitudes au format JSON

Les rappels sont des notifications Android et peuvent être retardés par le système ou les réglages d’économie de batterie. Ils ne remplacent pas une alarme exacte.

## Architecture

Le projet suit une organisation MVVM :

- `lib/models/` : modèle `Habit` et règles de calcul
- `lib/viewmodels/` : habitudes, profil et thème
- `lib/views/` : accueil, habitudes, calendrier et statistiques
- `lib/services/` : rappels locaux

Les habitudes, le profil et le thème sont enregistrés localement avec `shared_preferences`.

## Prérequis

- Flutter SDK installé
- Android Studio avec Android SDK et NDK
- JDK 17 (fourni avec Android Studio)

## Installation et lancement

```sh
flutter pub get
flutter run
```

## Tests et APK

```sh
flutter test
flutter build apk --release
```

L’APK est généré dans `build/app/outputs/flutter-apk/app-release.apk`.

## Documents du projet

- `Cahier_des_charges_Suivi_Habitudes.docx` — cahier des charges fondé sur la version actuelle
- `Rapport_Suivi_Habitudes.docx` — rapport de projet
- `Presentation_Suivi_Habitudes.pptx` — présentation du projet

## Captures d’écran

Captures fournies depuis l’application Android. Certains écrans de gestion ont évolué depuis ces captures.

| Accueil, thème clair | Accueil, thème sombre |
| --- | --- |
| <a href="docs/captures/accueil-clair.jpg"><img src="docs/captures/accueil-clair.jpg" alt="Accueil en thème clair" width="220"></a> | <a href="docs/captures/accueil-sombre.jpg"><img src="docs/captures/accueil-sombre.jpg" alt="Accueil en thème sombre" width="220"></a> |

| Menu des options | Liste des habitudes |
| --- | --- |
| <a href="docs/captures/menu-options.jpg"><img src="docs/captures/menu-options.jpg" alt="Menu des options" width="220"></a> | <a href="docs/captures/habitudes.jpg"><img src="docs/captures/habitudes.jpg" alt="Liste des habitudes" width="220"></a> |

| Formulaire de création | Modification d’une habitude |
| --- | --- |
| <a href="docs/captures/ajout-habitude.jpg"><img src="docs/captures/ajout-habitude.jpg" alt="Formulaire de création" width="220"></a> | <a href="docs/captures/modification.jpg"><img src="docs/captures/modification.jpg" alt="Modification d’une habitude" width="220"></a> |

| Calendrier | Progrès |
| --- | --- |
| <a href="docs/captures/calendrier.jpg"><img src="docs/captures/calendrier.jpg" alt="Calendrier" width="220"></a> | <a href="docs/captures/progres.jpg"><img src="docs/captures/progres.jpg" alt="Statistiques de progrès" width="220"></a> |

### Tests Flutter

La capture suivante montre une exécution de `flutter test`.

<a href="docs/captures/tests.jpg"><img src="docs/captures/tests.jpg" alt="Résultat des tests Flutter" width="560"></a>
