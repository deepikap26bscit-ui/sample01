import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/speakora_catalog.dart';
import '../state/speakora_state.dart';
import '../theme/speakora_theme.dart';

/// Interactive drills for Minimal Pairs, Tongue Twisters, and IPA Phonemes.
class DrillsScreen extends StatefulWidget {
  const DrillsScreen({
    super.key,
    required this.state,
    this.selectedTab,
    this.onTabChanged,
  });

  final SpeakoraState state;
  final int? selectedTab;
  final ValueChanged<int>? onTabChanged;

  @override
  State<DrillsScreen> createState() => _DrillsScreenState();
}

class _DrillsScreenState extends State<DrillsScreen> {
  int _localTab = 0;
  int _pairIndex = 0;
  bool _askSecond = false;
  bool? _lastCorrect;
  int? _pickedOption;

  int get _tab => widget.selectedTab ?? _localTab;

  void _selectTab(int index) {
    if (widget.onTabChanged != null) {
      widget.onTabChanged!(index);
    } else {
      setState(() => _localTab = index);
    }
  }

  void _pickPairOption(int optionIndex) {
    if (_lastCorrect != null) return;
    final expected = _askSecond ? 1 : 0;
    final correct = optionIndex == expected;
    HapticFeedback.lightImpact();
    setState(() {
      _pickedOption = optionIndex;
      _lastCorrect = correct;
    });
    widget.state.recordQuizAnswer(correct: correct);
  }

  void _nextPair() {
    setState(() {
      _pairIndex = (_pairIndex + 1) % kMinimalPairs.length;
      _askSecond = (_pairIndex * 3 + 1) % 2 == 0;
      _lastCorrect = null;
      _pickedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sound Drills')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: SpeakoraTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: SpeakoraTheme.border),
              ),
              child: Row(
                children: [
                  _TabPill(
                    label: 'Pairs',
                    selected: _tab == 0,
                    onTap: () => _selectTab(0),
                  ),
                  _TabPill(
                    label: 'Twisters',
                    selected: _tab == 1,
                    onTap: () => _selectTab(1),
                  ),
                  _TabPill(
                    label: 'IPA Guide',
                    selected: _tab == 2,
                    onTap: () => _selectTab(2),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: switch (_tab) {
                0 => _buildMinimalPairs(),
                1 => _buildTwisters(),
                _ => _buildPhonemeGuide(),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalPairs() {
    final pair = kMinimalPairs[_pairIndex];
    final targetIpa = _askSecond ? pair.secondIpa : pair.firstIpa;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: SpeakoraTheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: SpeakoraTheme.border),
          ),
          child: Column(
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
                        color: SpeakoraTheme.primarySoft,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        pair.contrast,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: SpeakoraTheme.primary,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.state.quizTotal > 0) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: SpeakoraTheme.successSoft,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${((widget.state.quizCorrect / widget.state.quizTotal) * 100).round()}%',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: SpeakoraTheme.success,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          'Score: ${widget.state.quizCorrect}/${widget.state.quizTotal}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: SpeakoraTheme.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Which word matches this IPA?',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: SpeakoraTheme.inkMuted,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                targetIpa,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: SpeakoraTheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _PairOptionButton(
                      key: const Key('pair-option-0'),
                      word: pair.first,
                      selected: _pickedOption == 0,
                      isCorrectOption: !_askSecond,
                      revealed: _lastCorrect != null,
                      onTap: () => _pickPairOption(0),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PairOptionButton(
                      key: const Key('pair-option-1'),
                      word: pair.second,
                      selected: _pickedOption == 1,
                      isCorrectOption: _askSecond,
                      revealed: _lastCorrect != null,
                      onTap: () => _pickPairOption(1),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: _lastCorrect == null
                    ? const SizedBox.shrink()
                    : Column(
                        children: [
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: _lastCorrect!
                                  ? SpeakoraTheme.successSoft
                                  : SpeakoraTheme.warningSoft,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _lastCorrect!
                                      ? 'Spot on! +10 XP'
                                      : 'Almost — try noticing the vowel/consonant shape.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: _lastCorrect!
                                        ? SpeakoraTheme.success
                                        : SpeakoraTheme.warning,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pair.tip,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.35,
                                    color: SpeakoraTheme.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _nextPair,
                              icon: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                              ),
                              label: const Text('Next pair'),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'All minimal pairs',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: SpeakoraTheme.ink,
          ),
        ),
        const SizedBox(height: 10),
        ...kMinimalPairs.asMap().entries.map((entry) {
          final idx = entry.key;
          final p = entry.value;
          final active = idx == _pairIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () {
                setState(() {
                  _pairIndex = idx;
                  _askSecond = idx.isOdd;
                  _lastCorrect = null;
                  _pickedOption = null;
                });
              },
              tileColor: SpeakoraTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: active ? SpeakoraTheme.primary : SpeakoraTheme.border,
                ),
              ),
              title: Text(
                '${p.first}  vs.  ${p.second}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: SpeakoraTheme.ink,
                ),
              ),
              subtitle: Text(
                '${p.firstIpa} · ${p.secondIpa}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Text(
                p.contrast,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: SpeakoraTheme.primary,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTwisters() {
    final total = kTongueTwisters.length;
    final done = kTongueTwisters
        .where((t) => widget.state.isTwisterMastered(t.id))
        .length;
    final ratio = total == 0 ? 0.0 : done / total;

    return ListView.separated(
      key: const ValueKey('drills-twisters'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: total + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SpeakoraTheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: SpeakoraTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Twister mastery',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: SpeakoraTheme.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$done / $total',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: SpeakoraTheme.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 7,
                    backgroundColor: SpeakoraTheme.successSoft,
                    color: SpeakoraTheme.success,
                  ),
                ),
              ],
            ),
          );
        }
        final t = kTongueTwisters[index - 1];
        final mastered = widget.state.isTwisterMastered(t.id);

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SpeakoraTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: mastered ? SpeakoraTheme.success : SpeakoraTheme.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: t.difficulty.softColor,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            t.difficulty.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: t.difficulty.color,
                            ),
                          ),
                        ),
                        Text(
                          t.targetSound,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: SpeakoraTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: mastered ? 'Unmark mastered' : 'Mark mastered',
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      widget.state.toggleTwisterMastered(t.id);
                    },
                    icon: Icon(
                      mastered
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: mastered
                          ? SpeakoraTheme.success
                          : SpeakoraTheme.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '"${t.text}"',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                  color: SpeakoraTheme.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t.tip,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  color: SpeakoraTheme.inkMuted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhonemeGuide() {
    return ListView.separated(
      key: const ValueKey('drills-phonemes'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: kPhonemes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final p = kPhonemes[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SpeakoraTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SpeakoraTheme.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: SpeakoraTheme.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    p.symbol,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: SpeakoraTheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: SpeakoraTheme.ink,
                          ),
                        ),
                        Text(
                          p.group,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: SpeakoraTheme.inkMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.placement,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: SpeakoraTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: p.examples.map((ex) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: SpeakoraTheme.background,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            ex,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: SpeakoraTheme.primary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? SpeakoraTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : SpeakoraTheme.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _PairOptionButton extends StatelessWidget {
  const _PairOptionButton({
    super.key,
    required this.word,
    required this.selected,
    required this.isCorrectOption,
    required this.revealed,
    required this.onTap,
  });

  final String word;
  final bool selected;
  final bool isCorrectOption;
  final bool revealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = SpeakoraTheme.background;
    Color border = SpeakoraTheme.border;
    Color textColor = SpeakoraTheme.ink;

    if (revealed && isCorrectOption) {
      bg = SpeakoraTheme.successSoft;
      border = SpeakoraTheme.success;
      textColor = SpeakoraTheme.success;
    } else if (revealed && selected && !isCorrectOption) {
      bg = SpeakoraTheme.dangerSoft;
      border = SpeakoraTheme.danger;
      textColor = SpeakoraTheme.danger;
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Text(
            word,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
