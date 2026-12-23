# L'horloge animée d'iOS

L'icône Horloge de l'iPhone donne l'heure exacte, avec une trotteuse fluide. En mode économie d'énergie, la trotteuse saute de seconde en seconde. Ce dépôt explique comment et le reproduit.

- `web/index.html` : la démo en temps réel, à ouvrir dans un navigateur, sans installation.
- `HorlogeIOS.xcodeproj` : l'app iPhone et iPad, en SwiftUI (iOS 17 ou plus récent).
- `HorlogeIOS/` : le code de l'app.

## Lancer l'app

Ouvrir `HorlogeIOS.xcodeproj` avec Xcode 16 ou plus récent, choisir un simulateur, puis Exécuter (⌘R).

Sur un vrai iPhone : dans Signing & Capabilities, choisir son équipe et remplacer l'identifiant `com.example.HorlogeIOS`. Pour voir la trotteuse sauter, activer le mode économie d'énergie dans Réglages → Batterie.

## Comment fait iOS

Observé dans le framework `SpringBoardHome` d'iOS 27.2.1 (iPhone 15 Pro).

L'icône n'est pas une image animée. C'est une vue, `SBHClockApplicationIconImageView`, dessinée par l'écran d'accueil, même quand l'app Horloge est fermée. Elle superpose un fond et un calque par aiguille, puis fait tourner les calques selon l'heure système.

| | Normal | Économie d'énergie |
|---|---|---|
| Moteur | `CADisplayLink` | minuteur relancé à chaque seconde |
| Cadence demandée | 8 ou 10 images/s (maximum autorisé : 120) | 1 mise à jour/s |
| Trotteuse | seconde + fraction | seconde entière |

La trotteuse avance de 6° par seconde. À 10 images/s, chaque pas fait 0,6° : sur une petite icône, cela paraît fluide.

### Ce qui est déduit

Certains appels système n'ont pas de nom lisible dans les binaires étudiés. Le lien avec le mode économie et les noms des moteurs sont déduits des noms de méthodes (`sweepsSecondHand`, `lowPowerModeDidChange:`, `_resetDisplayLink`, `_resetTickTimer`) et de leur logique. Le critère de choix entre 8 et 10 images/s reste inconnu.

## Différences avec l'icône d'Apple

- Le mode à 60 images/s est un ajout.
- Le dessin est une imitation, sans les dimensions exactes.
- Une app tierce ne peut pas animer ainsi sa propre icône sur l'écran d'accueil.

Projet indépendant, non affilié à Apple. Aucun code ni aucune image d'Apple n'est inclus.
