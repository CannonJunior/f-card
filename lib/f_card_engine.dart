/// F-Card Engine - Modular Flutter Card Game Engine
///
/// A modular card game engine with component system (FCS) that can be
/// imported and integrated into other Flutter applications.
library f_card_engine;

// Core Components
export 'core/components/game_component.dart';
export 'core/game_loop/game_loop.dart';

// Models
export 'models/card_model.dart';
export 'models/card_instance.dart';
export 'models/card_zone.dart';
export 'models/game_config.dart';
export 'models/player.dart';

// Managers
export 'managers/deck_manager.dart';
export 'managers/game_state_manager.dart';

// UI Widgets (optional - for embedding in other apps)
export 'ui/widgets/card_widget.dart';
export 'ui/widgets/zone_widget.dart';
export 'ui/screens/game_screen.dart';
