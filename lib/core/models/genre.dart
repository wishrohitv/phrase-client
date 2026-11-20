enum Genre {
  all,
  drama,
  thriller,
  sciFi,
  comedy,
  crime,
  historical,
  literary;

  String get label {
    return switch (this) {
      Genre.all => 'All',
      Genre.drama => 'Drama',
      Genre.thriller => 'Thriller',
      Genre.sciFi => 'Sci-Fi',
      Genre.comedy => 'Comedy',
      Genre.crime => 'Crime',
      Genre.historical => 'Historical',
      Genre.literary => 'Literary',
    };
  }
}
