# 🌟 Erişilebilir Yaşam Rehberi (Gözüm Ol) 🌟

![Erişilebilir Yaşam Rehberi Banner](https://img.shields.io/badge/Flutter-Dezavantajl%C4%B1%20Bireyler%20%C3%87%C3%B6z%C3%BCm-DeepPurple?style=for-the-badge&logo=flutter)

**"Dezavantajlı Bireyler İçin Özgün Mobil Çözüm"** projesi kapsamında, görme engelliler ve bakıma muhtaç yaşlılar/bireyler için tasarlanmış; tamamen **çevrimdışı (offline)** çalışabilen, yüksek kontrastlı ve sese dayalı mobil asistan.

---

## 📖 1. Proje Özeti ve Gerçek Problem
Toplumumuzdaki dezavantajlı grupların (özellikle görme engelli bireyler ve yaşlıların) günlük hayatta karşılaştıkları en büyük bariyer, dijital dünyadaki ve fiziksel dünyadaki bilgiye erişim eksikliğidir. Birçok çözüm internet bağlantısına (bulut yapay zeka servislerine) bağımlıdır ve acil durumlarda kullanılamaz durumdadır.

Bu proje, gücünü **Cihaz Özellikleri ve Native API'lerden** alarak; internetin olmadığı metro istasyonları, kırsal kesimler veya bağlantı kopukluklarında dahi çalışabilen "Gözüm Ol" (Erişilebilir Yaşam Rehberi) çözümünü sunmaktadır.

## 🎯 2. Temel Çözümler ve Dezavantajlı Gruplar İçin Faydası

1. **Görme Engelliler İçin - Çevreyi Tanı Bölümü:**
   Uygulama açılır açılmaz TTS (Metin-Ses okuma) sistemi ile kişiyi yönlendirir. Ekrana dokunulduğunda doğrudan Cihaz Kamerası açılır ve Machine Learning (Google ML Kit on-device model) kullanılarak arka arkaya nesneler tespit edilir. Tespit edilen nesneler anında Türkçeye çevrilerek **sesli (TTS)** olarak kişiye bildirilir. (Örn: "Masa bulundu.", "Sandalye bulundu.")

2. **Yaşlılar ve Bakıma Muhtaç Bireyler - Acil Durum / SOS:**
   Kaybolma veya düşme/acil yardım durumlarında tek dokunuşla (Yüksek Konstrastlı dev buton) `Geolocator` servisi cihaz yerel GPS modülünü tetikler. Alınan konum doğrudan Cihazın kendi SMS / Mesaj uygulaması kanalı ile "ACİL DURUM" şablonunda iletilmek üzere hazırlanır (`url_launcher` URI scheme).

---

## 🛠 3. Kullanılan Cihaz Özellikleri ve Native API Dökümü

Bu projede BMU1422 ders gereksinimlerine mükemmel uyum sağlayacak şu donanım ve API'ler entegre edilmiştir:

### A. Kamera & Galeri (Camera API)
- **Kullanım:** `camera` paketi üzerinden arka kameraya doğrudan erişim.
- **Mantık:** Saniyede birden fazla kare (frame) Capture edilir ve Native formatla (NV21) işlenerek doğrudan cihazın yerel CPU/NPU çekirdekleine gönderilir İşlenen karelerden elde edilen bulgular cihazdaki algoritmalar ile taranır.

### B. Ses & Video (Audio / TTS API)
- **Kullanım:** `flutter_tts` entegrasyonu.
- **Mantık:** Android'deki `TextToSpeech` sınıfını ve iOS'taki `AVSpeechSynthesizer` sınıflarını Native Channel ile çağırır. Görme engelli birey UI'a bakma ihtiyacı duymaz, tüm sistem konuşarak asistanlık yapar.

### C. Konum Servisleri (Location Services)
- **Kullanım:** `geolocator` kütüphanesi.
- **Mantık:** Uygulama WiFi vb. ağlara dayanmaz, doğrudan `LocationAccuracy.high` (GPS) seviyesinde uydular üzerinden gerçek enlem ve boylam bilgisini alır.

### D. Bağlantı ve Offline Özellikler (Connectivity & Background)
- **Kullanım:** İnternetsiz çalışma garantisi `google_mlkit_object_detection` (base local model) ile on-device yapay zeka sağlanmıştır. Bulut API'si (Cloud Vision) kullanılmış olsa internet gerekirdi; yerel bir tflite modülü projenin özgünlüğüdür.
- **Yarar:** Kırsal veya bağlantı barındırmayan bölgelerde görme engellinin objeleri/kapıları bulması garantilenir.

### E. Gizlilik & Güvenlik
- Uçtan uca tüm veriler cihazda işlendiğinden, kamera akışı hiçbir üçüncü taraf sunucuya gönderilmez. (Privacy by design).
- Native İzin the istemleri manifest seviyesinde minimize edilmiştir (`CAMERA`, `ACCESS_FINE_LOCATION`).

---

## 📱 4. Özgün UI / UX Mimari Kararları
1. **Yüksek Kontrast ve Tipografi:** Renkler `Siyah (Arka Plan)`, `Mavi (Görme Bölümü)` ve `Kırmızı (Acil Durum)` olmak üzere, renk körleri ve az görenler (low-vision) için maksimum kontrasta göre ayarlandı.
2. **Gesture ve Semantics:** İşletim sisteminin *TalkBack* modlarıyla uyumlu olması için tüm ekran bölünen 2 büyük Inkwell (Gesture) ile dolduruldu. Görme engelli kişi ekranın alt veya üst tarafına dokunması gerektiğini kolayca bulabilir.

---

## 🚀 5. Kurulum ve Çalıştırma (Developer Guide)

```bash
# 1. Repoyu Klonlayın
git clone https://github.com/USERNAME/yasam_rehberi.git

# 2. Bağımlılıkları Kurun
cd yasam_rehberi
flutter pub get

# 3. Android Cihaz (Debugger veya Emulator) Bağlayın
flutter run
```

### Kurulum Sırasında Olası Hatalar ve Çözümler
* **MinSdkVersion:** `google_mlkit_object_detection` 21 SDK ister. Hata alırsanız `android/app/build.gradle` içindeki minSdk değerinin 21 olduğunu doğrulayın. (Projemizde güncellenmiştir).
* **Kamera İzni Eksikliği:** Cihazda çalıştırıldığında ayarlar kısmından projeye Kamera ve Konum yetkisini verdiğinizden emin olun. (Run-time Permissions).

---

## 📁 6. Mimari Klasör Yapısı

```
/lib
  ├── main.dart                      # Uygulama Giriş Noktası & Temalar
  └── /screens
      ├── home_screen.dart           # Ana Seçim ve Sesli Yönlendirme (TTS Init)
      ├── camera_detector_screen.dart# Object Detection / On-device ML
      └── sos_screen.dart            # GPS Konum tespiti ve Native SMS URI Yönlendirmesi
```

---

## 🛣 7. Gelecek Vizyonu (V2 Yol Haritası)
Projeyi daha da ileri götürmek adına eklenecek özellikler:
- **Derin Öğrenme Model Genişletilmesi:** Daha kapsamlı bir `.tflite` modeli ile ilaç kutuları, banknot algılama.
- **Sensörler:** İvmeölçer (Accelerometer) API'si ile yaşlıların olası bir düşmesinde (fall detection) kendiliğinden SOS ekranına geçmesi.
- **Platform Channels:** Gelişmiş donanım titreşimi (haptic feedback) için batarya ve ivme değerlerine göre özelleştirilmiş titreşim komutları yazmak.

### Geliştirici ve Bildirim
Bu proje bir sınıf içi/dönem etkinliği çıktısı olarak `BMU1422 Cihaz Özellikleri ve Native API'ler` dersi için oluşturulmuştur.
Kullanılan teknolojiler Tamamen `Open Source` (Açık kaynak). Tüm hakları saklıdır.
