import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../managers/game_state_manager.dart';
import '../../models/card_instance.dart';
import '../../models/card_zone.dart';
import '../widgets/zone_widget.dart';

/// Main game screen displaying all zones and game controls
class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  CardInstance? _selectedCard;
  CardZone _selectedDestination = CardZone.discard;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('F-Card Engine'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<GameStateManager>().resetGame();
              setState(() {
                _selectedCard = null;
              });
            },
            tooltip: 'Reset Game',
          ),
        ],
      ),
      body: Consumer<GameStateManager>(
        builder: (context, gameState, child) {
          if (!gameState.gameStarted) {
            return _buildStartScreen(gameState);
          }

          return _buildGameView(gameState);
        },
      ),
    );
  }

  Widget _buildStartScreen(GameStateManager gameState) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.style,
            size: 100,
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 24),
          const Text(
            'F-Card Engine',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            'Modular Card Game Engine',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: () => gameState.startGame(),
            icon: const Icon(Icons.play_arrow),
            label: const Text('START GAME'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Cards in deck: ${gameState.deckManager.cardsRemaining}',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildGameView(GameStateManager gameState) {
    final currentPlayer = gameState.currentPlayer;

    return Column(
      children: [
        // Game status bar
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.deepPurple.shade50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                currentPlayer != null
                    ? 'Current: ${currentPlayer.name}'
                    : 'No player',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Deck: ${gameState.deckManager.cardsRemaining}',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
        // Game zones
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Deck zone
                ZoneWidget(
                  zone: CardZone.deck,
                  cards: gameState.deckManager.deck,
                ),
                // Current player's hand
                if (currentPlayer != null)
                  ZoneWidget(
                    zone: CardZone.hand,
                    cards: currentPlayer.hand,
                    onCardTap: (card) {
                      setState(() {
                        _selectedCard = card;
                      });
                    },
                    selectedCard: _selectedCard,
                  ),
                // In-Play zone
                ZoneWidget(
                  zone: CardZone.inPlay,
                  cards: gameState.inPlay,
                  onCardTap: (card) {
                    setState(() {
                      _selectedCard = card;
                    });
                  },
                  selectedCard: _selectedCard,
                ),
                // Discard zone
                ZoneWidget(
                  zone: CardZone.discard,
                  cards: gameState.discard,
                ),
                // Removed zone
                ZoneWidget(
                  zone: CardZone.removed,
                  cards: gameState.removed,
                ),
              ],
            ),
          ),
        ),
        // Action buttons
        _buildActionPanel(gameState, currentPlayer),
      ],
    );
  }

  Widget _buildActionPanel(GameStateManager gameState, dynamic currentPlayer) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_selectedCard != null) ...[
            Text(
              'Selected: ${_selectedCard!.card.name}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Destination: '),
                DropdownButton<CardZone>(
                  value: _selectedDestination,
                  items: [
                    CardZone.discard,
                    CardZone.inPlay,
                    CardZone.removed,
                  ].map((zone) {
                    return DropdownMenuItem(
                      value: zone,
                      child: Text(zone.toString()),
                    );
                  }).toList(),
                  onChanged: (zone) {
                    if (zone != null) {
                      setState(() {
                        _selectedDestination = zone;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    if (_selectedCard != null &&
                        currentPlayer != null &&
                        currentPlayer.hand.contains(_selectedCard)) {
                      gameState.playCard(_selectedCard!, destination: _selectedDestination);
                      setState(() {
                        _selectedCard = null;
                      });
                    }
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Play Card'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedCard = null;
                    });
                  },
                  child: const Text('Cancel'),
                ),
              ],
            ),
            const Divider(height: 32),
          ],
          ElevatedButton.icon(
            onPressed: () {
              final success = gameState.endTurn();
              if (!success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cannot end turn: Must play a card first'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            icon: const Icon(Icons.skip_next),
            label: const Text('End Turn'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
