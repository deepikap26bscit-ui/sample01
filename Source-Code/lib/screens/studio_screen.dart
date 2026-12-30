import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/speakora_catalog.dart';
import '../models/word_item.dart';
import '../state/speakora_state.dart';
import '../theme/speakora_theme.dart';
import '../widgets/score_card.dart';
import '../widgets/waveform_bars.dart';

/// Interactive Pronunciation Studio with syllable stress guide, accent toggle,
/// speed selector, animated playback, and simulated mic scoring.
class StudioScreen extends StatefulWidget {
  const StudioScreen({super.key, required this.state});

  final SpeakoraState state;

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen>
    with SingleTickerProviderStateMixin {
  final _scrollController = ScrollController();
  late final AnimationController _pulseController;
  bool _isPlaying = false;
  bool _isRecording = false;
  int _activeSyllable = -1;
  Timer? _playTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void dispose() {
    _playTimer?.cancel();
    _pulseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _setRecording(bool value) {
    setState(() => _isRecording = value);
    if (value) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  void _stopPlayback() {
    _playTimer?.cancel();
    _playTimer = null;
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _activeSyllable = -1;
      });
    }
  }

  void _playWord(WordItem word) {
    if (_isRecording) return;
    if (_isPlaying) {
      _stopPlayback();
      return;
    }

    final stepMs = (560 / widget.state.speed).round().clamp(300, 950);
    setState(() {
      _isPlaying = true;
      _activeSyllable = 0;
    });

    _playTimer = Timer.periodic(Duration(milliseconds: stepMs), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = _activeSyllable + 1;
      if (next >= word.syllables.length) {
        timer.cancel();
        _playTimer = null;
        setState(() {
          _isPlaying = false;
          _activeSyllable = -1;
        });
      } else {
        setState(() => _activeSyllable = next);
      }
    });
  }

  void _toggleRecording() {
    if (_isPlaying) _stopPlayback();

    if (!_isRecording) {
      HapticFeedback.mediumImpact();
      _setRecording(true);
      return;
    }

    HapticFeedback.lightImpact();
    _setRecording(false);
    widget.state.scoreCurrentWord();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final target = (_scrollController.offset + 220)
            .clamp(0.0, _scrollController.position.maxScrollExtent);
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _goPreviousWord() {
    _stopPlayback();
    _setRecording(false);
    HapticFeedback.selectionClick();
    widget.state.selectPreviousWord();
  }

  void _goNextWord() {
    _stopPlayback();
    _setRecording(false);
    HapticFeedback.selectionClick();
    widget.state.selectNextWord();
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.state.selectedWord;
    final category = categoryById(word.categoryId);
    final isSaved = widget.state.isSaved(word.id);
    final result = widget.state.latestResult?.wordId == word.id
        ? widget.state.latestResult
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Studio'),
        actions: [
          IconButton(
            tooltip: isSaved ? 'Remove bookmark' : 'Save word',
            onPressed: () => widget.state.toggleSaved(word.id),
            icon: Icon(
              isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
              color: isSaved ? SpeakoraTheme.primary : SpeakoraTheme.ink,
            ),
          ),
          IconButton(
            tooltip: widget.state.showIpa ? 'Hide IPA' : 'Show IPA',
            onPressed: widget.state.toggleShowIpa,
            icon: Icon(
              widget.state.showIpa
                  ? Icons.subtitles_rounded
                  : Icons.subtitles_off_outlined,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        controller: _scrollController,
        key: const Key('studio-scroll'),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _PillSegment<Accent>(
                  values: Accent.values,
                  selected: widget.state.accent,
                  labelOf: (a) => a.code,
                  onChanged: (a) {
                    HapticFeedback.selectionClick();
                    widget.state.setAccent(a);
                  },
                ),
                _PillSegment<double>(
                  values: const [0.6, 0.85, 1.0],
                  selected: widget.state.speed,
                  labelOf: (s) => '${s}x',
                  onChanged: (s) {
                    HapticFeedback.selectionClick();
                    widget.state.setSpeed(s);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Word ${widget.state.selectedWordIndex + 1} of ${widget.state.allWords.length}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: SpeakoraTheme.inkMuted,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Previous word',
                visualDensity: VisualDensity.compact,
                onPressed: _goPreviousWord,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                tooltip: 'Next word',
                visualDensity: VisualDensity.compact,
                onPressed: _goNextWord,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: SpeakoraTheme.surface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: SpeakoraTheme.border),
              boxShadow: [
                BoxShadow(
                  color: SpeakoraTheme.ink.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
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
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: category.softColor,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              category.name,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: category.color,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: word.difficulty.softColor,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              word.difficulty.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: word.difficulty.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (widget.state.bestScoreFor(word.id) != null)
                        Text(
                          'Best ${widget.state.bestScoreFor(word.id)}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: SpeakoraTheme.scoreColor(
                              widget.state.bestScoreFor(word.id)!,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  word.word,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: SpeakoraTheme.ink,
                  ),
                ),
                const SizedBox(height: 6),
                if (widget.state.showIpa)
                  Text(
                    word.ipaFor(widget.state.accent),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: SpeakoraTheme.primary,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  word.respelling,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: SpeakoraTheme.inkMuted,
                  ),
                ),
                if (widget.state.showIpa && word.ipaUs != word.ipaUk) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: SpeakoraTheme.background,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      widget.state.accent == Accent.us
                          ? 'UK: ${word.ipaUk}'
                          : 'US: ${word.ipaUs}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: SpeakoraTheme.inkMuted,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: word.syllables.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final part = entry.value;
                    final highlighted = idx == _activeSyllable;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _activeSyllable = idx);
                        Future<void>.delayed(
                          const Duration(milliseconds: 450),
                          () {
                            if (mounted && _activeSyllable == idx) {
                              setState(() => _activeSyllable = -1);
                            }
                          },
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: highlighted
                              ? SpeakoraTheme.primary
                              : part.stressed
                                  ? SpeakoraTheme.primarySoft
                                  : SpeakoraTheme.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: highlighted || part.stressed
                                ? SpeakoraTheme.primary
                                : SpeakoraTheme.border,
                            width: part.stressed ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          part.stressed ? part.text.toUpperCase() : part.text,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: part.stressed || highlighted
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: highlighted
                                ? Colors.white
                                : part.stressed
                                    ? SpeakoraTheme.primary
                                    : SpeakoraTheme.ink,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tap any syllable to highlight · UPPERCASE marks primary stress',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: SpeakoraTheme.inkMuted,
                  ),
                ),
                const SizedBox(height: 18),
                WaveformBars(
                  active: _isPlaying || _isRecording,
                  color: _isRecording
                      ? SpeakoraTheme.accentCoral
                      : SpeakoraTheme.primary,
                  barCount: 20,
                  height: 40,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('studio-listen-btn'),
                        onPressed: () => _playWord(word),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isPlaying
                                  ? Icons.stop_rounded
                                  : Icons.volume_up_rounded,
                              size: 20,
                              color: SpeakoraTheme.primary,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isPlaying ? 'Stop' : 'Listen',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    GestureDetector(
                      key: const Key('studio-mic-btn'),
                      onTap: _toggleRecording,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final pulse = _isRecording
                              ? _pulseController.value
                              : 0.0;
                          return SizedBox(
                            width: 82,
                            height: 82,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                if (_isRecording)
                                  Transform.scale(
                                    scale: 1.0 + (pulse * 0.22),
                                    child: Container(
                                      width: 68,
                                      height: 68,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: SpeakoraTheme.accentCoral
                                            .withValues(
                                          alpha: 0.22 * (1 - pulse * 0.55),
                                        ),
                                      ),
                                    ),
                                  ),
                                child!,
                              ],
                            ),
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: _isRecording
                                ? SpeakoraTheme.micRecordingGradient
                                : SpeakoraTheme.brandGradient,
                            boxShadow: [
                              BoxShadow(
                                color: (_isRecording
                                        ? SpeakoraTheme.accentCoral
                                        : SpeakoraTheme.primary)
                                    .withValues(alpha: 0.34),
                                blurRadius: _isRecording ? 22 : 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            _isRecording
                                ? Icons.stop_rounded
                                : Icons.mic_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('studio-next-btn'),
                        onPressed: _goNextWord,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                        ),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.skip_next_rounded, size: 20),
                            SizedBox(height: 2),
                            Text('Next', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _isRecording
                      ? 'Listening... tap mic again to get your score'
                      : 'Guided practice mode · tap mic to record & check score',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: _isRecording ? FontWeight.w700 : FontWeight.w500,
                    color: _isRecording
                        ? SpeakoraTheme.accentCoral
                        : SpeakoraTheme.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          if (result != null) ...[
            const SizedBox(height: 16),
            ScoreCard(
              result: result,
              onRetry: () {
                HapticFeedback.mediumImpact();
                _setRecording(true);
              },
              onNext: _goNextWord,
            ),
          ],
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
                const Row(
                  children: [
                    Icon(
                      Icons.record_voice_over_outlined,
                      size: 18,
                      color: SpeakoraTheme.primary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Coaching Tip',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: SpeakoraTheme.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  word.tip,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: SpeakoraTheme.ink,
                  ),
                ),
                const Divider(height: 24, color: SpeakoraTheme.border),
                const Text(
                  'Meaning',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: SpeakoraTheme.inkMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  word.meaning,
                  style: const TextStyle(
                    fontSize: 14,
                    color: SpeakoraTheme.ink,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'In a sentence',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: SpeakoraTheme.inkMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '"${word.example}"',
                  style: const TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: SpeakoraTheme.ink,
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

class _PillSegment<T> extends StatelessWidget {
  const _PillSegment({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: SpeakoraTheme.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: SpeakoraTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: values.map((v) {
          final active = v == selected;
          return Material(
            color: active ? SpeakoraTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(99),
            child: InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () => onChanged(v),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: active ? SpeakoraTheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  labelOf(v),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : SpeakoraTheme.inkMuted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
