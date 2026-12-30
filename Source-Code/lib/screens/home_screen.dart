import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/speakora_catalog.dart';
import '../models/word_item.dart';
import '../state/speakora_state.dart';
import '../theme/speakora_theme.dart';

/// Home discovery screen: daily goal, Word of the Day, and categories.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenStudio,
    required this.onOpenCategory,
    required this.onOpenDrills,
  });

  final SpeakoraState state;
  final VoidCallback onOpenStudio;
  final ValueChanged<String> onOpenCategory;
  final VoidCallback onOpenDrills;

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning · speak clearly';
    if (hour < 17) return 'Good afternoon · keep practicing';
    return 'Good evening · daily warm-up';
  }

  @override
  Widget build(BuildContext context) {
    final wordOfDay = state.wordOfTheDay;
    final showResumeCard = state.selectedWord.id != wordOfDay.id;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: SpeakoraTheme.brandGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: SpeakoraTheme.primary.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.graphic_eq_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Speakora',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: SpeakoraTheme.ink,
                      ),
                    ),
                    Text(
                      _greetingText(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: SpeakoraTheme.inkMuted,
                        fontWeight: FontWeight.w500,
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
                  onTap: () {
                    HapticFeedback.selectionClick();
                    state.setAccent(
                      state.accent == Accent.us ? Accent.uk : Accent.us,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: SpeakoraTheme.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      state.accent.code,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: SpeakoraTheme.accentCoral.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 16,
                      color: SpeakoraTheme.accentCoral,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${state.streakDays}d',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: SpeakoraTheme.accentCoral,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _DailyGoalCard(state: state, onContinue: onOpenStudio),
          if (showResumeCard) ...[
            const SizedBox(height: 12),
            _ResumeWordCard(
              word: state.selectedWord,
              accent: state.accent,
              showIpa: state.showIpa,
              bestScore: state.bestScoreFor(state.selectedWord.id),
              onTap: onOpenStudio,
            ),
          ],
          const SizedBox(height: 18),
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
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Practice categories',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: SpeakoraTheme.ink,
                  ),
                ),
              ),
              Text(
                '${state.masteredCount}/${state.allWords.length} mastered',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: SpeakoraTheme.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                onTap: () => onOpenCategory(cat.id),
              );
            },
          ),
          const SizedBox(height: 20),
          _DrillBanner(onOpenDrills: onOpenDrills),
        ],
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

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SpeakoraTheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: SpeakoraTheme.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 66,
            height: 66,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 7,
                  backgroundColor: SpeakoraTheme.primarySoft,
                  color: progress >= 1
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
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily Goal',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: SpeakoraTheme.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  remaining == 0
                      ? 'Goal complete! Keep your streak alive.'
                      : '$remaining more word${remaining == 1 ? '' : 's'} to reach today\'s goal',
                  style: const TextStyle(
                    fontSize: 13,
                    color: SpeakoraTheme.inkMuted,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onContinue,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.padded,
                    backgroundColor: progress >= 1
                        ? SpeakoraTheme.successSoft
                        : SpeakoraTheme.primarySoft,
                    foregroundColor: progress >= 1
                        ? SpeakoraTheme.success
                        : SpeakoraTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: Icon(
                    progress >= 1
                        ? Icons.check_circle_outline_rounded
                        : Icons.arrow_forward_rounded,
                    size: 16,
                  ),
                  label: Text(
                    progress >= 1 ? 'Keep practicing' : 'Open Studio',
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
                  Icons.play_arrow_rounded,
                  color: SpeakoraTheme.primary,
                  size: 22,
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
                      '${word.word}  ·  ${showIpa ? word.ipaFor(accent) : word.respelling}',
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
                    '${accent.code} · ${word.difficulty.label}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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
                    fontWeight: s.stressed ? FontWeight.w800 : FontWeight.w600,
                    color: s.stressed ? SpeakoraTheme.primary : Colors.white,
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

class _DrillBanner extends StatelessWidget {
  const _DrillBanner({required this.onOpenDrills});

  final VoidCallback onOpenDrills;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SpeakoraTheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onOpenDrills,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: SpeakoraTheme.secondary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.hearing_rounded,
                  color: SpeakoraTheme.secondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Minimal Pairs & Twisters',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: SpeakoraTheme.ink,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Train tricky contrasts like ship vs. sheep',
                      style: TextStyle(
                        fontSize: 12,
                        color: SpeakoraTheme.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: SpeakoraTheme.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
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
