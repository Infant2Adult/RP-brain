# ══ 0.harmonise.R ── REPEAT AT EVERY SITE

scanner_codes <- list(
  GenR  = "GenR",
  ALSPAC = "GenR",
  BLS = c("Site1", "Site2", "Site3", "Site4")   # first = within-site reference
)

var_levels <- list(
  RPs       = c("Never_RPs", "Multiple_RPs", "Persistent_RPs", "Multiple_Persistent_RPs"),
  sex       = c("Male", "Female"),
  ethnicity = c("Majority", "Minority"),
  ses       = c("Low", "Middle", "High")
)

# cohort-qualified, syntactically valid, deterministic
scanner_gid <- function(site, raw) make.names(paste0(site, "_", as.character(raw)))

# non-reference scanners only; single-scanner cohorts contribute none
scanner_contrast <- unlist(lapply(names(scanner_codes), function(s) {
  codes <- as.character(scanner_codes[[s]])
  if (length(codes) > 1) scanner_gid(s, codes[-1]) else NULL
}), use.names = FALSE)
# -> "BLS__Site2" "BLS__Site3" "BLS__Site4"

scanner_cols <- paste0("scn_", scanner_contrast)

formula_rhs <- paste(c(
  "~ RPs + sex + age_mri + birth_weight + gest_age + ses + ethnicity",
  scanner_cols), collapse = " + ")


harmonise_pheno <- function(pheno, site) {
  
  stopifnot(site %in% names(scanner_codes))
  
  # 1. factors: globally fixed levels AND reference level
  for (v in names(var_levels)) {
    x   <- trimws(as.character(pheno[[v]]))
    bad <- setdiff(unique(x[!is.na(x)]), var_levels[[v]])
    if (length(bad)) stop(sprintf("Unexpected level(s) in '%s': %s",
                                  v, paste(bad, collapse = ", ")))
    pheno[[v]] <- factor(x, levels = var_levels[[v]])
  }
 
  # 3. scanner -> cohort-qualified id -> contrast dummies
  raw <- trimws(as.character(pheno$scanner))
  if (anyNA(raw)) stop(sprintf("%d row(s) have a missing `scanner` value.", sum(is.na(raw))))
  
  bad <- setdiff(unique(raw), as.character(scanner_codes[[site]]))
  if (length(bad)) stop(sprintf(
    "Scanner code(s) present in the data but missing from scanner_codes$%s: %s",
    site, paste(bad, collapse = ", ")))
  
  gid <- scanner_gid(site, raw)
  
  # every cohort's columns exist in every cohort; only this cohort's are non-zero
  for (i in seq_along(scanner_contrast)) {
    pheno[[scanner_cols[i]]] <- as.integer(gid == scanner_contrast[i])
  }
  
  pheno
}


check_harmonisation <- function(pheno, site) {
  
  codes <- as.character(scanner_codes[[site]])
  own   <- if (length(codes) > 1) paste0("scn_", scanner_gid(site, codes[-1])) else character(0)
  
  tab <- table(factor(trimws(as.character(pheno$scanner)), levels = codes))
  print(tab)
  if (any(tab == 0)) stop(
    "Scanner(s) with zero rows after filtering: ", paste(names(tab)[tab == 0], collapse = ", "),
    ". Remove them from scanner_codes -- every cohort must then re-run.")
  
  foreign <- setdiff(scanner_cols, own)
  stopifnot(all(vapply(pheno[foreign], function(z) all(z == 0), logical(1))))
  
  X <- model.matrix(as.formula(formula_rhs), data = pheno)
  stopifnot(nrow(X) == nrow(pheno))
  
  cat("\nterms (must be identical() across cohorts):\n"); print(colnames(X))
  cat(sprintf("rank %d of %d columns; expected deficiency %d\n\n",
              qr(X)$rank, ncol(X), length(foreign)))
  invisible(colnames(X))
}
