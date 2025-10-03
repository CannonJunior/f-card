# F-Card Engine - Quick Start Guide

## 🚀 Get Started in 5 Minutes

### 1. Install Flutter (if not already installed)

```bash
sudo snap install flutter --classic
```

### 2. Install Dependencies

```bash
cd /home/junior/src/f-card
flutter pub get
```

### 3. Enable Platforms

```bash
# For web
flutter config --enable-web

# For Linux desktop
flutter config --enable-linux-desktop
```

### 4. Run the Application

```bash
# Easy way - using the launch script
./start.sh

# Or directly with Flutter
flutter run -d chrome    # Web
flutter run -d linux     # Desktop
flutter run -d android   # Android
```

## 🎮 How to Play

1. **Click "START GAME"** to begin
2. **Select a card** from your hand (it will highlight in blue)
3. **Choose a destination** (Discard, In-Play, or Removed)
4. **Click "PLAY CARD"** to play the selected card
5. **Click "END TURN"** to draw new cards and continue

## 🎨 Customize Your Deck

Edit cards in `assets/cards/card_*.json`:

```json
{
  "id": "card_1",
  "name": "My Custom Card",
  "description": "Does something awesome!",
  "cost": 3,
  "type": "special",
  "attributes": {
    "power": 5,
    "rarity": "legendary"
  }
}
```

Then hot reload the app (press `r` in terminal).

## ⚙️ Configure Game Rules

Edit `lib/main.dart`:

```dart
final gameConfig = const GameConfig(
  initialHandSize: 7,              // Start with 7 cards
  numberOfPlayers: 2,               // 2 players
  requireCardPlayedPerTurn: true,   // Must play each turn
  drawCardOnTurnEnd: true,
  cardsDrawnOnTurnEnd: 2,          // Draw 2 cards per turn
);
```

## 📦 Import as a Module

To use this engine in another Flutter project:

```dart
// In your other project's pubspec.yaml
dependencies:
  f_card_engine:
    path: ../f-card

// In your Dart code
import 'package:f_card_engine/f_card_engine.dart';

final deckManager = DeckManager();
final gameState = GameStateManager(
  deckManager: deckManager,
  config: GameConfig(initialHandSize: 5),
);

await gameState.initializeGame();
gameState.startGame();
```

## 🐛 Troubleshooting

**Flutter not found?**
```bash
sudo snap install flutter --classic
```

**Dependencies not installed?**
```bash
flutter pub get
```

**App won't run?**
```bash
flutter clean
flutter pub get
flutter run -d chrome
```

## 📊 View Event Logs

All game events are logged to the console. Look for:
- `EVENT: game_started`
- `EVENT: card_played`
- `EVENT: turn_ended`

Each card play includes full JSON data ready for external processing.

## 🎯 Next Steps

- Customize the 40 cards in `assets/cards/`
- Modify game rules in `lib/main.dart`
- Add new card types by editing `CardWidget._getTypeColor()`
- Extend the component system in `lib/core/components/`
- Integrate with external game logic modules

Enjoy building your card game! 🎴
