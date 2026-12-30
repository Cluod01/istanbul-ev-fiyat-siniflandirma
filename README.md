<div align="center">

<b>🇹🇷 Türkçe</b> | <a href="./README.en.md">🇬🇧 English</a>

</div>

# İstanbul Ev Fiyatları – Örüntü Tanıma ile Sınıflandırma (MATLAB)

İstanbul'daki ilanların **metrekare** ve **oda sayısı** bilgisine bakarak bir evin
**ucuz (Sınıf 1)** mu **pahalı (Sınıf 2)** mı olduğunu tahmin eden, k-katlamalı çapraz
doğrulamalı bir örüntü tanıma uygulaması.

## Veri

`data/istanbul-ev-fiyatlari.csv` — yaklaşık 25.000 ilan. Kullanılan sütunlar:

| Sütun        | Açıklama              | Rolü      |
|--------------|-----------------------|-----------|
| `Fiyat`      | İlan fiyatı (TL)      | Etiket    |
| `Metrekare`  | Brüt alan (m²)        | Öznitelik |
| `Oda_Sayisi` | Oda sayısı            | Öznitelik |

> **Not:** Veri seti dosyası (`data/istanbul-ev-fiyatlari.csv`) bu depoda yer almaz. Kodu çalıştırmadan önce ilgili CSV dosyasını (`Fiyat`, `Metrekare`, `Oda_Sayisi` sütunlarıyla) `data/` klasörüne yerleştirin.

Etiketleme: `Fiyat <= sınır` → Sınıf 1 (ucuz), `Fiyat > sınır` → Sınıf 2 (pahalı).
Sınır varsayılan olarak **4.000.000 TL**'dir ve `AnaKod.m` içinden değiştirilebilir.

## Gereksinimler

- MATLAB (R2024b ile geliştirildi)
- Statistics and Machine Learning Toolbox (`cvpartition`, `pca`, `fitcsvm`, `fitcknn`)

## Çalıştırma

1. Depoyu indirin / klonlayın.
2. Veri seti dosyasını `data/istanbul-ev-fiyatlari.csv` konumuna yerleştirin.
3. MATLAB'de proje klasörünü **Current Folder** yapın.
4. `AnaKod.m` dosyasını açıp **Run** (F5).

Sonuçlar **Command Window**'a yazdırılır. Klasör yolu otomatik bulunduğu için elle yol
yazmanız gerekmez.

## Ayarlar (`AnaKod.m`)

| Parametre                      | Varsayılan | Açıklama                                      |
|--------------------------------|------------|-----------------------------------------------|
| `CapDogYontem.testYuzdesi`     | `20`       | Test oranı → k = 100 / 20 = 5 katlama         |
| `CapDogYontem.sinir`           | `4000000`  | Ucuz/pahalı sınırı (TL)                       |
| `CapDogYontem.tohum`           | `42`       | Rastgelelik tohumu (tekrarlanabilir sonuç)    |
| `oznitelikYontem.isim`         | `'DAA'`    | PCA tabanlı izdüşüm                           |
| `oznitelikYontem.boyut`        | `2`        | İzdüşüm boyutu                                |
| `siniflandirmaYontem.isim`     | `'SVM'`    | `'SVM'`, `'Bayes'` veya `'kNN'`               |
| `siniflandirmaYontem.izdusum`  | `'linear'` | SVM çekirdeği: `'linear'` veya `'rbf'`        |

## Dosya Yapısı ve Akış

```
istanbul-ev-fiyat-siniflandirma/
├── AnaKod.m                    # Ana betik: ayarlar, katlama döngüsü, sonuç raporu
├── CaprazDogrulama.m           # CSV okuma, etiketleme, tabakalı k-katlama, .mat kaydı
├── OznitelikCikarimi.m         # PCA ile izdüşüm
├── Siniflandirma.m             # SVM / Bayes / k-NN eğitimi ve tahmin
├── BayesSiniflandirici.m       # Gauss varsayımlı Bayes karar kuralı
├── KarmasiklikMatrisi.m        # Tahminlerden karmaşıklık matrisi
├── PerformansDegerlendirme.m   # Accuracy, Recall, Specificity, Precision, F1 (+ makro/mikro/ağırlıklı)
├── README.md
├── README.en.md
└── data/
    └── istanbul-ev-fiyatlari.csv  # (depoda yer almaz)
```

```mermaid
flowchart LR
    A[AnaKod.m] --> B[CaprazDogrulama.m]
    B -->|"k adet Egitim/Test .mat"| C[OznitelikCikarimi.m]
    C --> D[Siniflandirma.m]
    D -.->|"isim = Bayes"| E[BayesSiniflandirici.m]
    D --> F[KarmasiklikMatrisi.m]
    F --> G[PerformansDegerlendirme.m]
    G --> H[Command Window raporu]
```

### Veri yapısı

Fonksiyonlar arasında veri **hücre dizisi** olarak taşınır:

- `Egitim{c,i}` → c. sınıfın i. eğitim örneği, `2x1` vektör `[Metrekare; Oda_Sayisi]`
- `Test{c,i}` → gerçek sınıfı c olan i. test örneği
- Sınıfların örnek sayıları farklı olduğundan kısa satırın sonundaki hücreler boştur (`[]`);
  tüm fonksiyonlar boş hücreleri atlar.
- Sınıflandırma çıktısı `K(c,i)` = `Test{c,i}` için tahmin edilen sınıf (boş hücreler için `0`).

## Örnek Sonuç

4.000.000 TL sınırı, doğrusal SVM, 5 katlama ile alınan bir çalıştırma:

| Gerçek \ Tahmin | Sınıf 1 | Sınıf 2 |
|-----------------|--------:|--------:|
| **Sınıf 1**     | 20534   | 223     |
| **Sınıf 2**     | 3509    | 889     |

| Metrik         | Sınıf 1 | Sınıf 2 |
|----------------|--------:|--------:|
| Duyarlılık     | 98.93%  | 20.21%  |
| Kesinlik       | 85.41%  | 79.95%  |
| F1-Skoru       | 91.67%  | 32.27%  |

Genel doğruluk (mikro F1): **%85.16** · Makro F1: **%61.97**

> Bölmeler rastgele olduğu için sonuçlar çalıştırmadan çalıştırmaya biraz değişebilir.

## Bilinen Sınırlamalar

- **Pahalı evlerin çoğu kaçırılıyor.** Sınıf 2'nin duyarlılığı düşük (~%20). Yalnızca
  metrekare ve oda sayısı, fiyatı belirleyen asıl etkenleri (ilçe, bina yaşı, kat vb.)
  içermiyor; ayrıca sınıflar dengesiz. Bu yüzden genel doğruluk tek başına yanıltıcıdır,
  makro F1'e bakılmalı.
- **`DAA` aslında PCA.** 2 öznitelikten 2 boyuta izdüşüm yalnızca eksenleri döndürür,
  bilgi azaltmaz. Gerçek bir diskriminant analizi (LDA) ileride eklenebilir.
- `OVY` / `AOVY` seçenekleri şablonda yer tutucu olarak duruyor, uygulanmadı.
- Veriler ham haliyle kullanılıyor; aykırı değer temizliği yapılmıyor.
