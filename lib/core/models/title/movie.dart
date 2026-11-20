// ignore_for_file: non_constant_identifier_names

class Movie {
  final int id;
  final String unique_id;
  final String imdb_id;
  final String parent_imdb_id;

  new({
    required this.id,
    required this.unique_id,
    required this.imdb_id,
    required this.parent_imdb_id,
  });
}
