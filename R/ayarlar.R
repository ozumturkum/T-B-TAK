# =====================================================================
# Ayarlar
# Excel'deki sütun adlarını burada eşleştir. Diğer betikler adları
# yalnızca buradan okur. Değişken_Sozlugu sayfasındaki adlar farklıysa
# sadece bu dosyayı güncellemen yeterli.
# =====================================================================

# Veri dosyası (.xlsx veya .csv). TUBITAK_VERI ortam değişkeniyle de verilebilir.
VERI_DOSYASI <- Sys.getenv("TUBITAK_VERI", "data/raw/Panel_Veri_2013_2024_v4.xlsx")
VERI_SAYFASI <- "Panel"   # yalnızca .xlsx için

# Panel indeksleri
IL  <- "il"
YIL <- "yil"

# Bağımlı değişken: reel kişi başı GSYH'nin logu (2013 fiyatları, TÜFE ile)
BAGIMLI <- "ln_kbgsyh_reel"

# Ana bağımsız değişken: 15+ nüfusta bitirilen eğitim düzeyine göre KİŞİ SAYISI.
# Referans grup (modele girmeyen): okuma yazma bilmeyen ve okul bitirmeyenler.
# Betik bu sütunların logunu alır (ln_ öneki ekler).
EGITIM_TOPLAM <- c(
  "egt_ilkokul_t", "egt_ilkogretim_t", "egt_ortaokul_t", "egt_lise_t",
  "egt_yuksekokul_fakulte_t", "egt_yuksek_lisans_t", "egt_doktora_t"
)
EGITIM_KADIN <- sub("_t$", "_k", EGITIM_TOPLAM)
EGITIM_ERKEK <- sub("_t$", "_e", EGITIM_TOPLAM)

# Sağlamlık için eğitim payları (yüzde). Kullanılmayacaksa NULL bırak.
EGITIM_PAY <- NULL   # örn: sub("^egt_", "pay_", EGITIM_TOPLAM)

# Ölçek kontrolü: kişi sayıları nüfusla birlikte büyüdüğü için 15+ nüfusun logu eklenir.
NUFUS_15 <- "nufus_15_ustu"

# Logu alınacak kontrol değişkenleri
KONTROLLER_LOG <- c("kredi_kisibasi_reel", "ihracat_bin_usd")

# Olduğu gibi girecek kontrol değişkenleri (oranlar vb.)
KONTROLLER <- c("net_goc_hizi", "kentlesme_orani")

# Çıktı klasörü
CIKTI <- "output/tablolar"
