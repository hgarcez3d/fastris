import 'package:material_ui/material_ui.dart';

import '../game/game_config.dart';
import '../game/game_state.dart';
import 'hud_bar.dart';

/// Hero **KIKITRIS** Splash Card displaying the uploaded character + logo
/// emblem over the live animated arena!
class KikitrisTitleOverlay extends StatelessWidget {
  const KikitrisTitleOverlay({
    super.key,
    required this.onPlay,
  });

  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPlay,
      child: Container(
        color: const Color(0x78081B33),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 330),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFF0D3B75),
                width: 2.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4D081B33),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const KikiDressStripeRibbon(height: 6),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Full KIKITRIS Logo Artwork on crisp white canvas!
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 225),
                        child: Image.asset(
                          'assets/images/kikitris_logo.jpg',
                          cacheWidth: 680,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Match empty spaces • Build full straight lines!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF3B1B10),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: onPlay,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: GameConfig.playerOrange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 22),
                          label: const Text(
                            'PLAY KIKITRIS',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal overlay rendered on Win or Game Over in **KIKITRIS** dress-palette styling.
class FastrisStatusOverlay extends StatelessWidget {
  const FastrisStatusOverlay({
    super.key,
    required this.snapshot,
    required this.onRetry,
    required this.onNextLevel,
  });

  final FastrisHudSnapshot snapshot;
  final VoidCallback onRetry;
  final VoidCallback onNextLevel;

  @override
  Widget build(BuildContext context) {
    if (snapshot.phase == GamePlayPhase.playing) {
      return const SizedBox.shrink();
    }

    final isWin = snapshot.phase == GamePlayPhase.won;
    final fail = snapshot.failReason ?? FailReason.crushedByBlock;
    final isFinalLevel = snapshot.levelNumber >= snapshot.totalLevels;

    return Container(
      color: const Color(0x6E081B33),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isWin ? GameConfig.playerOrange : GameConfig.dangerHighlight,
            width: 2.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40081B33),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const KikiDressStripeRibbon(height: 5),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isWin) ...[
                    SizedBox(
                      height: 92,
                      child: Image.asset(
                        'assets/images/kikitris_logo.jpg',
                        cacheWidth: 360,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Status Badge Pill
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: isWin
                          ? GameConfig.playerOrange.withValues(alpha: 0.14)
                          : GameConfig.dangerHighlight.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isWin
                          ? 'LEVEL ${snapshot.levelNumber} CLEARED'
                          : fail.shortReason,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: isWin
                            ? GameConfig.playerOrangeDark
                            : GameConfig.dangerHighlight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Headline
                  Text(
                    isWin
                        ? (isFinalLevel
                            ? 'KIKITRIS MASTERED!'
                            : '${snapshot.levelTitle} Complete!')
                        : fail.headline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0A264D),
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Detailed Explanation
                  Text(
                    isWin
                        ? 'All ${snapshot.totalTrackColumns} columns locked into straight lines!'
                        : fail.explanation,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.38,
                      color: Color(0xFF4A3528),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Primary & Secondary CTAs
                  Row(
                    children: [
                      if (isWin) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onRetry,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              side: const BorderSide(color: Color(0xFFD8C8AE)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            child: const Text(
                              'Replay',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF3B1B10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: onNextLevel,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: GameConfig.playerOrange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            icon: Icon(
                              isFinalLevel
                                  ? Icons.replay_circle_filled_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                            label: Text(
                              isFinalLevel ? 'Play From Lvl 1' : 'Next Level',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: onRetry,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0A264D),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text(
                              'Try Again',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
