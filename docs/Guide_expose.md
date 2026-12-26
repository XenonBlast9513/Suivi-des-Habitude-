# Exposé — Suivi d’habitudes

Durée proposée de 5 à 7 minutes, hors questions. Répartition proposée à adapter ensemble.

## LUWANSANGU GRACE — Introduction et démonstration

Bonjour, nous présentons notre application Suivi d’habitudes, réalisée avec Flutter et Dart pour le sujet 13. Elle aide à planifier des routines et à suivre leur réalisation au fil des jours.

Sur l’accueil, nous voyons les habitudes prévues aujourd’hui. Dans Habitudes, nous pouvons choisir une catégorie, les jours et l’heure du rappel. Je crée une habitude, puis je la coche pour montrer la progression et le message d’encouragement.

## KWAMBO SYLVIA — Fonctionnement et architecture

Le modèle Habit conserve les dates et les jours prévus. Les séries ignorent les jours non planifiés et les repos. Une journée prévue manquée interrompt la série.

Nous utilisons MVVM. Les vues affichent les écrans, les ViewModels gèrent les actions et la persistance, et le modèle porte les règles. SharedPreferences conserve les données sur l’appareil. Le service de rappels programme les notifications aux jours choisis.

Montrer le calendrier et les statistiques après avoir coché une habitude.

## NKIAMBIYAVANGA URSULA — Vérification et conclusion

Nous avons exécuté 15 tests Flutter avec succès. Ils couvrent notamment les séries, les formulaires, le profil et la validation des sauvegardes. La version Android 1.0.1 est disponible dans GitHub Releases.

Les notifications dépendent des autorisations et des réglages Android. Le système peut différer leur livraison. La sauvegarde JSON peut être copiée puis restaurée après validation.

Conclusion proposée. L’application permet de suivre une routine, de consulter son historique et de retrouver ses données sur le même appareil.

## Répétition avant l’exposition

1. Installer la version 1.0.1 sur le téléphone de démonstration et autoriser les notifications.
2. Créer une habitude prévue aujourd’hui avec un rappel dans quelques minutes. Laisser le téléphone verrouillé et observer la notification. Vérifier aussi un jour non sélectionné lors d’un essai ultérieur.
3. Tester la coche, le calendrier, les statistiques et le thème sombre.
4. Ouvrir les diapositives et le rapport. Préparer un exemple de données pour la démonstration.
5. Répartir les prises de parole et répéter une fois avec un chronomètre.

## Questions possibles

- **Pourquoi MVVM ?** Pour séparer l’affichage, les actions et les règles métier.
- **Les données sont-elles synchronisées ?** Elles sont conservées localement. L’application ne propose pas de compte en ligne.
- **Le rappel sonne-t-il exactement à l’heure ?** Android peut le différer selon les autorisations et les réglages d’économie d’énergie.
- **Que se passe-t-il si le JSON est invalide ?** La restauration est refusée avant le remplacement des habitudes.
