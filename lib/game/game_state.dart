import 'package:flutter/foundation.dart';

enum ControlMode {
  dpadSwipe,
  relativeDrag,
}

enum GamePlayPhase {
  playing,
  won,
  gameOver,
}

enum FailReason {
  crushedByBlock,
  enteredFakeGap,
  trappedOuterColumns,
}

extension FailReasonCopy on FailReason {
  String get headline {
    switch (this) {
      case FailReason.crushedByBlock:
        return 'OUT OF LIVES!';
      case FailReason.enteredFakeGap:
        return 'FAKE GAP TRAP!';
      case FailReason.trappedOuterColumns:
        return 'WALL TRAP! Clear outer lanes first!';
    }
  }

  String get shortReason {
    switch (this) {
      case FailReason.crushedByBlock:
        return 'Crushed by block';
      case FailReason.enteredFakeGap:
        return 'Entered a Fake Gap!';
      case FailReason.trappedOuterColumns:
        return 'Trapped outer columns!';
    }
  }

  String get explanation {
    switch (this) {
      case FailReason.crushedByBlock:
        return 'You ran out of lives touching moving bricks horizontally! Grab green +1 ♥ Extra Life squares in the corridors to stay alive.';
      case FailReason.enteredFakeGap:
        return 'That ~0.76x Fake Gap was smaller than 1 brick and cost your final life! Compare gaps against 1x1 squares before stepping in.';
      case FailReason.trappedOuterColumns:
        return 'Completing an inner straight line sealed off unfinished outer columns on that side. Complete outer lines first!';
    }
  }
}

/// Immutable snapshot of HUD & overlay state published by [FastrisGame].
@immutable
class FastrisHudSnapshot {
  const FastrisHudSnapshot({
    required this.levelNumber,
    required this.totalLevels,
    required this.levelTitle,
    required this.levelSubtitle,
    required this.columnsRemaining,
    required this.totalTrackColumns,
    required this.slotsFilled,
    required this.totalSlots,
    required this.lives,
    required this.maxLives,
    required this.controlMode,
    required this.phase,
    this.isMuted = false,
    this.failReason,
    this.isAlignedInTargetSlot = false,
  });

  final int levelNumber;
  final int totalLevels;
  final String levelTitle;
  final String levelSubtitle;
  final int columnsRemaining;
  final int totalTrackColumns;
  final int slotsFilled;
  final int totalSlots;
  final int lives;
  final int maxLives;
  final ControlMode controlMode;
  final GamePlayPhase phase;
  final bool isMuted;
  final FailReason? failReason;
  final bool isAlignedInTargetSlot;
}
