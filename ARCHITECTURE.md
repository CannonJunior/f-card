# F-Card Engine - Architecture Overview

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        F-Card Engine                             │
│                   Modular Game Engine Layer                      │
└─────────────────────────────────────────────────────────────────┘
                                │
                    ┌───────────┴───────────┐
                    │                       │
        ┌───────────▼──────────┐  ┌────────▼─────────┐
        │   Core FCS System    │  │   Game Logic     │
        │  (Component System)  │  │   & State        │
        └──────────────────────┘  └──────────────────┘
                    │                       │
        ┌───────────┴───────────┐  ┌────────┴─────────┐
        │                       │  │                  │
┌───────▼─────────┐  ┌─────────▼──────┐  ┌───────▼────────┐
│  Game Loop      │  │  Sprites &     │  │  Card System   │
│  & Rendering    │  │  Animations    │  │  & Zones       │
└─────────────────┘  └────────────────┘  └────────────────┘
                                                  │
                                          ┌───────┴────────┐
                                          │                │
                                  ┌───────▼────┐   ┌──────▼──────┐
                                  │ Deck       │   │ Game State  │
                                  │ Manager    │   │ Manager     │
                                  └────────────┘   └─────────────┘
                                          │
                                  ┌───────┴────────┐
                                  │                │
                          ┌───────▼─────┐  ┌──────▼──────┐
                          │ JSON Assets │  │ Event Log   │
                          │ (40 Cards)  │  │ & External  │
                          └─────────────┘  └─────────────┘
```

## Component Layers

### 1. Core FCS (Flutter Component System)

```
GameComponent (Abstract Base)
    │
    ├─> SpriteComponent (Visual Entities)
    │       │
    │       └─> Properties: position, size, color, rotation, opacity
    │       └─> Methods: update(), render(), containsPoint()
    │
    └─> AnimationComponent (Animation Control)
            │
            └─> Properties: duration, curve, progress
            └─> Methods: update(), reset()

GameLoop (Game Engine)
    │
    ├─> Manages component lifecycle
    ├─> Ticker-based updates (60 FPS)
    ├─> Hot reload support
    └─> Renders all active components
```

### 2. Card System

```
CardModel (Template)
    │
    ├─> id, name, description
    ├─> cost, type, attributes
    └─> JSON serialization
    │
    ▼
CardInstance (Runtime)
    │
    ├─> Links to CardModel
    ├─> currentZone, previousZone
    ├─> Track origin & destination
    └─> External data export
    │
    ▼
CardZone (Enum)
    │
    ├─> deck
    ├─> hand
    ├─> inPlay
    ├─> discard
    └─> removed
```

### 3. Game State Flow

```
Initialize Game
    │
    ├─> Create Players
    ├─> Load 40 Cards from JSON
    └─> Create Card Instances
    │
    ▼
Start Game
    │
    ├─> Shuffle Deck
    ├─> Deal Initial Hands (configurable)
    └─> Set Current Player
    │
    ▼
Game Loop
    │
    ├─> Player Selects Card
    ├─> Choose Destination
    ├─> Play Card
    │   ├─> Move Card to Zone
    │   ├─> Log Event
    │   └─> Export JSON Data
    │
    ├─> End Turn
    │   ├─> Check Requirements
    │   ├─> Draw Cards (if configured)
    │   └─> Next Player
    │
    └─> Repeat
```

### 4. Data Flow

```
JSON Card Files
    │
    ▼
DeckManager.loadCards()
    │
    ├─> Parse 40 JSON files
    ├─> Create CardModel templates
    └─> Create CardInstance objects
    │
    ▼
GameStateManager
    │
    ├─> Manages all zones
    ├─> Tracks player states
    ├─> Logs all events
    │
    ▼
Event Log (JSON)
    │
    └─> Available for external consumption
        │
        ├─> game_initialized
        ├─> game_started
        ├─> card_played
        ├─> cards_drawn
        └─> turn_ended
```

### 5. UI Architecture

```
GameScreen (Main)
    │
    ├─> Start Screen
    │   └─> Start Game Button
    │
    └─> Game View
        │
        ├─> Status Bar
        │   ├─> Current Player
        │   └─> Deck Count
        │
        ├─> Zone Widgets
        │   ├─> Deck Zone
        │   ├─> Hand Zone (scrollable)
        │   ├─> In-Play Zone
        │   ├─> Discard Zone
        │   └─> Removed Zone
        │
        └─> Action Panel
            ├─> Selected Card Info
            ├─> Destination Selector
            ├─> Play Card Button
            └─> End Turn Button
```

## State Management

```
Provider Pattern (ChangeNotifier)
    │
GameStateManager (Root State)
    │
    ├─> notifyListeners() on state change
    │
    ▼
Consumer<GameStateManager>
    │
    └─> UI rebuilds automatically
        │
        ├─> GameScreen
        ├─> ZoneWidget
        └─> CardWidget
```

## External Integration Points

### 1. Event System

```dart
// Every action generates an event
{
  "type": "card_played",
  "timestamp": "2025-10-02T20:00:00.000Z",
  "data": {
    "instanceId": "card_instance_123",
    "card": { /* full card data */ },
    "origin": "Hand",
    "destination": "Discard"
  }
}

// Access via:
gameStateManager.getEventLogJson()
gameStateManager.eventLog
```

### 2. Configuration System

```dart
GameConfig(
  initialHandSize: 5,              // Game start
  numberOfPlayers: 1,               // Multi-player
  requireCardPlayedPerTurn: false,  // Rules
  drawCardOnTurnEnd: true,          // Turn end
  cardsDrawnOnTurnEnd: 1,          // Draw count
)

// Pass to GameStateManager
GameStateManager(
  deckManager: deckManager,
  config: config,
)
```

### 3. Module Export

```dart
// lib/f_card_engine.dart
library f_card_engine;

export 'core/components/game_component.dart';
export 'core/game_loop/game_loop.dart';
export 'models/card_model.dart';
export 'models/card_instance.dart';
export 'models/card_zone.dart';
export 'models/game_config.dart';
export 'models/player.dart';
export 'managers/deck_manager.dart';
export 'managers/game_state_manager.dart';
export 'ui/widgets/card_widget.dart';
export 'ui/widgets/zone_widget.dart';
export 'ui/screens/game_screen.dart';

// Import in other projects:
import 'package:f_card_engine/f_card_engine.dart';
```

## Card Lifecycle

```
1. Template Loading (Startup)
   JSON File → CardModel.fromJson() → CardModel Template

2. Instance Creation (Game Init)
   CardModel → CardInstance() → Assigned to Deck Zone

3. Card Movement (Gameplay)
   Deck → Hand (Draw)
   Hand → In-Play/Discard/Removed (Play)
   In-Play → Discard/Removed (Resolution)

4. Zone Tracking
   previousZone (origin) ← currentZone (destination)

5. Event Generation
   CardInstance.toExternalData() → JSON Event Log

6. External Processing
   Event Log → External Game Engine → Game Rules
```

## Performance Considerations

### Rendering
- GameLoop uses Flutter Ticker (60 FPS)
- CustomPainter for efficient rendering
- Only active components updated
- Canvas-based drawing for sprites

### State Updates
- ChangeNotifier pattern
- Selective widget rebuilds
- Efficient list operations
- Minimal state copying

### Hot Reload
- Preserves game state
- Instant code updates
- Component system supports dynamic changes

## Modularity Design

### Loose Coupling
```
DeckManager ──────────> (JSON Assets)
     │
     ▼
GameStateManager ──────> (External Event Processor)
     │
     ▼
GameScreen ──────────> (UI Layer)
```

Each layer can be:
- Replaced independently
- Extended without modifying others
- Tested in isolation
- Imported partially

### Extension Points

1. **Custom Components**
   - Extend GameComponent
   - Add to GameLoop

2. **Custom Cards**
   - Add JSON files
   - Extend CardModel attributes

3. **Custom Rules**
   - Extend GameConfig
   - Override GameStateManager methods

4. **Custom UI**
   - Use managers without UI
   - Create custom widgets
   - Embed GameScreen

5. **External Integration**
   - Listen to event log
   - Send to external API
   - Process with external engine

## Technology Stack

- **Framework**: Flutter 3.0+
- **Language**: Dart
- **State Management**: Provider (ChangeNotifier)
- **Game Loop**: Flutter Ticker
- **Rendering**: CustomPainter + Canvas
- **Data Format**: JSON
- **Platforms**: Web, Desktop (Linux), Android

## File Organization

```
lib/
├── core/              # Engine core (FCS)
│   ├── components/    # Component system
│   └── game_loop/     # Game loop
├── models/            # Data structures
├── managers/          # Business logic
├── ui/                # Presentation layer
│   ├── screens/       # Full screens
│   └── widgets/       # Reusable widgets
├── services/          # External services (future)
└── main.dart          # Entry point

assets/
└── cards/             # 40 JSON card definitions

start.sh               # Launch script
pubspec.yaml           # Dependencies
```

## Summary

The F-Card Engine is a **modular, loosely coupled, event-driven card game engine** designed for:

✅ **Modularity** - Import and use in any Flutter app
✅ **Extensibility** - Easy to add features and customize
✅ **Integration** - JSON events for external processing
✅ **Performance** - Efficient rendering and state management
✅ **Developer Experience** - Hot reload, clean architecture
✅ **Cross-Platform** - Web, Desktop, Mobile support

The architecture supports both **standalone use** and **integration as a microservice** in larger game systems.
