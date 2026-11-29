import 'package:material_ui/material_ui.dart';

import '../game/game_config.dart';
import '../game/game_state.dart';
import '../levels/levels_catalog.dart';

/// Compact portrait mobile top HUD:
/// - Level indicator + quick level picker for rapid playtesting
/// - Columns Remaining counter
/// - Control Mode toggle (Swipe/D-Pad vs 1:1 Drag)
/// - Restart button
class FastrisHudBar extends StatelessWidget {
  const FastrisHudBar({
    super.key,
    required this.snapshot,
    required this.onToggleControlMode,
    required this.onToggleMute,
    required this.onRestart,
    required this.onSelectLevel,
  });

  final FastrisHudSnapshot snapshot;
  final VoidCallback onToggleControlMode;
  final VoidCallback onToggleMute;
  final VoidCallback onRestart;
  final ValueChanged<int> onSelectLevel;

  @override
  Widget build(BuildContext context) {
    final isDrag = snapshot.controlMode == ControlMode.relativeDrag;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 7),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Brand + Level Picker Menu
                          PopupMenuButton<int>(
                            tooltip: 'Jump to Level',
                            onSelected: onSelectLevel,
                            offset: const Offset(0, 34),
                            itemBuilder: (context) => [
                              for (int i = 0; i < LevelsCatalog.all.length; i++)
                                PopupMenuItem<int>(
                                  value: i,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 22,
                                        height: 22,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: (i + 1 == snapshot.levelNumber)
                                              ? GameConfig.playerOrange
                                              : const Color(0xFFE2E8F0),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          '${i + 1}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color:
                                                (i + 1 == snapshot.levelNumber)
                                                    ? Colors.white
                                                    : const Color(0xFF0F172A),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          LevelsCatalog.all[i].title,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: GameConfig.playerOrange,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'LVL ${snapshot.levelNumber}/${snapshot.totalLevels}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 14,
                                    color: Colors.white70,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Columns Remaining Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(7),
                              border:
                                  Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.view_week_rounded,
                                  size: 13,
                                  color: GameConfig.trackBlockPrimary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${snapshot.columnsRemaining} LEFT',
                                  style: const TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Lives / Extra Life Hearts Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: snapshot.lives <= 1
                                  ? const Color(0xFFFEF2F2)
                                  : const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: snapshot.lives <= 1
                                    ? const Color(0xFFFCA5A5)
                                    : const Color(0xFF6EE7B7),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.favorite_rounded,
                                  size: 13,
                                  color: snapshot.lives <= 1
                                      ? GameConfig.dangerHighlight
                                      : GameConfig.extraLifeGreen,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${snapshot.lives}',
                                  style: TextStyle(
                                    color: snapshot.lives <= 1
                                        ? const Color(0xFF991B1B)
                                        : GameConfig.extraLifeGreenDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Switchable Control Mode Toggle
                          InkWell(
                            onTap: onToggleControlMode,
                            borderRadius: BorderRadius.circular(7),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isDrag
                                    ? GameConfig.playerOrange
                                        .withValues(alpha: 0.14)
                                    : GameConfig.trackBlockPrimary
                                        .withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: isDrag
                                      ? GameConfig.playerOrange
                                      : GameConfig.trackBlockPrimary,
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isDrag
                                        ? Icons.touch_app_rounded
                                        : Icons.gamepad_rounded,
                                    size: 13,
                                    color: isDrag
                                        ? GameConfig.playerOrangeDark
                                        : GameConfig.trackBlockDeep,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isDrag ? '1:1 DRAG' : 'D-PAD',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDrag
                                          ? GameConfig.playerOrangeDark
                                          : GameConfig.trackBlockDeep,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),

                          // Sound / Mute Toggle Button
                          SizedBox(
                            width: 30,
                            height: 30,
                            child: IconButton(
                              onPressed: onToggleMute,
                              tooltip: snapshot.isMuted
                                  ? 'Unmute Sound (M)'
                                  : 'Mute Sound (M)',
                              padding: EdgeInsets.zero,
                              style: IconButton.styleFrom(
                                backgroundColor: snapshot.isMuted
                                    ? const Color(0xFFFEE2E2)
                                    : const Color(0xFFF1F5F9),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              icon: Icon(
                                snapshot.isMuted
                                    ? Icons.volume_off_rounded
                                    : Icons.volume_up_rounded,
                                size: 16,
                                color: snapshot.isMuted
                                    ? GameConfig.dangerHighlight
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),

                          // Compact Restart Button
                          SizedBox(
                            width: 30,
                            height: 30,
                            child: IconButton(
                              onPressed: onRestart,
                              tooltip: 'Restart Level (R)',
                              padding: EdgeInsets.zero,
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(0xFFF1F5F9),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              icon: const Icon(
                                Icons.refresh_rounded,
                                size: 16,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${snapshot.levelTitle} — ${snapshot.levelSubtitle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Slots ${snapshot.slotsFilled}/${snapshot.totalSlots}',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: GameConfig.playerOrangeDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
