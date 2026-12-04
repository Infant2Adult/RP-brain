library(verywise)

proj_dir <- "/gpfs/work2/0/einf1049/scratch/sdefina/I2A"
subj_dir <- "/gpfs/work2/0/einf1049/data/mega_analysis/qdecr"

frees_home <- "/home/genr/software/freesurfer/6.0.0/"

data_dir <- file.path(proj_dir, "data")
outp_dir <- file.path(proj_dir, "RP-brain", "3.RP-brain-hitop", "results")

analysis_id <- as.integer(Sys.getenv('SLURM_ARRAY_TASK_ID', unset = 1))
n_cores <- as.integer(Sys.getenv('SLURM_CPUS_PER_TASK', unset = 1))

# Parameter space =================================================================
hemis <- c('lh','rh')
outcs <- c('thickness', 'area', 'w_g.pct')

param_grid <- expand.grid('hemi'=hemis, 'outc'=outcs, stringsAsFactors = FALSE)

# Parameter selection --------------------------------------------------------------
params <- param_grid[analysis_id, ]
attach(params)

outc_name <- paste0('vw_', outc)

formula_rhs <- "~ RP_Combined + sex + age_mri + birth_weight + SES + ethnicity + dep_mother + anx_mother"

formula_spec <- as.formula(paste(outc_name, formula_rhs))

run_vw_lm(
  formula = formula_spec,
  pheno = file.path(data_dir, 'GenR_pheno_mids.rds'), 
  subj_dir = subj_dir,
  outp_dir = outp_dir,
  hemi = hemi,
  folder_id = 'folder_id',
  tolerate_surf_not_found = 20L, # gwc has a lot (?) -- resolved
  mtc = "mcz",
  n_cores = n_cores,
  save_ss = TRUE,
  FS_HOME = frees_home
)
