# Türkiye'de Eğitim ve Ekonomik Büyüme İlişkisinin İller Arası Karşılaştırmalı Panel Veri Analizi (2013–2024)

TÜBİTAK 2209-A Üniversite Öğrencileri Araştırma Projeleri Destekleme Programı kapsamında desteklenen proje.

- **Proje yürütücüsü:** Mina Özüm Türküm, İstanbul Medeniyet Üniversitesi, İktisat (İngilizce)
- **Danışman:** Dr. Öğr. Üyesi Gülbin Erdem Karahanoğlu

Bu repo, projenin veri hazırlama ve ekonometrik analiz kodlarını içerir. Başvuru formunda belirtildiği gibi kodlar, şeffaflık ve yeniden üretilebilirlik için açık olarak paylaşılmaktadır.

## Araştırma sorusu

İl bazlı eğitim düzeyindeki artışın, o ilin ekonomik gelişmişliği (kişi başı GSYH) üzerinde pozitif ve anlamlı bir etkisi var mıdır?

**H1:** Diğer faktörler kontrol edildiğinde, eğitim düzeyi ile kişi başı GSYH arasındaki ilişki pozitif ve istatistiksel olarak anlamlıdır.

## Neden panel veri?

Türkiye'de il düzeyindeki çalışmaların çoğu tek bir yılın kesitsel verisine dayanır ve illere özgü, zaman içinde değişmeyen gözlemlenemeyen farkları (coğrafi konum, kültürel yapı vb.) kontrol edemez. Bu proje 81 il ve 12 yıllık (2013–2024) bir panel kurar ve bu farkları **Sabit Etkiler** modeliyle kontrol eder (Islam, 1995).

## Veri

81 il × 12 yıl = **972 gözlem**. Tüm veriler kamuya açık, toplulaştırılmış resmi verilerdir; anket veya mülakat yoktur.

| Değişken | Rolü | Kaynak | Not |
|---|---|---|---|
| Kişi başı GSYH (reel, ln) | Bağımlı | TÜİK Bölgesel İstatistikler | TÜFE ile 2013 fiyatlarına çevrildi |
| Eğitim durumu, 15+ nüfus | Ana bağımsız | TÜİK | Her kademedeki kişi sayısı; kadın, erkek, toplam. Referans: okuma yazma bilen fakat bir okul bitirmeyenler |
| 15+ nüfus (ln) | Ölçek kontrolü | TÜİK | Kişi sayıları nüfusla büyüdüğü için |
| Kredi, mevduat | Kontrol | TBB | Kişi başı reel |
| İhracat, ithalat | Kontrol | TÜİK dış ticaret | Firma merkezine göre derlenir |
| Net göç hızı, kentleşme | Kontrol | TÜİK | |
| İşsizlik, istihdam | Kontrol (değerlendiriliyor) | TÜİK HİA | İBBS-2 düzeyinde |
| Ar-Ge harcaması | Kontrol (değerlendiriliyor) | TÜİK | İBBS-2, yalnız 2018–2024 |

Veri dosyası (`Panel_Veri_2013_2024_SON.xlsx`, `Ana_Model` sayfası) repoda yer almaz; talep halinde paylaşılır. Çalıştırmak için dosyayı `data/raw/` klasörüne koyun.

## Model

```
ln(KBGSYH_it) = α + β·E_it + δ·X_it + u_i + λ_t + ε_it
```

- `E_it`: eğitim düzeyleri (ln kişi sayısı), `X_it`: kontrol değişkenleri
- `u_i`: il sabit etkileri, `λ_t`: yıl sabit etkileri
- Standart hatalar il düzeyinde kümelenmiş ve dirençlidir (Arellano)

## Analiz adımları

| Adım | Betik | İçerik |
|---|---|---|
| İP-1 | `R/01_veri_hazirlama.R` | Veriyi okuma, 81 × 12 denge kontrolü, log dönüşümleri, eksik gözlem raporu |
| İP-2 | `R/02_betimsel.R` | Tanımlayıcı istatistikler, yıllara göre iller arası yayılım |
| İP-3 | `R/03_model_secimi.R` | Havuzlanmış EKK, Sabit ve Rassal Etkiler; F, Breusch-Pagan LM ve Hausman testleri |
| İP-3 | `R/04_ana_model.R` | İki yönlü sabit etkiler (ana model), il etkisi + COVID-19 kuklası, havuzlanmış EKK |
| İP-3/4 | `R/05_saglamlik.R` | Kadın ve erkek eğitim düzeyleri; otokorelasyon, yatay kesit bağımlılığı ve birim kök testleri |

Durağanlık veya otokorelasyon sorunu çıkarsa B planı dinamik panel (Panel GMM) modelleridir.

## Çalıştırma

R (≥ 4.2) ve RStudio ile `T-B-TAK.Rproj` dosyasını açın, sonra:

```r
source("run_all.R")
```

Gerekli paketler (`plm`, `lmtest`, `sandwich`, `readxl`) eksikse otomatik kurulur. Excel'deki sütun adları farklıysa yalnızca `R/ayarlar.R` güncellenir. Sonuç tabloları `output/tablolar/` klasörüne CSV olarak yazılır.

## Klasör yapısı

```
.
├── R/
│   ├── ayarlar.R            # sütun adları ve dosya yolları
│   ├── fonksiyonlar.R       # formül, dirençli standart hata, tablo yardımcıları
│   ├── 01_veri_hazirlama.R
│   ├── 02_betimsel.R
│   ├── 03_model_secimi.R
│   ├── 04_ana_model.R
│   └── 05_saglamlik.R
├── data/
│   ├── raw/                 # ham veri (repoda yok)
│   └── processed/           # panel.rds (betik üretir)
├── output/tablolar/         # sonuç tabloları
└── run_all.R
```

## Proje durumu (Aralık 2026)

- [x] Başvuru kabul edildi
- [x] Giriş ve literatür taraması
- [ ] İP-1: Veri seti (toplandı; temizlik ve değişken kararları sürüyor)
- [ ] İP-2: Tanımlayıcı analizler
- [ ] İP-3: Model seçimi ve tahmin
- [ ] İP-4: Sağlamlık, sonuç ve politika önerileri

## Temel kaynaklar

- Barro, R. J. (1991). Economic Growth in a Cross Section of Countries. *QJE*, 106(2), 407–443.
- Mankiw, N. G., Romer, D. & Weil, D. N. (1992). A Contribution to the Empirics of Economic Growth. *QJE*, 107(2), 407–437.
- Islam, N. (1995). Growth Empirics: A Panel Data Approach. *QJE*, 110(4), 1127–1170.
- Hanushek, E. A. & Woessmann, L. (2021). Education and Economic Growth. *Oxford Research Encyclopedia of Economics and Finance*.
- Croissant, Y. & Millo, G. (2018). *Panel Data Econometrics with R*. Wiley.
- Doğrul, N. (2015). Gelir Seviyeleri Farklı İllerde Eğitimin Ekonomik Büyümeye Etkisi. *Dumlupınar Üniversitesi Sosyal Bilimler Dergisi*, 23.
- Filiztekin, A. (2008). *Türkiye'de Bölgesel Farklar ve Politikalar*. TÜSİAD.
