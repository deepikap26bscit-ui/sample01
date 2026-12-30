import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/speakora_catalog.dart';
import '../models/word_item.dart';
import '../services/pronunciation_service.dart';

/// Central state store for Speakora with local persistence.
class SpeakoraState extends ChangeNotifier {
  SpeakoraState({PronunciationService? service})
      : _service = service ?? PronunciationService();

  static const _kSaved = 'speakora.saved';
  static const _kScores = 'speakora.scores';
  static const _kAttempts = 'speakora.attempts';
  static const _kCustom = 'speakora.custom';
  static const _kTwisters = 'speakora.twisters';
  static const _kQuizCorrect = 'speakora.quiz_correct';
  static const _kQuizTotal = 'speakora.quiz_total';
  static const _kWeekly = 'speakora.weekly';
  static const _kSettings = 'speakora.settings';

  final PronunciationService _service;

  WordItem _selectedWord = kWordCatalog.first;
  Accent _accent = Accent.us;
  double _speed = 1.0;
  bool _showIpa = true;
  int _dailyGoal = 8;
  int _streakDays = 3;
  int _xp = 120;
  bool _isLoggedIn = false;
  String _userName = '';
  String _userEmail = '';

  final List<String> _savedIds = [];
  final Map<String, int> _bestScores = {};
  final Map<String, int> _attemptCounts = {};
  final List<WordItem> _customWords = [];
  final List<String> _masteredTwisters = [];
  final List<int> _weeklyPractice = [4, 7, 5, 9, 6, 8, 2];

  int _quizCorrect = 0;
  int _quizTotal = 0;
  PracticeResult? _latestResult;

  WordItem get selectedWord => _selectedWord;
  Accent get accent => _accent;
  double get speed => _speed;
  bool get showIpa => _showIpa;
  int get dailyGoal => _dailyGoal;
  int get streakDays => _streakDays;
  int get xp => _xp;
  bool get isLoggedIn => _isLoggedIn;
  String get userName => _userName;
  String get userEmail => _userEmail;
  int get quizCorrect => _quizCorrect;
  int get quizTotal => _quizTotal;
  PracticeResult? get latestResult => _latestResult;

  List<WordItem> get customWords => List.unmodifiable(_customWords);
  List<WordItem> get allWords => [..._customWords, ...kWordCatalog];
  List<String> get savedIds => List.unmodifiable(_savedIds);
  List<String> get masteredTwisters => List.unmodifiable(_masteredTwisters);
  List<int> get weeklyPractice => List.unmodifiable(_weeklyPractice);
  Map<String, int> get bestScores => Map.unmodifiable(_bestScores);

  int get todayPracticed => _weeklyPractice[DateTime.now().weekday - 1];

  static const int _xpPerLevel = 100;
  int get currentLevel => (_xp ~/ _xpPerLevel) + 1;
  int get xpIntoLevel => _xp % _xpPerLevel;
  int get xpForNextLevel => _xpPerLevel;
  double get levelProgress => (xpIntoLevel / _xpPerLevel).clamp(0.0, 1.0);
  int get weeklyTotal => _weeklyPractice.fold(0, (sum, v) => sum + v);

  int get selectedWordIndex {
    final idx = allWords.indexWhere((w) => w.id == _selectedWord.id);
    return idx < 0 ? 0 : idx;
  }

  List<WordItem> get savedWords => _savedIds
      .map(wordById)
      .whereType<WordItem>()
      .toList();

  List<WordItem> get masteredWords => allWords
      .where((w) => (_bestScores[w.id] ?? 0) >= 85)
      .toList();

  int get masteredCount => masteredWords.length;

  int get averageAccuracy {
    if (_bestScores.isEmpty) return 0;
    final sum = _bestScores.values.reduce((a, b) => a + b);
    return (sum / _bestScores.length).round();
  }

  double get dailyProgress =>
      (_dailyGoal <= 0 ? 0.0 : todayPracticed / _dailyGoal).clamp(0.0, 1.0);

  WordItem get wordOfTheDay {
    final dayIndex = DateTime.now().day % kWordCatalog.length;
    return kWordCatalog[dayIndex];
  }

  WordItem? wordById(String id) {
    for (final w in allWords) {
      if (w.id == id) return w;
    }
    return null;
  }

  int? bestScoreFor(String wordId) => _bestScores[wordId];

  bool isSaved(String wordId) => _savedIds.contains(wordId);

  bool isMastered(String wordId) => (_bestScores[wordId] ?? 0) >= 85;

  bool isTwisterMastered(String id) => _masteredTwisters.contains(id);

  int masteredCountInCategory(String categoryId) {
    return allWords
        .where((w) => w.categoryId == categoryId && isMastered(w.id))
        .length;
  }

  int totalCountInCategory(String categoryId) {
    return allWords.where((w) => w.categoryId == categoryId).length;
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _savedIds
        ..clear()
        ..addAll(prefs.getStringList(_kSaved) ?? const []);

      _masteredTwisters
        ..clear()
        ..addAll(prefs.getStringList(_kTwisters) ?? const []);

      final rawCustom = prefs.getStringList(_kCustom) ?? const [];
      _customWords
        ..clear()
        ..addAll(rawCustom
            .map((e) {
              try {
                return WordItem.fromJson(
                    jsonDecode(e) as Map<String, dynamic>);
              } catch (_) {
                return null;
              }
            })
            .whereType<WordItem>());

      final rawScores = prefs.getString(_kScores);
      _bestScores.clear();
      if (rawScores != null && rawScores.isNotEmpty) {
        final decoded = Map<String, dynamic>.from(jsonDecode(rawScores) as Map);
        decoded.forEach((k, v) {
          if (v is num) _bestScores[k] = v.toInt();
        });
      }

      final rawAttempts = prefs.getString(_kAttempts);
      _attemptCounts.clear();
      if (rawAttempts != null && rawAttempts.isNotEmpty) {
        final decoded =
            Map<String, dynamic>.from(jsonDecode(rawAttempts) as Map);
        decoded.forEach((k, v) {
          if (v is num) _attemptCounts[k] = v.toInt();
        });
      }

      final rawWeekly = prefs.getStringList(_kWeekly);
      if (rawWeekly != null && rawWeekly.length == 7) {
        for (var i = 0; i < 7; i++) {
          _weeklyPractice[i] = int.tryParse(rawWeekly[i]) ?? _weeklyPractice[i];
        }
      }

      _quizCorrect = prefs.getInt(_kQuizCorrect) ?? 0;
      _quizTotal = prefs.getInt(_kQuizTotal) ?? 0;

      final rawSettings = prefs.getString(_kSettings);
      if (rawSettings != null && rawSettings.isNotEmpty) {
        final map = Map<String, dynamic>.from(jsonDecode(rawSettings) as Map);
        _accent = Accent.values.asNameMap()[map['accent']] ?? Accent.us;
        _speed = (map['speed'] as num?)?.toDouble() ?? 1.0;
        _showIpa = map['showIpa'] as bool? ?? true;
        _dailyGoal = (map['dailyGoal'] as num?)?.toInt() ?? 8;
        _streakDays = (map['streakDays'] as num?)?.toInt() ?? 3;
        _xp = (map['xp'] as num?)?.toInt() ?? 120;
        _isLoggedIn = map['isLoggedIn'] as bool? ?? false;
        _userName = map['userName'] as String? ?? '';
        _userEmail = map['userEmail'] as String? ?? '';
        final selectedId = map['selectedWordId'] as String?;
        if (selectedId != null) {
          _selectedWord = wordById(selectedId) ?? kWordCatalog.first;
        }
      }
    } catch (_) {
      // Keep default in-memory state if storage is unavailable.
    }
    notifyListeners();
  }

  void selectWord(WordItem word) {
    _selectedWord = word;
    if (_latestResult?.wordId != word.id) {
      _latestResult = null;
    }
    notifyListeners();
    _persist();
  }

  void selectNextWord() {
    final list = allWords;
    if (list.isEmpty) return;
    final idx = list.indexWhere((w) => w.id == _selectedWord.id);
    final next = list[(idx + 1) % list.length];
    selectWord(next);
  }

  void selectPreviousWord() {
    final list = allWords;
    if (list.isEmpty) return;
    final idx = list.indexWhere((w) => w.id == _selectedWord.id);
    final prev = idx <= 0 ? list.length - 1 : idx - 1;
    selectWord(list[prev]);
  }

  void setAccent(Accent accent) {
    _accent = accent;
    notifyListeners();
    _persist();
  }

  void setSpeed(double speed) {
    _speed = speed;
    notifyListeners();
    _persist();
  }

  void toggleShowIpa() {
    _showIpa = !_showIpa;
    notifyListeners();
    _persist();
  }

  void setDailyGoal(int goal) {
    _dailyGoal = goal;
    notifyListeners();
    _persist();
  }

  void toggleSaved(String wordId) {
    if (_savedIds.contains(wordId)) {
      _savedIds.remove(wordId);
    } else {
      _savedIds.add(wordId);
    }
    notifyListeners();
    _persist();
  }

  void toggleTwisterMastered(String twisterId) {
    if (_masteredTwisters.contains(twisterId)) {
      _masteredTwisters.remove(twisterId);
    } else {
      _masteredTwisters.add(twisterId);
      _xp += 15;
    }
    notifyListeners();
    _persist();
  }

  void recordQuizAnswer({required bool correct}) {
    _quizTotal++;
    if (correct) {
      _quizCorrect++;
      _xp += 10;
    } else {
      _xp += 2;
    }
    notifyListeners();
    _persist();
  }

  PracticeResult scoreCurrentWord() {
    final id = _selectedWord.id;
    final attempts = (_attemptCounts[id] ?? 0) + 1;
    _attemptCounts[id] = attempts;

    final result = _service.evaluateAttempt(_selectedWord, attemptCount: attempts);
    _latestResult = result;

    final prevBest = _bestScores[id] ?? 0;
    if (result.overallScore > prevBest) {
      _bestScores[id] = result.overallScore;
    }

    final dayIndex = DateTime.now().weekday - 1;
    _weeklyPractice[dayIndex] = _weeklyPractice[dayIndex] + 1;
    _xp += result.overallScore >= 85 ? 20 : 10;

    notifyListeners();
    _persist();
    return result;
  }

  WordItem addCustomWord({
    required String word,
    required String categoryId,
    required Difficulty difficulty,
    String respelling = '',
    String meaning = '',
    String tip = '',
  }) {
    final cleanWord = word.trim();
    final parts = cleanWord.contains('-')
        ? cleanWord.split('-')
        : cleanWord.split(RegExp(r'\s+'));
    final syllables = parts
        .where((p) => p.trim().isNotEmpty)
        .toList()
        .asMap()
        .entries
        .map((e) => SyllablePart(text: e.value.trim(), stressed: e.key == 0))
        .toList();

    final item = WordItem(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      word: cleanWord.replaceAll('-', ''),
      categoryId: categoryId,
      difficulty: difficulty,
      ipaUs: respelling.trim().isEmpty
          ? '/${cleanWord.toLowerCase()}/'
          : '/${respelling.trim()}/',
      ipaUk: respelling.trim().isEmpty
          ? '/${cleanWord.toLowerCase()}/'
          : '/${respelling.trim()}/',
      respelling:
          respelling.trim().isEmpty ? cleanWord.toUpperCase() : respelling.trim(),
      syllables: syllables.isEmpty
          ? [SyllablePart(text: cleanWord, stressed: true)]
          : syllables,
      meaning: meaning.trim().isEmpty
          ? 'Custom word added for focused pronunciation practice.'
          : meaning.trim(),
      example: 'Practice saying "$cleanWord" clearly three times in a row.',
      tip: tip.trim().isEmpty
          ? 'Break the word into slow beats, then smoothly link them at natural speed.'
          : tip.trim(),
      isCustom: true,
    );

    _customWords.insert(0, item);
    _selectedWord = item;
    _latestResult = null;
    _xp += 15;
    notifyListeners();
    _persist();
    return item;
  }

  void deleteCustomWord(String id) {
    _customWords.removeWhere((w) => w.id == id);
    _savedIds.remove(id);
    _bestScores.remove(id);
    _attemptCounts.remove(id);
    if (_selectedWord.id == id) {
      _selectedWord = kWordCatalog.first;
      _latestResult = null;
    }
    notifyListeners();
    _persist();
  }

  void signIn({required String email, String? name}) {
    _isLoggedIn = true;
    _userEmail = email.trim();
    if (name != null && name.trim().isNotEmpty) {
      _userName = name.trim();
    }
    notifyListeners();
    _persist();
  }

  void register({required String name, required String email}) {
    signIn(email: email, name: name);
  }

  void signOut() {
    _isLoggedIn = false;
    notifyListeners();
    _persist();
  }

  Future<void> resetProgress() async {
    _savedIds.clear();
    _bestScores.clear();
    _attemptCounts.clear();
    _masteredTwisters.clear();
    _quizCorrect = 0;
    _quizTotal = 0;
    _latestResult = null;
    _xp = 0;
    _streakDays = 1;
    for (var i = 0; i < 7; i++) {
      _weeklyPractice[i] = 0;
    }
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kSaved, _savedIds);
      await prefs.setStringList(_kTwisters, _masteredTwisters);
      await prefs.setStringList(
        _kCustom,
        _customWords.map((w) => jsonEncode(w.toJson())).toList(),
      );
      await prefs.setString(_kScores, jsonEncode(_bestScores));
      await prefs.setString(_kAttempts, jsonEncode(_attemptCounts));
      await prefs.setStringList(
        _kWeekly,
        _weeklyPractice.map((v) => v.toString()).toList(),
      );
      await prefs.setInt(_kQuizCorrect, _quizCorrect);
      await prefs.setInt(_kQuizTotal, _quizTotal);
      await prefs.setString(
        _kSettings,
        jsonEncode({
          'accent': _accent.name,
          'speed': _speed,
          'showIpa': _showIpa,
          'dailyGoal': _dailyGoal,
          'streakDays': _streakDays,
          'xp': _xp,
          'isLoggedIn': _isLoggedIn,
          'userName': _userName,
          'userEmail': _userEmail,
          'selectedWordId': _selectedWord.id,
        }),
      );
    } catch (_) {
      // Ignore storage errors gracefully.
    }
  }
}
