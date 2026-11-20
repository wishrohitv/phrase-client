import '../models/genre.dart';
import '../models/movie.dart';
import '../models/scene.dart';
import '../models/vocab_term.dart';

abstract class MockData {
  // ---------------------------------------------------------------------------
  // Featured movie (Hero section)
  // ---------------------------------------------------------------------------
  static const Movie featuredMovie = Movie(
    id: 'featured',
    title: 'Interstellar',
    year: '2014',
    director: 'Christopher Nolan',
    genres: [Genre.sciFi, Genre.drama],
    synopsis: 'Explore complex astrophysical terminology and conversational narrative structures in this sci-fi masterpiece. Perfect for advanced vocabulary acquisition.',
    posterUrl: 'https://images.unsplash.com/photo-1446776811953-b23d57bd21aa?w=400&q=80',
    backdropUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuA6wilr_X_PHsX_Ec-9enq5Yo3hljAtht0pfsDnHqULGwtr25Ro-WVN1LD5SIuU2LveRqNqURBYwb2Gw9yei0nFZQljvTAzj7orRSXKxbUvnNpvRF7tdZm10kNHX4npAHIfgh0ArWdSWUbkA55q7rjQ-2QB4GYy8zUpiPV9cyi5QQkUJsbgBS37tWV3aWndebEM7tBcBP5FJMEB8JHmJGiLdtFt4Seq6_oQpzZ2W6NN8jUKMl3ar1sW',
    difficulty: DifficultyBand.mastery,
    cefrLevel: CefrLevel.c2,
    termCount: 38,
    rating: 8.6,
    duration: '2h 49m',
    vocabTag: 'Astrophysics',
  );

  // ---------------------------------------------------------------------------
  // Trending movies (grid)
  // ---------------------------------------------------------------------------
  static const List<Movie> trendingMovies = [
    Movie(
      id: 't1',
      title: 'The Crown',
      year: '2016',
      director: 'Peter Morgan',
      genres: [Genre.drama, Genre.historical],
      synopsis: 'The reign of Queen Elizabeth II, focusing on the political rivalries and personal struggles that shaped the second half of the 20th century.',
      posterUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuB0Wfhu8tTB8nbvEQ-hrf20U8U-1BRmZu72S7mP3QK-U6eh6cVBKOgSTUODyREIS2mQHR-7CKeET9-k1-ZYu1-0t-mj4Wz2NEUkqO8PiXVGGb8tz8EhteQkd2Q1BRCYvQc7F6YiAOeHAmhyrxrPGU4LQWbsjahZoNwKnBkCkIGQcDJxLtx42hRfn04QInpvp6gYCE5Uq62eHeYM68H4Wyjg0k12ihZHtxc-lQZERsYGPPrrfgECnbAx',
      difficulty: DifficultyBand.advanced,
      cefrLevel: CefrLevel.c1,
      termCount: 21,
      rating: 8.7,
      duration: '58m',
      vocabTag: 'British English',
    ),
    Movie(
      id: 't2',
      title: 'Blade Runner 2049',
      year: '2017',
      director: 'Denis Villeneuve',
      genres: [Genre.sciFi, Genre.thriller],
      synopsis: 'A young blade runner\'s discovery of a long-buried secret leads him to track down former blade runner Rick Deckard.',
      posterUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAAyTWBH40OGAenPTa3U8ZUBywcN1irqFVfrjhG0oL8DoYJ-1OwceO2-B5HcwjmQrFjrCSvujEip0JhMlPz2BvGiVhaDBuufWsaJYFRA_fpPkBO1nFYsF6gbkF929GcbcbmH7oFlKrRk4nIFTiqqO24vCh1T6QdtgELTkFH4k_qYGn50ynjxt3Zfsa9L5A78SxmNJAE6JJLX9u3U5wAMIadrczKA56VYajNf6pZFxsoIUlVgkmPiIQi',
      difficulty: DifficultyBand.intermediate,
      cefrLevel: CefrLevel.b2,
      termCount: 15,
      rating: 8.0,
      duration: '2h 44m',
      vocabTag: 'Sci-Fi Slang',
    ),
    Movie(
      id: 't3',
      title: 'Succession',
      year: '2018',
      director: 'Jesse Armstrong',
      genres: [Genre.drama, Genre.comedy],
      synopsis: 'The Roy family, owners of a global media and entertainment conglomerate, fight for control of the company amid uncertainty about the health of their father.',
      posterUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCPClwBpsyhy8rKxcW6bbv7ZFq1V2FAw5PrB-E1qgD5wUY7xTP6MN_GZbB0lI3zmV2Cc-7OVEmit_AzbP3Y4R5dOl9TnZdm1DrAwOcD7cPe3GhS4jlrlZZ4Zbb4AlzsCGZBtTMOQnzosvq-OhjY5ufeEw4DgaHIOGoxL-4K1Gpa4g0_aVAvo1qzT-jray8NBl16kS2fZKIqRECZnY2LsDj9QEJgKpHTpC8lJULv-0T-5jva6qv5bJ4q',
      difficulty: DifficultyBand.mastery,
      cefrLevel: CefrLevel.c2,
      termCount: 29,
      rating: 8.9,
      duration: '1h',
      vocabTag: 'Business Idioms',
    ),
    Movie(
      id: 't4',
      title: 'The Bear',
      year: '2022',
      director: 'Christopher Storer',
      genres: [Genre.drama, Genre.comedy],
      synopsis: 'A young chef from the world of fine dining comes home to Chicago to run his family sandwich shop after a family tragedy.',
      posterUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuD4sIfWWWNRS4tCyNpPapr-9CL_2LABa5bt1-aS9UAlnPKiQ0k_Ba4g27ZSoeRhj0DzB4dPprr8UkgrWobWLVkHdgVn4ugrAWmw48wsbBnivQivy-tiIFPBA4O049XSHuFloCzC2_Oh3bd7hYBEO-47nxWOWtecmtTe8AgU1EMEzvrojYrLWmwQpfc9XFKCPD4fC43vl5qSulXOH6tYPmkZbssdwAvXQKsUl9ZEnKdF6f871337tIhZ',
      difficulty: DifficultyBand.intermediate,
      cefrLevel: CefrLevel.b2,
      termCount: 17,
      rating: 8.6,
      duration: '35m',
      vocabTag: 'Culinary Jargon',
    ),
    Movie(
      id: 't5',
      title: 'Game of Thrones',
      year: '2011',
      director: 'David Benioff',
      genres: [Genre.drama, Genre.historical],
      synopsis: 'Nine noble families fight for control over the lands of Westeros, while an ancient enemy returns after being dormant for millennia.',
      posterUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuA0EeDSeVuy5rUf8N9pqrkH2WMy3a_rLA-gzzY3usnR7NhAZhnzWs7ice5jz0Iqia5VTHDOZBxFBk57Zf7RFwPRoyisa94iG3IFYU06ISfn6Y8J0ZH2N5sWp5vnuSIs2g0svMg3jrQxJ_Ufkf5l_Bxmf8mf01dtLimtEpHWLBaUIxU9xl55-hO7vRcFG2MIP2nYt2hR2-C2ljJdKclxK83n5QlBmzr-xvg848jfeBhiE8xduyVqAaJi',
      difficulty: DifficultyBand.advanced,
      cefrLevel: CefrLevel.c1,
      termCount: 24,
      rating: 9.2,
      duration: '1h',
      vocabTag: 'Archaic Terms',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Browse / Discover movies (original list, retained for the browse grid)
  // ---------------------------------------------------------------------------
  static const List<Movie> movies = [
    Movie(
      id: 'm1',
      title: 'There Will Be Blood',
      year: '2007',
      director: 'Paul Thomas Anderson',
      genres: [Genre.drama, Genre.historical],
      synopsis: 'A story of family, religion, hatred, oil, and madness told through the rise of oil prospector Daniel Plainview at the turn of the 20th century.',
      posterUrl: 'https://images.unsplash.com/photo-1518676590629-3dcbd9c5a5c9?w=400&q=80',
      backdropUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1200&q=80',
      difficulty: DifficultyBand.mastery,
      cefrLevel: CefrLevel.c2,
      termCount: 24,
      rating: 8.2,
      duration: '2h 38m',
      vocabTag: 'Period Drama',
    ),
    Movie(
      id: 'm2',
      title: 'No Country for Old Men',
      year: '2007',
      director: 'Coen Brothers',
      genres: [Genre.thriller, Genre.crime],
      synopsis: 'Violence and fate collide on the Texas plains as a hunter stumbles upon a drug deal gone wrong and a philosophically inclined killer pursues him relentlessly.',
      posterUrl: 'https://images.unsplash.com/photo-1489824904134-891ab64532f1?w=400&q=80',
      backdropUrl: 'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?w=1200&q=80',
      difficulty: DifficultyBand.advanced,
      cefrLevel: CefrLevel.c1,
      termCount: 18,
      rating: 8.1,
      duration: '2h 2m',
      vocabTag: 'Noir Philosophy',
    ),
    Movie(
      id: 'm3',
      title: 'Arrival',
      year: '2016',
      director: 'Denis Villeneuve',
      genres: [Genre.sciFi, Genre.drama],
      synopsis: 'A linguist is recruited to communicate with alien lifeforms after mysterious spacecraft land around the world.',
      posterUrl: 'https://images.unsplash.com/photo-1446776811953-b23d57bd21aa?w=400&q=80',
      backdropUrl: 'https://images.unsplash.com/photo-1419242902214-272b3f66ee7a?w=1200&q=80',
      difficulty: DifficultyBand.advanced,
      cefrLevel: CefrLevel.c1,
      termCount: 31,
      rating: 7.9,
      duration: '1h 56m',
      vocabTag: 'Linguistics',
    ),
    Movie(
      id: 'm4',
      title: 'Parasite',
      year: '2019',
      director: 'Bong Joon-ho',
      genres: [Genre.thriller, Genre.drama, Genre.crime],
      synopsis: 'Greed and class discrimination threaten the newly formed symbiotic relationship between the wealthy Park family and the destitute Kim clan.',
      posterUrl: 'https://images.unsplash.com/photo-1485846234645-a62644f84728?w=400&q=80',
      backdropUrl: 'https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=1200&q=80',
      difficulty: DifficultyBand.advanced,
      cefrLevel: CefrLevel.c1,
      termCount: 22,
      rating: 8.5,
      duration: '2h 12m',
      vocabTag: 'Social Theory',
    ),
    Movie(
      id: 'm5',
      title: 'The Master',
      year: '2012',
      director: 'Paul Thomas Anderson',
      genres: [Genre.drama],
      synopsis: "A naval veteran arrives home from war deeply unsettled and finds a cause in The Cause, a charismatic leader's new religion.",
      posterUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&q=80',
      backdropUrl: 'https://images.unsplash.com/photo-1501594907352-04cda38ebc29?w=1200&q=80',
      difficulty: DifficultyBand.mastery,
      cefrLevel: CefrLevel.c2,
      termCount: 28,
      rating: 7.1,
      duration: '2h 17m',
      vocabTag: 'Psychology',
    ),
    Movie(
      id: 'm6',
      title: 'Knives Out',
      year: '2019',
      director: 'Rian Johnson',
      genres: [Genre.thriller, Genre.comedy, Genre.crime],
      synopsis: 'A detective investigates the death of a patriarch of an eccentric, combative family, uncovering a web of suspects and hidden motives.',
      posterUrl: 'https://images.unsplash.com/photo-1522770179533-24471fcdba45?w=400&q=80',
      backdropUrl: 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?w=1200&q=80',
      difficulty: DifficultyBand.intermediate,
      cefrLevel: CefrLevel.b2,
      termCount: 15,
      rating: 7.9,
      duration: '2h 10m',
      vocabTag: 'Detective Wit',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Scenes
  // ---------------------------------------------------------------------------
  static const List<Scene> scenes = [
    Scene(
      id: 's1',
      movieId: 'm1',
      timestamp: '00:34:12',
      dialogue: '"I have a competition in me. I want no one else to succeed. I hate most people." — Daniel Plainview',
      stillImageUrl: 'https://images.unsplash.com/photo-1518676590629-3dcbd9c5a5c9?w=800&q=80',
      setting: 'Church gathering, Little Boston, California, 1911',
      termIds: ['t1', 't2'],
    ),
    Scene(
      id: 's2',
      movieId: 'm1',
      timestamp: '01:12:45',
      dialogue: '"If you have a milkshake, and I have a milkshake, and I have a straw... I drink your milkshake!" — Daniel Plainview',
      stillImageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&q=80',
      setting: 'Bandy ranch, confrontation scene',
      termIds: ['t3'],
    ),
    Scene(
      id: 's3',
      movieId: 'm2',
      timestamp: '00:22:08',
      dialogue:
          '"What\'s the most you ever lost on a coin toss?" — Anton Chigurh',
      stillImageUrl: 'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?w=800&q=80',
      setting: 'Gas station, West Texas',
      termIds: ['t4', 't5'],
    ),
    Scene(
      id: 's4',
      movieId: 'm3',
      timestamp: '00:48:33',
      dialogue: '"Language is the first weapon drawn in a conflict." — Dr. Louise Banks',
      stillImageUrl: 'https://images.unsplash.com/photo-1446776811953-b23d57bd21aa?w=800&q=80',
      setting: 'Inside the alien vessel, communication chamber',
      termIds: ['t6', 't7'],
    ),
    Scene(
      id: 's5',
      movieId: 'm4',
      timestamp: '00:55:21',
      dialogue: '"They\'re not investing in this house. They\'re investing in each other." — Ki-woo',
      stillImageUrl: 'https://images.unsplash.com/photo-1485846234645-a62644f84728?w=800&q=80',
      setting: 'Park family living room, Seoul',
      termIds: ['t8', 't9'],
    ),
    Scene(
      id: 's6',
      movieId: 'm6',
      timestamp: '00:18:44',
      dialogue: '"The simplest explanation is almost always someone did it for the money." — Benoit Blanc',
      stillImageUrl: 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?w=800&q=80',
      setting: 'Thrombey estate, study',
      termIds: ['t10', 't11'],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Vocabulary Terms
  // ---------------------------------------------------------------------------
  static const List<VocabTerm> terms = [
    VocabTerm(
      id: 't1',
      term: 'avarice',
      partOfSpeech: 'noun',
      definition: 'Extreme greed for wealth or material gain; an insatiable desire to accumulate possessions.',
      contextQuote: 'His avarice was not merely personal — it was elemental, like drought.',
      culturalNote: "Avarice is one of the Seven Deadly Sins in Christian theology, a theme PTA deliberately threads through Plainview's character arc.",
      exampleSentence: 'The executive\'s avarice led him to embezzle millions from the pension fund.',
      type: TermType.vocabulary,
      level: DifficultyLevel.c1,
      movieId: 'm1',
      sceneId: 's1',
      timestamp: '00:34:12',
    ),
    VocabTerm(
      id: 't2',
      term: 'misanthrope',
      partOfSpeech: 'noun',
      definition: 'A person who dislikes humankind and avoids human society; one who holds a cynical view of humanity.',
      contextQuote:
          '"I hate most people." — a declaration that defines the misanthrope.',
      culturalNote: 'Molière\'s 1666 play "Le Misanthrope" made the archetype canonical in Western literature.',
      exampleSentence: "The reclusive writer was a confirmed misanthrope who hadn't left his cabin in three years.",
      type: TermType.vocabulary,
      level: DifficultyLevel.c1,
      movieId: 'm1',
      sceneId: 's1',
      timestamp: '00:34:12',
    ),
    VocabTerm(
      id: 't3',
      term: 'drain your milkshake',
      partOfSpeech: 'idiom',
      definition: "To exploit or extract another person's resources, wealth, or opportunities from a distance without their awareness.",
      contextQuote: '"I drink your milkshake!" — Daniel Plainview',
      culturalNote: 'The phrase originated in a 1924 US Senate hearing about oil drainage rights. PTA turned it into one of cinema\'s most quoted metaphors for capitalism.',
      exampleSentence: 'Tech monopolies drain the milkshake of smaller startups by copying features.',
      type: TermType.idiom,
      level: DifficultyLevel.c2,
      movieId: 'm1',
      sceneId: 's2',
      timestamp: '01:12:45',
    ),
    VocabTerm(
      id: 't4',
      term: 'laconic',
      partOfSpeech: 'adjective',
      definition: 'Using very few words; brief and concise to the point of seeming rude or mysterious.',
      contextQuote: "Chigurh's laconic delivery makes each utterance feel like a verdict.",
      culturalNote: 'From the ancient Spartans (Laconians), renowned for terse speech. "If." — the Spartan reply to Philip II of Macedon\'s threat.',
      exampleSentence:
          'Her laconic response — "no" — ended the negotiation immediately.',
      type: TermType.vocabulary,
      level: DifficultyLevel.c1,
      movieId: 'm2',
      sceneId: 's3',
      timestamp: '00:22:08',
    ),
    VocabTerm(
      id: 't5',
      term: 'determinism',
      partOfSpeech: 'noun',
      definition: 'The philosophical doctrine that all events are completely determined by previously existing causes, leaving no room for free will.',
      contextQuote: '"The coin don\'t have no say. It\'s just you." — implicit refutation of determinism.',
      culturalNote: "Hard determinism vs. compatibilism is a central debate in moral philosophy. Chigurh functions as determinism personified.",
      exampleSentence: "The judge's strict determinism led him to question whether punishment was ever truly just.",
      type: TermType.vocabulary,
      level: DifficultyLevel.c2,
      movieId: 'm2',
      sceneId: 's3',
      timestamp: '00:22:08',
    ),
    VocabTerm(
      id: 't6',
      term: 'semiotics',
      partOfSpeech: 'noun',
      definition: 'The study of signs and symbols and their use or interpretation; the science of meaning-making in language and communication.',
      contextQuote: "Louise's work is pure semiotics — decoding meaning from form without a shared lexicon.",
      culturalNote: 'Ferdinand de Saussure and Charles Peirce founded modern semiotics. The film is essentially a dramatisation of its core problems.',
      exampleSentence: 'A background in semiotics helps marketers understand why logos trigger emotional responses.',
      type: TermType.vocabulary,
      level: DifficultyLevel.c2,
      movieId: 'm3',
      sceneId: 's4',
      timestamp: '00:48:33',
    ),
    VocabTerm(
      id: 't7',
      term: 'Sapir-Whorf hypothesis',
      partOfSpeech: 'noun phrase',
      definition: 'The theory that the language you speak shapes and constrains the way you perceive and think about reality.',
      contextQuote: '"Language is the first weapon drawn in a conflict." — implying language shapes perception of conflict itself.',
      culturalNote: 'Arrival is a rare mainstream film that dramatises a genuine linguistic theory. The strong version (linguistic determinism) is largely rejected by modern linguists.',
      exampleSentence: 'The Sapir-Whorf hypothesis suggests that speakers of languages with no future tense may experience time differently.',
      type: TermType.literary,
      level: DifficultyLevel.c2,
      movieId: 'm3',
      sceneId: 's4',
      timestamp: '00:48:33',
    ),
    VocabTerm(
      id: 't8',
      term: 'symbiosis',
      partOfSpeech: 'noun',
      definition: 'An interaction between two different entities where each benefits from the other; a mutually advantageous partnership.',
      contextQuote: '"They\'re investing in each other" — Ki-woo frames exploitation as symbiosis.',
      culturalNote: "Bong Joon-ho deliberately chose \"parasite\" to complicate the symbiosis metaphor — asking who truly benefits.",
      exampleSentence: 'The artist and the gallery existed in creative symbiosis for over a decade.',
      type: TermType.vocabulary,
      level: DifficultyLevel.b2,
      movieId: 'm4',
      sceneId: 's5',
      timestamp: '00:55:21',
    ),
    VocabTerm(
      id: 't9',
      term: 'social stratification',
      partOfSpeech: 'noun phrase',
      definition: 'The hierarchical arrangement of individuals in society into categories based on wealth, power, and social status.',
      contextQuote: 'Every frame in Parasite is a diagram of social stratification — who stands above, who is underground.',
      culturalNote: 'Bong visualises class through vertical space: the Kim family\'s semi-basement flat vs. the Park family\'s hilltop modernist house.',
      exampleSentence: 'The study found that social stratification had deepened significantly over the past two decades.',
      type: TermType.phrase,
      level: DifficultyLevel.c1,
      movieId: 'm4',
      sceneId: 's5',
      timestamp: '00:55:21',
    ),
    VocabTerm(
      id: 't10',
      term: "occam's razor",
      partOfSpeech: 'noun phrase',
      definition: 'The problem-solving principle that the simplest explanation — the one requiring the fewest assumptions — is usually correct.',
      contextQuote: '"The simplest explanation is almost always someone did it for the money."',
      culturalNote: "Named after 14th-century friar William of Ockham. Benoit Blanc weaponises it as both detective method and dark commentary on human motivation.",
      exampleSentence: "Applying Occam's razor, the engineers concluded the system failure was a simple power outage.",
      type: TermType.literary,
      level: DifficultyLevel.c1,
      movieId: 'm6',
      sceneId: 's6',
      timestamp: '00:18:44',
    ),
    VocabTerm(
      id: 't11',
      term: 'verisimilitude',
      partOfSpeech: 'noun',
      definition: 'The appearance of being true or real; the quality of seeming plausible or lifelike in a narrative.',
      contextQuote: "Blanc's theatrical delivery sacrifices verisimilitude for effect — he performs the detective, he doesn't just be one.",
      culturalNote: "A key concept in literary criticism. Aristotle argued in the Poetics that believability matters more than literal truth in storytelling.",
      exampleSentence: "The novel's verisimilitude was so complete that readers debated whether the events had really occurred.",
      type: TermType.vocabulary,
      level: DifficultyLevel.c2,
      movieId: 'm6',
      sceneId: 's6',
      timestamp: '00:18:44',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  static Movie? movieById(String id) {
    if (id == featuredMovie.id) return featuredMovie;
    final fromTrending = trendingMovies.cast<Movie?>().firstWhere(
      (m) => m?.id == id,
      orElse: () => null,
    );
    if (fromTrending != null) return fromTrending;
    try {
      return movies.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<Scene> scenesForMovie(String movieId) =>
      scenes.where((s) => s.movieId == movieId).toList();

  static Scene? sceneById(String id) {
    try {
      return scenes.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<VocabTerm> termsForMovie(String movieId) =>
      terms.where((t) => t.movieId == movieId).toList();

  static List<VocabTerm> termsForScene(String sceneId) =>
      terms.where((t) => t.sceneId == sceneId).toList();

  static VocabTerm? termById(String id) {
    try {
      return terms.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<Movie> moviesByGenre(Genre genre) {
    if (genre == Genre.all) return movies;
    return movies.where((m) => m.genres.contains(genre)).toList();
  }
}
