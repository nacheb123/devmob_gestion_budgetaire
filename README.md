# DEVMOB – Gestion Budgétaire

Application mobile Flutter de suivi des revenus et dépenses, avec catégories personnalisées, objectifs mensuels et rapports graphiques.

**Démo :** https://devmob-gestion-budgetaire.web.app

## Fonctionnalités

- Inscription / connexion sécurisée (Firebase Authentication)
- Chaque utilisateur accède uniquement à ses propres données (règles Firestore)
- Catégories personnalisées (revenu / dépense)
- Ajout, liste et suppression de transactions
- Solde global en temps réel
- Objectifs mensuels par catégorie avec alerte de dépassement
- Rapports : camembert par catégorie, évolution mensuelle (fl_chart)
- Profil utilisateur

## Technologies

- Flutter / Dart
- Firebase Authentication, Cloud Firestore, Firebase Hosting
- Provider (gestion d'état)
- fl_chart (graphiques)

## Architecture

```
lib/
├── models/       # AppUser, Category, TransactionModel, BudgetGoal
├── services/     # AuthService, CategoryService, TransactionService, BudgetService, ChartService
├── providers/    # AuthProvider, CategoryProvider, TransactionProvider, BudgetProvider
├── views/        # auth, dashboard, transaction, category, report, settings
├── widgets/      # PieChartWidget, BarChartWidget
└── main.dart
```

## Lancer le projet

```bash
git clone https://github.com/nacheb123/devmob_gestion_budgetaire.git
cd devmob_gestion_budgetaire
flutter pub get
flutter run -d chrome
```

## Tests

```bash
flutter test
```

Tests unitaires : calcul du solde, totaux par catégorie, respect des plafonds, évolution mensuelle.