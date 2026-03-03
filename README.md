# examen

# 💰 Examen de Flutter - Gestionnaire de Finances Personnelles

Ce projet est une application de gestion de finances personnelles développée avec **Flutter**. Elle permet aux utilisateurs de suivre leurs revenus, leurs dépenses et de gérer des budgets mensuels par catégorie.

## 🚀 Architecture du Projet (Clean Architecture)

L'application suit les principes de la **Clean Architecture** pour garantir la séparation des responsabilités, la testabilité et la maintenance du code :

* **Data Layer** : Implémentation des dépôts, modèles (JSON/Map) et sources de données (SQLite).
* **Domain Layer** : Entités métier et définitions des interfaces des dépôts (Logique pure).
* **Presentation Layer** : Interface utilisateur (UI), thèmes et gestion d'état (Widgets Flutter).

## ✨ Fonctionnalités

-   **Gestion des Transactions** : Ajout, modification et suppression des revenus et dépenses.
-   **Catégories Personnalisables** : Organisation des flux financiers par icônes et couleurs.
-   **Suivi Budgétaire** : Définition de limites mensuelles par catégorie avec calcul automatique du reste à dépenser.
-   **Persistance Locale** : Stockage sécurisé des données sur l'appareil via `Sqflite`.
-   **Interface Moderne** : Design épuré utilisant Google Fonts (Plus Jakarta Sans) et Material 3.

## 🛠️ Stack Technique

-   **Framework** : [Flutter](https://flutter.dev)
-   **Base de données** : [Sqflite](https://pub.dev/packages/sqflite) (SQLite pour Flutter)
-   **Design** : Google Fonts & Material 3
-   **Gestion des dates** : ISO8601 pour la compatibilité SQL

## 📂 Structure des dossiers

```text
lib/
├── core/            # Thèmes et configurations globales
├── data/            # Implémentation (Modèles, DB, Repositories)
│   ├── datasources/ # SQLite Database Service
│   ├── models/      # Modèles de données (FromMap/ToMap)
│   └── repositories/# Logique d'accès aux données
├── domain/          # Cœur métier (Entités & Contrats)
│   ├── entities/    # Objets métier simples
│   └── repositories/# Interfaces des dépôts
└── main.dart        # Point d'entrée de l'application
