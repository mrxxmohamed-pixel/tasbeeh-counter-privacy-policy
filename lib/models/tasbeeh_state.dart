class TasbeehEntry {
  const TasbeehEntry({
    required this.id,
    required this.phrase,
    required this.count,
  });

  final String id;
  final String phrase;
  final int count;

  TasbeehEntry copyWith({String? id, String? phrase, int? count}) {
    return TasbeehEntry(
      id: id ?? this.id,
      phrase: phrase ?? this.phrase,
      count: count ?? this.count,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'phrase': phrase, 'count': count};
  }

  factory TasbeehEntry.fromJson(Map<String, dynamic> json) {
    return TasbeehEntry(
      id: json['id'] as String? ?? '',
      phrase: json['phrase'] as String? ?? '',
      count: json['count'] as int? ?? 0,
    );
  }
}

class TasbeehState {
  const TasbeehState({required this.entries, required this.selectedId});

  final List<TasbeehEntry> entries;
  final String selectedId;

  factory TasbeehState.initial() {
    const entries = [
      TasbeehEntry(id: 'subhanallah', phrase: 'سبحان الله', count: 0),
      TasbeehEntry(id: 'alhamdulillah', phrase: 'الحمد لله', count: 0),
      TasbeehEntry(id: 'allahuakbar', phrase: 'الله أكبر', count: 0),
    ];

    return const TasbeehState(entries: entries, selectedId: 'subhanallah');
  }

  TasbeehEntry get selectedEntry {
    return entries.firstWhere(
      (entry) => entry.id == selectedId,
      orElse: () => entries.first,
    );
  }

  TasbeehState copyWith({List<TasbeehEntry>? entries, String? selectedId}) {
    return TasbeehState(
      entries: entries ?? this.entries,
      selectedId: selectedId ?? this.selectedId,
    );
  }

  TasbeehState selectPhrase(String id) {
    final phraseExists = entries.any((entry) => entry.id == id);
    if (!phraseExists) {
      return this;
    }

    return copyWith(selectedId: id);
  }

  TasbeehState incrementSelected() {
    return _mapSelected((entry) => entry.copyWith(count: entry.count + 1));
  }

  TasbeehState resetSelected() {
    return _mapSelected((entry) => entry.copyWith(count: 0));
  }

  TasbeehState addPhrase(String phrase) {
    final trimmedPhrase = phrase.trim();
    if (trimmedPhrase.isEmpty) {
      return this;
    }

    for (final entry in entries) {
      if (entry.phrase == trimmedPhrase) {
        return copyWith(selectedId: entry.id);
      }
    }

    final newEntry = TasbeehEntry(
      id: 'phrase_${DateTime.now().microsecondsSinceEpoch}',
      phrase: trimmedPhrase,
      count: 0,
    );

    return TasbeehState(
      entries: [...entries, newEntry],
      selectedId: newEntry.id,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'selectedId': selectedId,
      'entries': entries.map((entry) => entry.toJson()).toList(),
    };
  }

  factory TasbeehState.fromJson(Map<String, dynamic> json) {
    final entriesJson = json['entries'];
    if (entriesJson is! List) {
      return TasbeehState.initial();
    }

    final entries = entriesJson
        .whereType<Map>()
        .map(
          (entryJson) =>
              TasbeehEntry.fromJson(Map<String, dynamic>.from(entryJson)),
        )
        .where((entry) => entry.id.isNotEmpty && entry.phrase.trim().isNotEmpty)
        .toList();

    if (entries.isEmpty) {
      return TasbeehState.initial();
    }

    final selectedId = json['selectedId'] as String?;
    final safeSelectedId = entries.any((entry) => entry.id == selectedId)
        ? selectedId!
        : entries.first.id;

    return TasbeehState(entries: entries, selectedId: safeSelectedId);
  }

  TasbeehState _mapSelected(
    TasbeehEntry Function(TasbeehEntry entry) transform,
  ) {
    return TasbeehState(
      entries: entries.map((entry) {
        if (entry.id != selectedId) {
          return entry;
        }
        return transform(entry);
      }).toList(),
      selectedId: selectedId,
    );
  }
}
