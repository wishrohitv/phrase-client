import 'genre.dart';

enum DifficultyBand { intermediate, advanced, mastery }

/// CEFR-style label shown on cards (B2 / C1 / C2)
enum CefrLevel { b2, c1, c2 }

class Movie {
  final String id;
  final String title;
  final String year;
  final String director;
  final List<Genre> genres;
  final String synopsis;
  final String posterUrl;
  final String? backdropUrl;
  final DifficultyBand difficulty;
  final CefrLevel cefrLevel;
  final int termCount;
  final double rating;
  final String duration;

  /// Short genre/vocab tag shown on cards, e.g. "British English", "Sci-Fi Slang"
  final String vocabTag;

  const Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.director,
    required this.genres,
    required this.synopsis,
    required this.posterUrl,
    this.backdropUrl,
    required this.difficulty,
    required this.cefrLevel,
    required this.termCount,
    required this.rating,
    required this.duration,
    required this.vocabTag,
  });

  String get difficultyLabel {
    return switch (difficulty) {
      DifficultyBand.intermediate => 'Intermediate',
      DifficultyBand.advanced => 'Advanced',
      DifficultyBand.mastery => 'Mastery',
    };
  }

  String get cefrLabel {
    return switch (cefrLevel) {
      CefrLevel.b2 => 'B2',
      CefrLevel.c1 => 'C1',
      CefrLevel.c2 => 'C2',
    };
  }
}
