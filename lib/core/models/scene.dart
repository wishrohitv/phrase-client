class Scene {
  final String id;
  final String movieId;
  final String timestamp;
  final String dialogue;
  final String? stillImageUrl;
  final String? setting;
  final List<String> termIds;

  const Scene({
    required this.id,
    required this.movieId,
    required this.timestamp,
    required this.dialogue,
    this.stillImageUrl,
    this.setting,
    required this.termIds,
  });
}
