import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../components/game_component.dart';

/// Core game loop implementation with support for hot reload
class GameLoop {
  final List<GameComponent> _components = [];
  Ticker? _ticker;
  Duration _previousTime = Duration.zero;
  bool _isRunning = false;

  /// Add a component to the game loop
  void addComponent(GameComponent component) {
    _components.add(component);
    component.onMount();
  }

  /// Remove a component from the game loop
  void removeComponent(GameComponent component) {
    component.onRemove();
    _components.remove(component);
  }

  /// Get all components
  List<GameComponent> get components => List.unmodifiable(_components);

  /// Clear all components
  void clearComponents() {
    for (var component in _components) {
      component.onRemove();
    }
    _components.clear();
  }

  /// Start the game loop
  void start(TickerProvider vsync, VoidCallback onTick) {
    if (_isRunning) return;

    _isRunning = true;
    _previousTime = Duration.zero;
    _ticker = vsync.createTicker((elapsed) {
      final deltaTime = _previousTime == Duration.zero
          ? 0.0
          : (elapsed - _previousTime).inMicroseconds / 1000000.0;
      _previousTime = elapsed;

      // Update all active components
      for (var component in _components) {
        if (component.isActive) {
          component.update(deltaTime);
        }
      }

      onTick();
    });
    _ticker!.start();
  }

  /// Stop the game loop
  void stop() {
    _isRunning = false;
    _ticker?.stop();
    _ticker?.dispose();
    _ticker = null;
  }

  /// Pause the game loop
  void pause() {
    _ticker?.muted = true;
  }

  /// Resume the game loop
  void resume() {
    _ticker?.muted = false;
  }

  bool get isRunning => _isRunning;

  /// Dispose resources
  void dispose() {
    stop();
    clearComponents();
  }
}

/// Custom painter for rendering game components
class GamePainter extends CustomPainter {
  final List<GameComponent> components;

  GamePainter(this.components);

  @override
  void paint(Canvas canvas, Size size) {
    for (var component in components) {
      if (component.isActive) {
        component.render(canvas, size);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
