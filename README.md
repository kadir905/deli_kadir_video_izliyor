# Deli Kadir Video İzliyor

Telefonunuzdaki videoları tek bir yerde keşfetmek, sıralamak, favorilere ayırmak ve tam ekran izlemek için hazırlanmış Flutter video oynatıcı uygulaması.

## Özellikler

- Android cihazdaki yerel videoları otomatik keşfetme ve ana sayfada listeleme
- Yalnızca cihazda gerçekten bulunan videoları gösterme; örnek veya rastgele video kullanmama
- Videoları oluşturulma tarihine göre en yeniden en eskiye ya da en eskiden en yeniye sıralama
- Video küçük görselleri, dosya adı, tarih ve süre bilgisi
- Favorilere ekleme ve favoriler ekranında filtreleme
- Dikey ve yatay tam ekran video oynatma
- Android Picture-in-Picture desteğiyle video izlerken uygulamadan ayrılabilme
- Uygulama içi bildirim merkezi ve okunmamış bildirim göstergesi
- Telefon galerisindeki video erişimi için Android izin akışı
- Deli Kadir Video İzliyor markalı uygulama logosu ve launcher ikonu

## Ekranlar

| Alan | Açıklama |
| --- | --- |
| Ana sayfa | Telefonda bulunan videoları tarihe göre listeler. |
| Video oynatıcı | Oynatma, duraklatma, ilerleme ve yatay tam ekran kontrollerini sunar. |
| Favoriler | Kullanıcının favoriye aldığı yerel videoları gösterir. |
| Profil | Video, favori ve bildirim özetlerini sunar. |
| Bildirim merkezi | Tarama ve uygulama içi durum bildirimlerini yönetir. |

## Teknolojiler

- [Flutter](https://flutter.dev/)
- Dart
- [`video_player`](https://pub.dev/packages/video_player)
- [`photo_manager`](https://pub.dev/packages/photo_manager)
- [`material_ui`](https://pub.dev/packages/material_ui)

## Gereksinimler

- Flutter SDK ve Dart SDK
- Android Studio veya Android SDK
- Android cihaz ya da emülatör
- Android 13 ve üzeri için video medya izni; Android 12 ve altı için depolama izni

## Kurulum

```bash
git clone https://github.com/kadir905/deli_kadir_video_izliyor.git
cd deli_kadir_video_izliyor
flutter pub get
flutter run
```

Uygulama ilk açıldığında telefondaki videoları taramak için medya erişim izni ister. İzin verilmezse ana sayfada yerel videolar gösterilemez.

## APK oluşturma

```bash
flutter build apk --release
```

Oluşturulan dosya: `build/app/outputs/flutter-apk/app-release.apk`

## Test ve kalite kontrolü

```bash
flutter analyze
flutter test
```

## Android izinleri

Uygulama Android sürümüne göre gerekli medya erişim izinlerini manifest üzerinden tanımlar. Kullanıcı izni olmadan dosya taraması yapılmaz. Uygulama yalnızca video medya türünü sorgular ve oynatma için yerel dosya erişimi kullanır.

## Gizlilik

Bu uygulamanın amacı cihazdaki videoları listelemek ve oynatmaktır. Uygulama dışındaki uygulamalardan klavye girdisi toplamaz, keylogger içermez ve hassas kullanıcı girdilerini arka planda kaydetmez. Favoriler ve bildirimler uygulama içindeki kullanıcı etkileşimleriyle sınırlıdır.

## Proje yapısı

```text
lib/main.dart                         Ana Flutter uygulaması
assets/deli_kadir_logo.png             Uygulama logosu
android/app/src/main/                  Android izinleri, launcher ve PiP yapılandırması
test/widget_test.dart                  Widget testi
pubspec.yaml                           Paket ve asset tanımları
```

## Lisans

Bu proje özel kullanım için hazırlanmıştır. Yeniden dağıtım ve marka kullanımı için proje sahibinden izin alınmalıdır.
