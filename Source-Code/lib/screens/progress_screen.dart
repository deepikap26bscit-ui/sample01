import 'package:material_ui/material_ui.dart';

import '../models/word_item.dart';
import '../state/speakora_state.dart';
import '../theme/speakora_theme.dart';
import '../widgets/logout_dialog.dart';

/// Progress dashboard: streak, XP, weekly chart, achievements, and preferences.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.state,
    required this.onOpenWord,
    this.onSignOut,
  });

  final SpeakoraState state;
  final VoidCallback onOpenWord;
  final VoidCallback? onSignOut;

  Future<void> _confirmReset(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SpeakoraTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Reset progress?'),
        content: const Text(
          'This clears your saved scores, bookmarks, XP, and mastered twisters.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: SpeakoraTheme.danger,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await state.resetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final weekly = state.weeklyPractice;
    final maxBar = weekly.reduce((a, b) => a > b ? a : b).clamp(1, 999);
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayIdx = DateTime.now().weekday - 1;

    final badges = <(String, IconData, bool)>[
      ('First Score', Icons.mic_rounded, state.bestScores.isNotEmpty),
      ('3-Day Streak', Icons.local_fire_department_rounded, state.streakDays >= 3),
      ('Sharp Ear', Icons.hearing_rounded, state.quizCorrect >= 3),
      ('Twister Pro', Icons.bolt_rounded, state.masteredTwisters.isNotEmpty),
      ('5 Mastered', Icons.workspace_premium_rounded, state.masteredCount >= 5),
      ('Word Maker', Icons.edit_note_rounded, state.customWords.isNotEmpty),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Your Progress')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
        children: [
          _LevelHeroCard(state: state),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Streak',
                  value: '${state.streakDays}d',
                  icon: Icons.local_fire_department_rounded,
                  color: SpeakoraTheme.accentCoral,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Total XP',
                  value: '${state.xp}',
                  icon: Icons.stars_rounded,
                  color: SpeakoraTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Mastered',
                  value: '${state.masteredCount}',
                  icon: Icons.verified_rounded,
                  color: SpeakoraTheme.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Avg Score',
                  value: state.bestScores.isEmpty
                      ? '—'
                      : '${state.averageAccuracy}%',
                  icon: Icons.analytics_outlined,
                  color: SpeakoraTheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: SpeakoraTheme.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: SpeakoraTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Weekly practice',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: SpeakoraTheme.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${state.weeklyTotal} total',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: SpeakoraTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (i) {
                      final count = weekly[i];
                      final h = (count / maxBar) * 80;
                      final isToday = i == todayIdx;
                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isToday
                                    ? SpeakoraTheme.primary
                                    : SpeakoraTheme.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 22,
                              height: h.clamp(6, 80),
                              decoration: BoxDecoration(
                                color: isToday
                                    ? SpeakoraTheme.primary
                                    : SpeakoraTheme.primarySoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              days[i],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isToday
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isToday
                                    ? SpeakoraTheme.ink
                                    : SpeakoraTheme.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Achievements',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: SpeakoraTheme.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${badges.where((b) => b.$3).length}/${badges.length} unlocked',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: SpeakoraTheme.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: badges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, idx) {
              final b = badges[idx];
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: b.$3
                      ? SpeakoraTheme.primarySoft
                      : SpeakoraTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: b.$3
                        ? SpeakoraTheme.primary.withValues(alpha: 0.35)
                        : SpeakoraTheme.border,
                  ),
                ),
                child: Stack(
                  children: [
                    if (b.$3)
                      const Positioned(
                        right: 0,
                        top: 0,
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: SpeakoraTheme.success,
                        ),
                      ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            b.$2,
                            size: 26,
                            color: b.$3
                                ? SpeakoraTheme.primary
                                : SpeakoraTheme.inkMuted
                                    .withValues(alpha: 0.45),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            b.$1,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: b.$3
                                  ? SpeakoraTheme.ink
                                  : SpeakoraTheme.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (state.savedWords.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text(
              'Saved words',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: SpeakoraTheme.ink,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: state.savedWords.map((w) {
                return ActionChip(
                  label: Text(w.word),
                  avatar: const Icon(
                    Icons.bookmark_rounded,
                    size: 16,
                    color: SpeakoraTheme.primary,
                  ),
                  backgroundColor: SpeakoraTheme.surface,
                  onPressed: () {
                    state.selectWord(w);
                    onOpenWord();
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 18),
          Material(
            color: SpeakoraTheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: SpeakoraTheme.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Preferences',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: SpeakoraTheme.ink,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Preferred accent',
                        style: TextStyle(
                          fontSize: 14,
                          color: SpeakoraTheme.ink,
                        ),
                      ),
                    ),
                    SegmentedButton<Accent>(
                      segments: const [
                        ButtonSegment(value: Accent.us, label: Text('US')),
                        ButtonSegment(value: Accent.uk, label: Text('UK')),
                      ],
                      selected: {state.accent},
                      onSelectionChanged: (set) => state.setAccent(set.first),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Daily word goal',
                  style: TextStyle(
                    fontSize: 14,
                    color: SpeakoraTheme.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [5, 8, 12, 15].map((goal) {
                    final active = state.dailyGoal == goal;
                    return ChoiceChip(
                      label: Text('$goal words'),
                      selected: active,
                      onSelected: (_) => state.setDailyGoal(goal),
                      selectedColor: SpeakoraTheme.primarySoft,
                    );
                  }).toList(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Show IPA transcription',
                    style: TextStyle(fontSize: 14),
                  ),
                  value: state.showIpa,
                  onChanged: (_) => state.toggleShowIpa(),
                ),
                const Divider(color: SpeakoraTheme.border),
                if (onSignOut != null) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.account_circle_outlined,
                      color: SpeakoraTheme.primary,
                    ),
                    title: Text(
                      state.userName.isNotEmpty
                          ? state.userName
                          : state.userEmail.isNotEmpty
                              ? state.userEmail
                              : 'Speakora Learner',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      state.userName.isNotEmpty && state.userEmail.isNotEmpty
                          ? state.userEmail
                          : 'Signed in locally',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    trailing: TextButton.icon(
                      key: const Key('progress-logout-btn'),
                      onPressed: () async {
                        final ok = await showLogoutConfirmDialog(context);
                        if (ok) onSignOut!();
                      },
                      icon: const Icon(Icons.logout_rounded, size: 16),
                      label: const Text('Log out'),
                    ),
                  ),
                  const Divider(color: SpeakoraTheme.border),
                ],
                TextButton.icon(
                  onPressed: () => _confirmReset(context),
                  icon: const Icon(
                    Icons.restart_alt_rounded,
                    color: SpeakoraTheme.danger,
                  ),
                  label: const Text(
                    'Reset practice progress',
                    style: TextStyle(color: SpeakoraTheme.danger),
                  ),
                ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelHeroCard extends StatelessWidget {
  const _LevelHeroCard({required this.state});

  final SpeakoraState state;

  @override
  Widget build(BuildContext context) {
    final remainingXp = state.xpForNextLevel - state.xpIntoLevel;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: SpeakoraTheme.heroGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: SpeakoraTheme.primary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${state.currentLevel} Speaker',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$remainingXp XP to Level ${state.currentLevel + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.86),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${state.xp} XP',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: state.levelProgress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.22),
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: SpeakoraTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SpeakoraTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: SpeakoraTheme.ink,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: SpeakoraTheme.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
