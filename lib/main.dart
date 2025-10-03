import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'managers/deck_manager.dart';
import 'managers/game_state_manager.dart';
import 'models/game_config.dart';
import 'ui/screens/game_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Create managers
  final deckManager = DeckManager();
  final gameConfig = const GameConfig(
    initialHandSize: 5,
    numberOfPlayers: 1,
    requireCardPlayedPerTurn: false,
    drawCardOnTurnEnd: true,
    cardsDrawnOnTurnEnd: 1,
  );

  final gameStateManager = GameStateManager(
    deckManager: deckManager,
    config: gameConfig,
  );

  // Initialize game
  await gameStateManager.initializeGame();

  runApp(FCardEngineApp(gameStateManager: gameStateManager));
}

class FCardEngineApp extends StatelessWidget {
  final GameStateManager gameStateManager;

  const FCardEngineApp({Key? key, required this.gameStateManager})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gameStateManager,
      child: MaterialApp(
        title: 'F-Card Engine',
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          useMaterial3: true,
        ),
        home: const GameScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
