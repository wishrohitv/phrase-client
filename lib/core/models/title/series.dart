// ignore_for_file: non_constant_identifier_names

class Series {
  final int id;
  final String unique_id;
  final String imdb_id;
  final String parent_imdb_id;
  final int season;
  final int epidode;

  new({
    required this.id,
    required this.unique_id,
    required this.imdb_id,
    required this.parent_imdb_id,
    required this.season,
    required this.epidode,
  });
}
