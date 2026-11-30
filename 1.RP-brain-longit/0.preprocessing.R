# local_lib <- "/gpfs/home6/sdefina/R/x86_64-pc-linux-gnu-library/4.3"
# .libPaths(c(local_lib, .libPaths()))

library(haven)
library(dplyr)

proj_dir <- "/gpfs/work2/0/einf1049/scratch/sdefina/I2A"
data_dir <- file.path(proj_dir, 'data')

pheno_raw <- haven::read_sav(file.path(data_dir, "phenotype_latest.sav"))

# Transform labelled to R factors 
pheno <- pheno_raw %>%
  mutate(across(where(haven::is.labelled), forcats::as_factor)) %>%
  filter(Folder != "NA") # note: NA not correctly specified
summary(pheno)

table(table(pheno$idc))

table(pheno$assessment_wave)

# TODO: check this is what they want actually
pheno$assessment_wave <- pheno$assessment_wave - 1

summary(pheno)

saveRDS(pheno, file.path(data_dir, "phenotype_clean.rds"))

# Check new variable ===========================================================
# m <- merge(
#   pheno[,  c("idc", "RP_group")],
#   pheno2[, c("idc", "RP_groups")],
#   by = "idc", all = TRUE
# )
# 
# # map labels onto a common coding so renames don't register as changes
# lv_old <- c("never RP", "multiple RPs", "persistent RPs", "multiple and persistent RPs")
# lv_new <- c("Never RP", "Multiple RP only", "Persistent RP only", "Multiple and persistent RP")
# 
# m$old_i <- match(trimws(as.character(m$RP_group)),  lv_old)
# m$new_i <- match(trimws(as.character(m$RP_groups)), lv_new)
# 
# # anything that failed to map = a level you didn't account for
# subset(m, is.na(old_i) & !is.na(RP_group))
# subset(m, is.na(new_i) & !is.na(RP_groups))
# 
# both <- subset(m, !is.na(RP_group) & !is.na(RP_groups))
# table(old = both$RP_group, new = both$RP_groups)   # off-diagonal = moved
# sum(both$old_i != both$new_i)
# 
# # 2. people who gained or lost a group assignment entirely
# table(in_old = !is.na(m$RP_group), in_new = !is.na(m$RP_groups))
# 
# # 3. the IDs that moved
# subset(both, old_i != new_i)[, c("idc", "RP_group", "RP_groups")]
