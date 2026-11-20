/// A phrase/word extracted from a subtitle and explained by the backend.
///
/// Mirrors `TranslationsResponseSchema` (PhraseOrSentence + id/content_uid):
/// `GET /title/{imdb_id}?language=..` returns a list of these.
class Translation {
  final int id;
  final String contentUid;
  final String languageCode;
  final String difficultyLevel; // easy | medium | hard
  final String category;
  final String originalSentenceOrWord;
  final String sourceSentence;
  final String canonicalForm;
  final List<String> explanation;
  final List<String> speechRegister;
  final List<String> tone;
  final String confidence; // high | medium | low
  final String? contextNote;
  final List<TranslationUsage> usage;

  const Translation({
    required this.id,
    required this.contentUid,
    required this.languageCode,
    required this.difficultyLevel,
    required this.category,
    required this.originalSentenceOrWord,
    required this.sourceSentence,
    required this.canonicalForm,
    required this.explanation,
    required this.speechRegister,
    required this.tone,
    required this.confidence,
    this.contextNote,
    required this.usage,
  });

  factory Translation.fromJson(Map<String, dynamic> json) => Translation(
    id: _asInt(json['id']) ?? 0,
    contentUid: (json['content_uid'] ?? '').toString(),
    languageCode: (json['language_code'] ?? json['language'] ?? '').toString(),
    difficultyLevel: (json['difficulty_level'] ?? 'medium').toString(),
    category: (json['category'] ?? 'word').toString(),
    originalSentenceOrWord:
        (json['original_sentence_or_word'] ?? '').toString(),
    sourceSentence: (json['source_sentence'] ?? '').toString(),
    canonicalForm: (json['canonical_form'] ?? '').toString(),
    explanation: _asStringList(json['explanation']),
    speechRegister: _asStringList(json['speech_register']),
    tone: _asStringList(json['tone']),
    confidence: (json['confidence'] ?? 'medium').toString(),
    contextNote: json['context_note']?.toString(),
    usage:
        (json['usage'] as List<dynamic>?)
            ?.whereType<Map>()
            .map((e) => TranslationUsage.fromJson(Map<String, dynamic>.from(e)))
            .toList() ??
        const [],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'content_uid': contentUid,
    'language_code': languageCode,
    'difficulty_level': difficultyLevel,
    'category': category,
    'original_sentence_or_word': originalSentenceOrWord,
    'source_sentence': sourceSentence,
    'canonical_form': canonicalForm,
    'explanation': explanation,
    'speech_register': speechRegister,
    'tone': tone,
    'confidence': confidence,
    'context_note': contextNote,
    'usage': usage.map((u) => u.toJson()).toList(),
  };

  /// `phrasal_verb` → `Phrasal verb`
  String get categoryLabel => _titleCaseWords(category);

  String get difficultyLabel => difficultyLevel.toUpperCase();
}

/// One usage note (`{type, explanation}`).
class TranslationUsage {
  final String type;
  final String explanation;

  const TranslationUsage({required this.type, required this.explanation});

  factory TranslationUsage.fromJson(Map<String, dynamic> json) =>
      TranslationUsage(
        type: (json['type'] ?? 'Example').toString(),
        explanation: (json['explanation'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
    'type': type,
    'explanation': explanation,
  };
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

List<String> _asStringList(dynamic value) {
  if (value is List) {
    return value.map((e) => e.toString()).toList();
  }
  return const [];
}

String _titleCaseWords(String value) {
  final words = value.replaceAll('_', ' ').split(' ');
  return words
      .where((w) => w.isNotEmpty)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}
