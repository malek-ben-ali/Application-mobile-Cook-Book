#  CookBook – Application Mobile

### Discover • Explore • Enjoy

**CookBook** est une application mobile développée avec **Flutter** et **Dart**, conçue pour offrir une expérience simple et agréable autour de la découverte et de la consultation de recettes culinaires.

L'application met en valeur des recettes issues de différentes cultures et traditions gastronomiques, accompagnées de leurs images.

---

##  Présentation du projet

CookBook a pour objectif de faciliter l'exploration des recettes culinaires à travers une interface mobile intuitive.

Le projet permet de découvrir un univers gastronomique varié et de consulter des recettes provenant de plusieurs pays.

##  Fonctionnalités

- Découverte de recettes culinaires.
- Consultation des recettes et de leurs informations.
- Présentation visuelle des plats à travers des images.
- Expérience mobile développée avec Flutter.

##  Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Flutter | Développement de l'interface mobile |
| Dart | Langage de programmation |
| HTTP | Communication avec des services HTTP |
| Shared Preferences | Stockage local de préférences |
| Git & GitHub | Gestion du code source et collaboration |

##  Structure du projet

```text
Application-mobile-Cook-Book/
│
├── android/
├── ios/
├── lib/
│   ├── models/
│   ├── screens/
│   ├── services/
│   └── widgets/
│
├── assets/
│   └── images/
│       └── recipes/
│
├── test/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

##  Installation et lancement

### 1. Prérequis

- Flutter SDK installé.
- Dart SDK.
- Visual Studio Code ou Android Studio.
- Un émulateur Android ou un appareil compatible.

### 2. Cloner le projet

```bash
git clone https://github.com/malek-ben-ali/Application-mobile-Cook-Book.git
```

### 3. Accéder au dossier

```bash
cd Application-mobile-Cook-Book
```

### 4. Installer les dépendances

```bash
flutter pub get
```

### 5. Lancer l'application

```bash
flutter run
```

##  Ressources

Les images des recettes sont organisées dans le dossier :

```text
assets/images/recipes/
```

Elles sont déclarées dans le fichier `pubspec.yaml` afin d'être intégrées à l'application Flutter.

##  Travail collaboratif

Ce projet est développé dans un cadre académique avec une gestion du code source via Git et GitHub.

Le dépôt permet de centraliser les fichiers du projet, de suivre les modifications et de faciliter la collaboration entre les membres de l'équipe.

##  Objectif

Créer une application mobile conviviale qui rend la découverte des recettes culinaires plus accessible et agréable.

---

**CookBook – A world of recipes in one application.** 🍴
