import 'card_model.dart';
import 'card_zone.dart';

/// Represents an instance of a card in the game with tracking information
class CardInstance {
  final String instanceId;
  final CardModel card;
  CardZone currentZone;
  CardZone? previousZone;
  final DateTime createdAt;

  CardInstance({
    required this.instanceId,
    required this.card,
    this.currentZone = CardZone.deck,
    this.previousZone,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Move this card instance to a new zone
  void moveToZone(CardZone newZone) {
    previousZone = currentZone;
    currentZone = newZone;
  }

  /// Get the origin (previous zone) of this card
  CardZone? get origin => previousZone;

  /// Get the destination (current zone) of this card
  CardZone get destination => currentZone;

  /// Prepare card data for external client
  Map<String, dynamic> toExternalData() {
    return {
      'instanceId': instanceId,
      'card': card.toJson(),
      'origin': previousZone?.toString(),
      'destination': currentZone.toString(),
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  @override
  String toString() =>
      'CardInstance(id: $instanceId, card: ${card.name}, zone: $currentZone)';
}
