import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/speakora_catalog.dart';
import '../models/word_item.dart';
import '../state/speakora_state.dart';
import '../theme/speakora_theme.dart';
import '../widgets/logout_dialog.dart';

/// Home screen designed for clarity, quick navigation, and comfortable mobile use.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenLibrary,
    required this.onOpenStudio,
    required this.onOpenCategory,
    required this.onOpenDrills,
    required this.onOpenProgress,
    this.onOpenDrillsTab,
    this.onSignOut,
  });

  final SpeakoraState state;
  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenStudio;
  final ValueChanged<String> onOpenCategory;
  final VoidCallback onOpenDrills;
  final VoidCallback onOpenProgress;
  final ValueChanged<int>? onOpenDrillsTab;
  final VoidCallback? onSignOut;

  String _greetingText() {
    final hour = DateTime.now().hour;
    final base = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final firstName = state.userName.trim().split(RegExp(r'\s+')).first;
    return firstName.isNotEmpty ? '$base, $firstName' : base;
  }

  @override
  Widget build(BuildContext context) {
    final wordOfDay = state.wordOfTheDay;
    final showResumeCard = state.selectedWord.id != wordOfDay.id;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          _BrandHeader(
            greeting: _greetingText(),
            accent: state.accent,
            streakDays: state.streakDays,
            onToggleAccent: () {
              HapticFeedback.selectionClick();
              state.setAccent(
                state.accent == Accent.us ? Accent.uk : Accent.us,
              );
            },
            onLogout: onSignOut == null
                ? null
                : () async {
                    final ok = await showLogoutConfirmDialog(context);
                    if (ok) onSignOut!();
                  },
          ),
          const SizedBox(height: 20),
          _SectionHeading(
            title: 'Word of the Day',
            trailing: '${state.accent.label} · ${wordOfDay.difficulty.label}',
          ),
          const SizedBox(height: 10),
          _WordOfDayCard(
            word: wordOfDay,
            accent: state.accent,
            showIpa: state.showIpa,
            onPractice: () {
              HapticFeedback.lightImpact();
              state.selectWord(wordOfDay);
              onOpenStudio();
            },
          ),
          const SizedBox(height: 22),
          const _SectionHeading(
            title: 'Quick Navigation',
            trailing: 'Jump right in',
          ),
          const SizedBox(height: 10),
          _QuickNavGrid(
            onOpenStudio: () {
              HapticFeedback.selectionClick();
              onOpenStudio();
            },
            onOpenLibrary: () {
              HapticFeedback.selectionClick();
              onOpenLibrary();
            },
            onOpenDrills: () {
              HapticFeedback.selectionClick();
              onOpenDrills();
            },
            onOpenProgress: () {
              HapticFeedback.selectionClick();
              onOpenProgress();
            },
          ),
          const SizedBox(height: 22),
          _SectionHeading(
            title: "Today's Goal",
            trailing: 'Level ${state.currentLevel} · ${state.xp} XP',
          ),
          const SizedBox(height: 10),
          _DailyGoalCard(
            state: state,
            onContinue: onOpenStudio,
          ),
          if (showResumeCard) ...[
            const SizedBox(height: 10),
            _ResumeWordCard(
              word: state.selectedWord,
              accent: state.accent,
              showIpa: state.showIpa,
              bestScore: state.bestScoreFor(state.selectedWord.id),
              onTap: onOpenStudio,
            ),
          ],
          const SizedBox(height: 22),
          _SectionHeading(
            title: 'Practice Categories',
            trailing: '${state.masteredCount}/${state.allWords.length} mastered',
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: kSpeakoraCategories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.12,
            ),
            itemBuilder: (context, index) {
              final cat = kSpeakoraCategories[index];
              final total = state.totalCountInCategory(cat.id);
              final done = state.masteredCountInCategory(cat.id);
              final ratio = total == 0 ? 0.0 : done / total;
              return _CategoryTile(
                category: cat,
                done: done,
                total: total,
                progress: ratio,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onOpenCategory(cat.id);
                },
              );
            },
          ),
          const SizedBox(height: 22),
          const _SectionHeading(
            title: 'Learning Activities',
            trailing: 'Speak, listen & master',
          ),
          const SizedBox(height: 10),
          _LearningActivitiesGrid(
            quizCorrect: state.quizCorrect,
            quizTotal: state.quizTotal,
            twistersDone: state.masteredTwisters.length,
            twistersTotal: kTongueTwisters.length,
            masteredWords: state.masteredCount,
            totalWords: state.allWords.length,
            onOpenStudio: () {
              HapticFeedback.selectionClick();
              onOpenStudio();
            },
            onOpenDrillsTab: (tabIndex) {
              HapticFeedback.selectionClick();
              if (onOpenDrillsTab != null) {
                onOpenDrillsTab!(tabIndex);
              } else {
                onOpenDrills();
              }
            },
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({
    required this.greeting,
    required this.accent,
    required this.streakDays,
    required this.onToggleAccent,
    this.onLogout,
  });

  final String greeting;
  final Accent accent;
  final int streakDays;
  final VoidCallback onToggleAccent;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: SpeakoraTheme.brandGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: SpeakoraTheme.primary.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.graphic_eq_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Speakora',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: SpeakoraTheme.ink,
                ),
              ),
              Text(
                '$greeting · ready to speak?',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: SpeakoraTheme.inkMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Material(
          color: SpeakoraTheme.primarySoft,
          borderRadius: BorderRadius.circular(99),
          child: InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: onToggleAccent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: SpeakoraTheme.primary.withValues(alpha: 0.22),
                ),
              ),
              child: Text(
                accent.code,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: SpeakoraTheme.primary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: SpeakoraTheme.accentCoral.withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 15,
                color: SpeakoraTheme.accentCoral,
              ),
              const SizedBox(width: 2),
              Text(
                '${streakDays}d',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: SpeakoraTheme.accentCoral,
                ),
              ),
            ],
          ),
        ),
        if (onLogout != null) ...[
          const SizedBox(width: 4),
          IconButton(
            key: const Key('home-logout-btn'),
            tooltip: 'Log out',
            onPressed: onLogout,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            padding: const EdgeInsets.all(6),
            style: IconButton.styleFrom(
              backgroundColor: SpeakoraTheme.surface,
              side: const BorderSide(color: SpeakoraTheme.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            icon: const Icon(
              Icons.logout_rounded,
              size: 17,
              color: SpeakoraTheme.inkMuted,
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.trailing,
  });

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              color: SpeakoraTheme.ink,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              trailing!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: SpeakoraTheme.inkMuted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickNavGrid extends StatelessWidget {
  const _QuickNavGrid({
    required this.onOpenStudio,
    required this.onOpenLibrary,
    required this.onOpenDrills,
    required this.onOpenProgress,
  });

  final VoidCallback onOpenStudio;
  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenDrills;
  final VoidCallback onOpenProgress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionTile(
            label: 'Studio',
            icon: Icons.mic_rounded,
            color: SpeakoraTheme.primary,
            softColor: SpeakoraTheme.primarySoft,
            onTap: onOpenStudio,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionTile(
            label: 'Library',
            icon: Icons.menu_book_rounded,
            color: SpeakoraTheme.secondary,
            softColor: const Color(0xFFE0F2FE),
            onTap: onOpenLibrary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionTile(
            label: 'Drills',
            icon: Icons.hearing_rounded,
            color: SpeakoraTheme.accentCoral,
            softColor: const Color(0xFFFFF7ED),
            onTap: onOpenDrills,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionTile(
            label: 'Progress',
            icon: Icons.bar_chart_rounded,
            color: SpeakoraTheme.success,
            softColor: SpeakoraTheme.successSoft,
            onTap: onOpenProgress,
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.softColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color softColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SpeakoraTheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SpeakoraTheme.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: softColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: SpeakoraTheme.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({
    required this.state,
    required this.onContinue,
  });

  final SpeakoraState state;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final progress = state.dailyProgress;
    final remaining = (state.dailyGoal - state.todayPracticed).clamp(0, 99);
    final complete = progress >= 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SpeakoraTheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: complete
              ? SpeakoraTheme.success.withValues(alpha: 0.4)
              : SpeakoraTheme.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 7,
                      backgroundColor: complete
                          ? SpeakoraTheme.successSoft
                          : SpeakoraTheme.primarySoft,
                      color: complete
                          ? SpeakoraTheme.success
                          : SpeakoraTheme.primary,
                      strokeCap: StrokeCap.round,
                    ),
                    Center(
                      child: Text(
                        '${state.todayPracticed}/${state.dailyGoal}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: SpeakoraTheme.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      complete
                          ? 'Daily goal reached'
                          : 'Keep your streak growing',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: SpeakoraTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      complete
                          ? 'Great work today! Try a quick drill to earn bonus XP.'
                          : '$remaining more word${remaining == 1 ? '' : 's'} left to finish today.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.3,
                        color: SpeakoraTheme.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: onContinue,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        minimumSize: const Size(0, 34),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        backgroundColor: complete
                            ? SpeakoraTheme.successSoft
                            : SpeakoraTheme.primarySoft,
                        foregroundColor: complete
                            ? SpeakoraTheme.success
                            : SpeakoraTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: Icon(
                        complete
                            ? Icons.check_circle_outline_rounded
                            : Icons.play_arrow_rounded,
                        size: 16,
                      ),
                      label: Text(
                        complete ? 'Keep practicing' : 'Start session',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: SpeakoraTheme.border),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              const Text(
                'Daily target:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: SpeakoraTheme.inkMuted,
                ),
              ),
              ...[5, 8, 12, 15].map((goal) {
                final active = state.dailyGoal == goal;
                return InkWell(
                  key: Key('home-goal-$goal'),
                  borderRadius: BorderRadius.circular(99),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    state.setDailyGoal(goal);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? SpeakoraTheme.primary
                          : SpeakoraTheme.background,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: active
                            ? SpeakoraTheme.primary
                            : SpeakoraTheme.border,
                      ),
                    ),
                    child: Text(
                      '$goal',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: active ? Colors.white : SpeakoraTheme.inkMuted,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResumeWordCard extends StatelessWidget {
  const _ResumeWordCard({
    required this.word,
    required this.accent,
    required this.showIpa,
    required this.onTap,
    this.bestScore,
  });

  final WordItem word;
  final Accent accent;
  final bool showIpa;
  final int? bestScore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SpeakoraTheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SpeakoraTheme.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: SpeakoraTheme.primarySoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.history_rounded,
                  color: SpeakoraTheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CONTINUE PRACTICING',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: SpeakoraTheme.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${word.word} · ${showIpa ? word.ipaFor(accent) : word.respelling}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: SpeakoraTheme.ink,
                      ),
                    ),
                  ],
                ),
              ),
              if (bestScore != null) ...[
                const SizedBox(width: 8),
                Text(
                  '$bestScore%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: SpeakoraTheme.scoreColor(bestScore!),
                  ),
                ),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: SpeakoraTheme.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WordOfDayCard extends StatelessWidget {
  const _WordOfDayCard({
    required this.word,
    required this.accent,
    required this.showIpa,
    required this.onPractice,
  });

  final WordItem word;
  final Accent accent;
  final bool showIpa;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: SpeakoraTheme.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: SpeakoraTheme.primary.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -32,
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              right: 28,
              bottom: -48,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'WORD OF THE DAY',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            accent.code,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    word.word,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    showIpa ? word.ipaFor(accent) : word.respelling,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: word.syllables.map((s) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: s.stressed
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          s.stressed ? s.text.toUpperCase() : s.text,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                s.stressed ? FontWeight.w800 : FontWeight.w600,
                            color: s.stressed
                                ? SpeakoraTheme.primary
                                : Colors.white,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    word.meaning,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('practice-word-of-day'),
                      onPressed: onPractice,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: SpeakoraTheme.primaryDark,
                      ),
                      icon: const Icon(Icons.mic_rounded, size: 19),
                      label: const Text('Practice now'),
                    ),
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

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.done,
    required this.total,
    required this.progress,
    required this.onTap,
  });

  final PronunciationCategory category;
  final int done;
  final int total;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SpeakoraTheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SpeakoraTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: category.softColor,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(category.icon, color: category.color, size: 20),
                  ),
                  const Spacer(),
                  if (total > 0 && done >= total)
                    Icon(
                      Icons.verified_rounded,
                      size: 16,
                      color: category.color,
                    )
                  else
                    Text(
                      '$done/$total',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: SpeakoraTheme.inkMuted,
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: SpeakoraTheme.ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    category.subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: SpeakoraTheme.inkMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: category.softColor,
                      color: category.color,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LearningActivitiesGrid extends StatelessWidget {
  const _LearningActivitiesGrid({
    required this.quizCorrect,
    required this.quizTotal,
    required this.twistersDone,
    required this.twistersTotal,
    required this.masteredWords,
    required this.totalWords,
    required this.onOpenStudio,
    required this.onOpenDrillsTab,
  });

  final int quizCorrect;
  final int quizTotal;
  final int twistersDone;
  final int twistersTotal;
  final int masteredWords;
  final int totalWords;
  final VoidCallback onOpenStudio;
  final ValueChanged<int> onOpenDrillsTab;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ActivityCard(
                key: const Key('activity-speak-score'),
                title: 'Speak & Score',
                subtitle: '$masteredWords/$totalWords mastered',
                icon: Icons.mic_rounded,
                color: SpeakoraTheme.primary,
                softColor: SpeakoraTheme.primarySoft,
                onTap: onOpenStudio,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActivityCard(
                key: const Key('activity-minimal-pairs'),
                title: 'Minimal Pairs',
                subtitle: quizTotal == 0
                    ? 'Ship vs. sheep'
                    : '$quizCorrect/$quizTotal right',
                icon: Icons.hearing_rounded,
                color: SpeakoraTheme.secondary,
                softColor: const Color(0xFFE0F2FE),
                onTap: () => onOpenDrillsTab(0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActivityCard(
                key: const Key('activity-twisters'),
                title: 'Tongue Twisters',
                subtitle: '$twistersDone/$twistersTotal mastered',
                icon: Icons.bolt_rounded,
                color: SpeakoraTheme.accentCoral,
                softColor: const Color(0xFFFFF7ED),
                onTap: () => onOpenDrillsTab(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActivityCard(
                key: const Key('activity-ipa-guide'),
                title: 'IPA Sound Guide',
                subtitle: '12 key sounds',
                icon: Icons.record_voice_over_rounded,
                color: SpeakoraTheme.success,
                softColor: SpeakoraTheme.successSoft,
                onTap: () => onOpenDrillsTab(2),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.softColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color softColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SpeakoraTheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: softColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: SpeakoraTheme.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: SpeakoraTheme.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
