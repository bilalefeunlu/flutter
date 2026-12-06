<div align="center">

# Flutter Projeleri

**Flutter & Dart** ile geliştirilmiş mobil uygulama projelerimin toplandığı ana depo.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Flutter CI](https://github.com/bilalefe/flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/bilalefe/flutter/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-10B981.svg)](LICENSE)

</div>

---

## Projeler

| Proje | Açıklama | Öne Çıkan Özellikler | Klasör |
|---|---|---|---|
| **QR Scanner** | Minimalist ve modern QR kod tarayıcı | Canlı kamera & galeri tarama, tarih gruplu geçmiş, favoriler, çoklu silme, güvenli link önizleme | [`qr-scanner/`](qr-scanner/) |
| **Bilet Takip** | Çevrimdışı bilet satış, referans ve müşteri analiz uygulaması | SQLite depolama, KPI & cinsiyet grafiği, müşteri/referans analizi, CSV dışa aktarma | [`bilet_takip/`](bilet_takip/) |

---

## Kullanım

Her proje kendi klasörü altında bağımsız bir Flutter uygulaması olarak yapılandırılmıştır. Çalıştırmak istediğiniz projenin klasörüne girip bağımlılıkları yüklemeniz yeterlidir:

```bash
git clone https://github.com/bilalefe/flutter.git
cd flutter/qr-scanner
flutter pub get
flutter run
```

---

## Lisans

Bu depodaki projeler aksi belirtilmedikçe [MIT Lisansı](LICENSE) ile lisanslanmıştır.
