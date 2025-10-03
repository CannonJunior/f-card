import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../models/card_model.dart';
import '../models/card_instance.dart';
import '../models/card_zone.dart';

/// Manages deck of cards, loading from JSON assets
class DeckManager {
  final List<CardModel> _cardTemplates = [];
  final List<CardInstance> _deck = [];
  final Random _random = Random();

  List<CardInstance> get deck => List.unmodifiable(_deck);
  int get cardsRemaining => _deck.length;

  /// Load all card JSON files from assets directory
  Future<void> loadCards() async {
    _cardTemplates.clear();
    _deck.clear();

    // Load all 40 cards from JSON files
    for (int i = 1; i <= 40; i++) {
      try {
        final jsonString = await rootBundle.loadString('assets/cards/card_$i.json');
        final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
        final card = CardModel.fromJson(jsonData);
        _cardTemplates.add(card);
      } catch (e) {
        print('Warning: Could not load card_$i.json: $e');
      }
    }

    // Create card instances for the deck
    for (int i = 0; i < _cardTemplates.length; i++) {
      final instance = CardInstance(
        instanceId: 'card_instance_${DateTime.now().microsecondsSinceEpoch}_$i',
        card: _cardTemplates[i],
        currentZone: CardZone.deck,
      );
      _deck.add(instance);
    }

    print('Loaded ${_cardTemplates.length} card templates');
    print('Created deck with ${_deck.length} card instances');
  }

  /// Shuffle the deck
  void shuffle() {
    _deck.shuffle(_random);
  }

  /// Draw a card from the top of the deck
  CardInstance? drawCard() {
    if (_deck.isEmpty) return null;

    final card = _deck.removeAt(0);
    print('Drew card: ${card.card.name} (${cardsRemaining} cards remaining)');
    return card;
  }

  /// Draw multiple cards from the deck
  List<CardInstance> drawCards(int count) {
    final cards = <CardInstance>[];
    for (int i = 0; i < count && _deck.isNotEmpty; i++) {
      final card = drawCard();
      if (card != null) cards.add(card);
    }
    return cards;
  }

  /// Return a card to the deck (at bottom by default)
  void returnToDeck(CardInstance card, {bool toTop = false}) {
    card.moveToZone(CardZone.deck);
    if (toTop) {
      _deck.insert(0, card);
    } else {
      _deck.add(card);
    }
  }

  /// Reset the deck with all cards
  void reset() {
    _deck.clear();
    for (int i = 0; i < _cardTemplates.length; i++) {
      final instance = CardInstance(
        instanceId: 'card_instance_${DateTime.now().microsecondsSinceEpoch}_$i',
        card: _cardTemplates[i],
        currentZone: CardZone.deck,
      );
      _deck.add(instance);
    }
    shuffle();
  }

  /// Get a card template by ID
  CardModel? getCardTemplate(String id) {
    try {
      return _cardTemplates.firstWhere((card) => card.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get all card templates
  List<CardModel> get allCardTemplates => List.unmodifiable(_cardTemplates);
}
