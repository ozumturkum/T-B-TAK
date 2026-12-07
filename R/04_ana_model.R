# İP-3: Ana model tahmini
# ln(KBGSYH_it) = a + B*E_it + D*X_it + u_i (+ l_t) + e_it
# Standart hatalar il düzeyinde kümelenmiş ve dirençlidir.
source("R/ayarlar.R")
source("R/fonksiyonlar.R")

panel <- panel_oku()
f <- model_formulu(EGITIM_TOPLAM)

# (1) Ana model: il ve yıl sabit etkileri.
#     Yıl etkileri ortak şokları (COVID-19 dahil) ve ortak deflatör seçimini emer.
ana <- plm(f, data = panel, model = "within", effect = "twoways")

# (2) Yalnızca il sabit etkileri + COVID kuklası.
#     COVID kuklası yıl etkileriyle tam doğrusal olduğu için yalnız bu modele girer.
fe_covid <- plm(model_formulu(EGITIM_TOPLAM, ek = "covid"),
                data = panel, model = "within", effect = "individual")

# (3) Karşılaştırma için havuzlanmış EKK
pooled <- plm(f, data = panel, model = "pooling")

sonuclar <- rbind(
  katsayi_tablosu(ana, "FE iki yönlü (ana model)"),
  katsayi_tablosu(fe_covid, "FE il + COVID"),
  katsayi_tablosu(pooled, "Havuzlanmış EKK")
)
tablo_yaz(sonuclar, "ana_model_katsayilar.csv")

ozet <- data.frame(
  model = c("FE iki yönlü (ana model)", "FE il + COVID", "Havuzlanmış EKK"),
  gozlem = sapply(list(ana, fe_covid, pooled), nobs),
  r2_within = sapply(list(ana, fe_covid, pooled), function(m) unname(r.squared(m))),
  r2_duz = sapply(list(ana, fe_covid, pooled), function(m) unname(r.squared(m, type = "rss")))
)
tablo_yaz(ozet, "ana_model_ozet.csv")

print(coeftest(ana, vcov. = robust_vcov(ana)))

dir.create("output", showWarnings = FALSE)
saveRDS(list(ana = ana, fe_covid = fe_covid, pooled = pooled), "output/modeller.rds")
