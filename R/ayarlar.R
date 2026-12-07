# =====================================================================
# Ayarlar
# Excel'deki sütun adları burada eşleştirilir. Diğer betikler adları
# yalnızca buradan okur. Sütun adları Degisken_Sozlugu sayfasındakilerdir.
# =====================================================================

# Veri dosyası (.xlsx veya .csv). TUBITAK_VERI ortam değişkeniyle de verilebilir.
VERI_DOSYASI <- Sys.getenv("TUBITAK_VERI", "data/raw/Panel_Veri_2013_2024_SON.xlsx")
VERI_SAYFASI <- "Ana_Model"   # yalnızca .xlsx için

# Panel indeksleri
IL  <- "il_kodu"
YIL <- "yil"

# Bağımlı değişken: reel kişi başı GSYH'nin logu (2013 fiyatları, Türkiye TÜFE ile)
BAGIMLI <- "ln_kbgsyh_reel"

# Ana bağımsız değişken: 15+ nüfusta bitirilen eğitim düzeyine göre KİŞİ SAYISI.
# Referans grup (modele girmeyen): okuma yazma bilen fakat bir okul bitirmeyenler.
# "Bilinmeyen" kategorisi modele alınmaz. Betik bu sütunların logunu alır (ln_ öneki).
EGITIM_DUZEYLERI <- c("okuryazar_degil", "ilkokul", "ilkogretim", "ortaokul",
                      "lise", "universite", "yukseklisans", "doktora")
EGITIM_TOPLAM <- paste0("egt_", EGITIM_DUZEYLERI, "_t")
EGITIM_KADIN  <- paste0("egt_", EGITIM_DUZEYLERI, "_k")
EGITIM_ERKEK  <- paste0("egt_", EGITIM_DUZEYLERI, "_e")

# Ölçek kontrolü: kişi sayıları nüfusla birlikte büyüdüğü için 15+ nüfusun logu eklenir.
# Kadın ve erkek modellerinde kendi 15+ nüfusları kullanılır.
NUFUS_15   <- "egt_15p_t"
NUFUS_15_K <- "egt_15p_k"
NUFUS_15_E <- "egt_15p_e"

# Sağlamlık için eğitim payları (%). Kullanılmayacaksa NULL bırak.
EGITIM_PAY <- c("pay_lise_t", "pay_yuksekogretim_t")

# Logu alınacak kontrol değişkenleri
KONTROLLER_LOG <- c("kredi_kb_reel_2013tl", "ihracat_bin_usd")

# Olduğu gibi girecek kontrol değişkenleri (oranlar vb.)
KONTROLLER <- c("net_goc_hizi", "kentlesme_orani")

# Danışman kararı bekleyenler (eklenecekse yukarıdaki listelere taşı):
#   issizlik_ibbs2             İBBS-2 düzeyinde, standart hatalar bölgeye göre kümelenmeli
#   arge_kb_reel_2013tl_ibbs2  İBBS-2, yalnız 2018-2024
#   yasam_suresi               yalnız 2013, 2014, 2017, 2020, 2023
#   elektrik_kb_kwh            üretim yerine kişi başı tüketim
#   disa_aciklik               ihracat yerine alternatif

# Çıktı klasörü
CIKTI <- "output/tablolar"
