# 🎮 Dames Françaises — Application Mobile

Application mobile de jeu de dames (règles françaises 10×10) avec mode local 1v1, IA, multijoueur en ligne et classement global.

---

## 📦 Stack Technique

| Couche | Technologie |
|---|---|
| Frontend Mobile | Flutter 3.10+ |
| Architecture | Clean Architecture (Data / Domain / Presentation) |
| State Management | BLoC + Cubit |
| Navigation | GoRouter |
| Backend & BDD | Supabase |
| Temps réel | Supabase Realtime |
| Animations | flutter_animate + Confetti |
| IA | Algorithme Minimax + Alpha-Beta (Livraison 3) |

---

## 🗂️ Structure du Projet

```
lib/
├── core/
│   ├── constants/         # GameConstants (types de pièces, résultats)
│   ├── theme/             # AppTheme, AppColors
│   └── utils/             # Helpers globaux
├── features/
│   ├── auth/
│   │   └── presentation/  # LoginScreen (pseudo)
│   ├── game/
│   │   ├── data/          # Repositories Supabase (Livraison 2+)
│   │   ├── domain/
│   │   │   ├── entities/  # Position, Piece, Move
│   │   │   └── usecases/  # GameEngine (moteur de règles françaises)
│   │   └── presentation/
│   │       ├── bloc/      # GameBloc, GameEvent, GameState
│   │       ├── screens/   # HomeScreen, GameScreen
│   │       └── widgets/   # BoardWidget, PieceWidget, GameInfoBar, GameEndOverlay
│   └── leaderboard/       # (Livraison 2)
├── app_router.dart        # GoRouter
└── main.dart
```

---

## ✅ Livraison 1 — Contenu

- [x] Moteur de jeu complet (règles françaises 10×10)
  - Prise obligatoire (prise maximale)
  - Prise multiple en chaîne (pions et dames)
  - Dame (grande dame — déplacement longue distance)
  - Prise arrière pour les pions
  - Détection fin de partie (plus de pions, blocage, match nul)
- [x] Interface du damier (10×10) interactive
- [x] Sélection des pièces + surlignage des coups possibles
- [x] Mode Local 1v1
- [x] Animation de victoire (confettis + troupe)
- [x] Animation de défaite
- [x] Écran de connexion (pseudo)
- [x] Écran d'accueil avec sélection de mode
- [x] BLoC state management complet
- [x] Thème dark luxury (Cinzel + Raleway)

---

## 🚀 Installation Locale (Développement)

### Prérequis

```bash
# Flutter SDK 3.10+
flutter --version

# Vérifier l'environnement
flutter doctor
```

### 1. Cloner le projet

```bash
git clone https://github.com/VOTRE_USERNAME/dames-app.git
cd dames-app
```

### 2. Installer les dépendances

```bash
flutter pub get
```

### 3. Créer les dossiers d'assets

```bash
mkdir -p assets/images assets/animations assets/sounds
# Ajouter un fichier placeholder pour éviter l'erreur de build
touch assets/images/.gitkeep
touch assets/animations/.gitkeep
touch assets/sounds/.gitkeep
```

### 4. Lancer en mode debug

```bash
# Android
flutter run -d android

# iOS (macOS uniquement)
flutter run -d ios

# Sur émulateur spécifique
flutter devices          # liste les devices
flutter run -d <device_id>
```

---

## 📱 Build de Production

### Android APK

```bash
flutter build apk --release
# Fichier généré : build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (Google Play)

```bash
flutter build appbundle --release
# Fichier : build/app/outputs/bundle/release/app-release.aab
```

### iOS (macOS + Xcode requis)

```bash
flutter build ios --release
```

---

## 🗄️ Base de Données — Supabase (Livraison 2)

### Tables à créer dans Supabase

```sql
-- Joueurs
CREATE TABLE players (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  username TEXT UNIQUE NOT NULL,
  wins INTEGER DEFAULT 0,
  losses INTEGER DEFAULT 0,
  draws INTEGER DEFAULT 0,
  total_games INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Parties
CREATE TABLE games (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  room_code TEXT UNIQUE,
  player_white_id UUID REFERENCES players(id),
  player_black_id UUID REFERENCES players(id),
  status TEXT DEFAULT 'waiting', -- waiting, in_progress, finished
  winner_id UUID REFERENCES players(id),
  board_state JSONB,
  current_player INTEGER DEFAULT 1,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Historique des coups
CREATE TABLE moves (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  game_id UUID REFERENCES games(id) ON DELETE CASCADE,
  player_id UUID REFERENCES players(id),
  from_row INTEGER,
  from_col INTEGER,
  to_row INTEGER,
  to_col INTEGER,
  captures JSONB DEFAULT '[]',
  move_number INTEGER,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index pour les performances
CREATE INDEX idx_games_room_code ON games(room_code);
CREATE INDEX idx_moves_game_id ON moves(game_id);
CREATE INDEX idx_players_wins ON players(wins DESC);
```

### Variables d'environnement (Livraison 2)

Créer un fichier `.env` à la racine (ne pas committer) :

```env
SUPABASE_URL=https://VOTRE_PROJECT.supabase.co
SUPABASE_ANON_KEY=votre_anon_key
```

---

## 🐳 Docker Compose (Backend VPS — Livraison 4)

```yaml
# docker-compose.yml
version: '3.8'
services:
  # Si vous hébergez Supabase en self-hosted
  supabase-db:
    image: postgres:15
    environment:
      POSTGRES_DB: dames_db
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./supabase/migrations:/docker-entrypoint-initdb.d
    ports:
      - "5432:5432"

  # Game server WebSocket (optionnel si Supabase cloud)
  game-server:
    build: ./server
    environment:
      DATABASE_URL: postgresql://postgres:${DB_PASSWORD}@supabase-db:5432/dames_db
      PORT: 3000
    ports:
      - "3000:3000"
    depends_on:
      - supabase-db

volumes:
  postgres_data:
```

### Déploiement VPS

```bash
# Sur votre VPS (Ubuntu 22.04)
apt update && apt install -y docker.io docker-compose git

git clone https://github.com/VOTRE_USERNAME/dames-app.git
cd dames-app

# Configurer les variables
cp .env.example .env
nano .env  # remplir les valeurs

# Lancer
docker-compose up -d

# Voir les logs
docker-compose logs -f
```

---

## 🔄 Déploiement GitHub Actions (CI/CD)

Créer `.github/workflows/build.yml` :

```yaml
name: Build & Test

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.13.0'
      - run: flutter pub get
      - run: flutter test
      - run: flutter analyze

  build-android:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.13.0'
      - run: flutter pub get
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v3
        with:
          name: release-apk
          path: build/app/outputs/flutter-apk/app-release.apk
```

---

## 📋 Livraisons Suivantes

| Livraison | Contenu |
|---|---|
| **L2** | Supabase Auth + profils + leaderboard en temps réel |
| **L3** | IA Minimax + Alpha-Beta (3 niveaux de difficulté) |
| **L4** | Multijoueur en ligne (code de salon + Supabase Realtime) |

---

## 🐛 Problèmes Courants

**`flutter pub get` échoue** → Vérifier la version Flutter : `flutter upgrade`

**Erreur d'assets** → S'assurer que `assets/images/`, `assets/animations/`, `assets/sounds/` existent avec au moins un fichier.

**Build Android échoue** → `flutter clean && flutter pub get && flutter build apk`

---

## 📄 Licence

MIT License — Projet personnel / éducatif.
