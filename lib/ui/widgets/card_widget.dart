import 'package:flutter/material.dart';
import '../../models/card_instance.dart';

/// Visual representation of a card
class CardWidget extends StatelessWidget {
  final CardInstance cardInstance;
  final bool isSelected;
  final VoidCallback? onTap;
  final double width;
  final double height;

  const CardWidget({
    Key? key,
    required this.cardInstance,
    this.isSelected = false,
    this.onTap,
    this.width = 100,
    this.height = 140,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final card = cardInstance.card;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade100 : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.black,
            width: isSelected ? 3 : 2,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name and cost
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _getTypeColor(card.type),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(6),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      card.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${card.cost}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _getTypeColor(card.type),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Card type
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                card.type.toUpperCase(),
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // Description
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  card.description,
                  style: const TextStyle(fontSize: 10),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            // Card ID
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                'ID: ${card.id}',
                style: TextStyle(
                  fontSize: 8,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'attack':
        return Colors.red;
      case 'defense':
        return Colors.blue;
      case 'support':
        return Colors.green;
      case 'special':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
