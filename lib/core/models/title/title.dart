// ignore_for_file: constant_identifier_names, non_constant_identifier_names

enum FeatureType { Movie, Episode, TvShow }

class Title {
  final String id;
  final String type;
  final Attributes attributes;

  const Title({required this.id, required this.type, required this.attributes});

  factory Title.fromJson(Map<String, dynamic> json) => Title(
    id: (json['id'] ?? '').toString(),
    type: (json['type'] ?? 'movie').toString(),
    attributes: Attributes.fromJson(
      Map<String, dynamic>.from(json['attributes'] as Map? ?? const {}),
    ),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'attributes': attributes.toJson(),
  };
}

class Attributes {
  final String title;
  final String? originalTitle;
  final dynamic year;
  final int subtitlesCount;
  final int seasonsCount;
  final Map<String, int> subtitlesCounts;
  final String? parentTitle;
  final int? seasonNumber;
  final int? episodeNumber;
  final int? imdbId;
  final dynamic tmdbId;
  final dynamic parentImdbId;
  final String featureId;
  final List<String> titleAka;
  final String imgUrl;
  final List<Season> seasons;

  const Attributes({
    required this.title,
    this.originalTitle,
    this.year,
    required this.subtitlesCount,
    required this.seasonsCount,
    required this.subtitlesCounts,
    this.parentTitle,
    this.seasonNumber,
    this.episodeNumber,
    this.imdbId,
    this.tmdbId,
    this.parentImdbId,
    required this.featureId,
    required this.titleAka,
    required this.imgUrl,
    this.seasons = const [],
  });

  factory Attributes.fromJson(Map<String, dynamic> json) => Attributes(
    title: (json['title'] ?? '').toString(),
    originalTitle: json['original_title'] as String?,
    year: json['year'],
    subtitlesCount: _asInt(json['subtitles_count']) ?? 0,
    seasonsCount: _asInt(json['seasons_count']) ?? 0,
    subtitlesCounts:
        (json['subtitles_counts'] as Map?)?.map(
          (k, v) => MapEntry(k.toString(), _asInt(v) ?? 0),
        ) ??
        const {},
    parentTitle: json['parent_title'] as String?,
    seasonNumber: _asInt(json['season_number']),
    episodeNumber: _asInt(json['episode_number']),
    imdbId: _asInt(json['imdb_id']),
    tmdbId: json['tmdb_id'],
    parentImdbId: json['parent_imdb_id'],
    featureId: (json['feature_id'] ?? '').toString(),
    titleAka:
        (json['title_aka'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const [],
    imgUrl: (json['img_url'] ?? '').toString(),
    seasons:
        (json['seasons'] as List<dynamic>?)
            ?.whereType<Map>()
            .map((e) => Season.fromJson(Map<String, dynamic>.from(e)))
            .toList() ??
        const [],
  );

  /// The IMDb identifier as the string the API paths expect.
  String? get imdbIdString => imdbId?.toString();

  Map<String, dynamic> toJson() => {
    'title': title,
    'original_title': originalTitle,
    'year': year,
    'subtitles_count': subtitlesCount,
    'seasons_count': seasonsCount,
    'subtitles_counts': subtitlesCounts,
    'parent_title': parentTitle,
    'season_number': seasonNumber,
    'episode_number': episodeNumber,
    'imdb_id': imdbId,
    'tmdb_id': tmdbId,
    'parent_imdb_id': parentImdbId,
    'feature_id': featureId,
    'title_aka': titleAka,
    'img_url': imgUrl,
    'seasons': seasons.map((s) => s.toJson()).toList(),
  };
}

class Season {
  final int seasonNumber;
  final List<Episode> episodes;

  const Season({required this.seasonNumber, this.episodes = const []});

  factory Season.fromJson(Map<String, dynamic> json) => Season(
    seasonNumber: _asInt(json['season_number']) ?? 0,
    episodes:
        (json['episodes'] as List<dynamic>?)
            ?.whereType<Map>()
            .map((e) => Episode.fromJson(Map<String, dynamic>.from(e)))
            .toList() ??
        const [],
  );

  Map<String, dynamic> toJson() => {
    'season_number': seasonNumber,
    'episodes': episodes.map((e) => e.toJson()).toList(),
  };
}

class Episode {
  final int episodeNumber;
  final String? title;
  final int featureImdbId;

  const Episode({
    required this.episodeNumber,
    this.title,
    required this.featureImdbId,
  });

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
    episodeNumber: _asInt(json['episode_number']) ?? 0,
    title: json['title'] as String?,
    featureImdbId: _asInt(json['feature_imdb_id']) ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'episode_number': episodeNumber,
    'title': title,
    'feature_imdb_id': featureImdbId,
  };
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}
