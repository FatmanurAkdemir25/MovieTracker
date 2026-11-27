# 🎬 MovieTracker - Film Keşif ve Takip Uygulaması

Letterboxd benzeri modern, estetik ve zengin bir film keşif ve sosyal takip mobil uygulaması. Kullanıcıların trend ve vizyondaki filmleri keşfedebileceği, arama yapabileceği, izleme listesi (Watchlist) oluşturabileceği, izlediklerini işaretleyip yıldız puanı verebileceği ve topluluk incelemeleri yazabileceği tam teşekküllü bir Flutter uygulamasıdır.

---

## 🚀 Öne Çıkan Özellikler

- **Gelişmiş Keşif (Discovery):** Günün trendleri, vizyondakiler, popüler ve en çok beğenilen filmler.
- **Dinamik Tür Filtreleme:** Aksiyon, Bilim Kurgu, Dram, Macera gibi türlere göre filtreleme chipleri.
- **Akıllı Sonsuz Kaydırma (Infinite Scroll):** Sayfa sonuna gelindiğinde yeni filmlerin otomatik yüklenmesi.
- **Anlık Film Arama (Debounced Search):** Sunucuya gereksiz istek atmayan 500ms debounce mekanizması ve son arama geçmişi (`shared_preferences`).
- **Letterboxd Tarzı Film Detayı:** Yüksek çözünürlüklü afişler (`SliverAppBar`), oyuncu kadrosu, film süresi, çıkış tarihi ve YouTube resmi fragman bağlantısı.
- **İzleme Listesi & İzlendi:** Tek tıkla filme ait izleme listesi (Watchlist) ve izlendi (Watched) durumunu yönetme.
- **Puanlama ve İnceleme:** 1–5 arası yıldız puanlama ve en az 10 karakterli inceleme yazma/düzenleme/silme.
- **Karanlık / Aydınlık Mod (Dark & Light Theme):** Sinematik koyu mod ve şık açık mod desteği (tercih yerel hafızada saklanır).
- **Zarif Çevrimdışı ve Mock Fallback:** API anahtarı girilmemiş olsa dahi uygulamanın çökmesini engelleyen ve kesintisiz deneyim sunan mock veri mimarisi.
- **TMDB Atıf & Yasal Uyarı:** TMDB API kullanım kurallarına uygun atıf ve bildirim alanı.

---

## 🛠️ Mimari ve Teknolojiler

Proje, **Feature-First / Layered Clean Architecture** yaklaşımıyla inşa edilmiştir:

```
lib/
├── core/
│   ├── constants/            # Renk paleti (AppColors), API adresleri (ApiConstants)
│   ├── network/              # Dio istemcisi, Auth & Log Interceptor'ları, Hata yönetimi
│   ├── theme/                # Material 3 Dark / Light temaları ve ThemeCubit
│   └── utils/                # Validatörler ve tarih/süre biçimlendiriciler
│
├── data/
│   ├── datasources/
│   │   ├── local/            # LocalStorageService (SharedPreferences)
│   │   └── remote/           # TmdbRemoteDataSource, TmdbMockData, FirestoreDataSource
│   ├── models/               # Freezed & JSON Modelleri (Movie, MovieDetail, Cast, Genre, Review, UserProfile)
│   └── repositories/         # MovieRepository, AuthRepository, SocialRepository
│
├── logic/                    # State Management (Bloc / Cubit)
│   ├── auth/                 # AuthCubit & AuthState (Firebase / Demo oturum)
│   ├── movies/               # MovieCubit, MovieState, MovieDetailCubit
│   ├── search/               # SearchCubit & SearchState (Debounce & Geçmiş)
│   └── social/               # WatchlistCubit, ReviewCubit
│
└── presentation/             # UI Katmanı
    ├── router/               # Declarative GoRouter yapılandırması
    ├── screens/              # HomeScreen, SearchScreen, MovieDetailScreen, ProfileScreen, LoginScreen, RegisterScreen
    └── widgets/              # MovieCard, ShimmerLoading, ErrorView, EmptyView, RatingDialog
```

### Neden Bloc / Cubit Seçildi?
- **Katman Ayrımı:** UI bileşenleri ağ veya veritabanı kodlarını doğrudan bilmez; iş mantığı tamamen Cubit sınıflarında yönetilir.
- **Tahmin Edilebilirlik:** Durumlar (Initial, Loading, Success, Empty, Error) kesin ve tip güvenli olarak modellenmiştir.
- **Test Edilebilirlik:** Repository'ler ve Cubit'ler bağımsız olarak mock'lanabilir ve test edilebilir.

---

## 🔑 TMDB API Anahtarını Alma ve Projeye Ekleme

Uygulamanız canlı TMDB API'den gerçek verileri çekmeye hazırdır. API anahtarınızı projenize eklemek için şu adımları izleyin:

1. [themoviedb.org](https://www.themoviedb.org/) adresine gidin ve ücretsiz bir hesap oluşturun.
2. Sağ üstteki profil simgenize tıklayıp **Ayarlar (Settings)** > **API** sekmesine geçin.
3. Bir geliştirici anahtarı oluşturun.
4. Karşınıza çıkacak olan:
   - **API Key (v3 auth)** (örn: `3a1b2c4d5e...`) veya
   - **API Read Access Token (v4 auth)** (uzun Bearer token) değerini kopyalayın.
5. Proje ana dizininde bulunan [`.env`](file:///.env) dosyasını açın:
   ```env
   TMDB_API_KEY=buraya_aldiginiz_api_anahtarini_yapistirin
   TMDB_READ_ACCESS_TOKEN=buraya_aldiginiz_tokeni_yapistirin (opsiyonel)
   TMDB_BASE_URL=https://api.themoviedb.org/3
   TMDB_IMAGE_BASE_URL=https://image.tmdb.org/t/p/w500
   TMDB_ORIGINAL_IMAGE_BASE_URL=https://image.tmdb.org/t/p/original
   ```
6. Dosyayı kaydedin. Uygulamayı yeniden başlattığınızda (`R` veya `flutter run`) canlı TMDB API verileri otomatik olarak gelecektir!
> **Not:** API anahtarınız henüz yoksa veya boşsa, uygulama önceden tanımlanmış zengin mock verilerle kesintisiz çalışmaya devam eder.

---

## ⚙️ Kurulum ve Çalıştırma

### Gereksinimler
- Flutter SDK 3.24+ (Dart 3+)
- Android Studio / VS Code & Android Emülatör veya Cihaz

### 1. Bağımlılıkları Yükleyin
```bash
flutter pub get
```

### 2. Modelleri Üretin (Gerekirse)
Projede Freezed ve JSON Serialization kullanılmıştır:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Analiz ve Testleri Çalıştırın
```bash
flutter analyze
flutter test
```
*(Proje 0 hata, 0 uyarı ile standartlara tam uygundur.)*

### 4. Uygulamayı Başlatın
```bash
flutter run
```

---

## 🔥 Firebase Kurulumu (Opsiyonel Canlı Bulut)

Firebase Firestore ve Authentication entegrasyonu kod seviyesinde tam hazırdır. Kendi Firebase projenizi bağlamak için:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

### Firestore Güvenlik Kuralları (`firestore.rules`):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Kullanıcı profili ve kişisel listeler
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;

      match /watchlist/{movieId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      match /watched/{movieId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }

    // İncelemeler: Herkes okuyabilir, yalnızca sahibi ekleyip silebilir
    match /reviews/{reviewId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && resource.data.userId == request.auth.uid;
    }
  }
}
```

---

## 📄 Lisans ve Atıf
Bu proje eğitim ve portfolyo amacıyla geliştirilmiştir. Film verileri ve görseller **TMDB (The Movie Database)** tarafından sağlanmaktadır.
