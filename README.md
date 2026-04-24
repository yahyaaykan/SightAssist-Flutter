**Geliştiren:** [Yahya Aykan](https://github.com/yahyaaykan)

<h1 align="center">
  🌟 Erişilebilir Yaşam Rehberi (Gözüm Ol) 🌟
</h1>

<p align="center">
  <strong>Dezavantajlı Bireyler İçin Özgün, Çevrimdışı (Offline) ve Native API Tabanlı Mobil Asistan</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" />
  <img src="https://img.shields.io/badge/Machine%20Learning-FF6F00?style=for-the-badge&logo=google&logoColor=white" />
  <img src="https://img.shields.io/badge/Accessibility-000000?style=for-the-badge&logo=accessibility&logoColor=white" />
</p>

## 📖 İçindekiler
1. [Proje Özeti ve Gerçek Problem](#-1-proje-özeti-ve-gerçek-problem)
2. [Sistem Mimarisi (Mermaid)](#-2-sistem-mimarisi)
3. [Temel Çözümler ve Dezavantajlı Gruplar İçin Faydası](#-3-temel-çözümler-ve-dezavantajlı-gruplar-i̇çin-faydası)
4. [Kullanılan Cihaz Özellikleri ve Native API Dökümü](#-4-kullanılan-cihaz-özellikleri-ve-native-api-dökümü)
5. [Özgün UI / UX Mimari Kararları](#-5-özgün-ui--ux-mimari-kararları)
6. [Mimari Klasör Yapısı](#-6-mimari-klasör-yapısı)
7. [Kurulum ve Çalıştırma (Developer Guide)](#-7-kurulum-ve-çalıştırma-developer-guide)
8. [Gelecek Vizyonu (V2 Yol Haritası)](#-8-gelecek-vizyonu-v2-yol-haritası)

---

## 📖 1. Proje Özeti ve Gerçek Problem
Toplumumuzdaki dezavantajlı grupların (özellikle **görme engelli bireyler** ve **yaşlıların**) günlük hayatta karşılaştıkları en büyük bariyer, fiziksel ortamı algılama ve acil bir durumda iletişim kurma zorluğudur. Piyasadaki mevcut birçok çözüm internet bağlantısına (bulut yapay zeka servislerine) bağımlıdır. 

Bu proje, gücünü **Cihaz Özellikleri ve Native API'lerden** alarak; internetin kısıtlı olduğu veya hiç olmadığı metro istasyonları, kırsal kesimler veya bağlantı kopukluklarında dahi çalışabilen "Gözüm Ol" çözümünü sunmaktadır. Uçtan uca tüm işlemler (kamera görüntü işleme, lokasyon bulma, seslendirme) **On-Device (Cihaz Üzerinde)** gerçekleşir.

---

## 🧠 2. Sistem Mimarisi

Uygulamanın çevrimdışı çalışma ve native donanımla iletişim mantığını aşağıdaki şemadan inceleyebilirsiniz:

```mermaid
graph TD
    A[Kullanıcı Arayüzü] -->|Dokunma/Gesture| B{Eylem Seçimi}
    
    B -->|Çevreyi Tanı Dokunuşu| C[Camera API Native]
    C -->|Frame Buffer NV21| D[Google ML Kit]
    D -->|Offline On-Device Inference| E[Nesne Tespit Sonuçları]
    E -->|Confidence > %65| F[Türkçe Çeviri Sözlüğü]
    F -->|Çevrilen Metin| G[Flutter TTS]
    G -->|Native Audio Engine| H((Sesli Çıktı))
    
    B -->|Acil Durum Dokunuşu| I[Geolocator API]
    I -->|GPS Uydusu Sinyali| J[Enlem & Boylam]
    J -->|URL Launcher URI| K[Native SMS İstemcisi]
    K -->|Otomatik Mesaj & Konum| L((Acil Çağrı Gönderimi))
```

---

## 🎯 3. Temel Çözümler ve Dezavantajlı Gruplar İçin Faydası

### 👁️ Görme Engelliler İçin: "Çevreyi Tanı"
Kullanıcı uygulamaya girdiği andan itibaren **Metin-Ses Sistemi (TTS)** ile yönlendirilir. Ana ekranda "çevreyi tanı" butonuna uzun veya kısa basıldığında **cihaz kamerası** devreye girer. Machine Learning kullanılarak nesneler saniyeler içinde taranır. Görülen nesneler, Türkçeye çevrilerek TTS motoru vasıtasıyla kullanıcıya sesli bir şekilde iletilir *(Örn: "Önünüzde sandalye bulundu. Sağ tarafta kapı var.")*. 

### 🧓 Yaşlılar ve Bakıma Muhtaç Bireyler: "Acil Durum (SOS)"
Kaybolma, yönünü şaşırma veya ani bir rahatsızlık (hipertansiyon, düşme vs.) durumlarında kompleks menülerde kaybolmaya gerek kalmaz. Ekran boyutunun yarısını kaplayan **dev yüksek kontrastlı butona** basıldığında cihazın GPS modülü harekete geçer, tam nokta atışı koordinat saptanır ve telefonun SMS servisi açılarak önceden belirlenmiş acil yardım mesajı ile birlikte koordinatlar kaydedilir.

---

## 🛠 4. Kullanılan Cihaz Özellikleri ve Native API Dökümü

Bu projede donanımın tam kapasiteyle ve düşük gecikmeyle kullanılması hedeflenmiştir.

| Native Cihaz Özelliği | Kullanılan Flutter Paketi | Teknik Mantık & Entegrasyon Detayı |
| :--- | :--- | :--- |
| **Kamera & Donanım** | `camera` | Saniyede alınan çoklu kareler (frames) `InputImage` formatına dönüştürülüp hafızaya işlenir. Android tarafında CameraX, iOS tarafında AVFoundation yönlendirmeleri ile çalışır. |
| **Ses Motoru (TTS)** | `flutter_tts` | İşletim sisteminin yerleşik Text-to-Speech motorlarını tetikleyerek (Android: TextToSpeech, iOS: AVSpeechSynthesizer) cihaz çevrimdışıyken sesli asistanlık sunulur. |
| **Konum (GPS) Servisi**| `geolocator` | `LocationAccuracy.best` ayarı ile baz istasyonu değil doğrudan donanım seviyesindeki GPS uydusundan enlem/boylam çekilir. |
| **Intent / URI Başlatıcı**| `url_launcher` | `sms:+905555555?body=Yardım...` formatındaki Intent (Android) veya URI Scheme (iOS) ile sistemin yerleşik SMS uygulamasına konum verisi transfer edilir. |
| **Özel İzin Yönetimi** | `permission_handler` | Camera ve GPS için Runtime Permission (Çalışma Zamanı İzinleri) asenkron mimaride yönetilir. |
| **Yapay Zeka (ML)** | `google_mlkit_object_detection` | Tamamen internet bağlantısından bağımsız çalışacak "Base" model `.tflite` formatında cihaza yüklenir. Bulut API'si yerine lokal inference kullanılarak verilerin veri gizliliği korunur ve milisaniyelik hız artırılır. |

---

## 📱 5. Özgün UI / UX Mimari Kararları

Erişilebilirlik (Accessibility) sadece bir özellik değil, bu uygulamanın **temel tasarım ilkesidir**:
1. **Maksimum Kontrast ve Tipografi:** Renkler `Siyah (Arka Plan)`, `Açık Mavi` ve `Koyu Kırmızı (Acil Durum)` olmak üzere, renk körleri ve az görenler (low-vision) için algılanması en kolay renk uzaylarında seçilmiştir.
2. **Büyük Hedef Alanları (Gesture'lar):** Uygulamadaki düğmeler neredeyse tüm ekranı kapsar. Ekranın kabaca üst veya alt kısmına dokunmak işlevin aktif olması için yeterlidir.
3. **Semantics Ağacı (Talkback Uyumlu):** Tüm widget'lar Flutter'ın `Semantics` sınıfı ile sarmalanmış olup, Android TalkBack ve iOS VoiceOver ekran okuyucularına detaylı açıklamalar (descriptions) gönderir.

---

## 📁 6. Mimari Klasör Yapısı

```bash
lib/
 ├── main.dart                      # Uygulama Giriş Noktası & Temalar
 └── screens/
      ├── home_screen.dart           # Ana Seçim ve Sesli Yönlendirme (TTS Init)
      ├── camera_detector_screen.dart# Object Detection / On-device ML
      └── sos_screen.dart            # GPS Konum tespiti ve Native SMS Yönlendirmesi
```

---

## 🚀 7. Kurulum ve Çalıştırma (Developer Guide)

> [!CAUTION]
> Projenin Native özellikleri simülatörlerde tam randımanlı test edilemeyebilir. Tam test için projenin gerçek bir cihaza (Fiziksel Android / Fiziksel iOS cihaz) yüklenmesi tavsiye edilir.

**Adımlar:**
1. **GitHub Üzerinden Klonlayın:**
   ```bash
   git clone https://github.com/yahyaaykan/SightAssist-Flutter.git
   cd SightAssist-Flutter
   ```
2. **Kütüphaneleri Kurun:**
   ```bash
   flutter pub get
   ```
3. **Fiziksel Cihazınızı Bağlayın ve Başlatın:**
   ```bash
   flutter run
   ```

### 💡 Kurulum Sırasında Olası Hatalar ve Çözümleri
* **MinSdkVersion Hatası:** `google_mlkit_object_detection` en az SDK 21 gerektirir. `android/app/build.gradle` içindeki minimum SDK versiyonu 21'e ayarlanmıştır, ancak farklı bir cihazda API hatası alırsanız kontrol edin.
* **Camera / Konum İzni Reddedildi Hatası:** İlk kurulum sağlandığında Cihazın **Ayarlar > Uygulamalar > Gözüm Ol > İzinler** menüsünden erişimlerin verildiğinden emin olun.
* **Emülatör Siyah Ekran (Impeller Engine Crash):** Bazı Android emülatörlerinde grafik motoru çökebilir. Bu sorun `AndroidManifest.xml` içerisine `EnableImpeller = false` eklenerek (projede mevcuttur) çözülmüştür.

---

## 🛣 8. Gelecek Vizyonu (V2 Yol Haritası)

Projeyi son kullanıcı uygulaması haline getirmek ve daha yetkin bir "Akıllı Baston" seviyesine ulaştırmak için planlanan güncellemeler:
* **Özel (Trained) .tflite Modelleri:** Günlük hayata dair daha spesifik (ilaç kutusu okuma, para/banknot tanıma) objeleri algılayabilen algoritma geliştirmeleri.
* **İvmeölçer (Accelerometer) Güvenliği:** Bir düşme/çarpma (Fall Detection) hissettiğinde, uygulamanın arka planda kendi kendine Acil Durum protokolünü başlatması.
* **Platform Channels Haptic (Titreşim):** LiDAR veya Native titreşim API'leri yardımıyda, nesne yakınlaştıkça akıllı titreşimler üreterek kullanıcıyı fiziksel olarak yönlendirmesi.

---
*Geliştirilen bu proje bir etkinlik çıktısı olarak **Cihaz Özellikleri ve Native API'ler** dersi kapsamında oluşturulmuştur. Tüm hakları saklıdır.*
