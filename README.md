# Kardiyo MLP

Yapay Zekanın Matematiksel Temelleri dersi projesi: 13 klinik bulgudan kalp-damar hastalığı olasılığını hesaplayan, NumPy ile sıfırdan eğitilmiş 13-8-1 sinir ağının Android uygulaması.

Ekip: Ali Alper Ünsal, Ayça Engindeniz, Irmak Atay, Ecegüneş Dağ

## Ekranlar

- **Giriş**: uygulamanın tanıtımı.
- **Teşhis**: 13 soru, numaralı kartlarda. Cevaplanmamış sorular mavi çerçeveyle görünür. Hepsi girilince olasılık üstte canlı olarak güncellenir. Karar eşiği τ 0,3 / 0,5 / 0,7 olarak seçilebilir (varsayılan 0,5).
- **Sinir Ağı**: 13 → 8 → 1 ağın çizimi. Bir gizli nörona dokunarak ham toplamını, ReLU çıktısını, sonuca katkısını ve onu en çok etkileyen 3 bulguyu görebilirsiniz. Altta adım adım hesap ve Z-skor tablosu var.
- **Model Lab**: final rapordaki doğruluk kıyaslaması, eğitim ayarları, eğitim eğrileri (Şekil 19 ve 20), eşik analizi (Şekil 21) ve geliştirme süreci.
- **Ayarlar**: açık / koyu / sistem teması, 3 yazı boyutu, yüksek kontrast, Türkçe / İngilizce.

## Model

`lib/model/mlp_model.dart` dosyasındaki μ, σ, W1, b1 ve W2 değerleri ilk sürümün `app-release.apk` dosyasından birebir alındı. b2 APK'da bulunamadı. Eski uygulamanın verdiği iki sonuçtan (%67,57 ve %97,15) 0,466814 olarak hesaplandı. Olası sapma en fazla ±0,006 yüzde puanıdır. `test/mlp_model_test.dart` bu iki sonucu doğrular.

## Derleme

Proje klasöründe bir terminal açıp şu komutları çalıştırın:

```
flutter create --org com.yzmt --project-name kardiyo_mlp --platforms android .
flutter pub get
flutter test
flutter build apk --release
```

İlk komut yalnızca eksik Android dosyalarını oluşturur, `lib/` klasörüne dokunmaz. APK şurada oluşur: `build/app/outputs/flutter-apk/app-release.apk`

Yazı tipleri (Atkinson Hyperlegible Next, Bricolage Grotesque) SIL Open Font License 1.1 ile lisanslıdır. Lisans metinleri `assets/fonts/` klasöründedir.

Akademik bir projedir, tıbbi tanı yerine geçmez.

## Ekip
- Ali Alper Ünsal – 241041092
- Ayça Engindeniz – 241041117
- Irmak Altay – 241046010
- Ecegüneş Dağ – 241046017
