# local_lib <- "/gpfs/home6/sdefina/R/x86_64-pc-linux-gnu-library/4.4"
# .libPaths(c(local_lib, .libPaths()))

# Load dependencies
# devtools::install_github("SereDef/verywise", lib=local_lib)
library(verywise)

proj_dir <- "/gpfs/work2/0/einf1049/scratch/sdefina/I2A"

frees_home <- "/home/genr/software/freesurfer/6.0.0/"

outp_dir <- file.path(proj_dir, "RP-brain", "1.RP-brain-longit", "results", "RPbyWave")
data_dir <- file.path(proj_dir, "data")

# subj_dir <- "/gpfs/work2/0/einf1049/data/mega_analysis/qdecr"
subj_dir <- file.path(outp_dir, "ss")

analysis_id <- as.integer(Sys.getenv('SLURM_ARRAY_TASK_ID', unset = 1))
n_cores <- as.integer(Sys.getenv('SLURM_CPUS_PER_TASK', unset = 1))

# Parameter space =================================================================
hemis <- c('lh','rh')
outcs <- c('thickness', 'area', 'w_g.pct')
model <- c('*') # '+'

param_grid <- expand.grid('hemi'=hemis, 'outc'=outcs, 'mode'=model)

# Parameter selection --------------------------------------------------------------
params <- param_grid[analysis_id, ]

covars <- 'assessment_wave + sex + birth_weight + gest_age + SES + ethnicity + dep_mother + anx_mother + (1|idc)' # fixed

outc_name <- paste0('vw_', params$outc)

formula_spec <- as.formula(paste(outc_name, '~ RP_group', params$mode, covars))

hemi <- as.character(params$hemi)

out <- verywise::run_vw_lmm(formula = formula_spec,
                  subj_dir = subj_dir,
                  outp_dir = outp_dir,
                  hemi = hemi,
                  pheno = file.path(data_dir, 'phenotype_clean.rds'), 
                  folder_id = 'Folder',
                  tolerate_surf_not_found = 1000L, # gwc has a lot (?)
                  n_cores = n_cores,
                  save_ss = TRUE,
                  FS_HOME = frees_home,
                  cwp_thr = 0.025,
                  lmm_control = lme4::lmerControl(autoscale = TRUE, calc.derivs = FALSE),
                  apply_cortical_mask = TRUE)
