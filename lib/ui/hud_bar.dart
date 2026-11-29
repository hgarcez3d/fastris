import 'package:material_ui/material_ui.dart';

import '../game/game_config.dart';
import '../game/game_state.dart';
import '../levels/levels_catalog.dart';

/// Signature horizontal stripe ribbon inspired by Kiki's striped dress!
class KikiDressStripeRibbon extends StatelessWidget {
  const KikiDressStripeRibbon({super.key, this.height = 3.5});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: const Row(
        children: [
          Expanded(flex: 3, child: ColoredBox(color: Color(0xFF2284A8))), // Petrol Teal
          Expanded(flex: 1, child: ColoredBox(color: Color(0xFFFFFDF9))), // Ivory Cream
          Expanded(flex: 2, child: ColoredBox(color: Color(0xFF3B1B10))), // Espresso
          Expanded(flex: 3, child: ColoredBox(color: Color(0xFFF5820D))), // Ochre Gold
          Expanded(flex: 1, child: ColoredBox(color: Color(0xFFFFFDF9))), // Ivory Cream
          Expanded(flex: 3, child: ColoredBox(color: Color(0xFFD64B31))), // Terracotta Rust
          Expanded(flex: 3, child: ColoredBox(color: Color(0xFF0D3B75))), // Deep Navy
        ],
      ),
    );
  }
}

/// Top portrait HUD featuring the **KIKITRIS** emblem, Level selector,
/// Columns Left, Lives Hearts, Control Mode toggle, Mute, and Restart!
class FastrisHudBar extends StatelessWidget {
  const FastrisHudBar({
    super.key,
    required this.snapshot,
    required this.onShowLogoSplash,
    required this.onToggleControlMode,
    required this.onToggleMute,
    required this.onRestart,
    required this.onSelectLevel,
  });

  final FastrisHudSnapshot snapshot;
  final VoidCallback onShowLogoSplash;
  final VoidCallback onToggleControlMode;
  final VoidCallback onToggleMute;
  final VoidCallback onRestart;
  final ValueChanged<int> onSelectLevel;

  @override
  Widget build(BuildContext context) {
    final isDrag = snapshot.controlMode == ControlMode.relativeDrag;

    return Container(
      color: const Color(0xFFFFFDF9),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    return FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minWidth: constraints.maxWidth),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // KIKITRIS Logo Badge (tap to view full Logo Splash!)
                                InkWell(
                                  onTap: onShowLogoSplash,
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 30,
                                    padding: const EdgeInsets.only(
                                      left: 3,
                                      right: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFF0D3B75),
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          child: Image.asset(
                                            'assets/images/kikitris_logo.jpg',
                                            width: 24,
                                            height: 24,
                                            cacheWidth: 96,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        const Text(
                                          'KIKITRIS',
                                          style: TextStyle(
                                            color: Color(0xFF0A264D),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),

                                // Level Picker Menu
                                PopupMenuButton<int>(
                                  tooltip: 'Jump to Level',
                                  onSelected: onSelectLevel,
                                  offset: const Offset(0, 34),
                                  itemBuilder: (context) => [
                                    for (int i = 0;
                                        i < LevelsCatalog.all.length;
                                        i++)
                                      PopupMenuItem<int>(
                                        value: i,
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 22,
                                              height: 22,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: (i + 1 ==
                                                        snapshot.levelNumber)
                                                    ? GameConfig.playerOrange
                                                    : const Color(0xFFEAE1CF),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                '${i + 1}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  color: (i + 1 ==
                                                          snapshot.levelNumber)
                                                      ? Colors.white
                                                      : const Color(0xFF0A264D),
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
                                      horizontal: 7,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0A264D),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'LVL ${snapshot.levelNumber}/${snapshot.totalLevels}',
                                          style: const TextStyle(
                                            color: Color(0xFFFFCA28),
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 13,
                                          color: Colors.white70,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),

                                // Columns Remaining Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF6EFE2),
                                    borderRadius: BorderRadius.circular(7),
                                    border: Border.all(
                                      color: const Color(0xFFD8C8AE),
                                    ),
                                  ),
                                  child: Text(
                                    '${snapshot.columnsRemaining} LEFT',
                                    style: const TextStyle(
                                      color: Color(0xFF210E08),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),

                                // Lives Hearts Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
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
                                        size: 12.5,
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
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Switchable Control Mode Toggle
                                InkWell(
                                  onTap: onToggleControlMode,
                                  borderRadius: BorderRadius.circular(7),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDrag
                                          ? GameConfig.playerOrange
                                              .withValues(alpha: 0.15)
                                          : const Color(0xFF2284A8)
                                              .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(7),
                                      border: Border.all(
                                        color: isDrag
                                            ? GameConfig.playerOrange
                                            : const Color(0xFF2284A8),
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
                                              : const Color(0xFF0F5673),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          isDrag ? '1:1 DRAG' : 'D-PAD',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: isDrag
                                                ? GameConfig.playerOrangeDark
                                                : const Color(0xFF0F5673),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),

                                // Mute Toggle
                                SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: IconButton(
                                    onPressed: onToggleMute,
                                    tooltip: snapshot.isMuted
                                        ? 'Unmute Sound (M)'
                                        : 'Mute Sound (M)',
                                    padding: EdgeInsets.zero,
                                    style: IconButton.styleFrom(
                                      backgroundColor: snapshot.isMuted
                                          ? const Color(0xFFFEE2E2)
                                          : const Color(0xFFF6EFE2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                    ),
                                    icon: Icon(
                                      snapshot.isMuted
                                          ? Icons.volume_off_rounded
                                          : Icons.volume_up_rounded,
                                      size: 15,
                                      color: snapshot.isMuted
                                          ? GameConfig.dangerHighlight
                                          : const Color(0xFF0A264D),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),

                                // Restart Button
                                SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: IconButton(
                                    onPressed: onRestart,
                                    tooltip: 'Restart Level (R)',
                                    padding: EdgeInsets.zero,
                                    style: IconButton.styleFrom(
                                      backgroundColor: const Color(0xFFF6EFE2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 15,
                                      color: Color(0xFF0A264D),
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
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5C4332),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Slots ${snapshot.slotsFilled}/${snapshot.totalSlots}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: GameConfig.playerOrangeDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const KikiDressStripeRibbon(height: 3.5),
        ],
      ),
    );
  }
}
