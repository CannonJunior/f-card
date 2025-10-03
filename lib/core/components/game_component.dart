import 'package:flutter/material.dart';

/// Base class for all game components in the FCS (Flutter Component System)
abstract class GameComponent {
  bool isActive = true;

  /// Called every frame to update component logic
  void update(double deltaTime);

  /// Called every frame to render the component
  void render(Canvas canvas, Size size);

  /// Called when component is added to the game
  void onMount() {}

  /// Called when component is removed from the game
  void onRemove() {}
}

/// Component for sprite-based entities
class SpriteComponent extends GameComponent {
  Offset position;
  Size size;
  Color color;
  double rotation;
  double opacity;

  SpriteComponent({
    this.position = Offset.zero,
    this.size = const Size(100, 100),
    this.color = Colors.white,
    this.rotation = 0,
    this.opacity = 1.0,
  });

  @override
  void update(double deltaTime) {
    // Override in subclasses for custom behavior
  }

  @override
  void render(Canvas canvas, Size canvasSize) {
    if (!isActive || opacity <= 0) return;

    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(rotation);

    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: size.width, height: size.height),
      paint,
    );

    canvas.restore();
  }

  /// Check if a point intersects with this sprite
  bool containsPoint(Offset point) {
    final rect = Rect.fromCenter(
      center: position,
      width: size.width,
      height: size.height,
    );
    return rect.contains(point);
  }
}

/// Animation controller for sprite components
class AnimationComponent {
  final double duration;
  final Curve curve;
  double elapsed = 0;
  bool isComplete = false;
  bool repeat;

  AnimationComponent({
    required this.duration,
    this.curve = Curves.linear,
    this.repeat = false,
  });

  void update(double deltaTime) {
    if (isComplete && !repeat) return;

    elapsed += deltaTime;
    if (elapsed >= duration) {
      if (repeat) {
        elapsed = elapsed % duration;
      } else {
        elapsed = duration;
        isComplete = true;
      }
    }
  }

  double get progress {
    if (duration == 0) return 1.0;
    final t = (elapsed / duration).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  void reset() {
    elapsed = 0;
    isComplete = false;
  }
}
