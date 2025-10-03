# Integration Example

This document shows how to integrate the F-Card Engine into another Flutter application or game.

## As a Package Module

### Step 1: Add to pubspec.yaml

In your external project's `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  f_card_engine:
    path: ../f-card  # Or use git/pub reference
```

### Step 2: Import and Initialize

```dart
import 'package:flutter/material.dart';
import 'package:f_card_engine/f_card_engine.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Create the card engine
  final deckManager = DeckManager();
  final gameState = GameStateManager(
    deckManager: deckManager,
    config: GameConfig(
      initialHandSize: 5,
      numberOfPlayers: 2,
      requireCardPlayedPerTurn: false,
      drawCardOnTurnEnd: true,
      cardsDrawnOnTurnEnd: 1,
    ),
  );

  await gameState.initializeGame();

  runApp(MyApp(gameState: gameState));
}
```

### Step 3: Use in Your App

```dart
class MyApp extends StatelessWidget {
  final GameStateManager gameState;

  const MyApp({Key? key, required this.gameState}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            // Your custom UI
            ElevatedButton(
              onPressed: () => gameState.startGame(),
              child: Text('Start Game'),
            ),

            // Or embed the full game screen
            Expanded(
              child: GameScreen(),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Headless Integration (No UI)

Use the engine for game logic only:

```dart
class GameLogicService {
  final GameStateManager gameState;

  GameLogicService() : gameState = GameStateManager(
    deckManager: DeckManager(),
    config: GameConfig(),
  );

  Future<void> initialize() async {
    await gameState.initializeGame();
    gameState.startGame();

    // Listen to state changes
    gameState.addListener(_onGameStateChanged);
  }

  void _onGameStateChanged() {
    print('Game state updated');
    print('Current player: ${gameState.currentPlayer?.name}');
    print('Cards in hand: ${gameState.currentPlayer?.hand.length}');
  }

  void playCard(CardInstance card) {
    gameState.playCard(card, destination: CardZone.inPlay);

    // Get event data for external processing
    final eventLog = gameState.getEventLogJson();
    sendToExternalSystem(eventLog);
  }

  void sendToExternalSystem(String eventData) {
    // Send to your core game module
    print('Sending to external system: $eventData');
  }
}
```

## Custom Event Handler

Process card events in real-time:

```dart
class CardEventHandler {
  final GameStateManager gameState;

  CardEventHandler(this.gameState) {
    gameState.addListener(_handleEvents);
  }

  void _handleEvents() {
    final events = gameState.eventLog;

    for (var event in events) {
      switch (event['type']) {
        case 'card_played':
          _handleCardPlayed(event['data']);
          break;
        case 'turn_ended':
          _handleTurnEnded(event['data']);
          break;
        case 'game_started':
          _handleGameStarted(event['data']);
          break;
      }
    }
  }

  void _handleCardPlayed(Map<String, dynamic> data) {
    print('Card played: ${data['card']['name']}');
    print('Origin: ${data['origin']}');
    print('Destination: ${data['destination']}');

    // Process with external game engine
    final externalData = {
      'action': 'play_card',
      'card': data['card'],
      'metadata': {
        'origin': data['origin'],
        'destination': data['destination'],
        'timestamp': data['timestamp'],
      },
    };

    // Send to external core game module
    processInExternalEngine(externalData);
  }

  void _handleTurnEnded(Map<String, dynamic> data) {
    print('Turn ended for player: ${data['player']}');
  }

  void _handleGameStarted(Map<String, dynamic> data) {
    print('Game started with ${data['numberOfPlayers']} players');
  }

  void processInExternalEngine(Map<String, dynamic> data) {
    // This is where you'd integrate with your core game module
    print('Processing in external engine: $data');
  }
}
```

## Custom Card Loader

Load cards from your own source:

```dart
class CustomDeckManager extends DeckManager {
  @override
  Future<void> loadCards() async {
    // Load from API, database, or custom source
    final cardsFromApi = await fetchCardsFromApi();

    _cardTemplates.clear();
    _deck.clear();

    for (var cardData in cardsFromApi) {
      final card = CardModel.fromJson(cardData);
      _cardTemplates.add(card);

      final instance = CardInstance(
        instanceId: 'card_${card.id}_${DateTime.now().microsecondsSinceEpoch}',
        card: card,
        currentZone: CardZone.deck,
      );
      _deck.add(instance);
    }
  }

  Future<List<Map<String, dynamic>>> fetchCardsFromApi() async {
    // Your API call here
    return [];
  }
}
```

## Complete Integration Example

```dart
import 'package:flutter/material.dart';
import 'package:f_card_engine/f_card_engine.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ExternalGameIntegration {
  final GameStateManager gameState;
  final String externalEngineUrl;

  ExternalGameIntegration({
    required this.gameState,
    required this.externalEngineUrl,
  }) {
    gameState.addListener(_syncWithExternalEngine);
  }

  Future<void> _syncWithExternalEngine() async {
    // Get latest events
    final events = gameState.eventLog;
    if (events.isEmpty) return;

    // Send to external game engine
    final response = await http.post(
      Uri.parse('$externalEngineUrl/game-events'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'events': events,
        'gameState': {
          'currentPlayer': gameState.currentPlayer?.id,
          'deckSize': gameState.deckManager.cardsRemaining,
          'inPlayCount': gameState.inPlay.length,
          'discardCount': gameState.discard.length,
        },
      }),
    );

    if (response.statusCode == 200) {
      // Process response from external engine
      final result = jsonDecode(response.body);
      print('External engine response: $result');

      // Apply any rules or modifications from external engine
      if (result['actions'] != null) {
        for (var action in result['actions']) {
          _applyExternalAction(action);
        }
      }
    }
  }

  void _applyExternalAction(Map<String, dynamic> action) {
    switch (action['type']) {
      case 'draw_cards':
        final count = action['count'] as int;
        final cards = gameState.deckManager.drawCards(count);
        for (var card in cards) {
          gameState.currentPlayer?.addToHand(card);
        }
        break;
      case 'move_card':
        // Handle card movement based on external rules
        break;
    }
  }
}

// Usage
void main() async {
  final deckManager = DeckManager();
  final gameState = GameStateManager(
    deckManager: deckManager,
    config: GameConfig(),
  );

  await gameState.initializeGame();

  // Connect to external game engine
  final integration = ExternalGameIntegration(
    gameState: gameState,
    externalEngineUrl: 'https://your-game-engine.com/api',
  );

  runApp(MyGameApp(gameState: gameState));
}
```

## Testing Integration

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:f_card_engine/f_card_engine.dart';

void main() {
  group('F-Card Engine Integration Tests', () {
    late DeckManager deckManager;
    late GameStateManager gameState;

    setUp(() async {
      deckManager = DeckManager();
      gameState = GameStateManager(
        deckManager: deckManager,
        config: GameConfig(initialHandSize: 5),
      );
      await gameState.initializeGame();
    });

    test('Game starts with correct hand size', () {
      gameState.startGame();
      expect(gameState.currentPlayer?.hand.length, equals(5));
    });

    test('Card play event is logged', () {
      gameState.startGame();
      final card = gameState.currentPlayer!.hand.first;
      gameState.playCard(card);

      expect(gameState.eventLog.length, greaterThan(0));
      expect(gameState.eventLog.last['type'], equals('card_played'));
    });

    test('Turn end draws cards', () {
      gameState.startGame();
      final initialHandSize = gameState.currentPlayer!.hand.length;

      // Play a card
      final card = gameState.currentPlayer!.hand.first;
      gameState.playCard(card);

      // End turn
      gameState.endTurn();

      expect(gameState.currentPlayer?.hand.length, equals(initialHandSize));
    });
  });
}
```

## Summary

The F-Card Engine can be integrated:

1. **As a complete UI component** - Embed `GameScreen` directly
2. **As a headless service** - Use managers without UI
3. **With custom event handling** - Process card events in real-time
4. **With external game engines** - Send card data to other systems
5. **With custom card sources** - Extend `DeckManager` for custom loading

All game actions are logged and available as JSON for external processing, making it easy to connect to any core game module or external service.
