library(dplyr)
library(verywise)
# library(haven)
# library(forcats)

proj_dir <- "/gpfs/work2/0/einf1049/scratch/sdefina/I2A"
subj_dir <- "/gpfs/work2/0/einf1049/data/mega_analysis/qdecr"

site <- "GenR"

data_dir <- file.path(proj_dir, "data")
outp_dir <- file.path(proj_dir, "RP-brain", "2.RP-brain-crosss", "results")

source(file.path(proj_dir,"RP-brain", "2.RP-brain-crosss", "0.harmonize.R")) # same file at every site

analysis_id <- as.integer(Sys.getenv('SLURM_ARRAY_TASK_ID', unset = 1))
n_cores <- as.integer(Sys.getenv('SLURM_CPUS_PER_TASK', unset = 1))

# Parameter space =================================================================
hemis <- c('lh','rh')
outcs <- c('thickness', 'area', 'w_g.pct')

param_grid <- expand.grid('hemi'=hemis, 'outc'=outcs, stringsAsFactors = FALSE)

# Parameter selection --------------------------------------------------------------
params <- param_grid[analysis_id, ]
attach(params)

pheno_raw <- haven::read_sav(file.path(data_dir, paste0("pheno_",site,"_v2.sav")))

# Transform labelled to R factors, clean NAs, filter 
pheno <- pheno_raw |>
  mutate(across(where(haven::is.labelled), forcats::as_factor)) |>
  filter(!folder_id %in% c("", "NA"))  # note: NA not correctly specified!
  
# NOTE folder_id not correctly specified...check what happened 
pheno$folder_id <- gsub('ses-01', 'ses-F17', pheno$folder_id)

pheno$RPs <- forcats::fct_recode(pheno$RP_Combined,
   "Never_RPs"               = "Never RP",
   "Multiple_RPs"            = "Multiple RP only",
   "Persistent_RPs"          = "Persistent RP only",
   "Multiple_Persistent_RPs" = "Multiple and persistent RP"
)

pheno$sex <- forcats::fct_recode(pheno$sex,
                                 "Male" = "boy",
                                 "Female" = "girl"
)

# Already coded as Majority vs. Minority
# pheno$ethnicity <- factor(pheno$ethnicity, levels = 0:1, labels = c("Majority", "Minority"))
# Already coded as Low - Middle - High
pheno$ses <- pheno$SES

pheno$scanner <- 'GenR'

pheno <- harmonise_pheno(pheno, site)

summary(pheno)

outc_name <- paste0('vw_', outc)

formula_spec <- as.formula(paste(outc_name, formula_rhs))

model_vars <- all.vars(formula_spec)[-1]

pheno |> summarise(across(all_of(model_vars), ~ sum(is.na(.x))))

pheno_cc <- pheno |>
  filter(include_mri == "include") |>
  tidyr::drop_na(all_of(model_vars))

run_vw_fed_local(
  site_name = site,
  formula   = formula_spec,
  pheno     = pheno_cc,
  folder_id = "folder_id",
  subj_dir  = subj_dir,
  outp_dir  = outp_dir,
  hemi      = hemi,
  save_ss   = TRUE,
  n_cores   = n_cores)

  
# compress_local(outp_dir, site) # Run after the entire array is finished
