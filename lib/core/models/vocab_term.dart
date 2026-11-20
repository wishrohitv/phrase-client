enum TermType { vocabulary, idiom, literary, phrase }

enum DifficultyLevel { b2, c1, c2 }

class VocabTerm {
  final String id;
  final String term;
  final String partOfSpeech;
  final String definition;
  final String contextQuote;
  final String? culturalNote;
  final String? exampleSentence;
  final TermType type;
  final DifficultyLevel level;
  final String movieId;
  final String sceneId;
  final String timestamp;
  final bool isSaved;

  const VocabTerm({
    required this.id,
    required this.term,
    required this.partOfSpeech,
    required this.definition,
    required this.contextQuote,
    this.culturalNote,
    this.exampleSentence,
    required this.type,
    required this.level,
    required this.movieId,
    required this.sceneId,
    required this.timestamp,
    this.isSaved = false,
  });

  VocabTerm copyWith({bool? isSaved}) {
    return VocabTerm(
      id: id,
      term: term,
      partOfSpeech: partOfSpeech,
      definition: definition,
      contextQuote: contextQuote,
      culturalNote: culturalNote,
      exampleSentence: exampleSentence,
      type: type,
      level: level,
      movieId: movieId,
      sceneId: sceneId,
      timestamp: timestamp,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  String get levelLabel {
    return switch (level) {
      DifficultyLevel.b2 => 'B2',
      DifficultyLevel.c1 => 'C1',
      DifficultyLevel.c2 => 'C2',
    };
  }

  String get typeLabel {
    return switch (type) {
      TermType.vocabulary => 'Vocabulary',
      TermType.idiom => 'Idiom',
      TermType.literary => 'Literary',
      TermType.phrase => 'Phrase',
    };
  }
}
