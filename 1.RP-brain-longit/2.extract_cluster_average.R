# module load 2025
# module load GCCcore/14.2.0 
# R/4.4.2-gfbf-2025a

library(verywise, lib.loc = '/gpfs/home6/sdefina/R_libs_gcc14')

res_dir <- "/gpfs/home6/sdefina/I2A/results"
ss_dir <- file.path(res_dir, "ss")

results_to_estract <- list(
  # Main effects
  list(hemi='lh', measure='area', term='RP_groupsMultiple RP only'),
  list(hemi='lh', measure='thickness', term='RP_groupsMultiple and persistent RP'),
  # Interaction effects
  list(hemi='rh', measure='area', term='RP_groupsPersistent RP only:age_centered'),
  list(hemi='rh', measure='area', term='RP_groupsMultiple and persistent RP:age_centered'),
  list(hemi='rh', measure='w_g.pct', term='RP_groupsPersistent RP only:age_centered'),
  list(hemi='lh', measure='w_g.pct', term='RP_groupsMultiple and persistent RP:age_centered')
)

# for (res in results_to_extract) {
#   
# }
medians <- lapply(results_to_estract, function(params) {
  df <- do.call(significant_cluster_stats, c(list(stat="median", 
                                                  ss_dir=ss_dir, 
                                                  res_dir=res_dir),
                                             params)) 
})

means <- lapply(results_to_estract, function(params) {
  df <- do.call(significant_cluster_stats, c(list(stat="mean", 
                                                  ss_dir=ss_dir, 
                                                  res_dir=res_dir),
                                             params)) 
})

results <- Reduce(function(df1, df2) merge(df1, df2, by = "folder_id", all = TRUE),
       c(medians, means))

write.csv(results, file.path(res_dir, 'avg_signif_clusters.csv'), row.names = FALSE)
          