# module load 2025
# module load NLopt/2.10.0-GCCcore-14.2.0
# module load R/4.5.1-gfbf-2025a 

library(verywise)

proj_dir <- "/gpfs/work2/0/einf1049/scratch/sdefina/I2A"

data_dir <- file.path(proj_dir, "data")
res_dir <- file.path(proj_dir, "RP-brain", "3.RP-brain-hitop", "results")

ss_dir <- file.path(res_dir, "ss")

results_to_estract <- list(
  # Main effects
  list(hemi='rh', measure='area', term='RP_CombinedPersistent_RP'),
  list(hemi='rh', measure='area', term='RP_CombinedMultiple_Persistent_RP'),
  
  list(hemi='rh', measure='thickness', term='RP_CombinedPersistent_RP'),
  list(hemi='rh', measure='thickness', term='RP_CombinedMultiple_Persistent_RP')
)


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

write.csv(results, file.path(data_dir, 'avg_signif_clusters_hiptop.csv'), row.names = FALSE)
          