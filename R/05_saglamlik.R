# İP-3/İP-4: Sağlamlık analizleri ve tanı testleri
source("R/ayarlar.R")
source("R/fonksiyonlar.R")

panel <- panel_oku()
f <- model_formulu(EGITIM_TOPLAM)
ana <- plm(f, data = panel, model = "within", effect = "twoways")
dene <- function(ifade) tryCatch(ifade, error = function(e) e)

# --- Alternatif eğitim ölçüleri -------------------------------------
alternatifler <- list(
  "Kadın eğitim düzeyleri" = model_formulu(EGITIM_KADIN, nufus = NUFUS_15_K),
  "Erkek eğitim düzeyleri" = model_formulu(EGITIM_ERKEK, nufus = NUFUS_15_E)
)
if (!is.null(EGITIM_PAY)) {
  alternatifler[["Eğitim payları (%)"]] <- model_formulu(EGITIM_PAY, log_egitim = FALSE)
}
saglamlik <- do.call(rbind, lapply(names(alternatifler), function(ad) {
  m <- plm(alternatifler[[ad]], data = panel, model = "within", effect = "twoways")
  katsayi_tablosu(m, ad)
}))
tablo_yaz(saglamlik, "saglamlik_katsayilar.csv")

# --- Tanı testleri ----------------------------------------------------
y <- panel[[BAGIMLI]]
tani <- rbind(
  test_satiri("Wooldridge otokorelasyon (FE)", dene(pwartest(f, data = panel)),
              "Hata terimlerinde otokorelasyon yok"),
  test_satiri("Breusch-Godfrey/Wooldridge (FE)", dene(pbgtest(ana, order = 1)),
              "Otokorelasyon yok"),
  test_satiri("Pesaran CD (yatay kesit bağımlılığı)", dene(pcdtest(ana, test = "cd")),
              "İller arası yatay kesit bağımlılığı yok"),
  test_satiri("Pesaran CIPS birim kök (bağımlı değişken)",
              dene(cipstest(y, type = "drift", lags = 1)),
              "Birim kök var (durağan değil)"),
  test_satiri("Im-Pesaran-Shin birim kök (bağımlı değişken)",
              dene(purtest(y, test = "ips", exo = "intercept", lags = 1)),
              "Tüm illerde birim kök var")
)
print(tani, row.names = FALSE)
tablo_yaz(tani, "tani_testleri.csv")

# Durağanlık veya otokorelasyon sorunu çıkarsa B planı (başvuru formu, Risk Yönetimi):
# dinamik panel / Panel GMM, ör. plm::pgmm ile lag(BAGIMLI) eklenmiş model.
