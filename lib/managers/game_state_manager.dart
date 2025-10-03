import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/card_instance.dart';
import '../models/card_zone.dart';
import '../models/game_config.dart';
import '../models/player.dart';
import 'deck_manager.dart';

/// Manages the overall game state
class GameStateManager extends ChangeNotifier {
  final DeckManager deckManager;
  GameConfig config;

  List<Player> _players = [];
  int _currentPlayerIndex = 0;
  bool _gameStarted = false;
  final List<CardInstance> _inPlay = [];
  final List<CardInstance> _discard = [];
  final List<CardInstance> _removed = [];
  final List<Map<String, dynamic>> _eventLog = [];

  GameStateManager({
    required this.deckManager,
    this.config = const GameConfig(),
  });

  // Getters
  List<Player> get players => List.unmodifiable(_players);
  Player? get currentPlayer =>
      _players.isEmpty ? null : _players[_currentPlayerIndex];
  bool get gameStarted => _gameStarted;
  List<CardInstance> get inPlay => List.unmodifiable(_inPlay);
  List<CardInstance> get discard => List.unmodifiable(_discard);
  List<CardInstance> get removed => List.unmodifiable(_removed);
  List<Map<String, dynamic>> get eventLog => List.unmodifiable(_eventLog);

  /// Initialize the game with players
  Future<void> initializeGame({int? numberOfPlayers}) async {
    final playerCount = numberOfPlayers ?? config.numberOfPlayers;
    _players.clear();

    for (int i = 0; i < playerCount; i++) {
      _players.add(Player(
        id: 'player_$i',
        name: 'Player ${i + 1}',
      ));
    }

    await deckManager.loadCards();
    _logEvent('game_initialized', {
      'numberOfPlayers': playerCount,
      'totalCards': deckManager.cardsRemaining,
    });

    notifyListeners();
  }

  /// Start the game
  void startGame({int? initialHandSize}) {
    if (_gameStarted) return;

    final handSize = initialHandSize ?? config.initialHandSize;
    deckManager.shuffle();

    // Deal cards to each player
    for (var player in _players) {
      final cards = deckManager.drawCards(handSize);
      for (var card in cards) {
        card.moveToZone(CardZone.hand);
        player.addToHand(card);
      }
    }

    _gameStarted = true;
    _currentPlayerIndex = 0;

    _logEvent('game_started', {
      'initialHandSize': handSize,
      'cardsRemaining': deckManager.cardsRemaining,
    });

    notifyListeners();
  }

  /// Play a card from the current player's hand
  void playCard(CardInstance card, {CardZone destination = CardZone.discard}) {
    final player = currentPlayer;
    if (player == null || !player.hand.contains(card)) return;

    // Remove from hand
    player.removeFromHand(card);
    card.moveToZone(destination);

    // Move to destination zone
    switch (destination) {
      case CardZone.inPlay:
        _inPlay.add(card);
        break;
      case CardZone.discard:
        _discard.add(card);
        break;
      case CardZone.removed:
        _removed.add(card);
        break;
      case CardZone.deck:
        deckManager.returnToDeck(card);
        break;
      case CardZone.hand:
        break; // Card stays in hand
    }

    player.hasPlayedCardThisTurn = true;

    // Log the card play event
    final eventData = card.toExternalData();
    _logEvent('card_played', eventData);

    // Prepare data for external client
    final externalData = jsonEncode(eventData);
    print('=== CARD PLAYED EVENT ===');
    print('Player: ${player.name}');
    print('Card: ${card.card.name}');
    print('Origin: ${card.origin}');
    print('Destination: ${card.destination}');
    print('External Data: $externalData');
    print('========================');

    notifyListeners();
  }

  /// End the current player's turn
  bool endTurn() {
    final player = currentPlayer;
    if (player == null) return false;

    // Check if card play is required
    if (config.requireCardPlayedPerTurn && !player.hasPlayedCardThisTurn) {
      _logEvent('turn_end_failed', {
        'reason': 'Card play required',
        'player': player.name,
      });
      return false;
    }

    // Draw cards if configured
    if (config.drawCardOnTurnEnd) {
      final drawnCards = deckManager.drawCards(config.cardsDrawnOnTurnEnd);
      for (var card in drawnCards) {
        card.moveToZone(CardZone.hand);
        player.addToHand(card);
      }

      _logEvent('cards_drawn', {
        'player': player.name,
        'count': drawnCards.length,
        'cardsRemaining': deckManager.cardsRemaining,
      });
    }

    player.resetTurn();
    _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;

    _logEvent('turn_ended', {
      'player': player.name,
      'nextPlayer': currentPlayer?.name,
    });

    notifyListeners();
    return true;
  }

  /// Move a card from in-play to another zone
  void moveCardFromPlay(CardInstance card, CardZone destination) {
    if (!_inPlay.contains(card)) return;

    _inPlay.remove(card);
    card.moveToZone(destination);

    switch (destination) {
      case CardZone.discard:
        _discard.add(card);
        break;
      case CardZone.removed:
        _removed.add(card);
        break;
      case CardZone.deck:
        deckManager.returnToDeck(card);
        break;
      case CardZone.hand:
        currentPlayer?.addToHand(card);
        break;
      case CardZone.inPlay:
        break;
    }

    _logEvent('card_moved', {
      'card': card.card.name,
      'from': card.origin.toString(),
      'to': destination.toString(),
    });

    notifyListeners();
  }

  /// Reset the game
  void resetGame() {
    _gameStarted = false;
    _currentPlayerIndex = 0;
    _inPlay.clear();
    _discard.clear();
    _removed.clear();
    _eventLog.clear();

    for (var player in _players) {
      player.clearHand();
      player.resetTurn();
    }

    deckManager.reset();
    _logEvent('game_reset', {});
    notifyListeners();
  }

  /// Log a game event
  void _logEvent(String eventType, Map<String, dynamic> data) {
    final event = {
      'type': eventType,
      'timestamp': DateTime.now().toIso8601String(),
      'data': data,
    };
    _eventLog.add(event);
    print('EVENT: $eventType - ${jsonEncode(data)}');
  }

  /// Get event log as JSON string
  String getEventLogJson() => jsonEncode(_eventLog);

  /// Clear event log
  void clearEventLog() {
    _eventLog.clear();
    notifyListeners();
  }
}
