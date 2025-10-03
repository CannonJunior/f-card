import 'package:flutter/material.dart';
import '../../models/card_instance.dart';
import '../../models/card_zone.dart';
import 'card_widget.dart';

/// Widget to display a zone containing cards
class ZoneWidget extends StatelessWidget {
  final CardZone zone;
  final List<CardInstance> cards;
  final Function(CardInstance)? onCardTap;
  final CardInstance? selectedCard;
  final bool showCardCount;

  const ZoneWidget({
    Key? key,
    required this.zone,
    required this.cards,
    this.onCardTap,
    this.selectedCard,
    this.showCardCount = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _getZoneColor().withOpacity(0.1),
        border: Border.all(color: _getZoneColor(), width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                zone.toString(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _getZoneColor(),
                ),
              ),
              if (showCardCount)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getZoneColor(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${cards.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (cards.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No cards',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          else
            _buildCardDisplay(),
        ],
      ),
    );
  }

  Widget _buildCardDisplay() {
    // Different display styles for different zones
    switch (zone) {
      case CardZone.deck:
        // Show only card back for deck
        return SizedBox(
          height: 150,
          child: Center(
            child: Container(
              width: 100,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.brown.shade700,
                border: Border.all(color: Colors.black, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Icon(Icons.layers, size: 48, color: Colors.white),
              ),
            ),
          ),
        );

      case CardZone.hand:
      case CardZone.inPlay:
        // Show all cards horizontally scrollable
        return SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: cards.length,
            itemBuilder: (context, index) {
              final card = cards[index];
              return CardWidget(
                cardInstance: card,
                isSelected: selectedCard == card,
                onTap: onCardTap != null ? () => onCardTap!(card) : null,
              );
            },
          ),
        );

      case CardZone.discard:
      case CardZone.removed:
        // Show top card if any
        return SizedBox(
          height: 150,
          child: cards.isEmpty
              ? const SizedBox()
              : CardWidget(
                  cardInstance: cards.last,
                  onTap: onCardTap != null ? () => onCardTap!(cards.last) : null,
                ),
        );
    }
  }

  Color _getZoneColor() {
    switch (zone) {
      case CardZone.deck:
        return Colors.brown;
      case CardZone.hand:
        return Colors.blue;
      case CardZone.inPlay:
        return Colors.green;
      case CardZone.discard:
        return Colors.orange;
      case CardZone.removed:
        return Colors.red;
    }
  }
}
