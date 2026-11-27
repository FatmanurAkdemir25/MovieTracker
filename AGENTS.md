# MovieTracker - AI Agent Rules & Development Guidelines

Bu dosya, projede çalışan yapay zeka asistanlarının (AI Agents) uymak zorunda olduğu kuralları ve geliştirme standartlarını tanımlar.

---

## 1. İletişim ve Dil Standartları
- **Dil:** Kullanıcı ile iletişim tamamen Türkçe olacaktır.
- **Açıklık:** Belirsiz veya eksik bir gereksinimle karşılaşıldığında tahmin yürütmek yerine kullanıcıya doğrudan soru sorulmalıdır.
- **Şeffaflık:** Yapılan işlemler adım adım ve anlaşılır bir dille kullanıcıya özetlenmelidir.

## 2. Git ve Versiyon Kontrolü
- Kullanıcının açık ve net onayı olmadan **hiçbir git komutu** (`git commit`, `git push`, `git merge`, branch değiştirme vb.) çalıştırılmamalıdır.
- Oluşturulan veya değiştirilen dosyalar Git durumuna uygun hazırlanmalı, repoya çöp veya geçici dosya bırakılmamalıdır.

## 3. Gizli Bilgiler ve Güvenlik (Secrets & Credentials)
- **API Key ve Tokenlar:** TMDB API Key, Read Access Token, Firebase yapılandırma anahtarları veya JWT token gibi hiçbir gizli bilgi asla kaynak koda, log mesajlarına veya kullanıcı yanıtlarına doğrudan yazılmamalıdır.
- **Çevre Değişkenleri:** Gizli değerler yalnızca `.env` dosyasında tutulmalıdır.
- **Git Koruması:** `.env`, `google-services.json`, `GoogleService-Info.plist` ve `firebase_options.dart` dosyaları `.gitignore` dosyasında yer almalı, repoya commit edilmemelidir. Repoya yalnızca örnek şablon içeren `.env.example` dosyası eklenmelidir.

## 4. Kod Standartları ve Mimari
- **İsimlendirme:**
  - Tüm sınıf, metot, değişken, model ve enum isimleri **İngilizce** olmalıdır.
  - Sınıflar ve tipler: `PascalCase`
  - Değişkenler ve fonksiyonlar: `camelCase`
  - Dosya ve klasör isimleri: `snake_case`
- **Mimari:** Feature-first / Layered Clean Architecture yaklaşımı uygulanmalıdır:
  - `core/`: Uygulama genelinde kullanılan sabitler, ağ yapılandırması, tema ve yardımcı sınıflar.
  - `data/`: Data source (TMDB API, Firestore), Freezed/JSON modelleri ve repository implementasyonları.
  - `logic/`: State management (Bloc/Cubit) katmanı. UI asla doğrudan Dio veya Firebase çağırmaz.
  - `presentation/`: Ekranlar (Screens), ortak bileşenler (Widgets) ve GoRouter navigasyonu.
- **İstenmeyen Refactor:** Görev kapsamı dışındaki çalışan kodlar gereksiz yere baştan yazılmamalı, mevcut mimari korunmalıdır.

## 5. Riskli İşlemler ve Kod Üretimi (Code Generation)
- **Dosya Silme / Paket Ekleme:** Kullanıcının haberi olmadan kritik dosyalar silinmemeli, gereksiz ağır bağımlılıklar eklenmemelidir.
- **Generated Code:** Kod üretimiyle oluşan dosyalar (`*.g.dart`, `*.freezed.dart`, API client dosyaları) kesinlikle elle düzenlenmemelidir. Model değişikliğinde `dart run build_runner build --delete-conflicting-outputs` komutu çalıştırılmalıdır.

## 6. Test, Kalite ve Doğrulama
- Her önemli değişiklikten sonra `flutter analyze` çalıştırılmalı ve 0 hata / 0 uyarı hedeflenmelidir.
- Kodlar `dart format` standartlarına uygun olmalıdır.
- Testleri geçirmek amacıyla test mantığı veya assertion'lar zayıflatılmamalıdır.
