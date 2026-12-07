# Tüm analizi baştan sona çalıştırır. Proje kök klasöründen çalıştır:
#   Rscript run_all.R
# Gerekli paketler: plm, lmtest, sandwich, readxl
gerekli <- c("plm", "lmtest", "sandwich", "readxl")
eksik <- gerekli[!vapply(gerekli, requireNamespace, logical(1), quietly = TRUE)]
if (length(eksik) > 0) install.packages(eksik)

for (betik in c("R/01_veri_hazirlama.R", "R/02_betimsel.R", "R/03_model_secimi.R",
                "R/04_ana_model.R", "R/05_saglamlik.R")) {
  message("\n==== ", betik, " ====")
  source(betik)
}
