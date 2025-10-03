# F-Card Engine

A modular Flutter card game engine with component system (FCS) for creating loosely coupled microservices that can be easily combined into different applications and games.

## Features

- **Modular Component System (FCS)**: Game loop implementation with sprites and animations
- **Hot Reload Support**: Rapid iteration during development
- **JSON-Based Card System**: 40-card deck with configurable card data
- **Multi-Zone Card Management**: Deck, Hand, In-Play, Discard, and Removed zones
- **Configurable Game Rules**: Customizable parameters for game behavior
- **Event Logging**: All card plays and game actions are logged for external integration
- **Cross-Platform**: Supports Web (Chrome), Desktop (Linux), and Android

## Project Structure

```
f-card/
├── lib/
│   ├── core/
│   │   ├── components/       # FCS component system
│   │   │   └── game_component.dart
│   │   └── game_loop/        # Game loop implementation
│   │       └── game_loop.dart
│   ├── models/               # Data models
│   │   ├── card_model.dart
│   │   ├── card_instance.dart
│   │   ├── card_zone.dart
│   │   ├── game_config.dart
│   │   └── player.dart
│   ├── managers/             # Game state management
│   │   ├── deck_manager.dart
│   │   └── game_state_manager.dart
│   ├── ui/
│   │   ├── screens/
│   │   │   └── game_screen.dart
│   │   └── widgets/
│   │       ├── card_widget.dart
│   │       └── zone_widget.dart
│   └── main.dart
├── assets/
│   └── cards/                # 40 JSON card definitions
│       ├── card_1.json
│       ├── card_2.json
│       └── ...
├── start.sh                  # Launch script
└── pubspec.yaml
```

## Installation

### Prerequisites

1. **Install Flutter**:
   ```bash
   # Via snap (Linux)
   sudo snap install flutter --classic

   # Or download from: https://docs.flutter.dev/get-started/install
   ```

2. **Enable required platforms**:
   ```bash
   # For web support
   flutter config --enable-web

   # For Linux desktop support
   flutter config --enable-linux-desktop
   ```

3. **Verify installation**:
   ```bash
   flutter doctor
   ```

### Install Dependencies

```bash
flutter pub get
```

## Running the Application

### Using the Launch Script (Recommended)

```bash
# Interactive menu
./start.sh

# Direct launch options
./start.sh web         # Launch in Chrome
./start.sh desktop     # Launch on Linux desktop
./start.sh android     # Launch on Android device/emulator
./start.sh devices     # List available devices
./start.sh install     # Install dependencies only
./start.sh clean       # Clean and rebuild
```

### Manual Launch

```bash
# Web
flutter run -d chrome

# Linux Desktop
flutter run -d linux

# Android
flutter run -d android

# List devices
flutter devices
```

## How to Play

1. **Start Game**: Click the "START GAME" button to initialize the game
2. **View Zones**: All card zones are displayed:
   - **Deck**: Remaining cards to draw from
   - **Hand**: Current player's cards
   - **In-Play**: Cards currently in play
   - **Discard**: Cards that have been played
   - **Removed**: Cards removed from the game
3. **Select Card**: Tap a card in your hand to select it
4. **Choose Destination**: Select where to play the card (Discard, In-Play, or Removed)
5. **Play Card**: Click "Play Card" to execute the action
6. **End Turn**: Click "End Turn" to draw new cards and pass to the next player

## Configuration

Edit `lib/main.dart` to modify game configuration:

```dart
final gameConfig = const GameConfig(
  initialHandSize: 5,              // Cards dealt at game start
  numberOfPlayers: 1,               // Number of players
  requireCardPlayedPerTurn: false,  // Must play a card each turn
  drawCardOnTurnEnd: true,          // Draw cards at turn end
  cardsDrawnOnTurnEnd: 1,          // Number of cards to draw
);
```

## Card JSON Format

Cards are defined in `assets/cards/` with the following structure:

```json
{
  "id": "card_1",
  "name": "Card Name",
  "description": "Card description and abilities",
  "cost": 3,
  "type": "attack",
  "attributes": {
    "power": 5,
    "rarity": "rare"
  },
  "imageAsset": ""
}
```

### Card Types
- `attack`: Offensive cards
- `defense`: Defensive cards
- `support`: Support/utility cards
- `special`: Special ability cards

## External Integration

The engine logs all card play events and prepares data for external clients:

```dart
// Example event output
{
  "instanceId": "card_instance_123",
  "card": { /* card data */ },
  "origin": "Hand",
  "destination": "Discard",
  "timestamp": "2025-10-02T20:00:00.000Z"
}
```

Events are logged to console and can be accessed via:
```dart
gameStateManager.getEventLogJson()
```

## Importing as a Module

This engine is designed to be imported by other Flutter projects:

```dart
import 'package:f_card_engine/managers/game_state_manager.dart';
import 'package:f_card_engine/managers/deck_manager.dart';
import 'package:f_card_engine/models/game_config.dart';

// Create and use the engine
final deckManager = DeckManager();
final gameState = GameStateManager(
  deckManager: deckManager,
  config: GameConfig(),
);

await gameState.initializeGame();
gameState.startGame();
```

## Development

### Hot Reload

The application supports Flutter's hot reload for rapid iteration:
1. Make code changes
2. Press `r` in the terminal or use your IDE's hot reload button
3. Changes appear instantly without losing game state

### Adding New Cards

1. Create a new JSON file in `assets/cards/`:
   ```json
   {
     "id": "card_41",
     "name": "New Card",
     "description": "Description",
     "cost": 2,
     "type": "special",
     "attributes": {},
     "imageAsset": ""
   }
   ```

2. Update `pubspec.yaml` if needed (asset folder already configured)

3. Hot reload the application

### Extending the Engine

The component system (FCS) allows easy extension:

```dart
// Create custom components
class MyCustomComponent extends GameComponent {
  @override
  void update(double deltaTime) {
    // Custom update logic
  }

  @override
  void render(Canvas canvas, Size size) {
    // Custom rendering
  }
}

// Add to game loop
gameLoop.addComponent(MyCustomComponent());
```

## Architecture

### Component System (FCS)

- **GameComponent**: Base class for all game entities
- **SpriteComponent**: Visual sprite-based entities
- **AnimationComponent**: Animation control system
- **GameLoop**: Core update/render loop with hot reload support

### State Management

Uses Flutter's Provider pattern for reactive state updates:
- **GameStateManager**: Central game state
- **DeckManager**: Deck and card management
- All UI automatically updates when state changes

### Card Lifecycle

1. **Template Loading**: JSON files loaded into CardModel templates
2. **Instance Creation**: CardInstance objects created from templates
3. **Zone Movement**: Cards move between zones with origin/destination tracking
4. **Event Logging**: All movements logged for external consumption

## Troubleshooting

### Flutter not found
```bash
# Add Flutter to PATH or install via snap
sudo snap install flutter --classic
```

### Dependencies not installed
```bash
./start.sh install
# or
flutter pub get
```

### Platform not enabled
```bash
flutter config --enable-web
flutter config --enable-linux-desktop
```

### Assets not loading
```bash
flutter clean
flutter pub get
./start.sh clean
```

## License

This project is designed as a demonstration module for modular game engine architecture.

## Future Enhancements

- Multiplayer networking
- Animation system integration with sprites
- Card image support
- Advanced game rules engine
- AI opponent
- Tournament mode
- Deck building interface

## Contact

For issues or contributions, please refer to the project repository.
