import 'package:movie_tracker/data/models/movie.dart';
import 'package:movie_tracker/data/models/movie_detail.dart';
import 'package:movie_tracker/data/models/genre.dart';
import 'package:movie_tracker/data/models/cast.dart';

class TmdbMockData {
  TmdbMockData._();

  static final List<Genre> mockGenres = [
    const Genre(id: 28, name: 'Aksiyon'),
    const Genre(id: 12, name: 'Macera'),
    const Genre(id: 16, name: 'Animasyon'),
    const Genre(id: 35, name: 'Komedi'),
    const Genre(id: 80, name: 'Suç'),
    const Genre(id: 18, name: 'Dram'),
    const Genre(id: 14, name: 'Fantastik'),
    const Genre(id: 27, name: 'Korku'),
    const Genre(id: 878, name: 'Bilim Kurgu'),
    const Genre(id: 53, name: 'Gerilim'),
  ];

  static final List<Movie> mockMovies = [
    const Movie(
      id: 693134,
      title: 'Dune: Çöl Gezegeni Bölüm İki',
      overview: 'Paul Atreides, ailesini yok eden komploculara karşı bir intikam savaşı yürütürken Chani ve Fremenler ile birleşir.',
      posterPath: '/8b8R8l88Qje9dn9OE8PY05Nxl1X.jpg',
      backdropPath: '/xOMo8BRK7PfcJv9JCnx7s520fff.jpg',
      releaseDate: '2024-02-27',
      voteAverage: 8.3,
      voteCount: 4890,
      genreIds: [878, 12],
    ),
    const Movie(
      id: 872585,
      title: 'Oppenheimer',
      overview: 'Amerikalı bilim insanı J. Robert Oppenheimer ve atom bombasının yapılış sürecindeki rolünün hikayesi.',
      posterPath: '/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg',
      backdropPath: '/rLb2cwF3Pazuxaj0sRXQ037tGI1.jpg',
      releaseDate: '2023-07-19',
      voteAverage: 8.1,
      voteCount: 8120,
      genreIds: [18, 36],
    ),
    const Movie(
      id: 157336,
      title: 'Yıldızlararası (Interstellar)',
      overview: 'İnsanlığın Dünya\'daki zamanı tükenirken, bir grup araştırmacı tarihin en önemli görevine çıkar.',
      posterPath: '/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
      backdropPath: '/rAiYTsqJJR9voehnh0SVAzda92G.jpg',
      releaseDate: '2014-11-05',
      voteAverage: 8.4,
      voteCount: 34500,
      genreIds: [12, 18, 878],
    ),
    const Movie(
      id: 27205,
      title: 'Başlangıç (Inception)',
      overview: 'Hedeflerinin bilinçaltına girerek bilgi çalan yetenekli bir hırsıza, bir fikri zihne yerleştirme görevi verilir.',
      posterPath: '/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg',
      backdropPath: '/8ZTVqvKDQ8emSGUEMjsS4yHAwrp.jpg',
      releaseDate: '2010-07-15',
      voteAverage: 8.4,
      voteCount: 36000,
      genreIds: [28, 878, 12],
    ),
    const Movie(
      id: 550,
      title: 'Dövüş Kulübü (Fight Club)',
      overview: 'Uykusuzluk çeken bir büro çalışanı ve karizmatik bir sabun üreticisi, kuralları olan yeraltı bir dövüş kulübü kurar.',
      posterPath: '/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg',
      backdropPath: '/hZkgoQYus5vegHoetLkCJzb17zJ.jpg',
      releaseDate: '1999-10-15',
      voteAverage: 8.4,
      voteCount: 28900,
      genreIds: [18],
    ),
    const Movie(
      id: 155,
      title: 'Kara Şövalye (The Dark Knight)',
      overview: 'Batman, Gotham\'ı terörize eden Joker olarak bilinen esrarengiz caniyle karşı karşıya gelir.',
      posterPath: '/qJ2tW6WMUDux911r6m7haRef0WH.jpg',
      backdropPath: '/nMKdUUepR0i5zn0y1T4CsSB5chy.jpg',
      releaseDate: '2008-07-16',
      voteAverage: 8.5,
      voteCount: 32000,
      genreIds: [18, 28, 80, 53],
    ),
    const Movie(
      id: 238,
      title: 'Baba (The Godfather)',
      overview: 'Yaşlanan bir mafya babası, gizli imparatorluğunun kontrolünü gönülsüz oğluna devreder.',
      posterPath: '/3bhkrj58Vtu7enYsRolD1fZdja1.jpg',
      backdropPath: '/tmU7GeKVybMWF9YOCagmsgn9XYd.jpg',
      releaseDate: '1972-03-14',
      voteAverage: 8.7,
      voteCount: 20000,
      genreIds: [18, 80],
    ),
    const Movie(
      id: 496243,
      title: 'Parazit (Parasite)',
      overview: 'Yoksul bir ailenin tüm fertleri, kurnazca zengin bir ailenin evine sızmayı başarır.',
      posterPath: '/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg',
      backdropPath: '/hiKmpZMGZsrkA3cdce8a7Dpos1j.jpg',
      releaseDate: '2019-05-30',
      voteAverage: 8.5,
      voteCount: 17800,
      genreIds: [35, 53, 18],
    ),
  ];

  static MovieDetail getMockDetail(int id) {
    final movie = mockMovies.firstWhere(
      (m) => m.id == id,
      orElse: () => mockMovies.first,
    );

    return MovieDetail(
      id: movie.id,
      title: movie.title,
      overview: movie.overview,
      posterPath: movie.posterPath,
      backdropPath: movie.backdropPath,
      releaseDate: movie.releaseDate,
      voteAverage: movie.voteAverage,
      voteCount: movie.voteCount,
      runtime: 166,
      tagline: 'Korku zihin katilidir.',
      genres: const [
        Genre(id: 878, name: 'Bilim Kurgu'),
        Genre(id: 12, name: 'Macera'),
      ],
      trailerKey: 'Way9Dexny3w',
      cast: const [
        Cast(id: 1, name: 'Timothée Chalamet', character: 'Paul Atreides', profilePath: '/BE2sdjpgsa2rNTFa66f7upkaOP.jpg'),
        Cast(id: 2, name: 'Zendaya', character: 'Chani', profilePath: '/tyFk5s9h6O4n6a2hI7i5u0U9b2g.jpg'),
        Cast(id: 3, name: 'Rebecca Ferguson', character: 'Lady Jessica', profilePath: '/6NRly9uFpW8xV3a31cR9g7e.jpg'),
        Cast(id: 4, name: 'Javier Bardem', character: 'Stilgar', profilePath: '/g4H3nZ5j4oGq8vX3n9z1m4.jpg'),
      ],
    );
  }
}
