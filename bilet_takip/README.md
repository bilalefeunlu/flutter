<div align="center">

# Bilet Takip

Çevrimdışı bilet satış, referans ve müşteri analiz uygulaması (**Flutter**).

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Flutter CI](https://github.com/bilalefe/flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/bilalefe/flutter/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-10B981.svg)](LICENSE)

<!-- Ekran görüntülerini screenshots/ klasörüne ekleyip aşağıdaki satırların başındaki yorum işaretlerini kaldırın -->
<!--
<p>
  <img src="screenshots/dashboard.png" width="240" alt="Özet Ekranı" />
  <img src="screenshots/sales.png" width="240" alt="Satışlar Ekranı" />
  <img src="screenshots/people.png" width="240" alt="Müşteriler Ekranı" />
</p>
-->

</div>

---

## Özellikler

| Özellik | Açıklama |
|---|---|
| **Özet & KPI Paneli** | Toplam ciro, bilet adetleri ve son satışları canlı olarak izleme |
| **Cinsiyet Dağılımı Grafiği** | Satışların cinsiyete göre dağılımını görsel grafikle analiz etme |
| **Satış Yönetimi & Filtreleme** | Yeni bilet satışı ekleme, ödeme durumu takibi ve filtreleme |
| **Müşteri & Referans Analizi** | Müşteri ve referans bazlı özetler ve detay panelleri |
| **CSV Dışa Aktarma & Paylaşım** | Satış verilerini CSV formatında dışa aktarıp paylaşma |
| **Çevrimdışı SQLite Depolama** | İnternet bağlantısı olmadan yerel SQLite veritabanında güvenli saklama |
| **Material 3 Arayüz** | Türkçe yerelleştirme destekli modern 3 sekmeli (`Özet`, `Satışlar`, `Müşteriler`) tasarım |

---

## Proje Mimarisi

```text
lib/
├── core/
│   ├── theme/
│   │   └── app_theme.dart                 # Material 3 tema tanımları
│   └── utils/
│       ├── csv_export.dart                # Satış kayıtlarını CSV formatına dönüştürme
│       ├── feedback.dart                  # Kullanıcı geri bildirim yardımcıları
│       ├── formatters.dart                # Tarih ve para birimi biçimlendirme
│       └── text_key.dart                  # Metin anahtarlama ve arama yardımcıları
├── models/
│   ├── analytics.dart                     # Özet (Dashboard) istatistik modelleri
│   ├── customer_summary.dart              # Müşteri özet modeli
│   ├── gender.dart                        # Cinsiyet enum ve etiketleri
│   ├── payment_status.dart                # Ödeme durumu enum ve etiketleri
│   ├── referral_summary.dart              # Referans özet modeli
│   ├── sale_filter.dart                   # Satış filtreleme modeli
│   └── ticket_sale.dart                   # Bilet satış veri modeli
├── providers/
│   └── sales_providers.dart               # Riverpod tabanlı durum yönetimi
├── repositories/
│   ├── ticket_repository.dart             # Depolama soyut arayüzü
│   ├── sqlite_ticket_repository.dart      # SQLite tabanlı yerel veritabanı
│   └── memory_ticket_repository.dart      # Test ve bellek içi depo
├── screens/
│   ├── home_shell.dart                    # 3 sekmeli alt gezinme kabuğu
│   ├── dashboard_screen.dart              # KPI, grafik ve son satışlar ekranı
│   ├── sales_screen.dart                  # Satış listesi ve filtreleme ekranı
│   ├── people_screen.dart                 # Müşteri ve referans analiz ekranı
│   ├── sale_form_sheet.dart               # Satış ekleme/düzenleme alt paneli
│   ├── customer_detail_sheet.dart         # Müşteri detay alt paneli
│   ├── referral_detail_sheet.dart         # Referans detay alt paneli
│   └── export_sheet.dart                  # CSV dışa aktarma alt paneli
├── widgets/
│   ├── empty_state.dart                   # Boş durum bileşeni
│   ├── gender_chart.dart                  # Cinsiyet dağılım grafiği
│   ├── kpi_card.dart                      # KPI özet kartı
│   ├── payment_badge.dart                 # Ödeme durumu rozeti
│   ├── sale_tile.dart                     # Satış liste satırı
│   ├── section_card.dart                  # Bölüm kartı kapsayıcısı
│   └── section_header.dart                # Bölüm başlığı
└── main.dart                              # Uygulama giriş noktası
```

---

## Kullanılan Paketler

| Paket | Amaç |
|---|---|
| [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) | Durum yönetimi ve bağımlılık enjeksiyonu |
| [`sqflite`](https://pub.dev/packages/sqflite) | Çevrimdışı yerel SQLite veritabanı |
| [`path`](https://pub.dev/packages/path) & [`path_provider`](https://pub.dev/packages/path_provider) | Veritabanı ve geçici dosya yolları |
| [`intl`](https://pub.dev/packages/intl) | Türkçe tarih, saat ve para birimi biçimlendirme |
| [`share_plus`](https://pub.dev/packages/share_plus) | Dışa aktarılan CSV dosyalarını paylaşma |

---

## Kurulum ve Çalıştırma

### Gereksinimler

- Flutter SDK `3.14.0+`
- Android SDK (API 21+) veya Xcode (iOS 12+)

### Adımlar

```bash
# Depoyu klonlayın ve proje klasörüne geçin
git clone https://github.com/bilalefe/flutter.git
cd flutter/bilet_takip

# Bağımlılıkları yükleyin
flutter pub get

# Bağlı cihazda veya emülatörde çalıştırın
flutter run

# Debug APK oluşturun
flutter build apk --debug
```

---

## Test ve Analiz

```bash
# Statik kod analizi
flutter analyze

# Birim ve widget testleri
flutter test
```

---

## Lisans

Bu proje [MIT Lisansı](LICENSE) altında lisanslanmıştır.
