import 'package:material_ui/material_ui.dart';

import '../data/speakora_catalog.dart';
import '../models/word_item.dart';
import '../state/speakora_state.dart';
import '../theme/speakora_theme.dart';
import '../widgets/add_word_dialog.dart';
import '../widgets/word_card.dart';

/// Searchable word bank with category filters, bookmarks, and custom word entry.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.state,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onSelectWord,
  });

  final SpeakoraState state;
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onSelectWord;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  Difficulty? _difficulty;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<WordItem> _filteredWords() {
    final filter = widget.selectedFilter;
    return widget.state.allWords.where((w) {
      if (filter == 'saved' && !widget.state.isSaved(w.id)) return false;
      if (filter == 'mastered' && !widget.state.isMastered(w.id)) return false;
      if (filter != 'all' &&
          filter != 'saved' &&
          filter != 'mastered' &&
          w.categoryId != filter) {
        return false;
      }
      if (_difficulty != null && w.difficulty != _difficulty) return false;
      if (_query.isNotEmpty) {
        final hay =
            '${w.word} ${w.respelling} ${w.ipaUs} ${w.ipaUk} ${w.meaning}'
                .toLowerCase();
        if (!hay.contains(_query)) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _openAddWord() async {
    final created = await showAddWordDialog(
      context,
      onAdd: widget.state.addCustomWord,
    );
    if (created != null && mounted) {
      widget.onSelectWord();
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = _filteredWords();
    final filterItems = <(String, String)>[
      ('all', 'All'),
      ('saved', 'Saved'),
      ('mastered', 'Mastered'),
      ...kSpeakoraCategories.map((c) => (c.id, c.name)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Library'),
        actions: [
          IconButton(
            tooltip: 'Add custom word',
            onPressed: _openAddWord,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              key: const Key('word-search-input'),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search word, phonetic hint, or meaning...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () => _searchController.clear(),
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filterItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = filterItems[index];
                final active = widget.selectedFilter == item.$1;
                return ChoiceChip(
                  label: Text(item.$2),
                  selected: active,
                  onSelected: (_) => widget.onFilterChanged(item.$1),
                  selectedColor: SpeakoraTheme.primarySoft,
                  backgroundColor: SpeakoraTheme.surface,
                  side: BorderSide(
                    color: active
                        ? SpeakoraTheme.primary
                        : SpeakoraTheme.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color:
                        active ? SpeakoraTheme.primary : SpeakoraTheme.inkMuted,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${words.length} word${words.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: SpeakoraTheme.inkMuted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${words.where((w) => widget.state.isMastered(w.id)).length} mastered',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: SpeakoraTheme.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _DifficultyPill(
                          label: 'All levels',
                          active: _difficulty == null,
                          color: SpeakoraTheme.primary,
                          softColor: SpeakoraTheme.primarySoft,
                          onTap: () => setState(() => _difficulty = null),
                        ),
                      ),
                      ...Difficulty.values.map((d) {
                        final active = _difficulty == d;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _DifficultyPill(
                            label: d.label,
                            active: active,
                            color: d.color,
                            softColor: d.softColor,
                            onTap: () =>
                                setState(() => _difficulty = active ? null : d),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: words.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: SpeakoraTheme.primarySoft,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.search_off_rounded,
                              color: SpeakoraTheme.primary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.selectedFilter == 'saved'
                                ? 'No saved words yet'
                                : widget.selectedFilter == 'mastered'
                                    ? 'No mastered words yet'
                                    : 'No matching words yet',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: SpeakoraTheme.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.selectedFilter == 'saved'
                                ? 'Bookmark words in the library or Studio to practice them here.'
                                : widget.selectedFilter == 'mastered'
                                    ? 'Score 85% or higher on a word in Studio to master it.'
                                    : 'Try another filter or add your own custom word to practice.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: SpeakoraTheme.inkMuted,
                            ),
                          ),
                          if (widget.selectedFilter != 'all' ||
                              _difficulty != null ||
                              _query.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            OutlinedButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _difficulty = null);
                                widget.onFilterChanged('all');
                              },
                              child: const Text('Clear filters'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                    itemCount: words.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final word = words[index];
                      return WordCard(
                        word: word,
                        accent: widget.state.accent,
                        showIpa: widget.state.showIpa,
                        isSaved: widget.state.isSaved(word.id),
                        bestScore: widget.state.bestScoreFor(word.id),
                        onTap: () {
                          widget.state.selectWord(word);
                          widget.onSelectWord();
                        },
                        onToggleSave: () => widget.state.toggleSaved(word.id),
                        onDeleteCustom: word.isCustom
                            ? () => widget.state.deleteCustomWord(word.id)
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('fab-add-word'),
        onPressed: _openAddWord,
        backgroundColor: SpeakoraTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add word'),
      ),
    );
  }
}

class _DifficultyPill extends StatelessWidget {
  const _DifficultyPill({
    required this.label,
    required this.active,
    required this.color,
    required this.softColor,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color color;
  final Color softColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? softColor : SpeakoraTheme.surface,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: active ? color : SpeakoraTheme.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: active ? color : SpeakoraTheme.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
