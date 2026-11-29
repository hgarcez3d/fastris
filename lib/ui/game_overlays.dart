import 'package:material_ui/material_ui.dart';

import '../game/game_config.dart';
import '../game/game_state.dart';

/// Clean modal overlay rendered on Win or Game Over, keeping the playfield
/// partially visible behind it so players can inspect trapped outer lanes or
/// deceptive 0.78x Fake Gaps.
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
      color: const Color(0x660F172A),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isWin
                ? GameConfig.playerOrange
                : GameConfig.dangerHighlight,
            width: 2.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x330F172A),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status Badge Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: isWin
                    ? GameConfig.playerOrange.withValues(alpha: 0.14)
                    : GameConfig.dangerHighlight.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isWin ? 'LEVEL ${snapshot.levelNumber} CLEARED' : fail.shortReason,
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
            const SizedBox(height: 12),

            // Headline
            Text(
              isWin
                  ? (isFinalLevel
                      ? 'FASTRIS MASTERED!'
                      : '${snapshot.levelTitle} Complete!')
                  : fail.headline,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),

            // Detailed Explanation
            Text(
              isWin
                  ? 'All ${snapshot.totalTrackColumns} conveyor tracks locked from the outside in!'
                  : fail.explanation,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 18),

            // Primary & Secondary CTAs
            Row(
              children: [
                if (isWin) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onRetry,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: const Text(
                        'Replay',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF334155),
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
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onRetry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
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
    );
  }
}
