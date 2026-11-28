library(patternize)
library(recolorize)

# read in aligned images
aligned_images <- readRDS("_rds_files/aligned_flank_2025-02-01.rds")

# make a folder for segmentations
seg_folder <- "_rds_files/init_segmentations/"
if (!dir.exists(seg_folder)) { dir.create(seg_folder) }

# create an empty vector
rc_list <- vector("list", length(aligned_images))

# make centers
centers <- rbind(rep(0.1, 3), rep(0.9, 3))

# segmentation code
# in this case - just use kmeans
for (i in 1:length(aligned_images)) {
  im_init <- brick_to_array(aligned_images[[i]])
  # im <- blurImage(im_init, blur_function = "isoblur", 2)
  # im <- blurImage(im_init, blur_function = "boxblur", 8)
  im <- blurImage(im_init, blur_function = "blur_anisotropic",
                  amplitude = 30,
                  sharpness = 0.1, plotting = F)

  rc_obj <- recolorize2(im, "kmeans",
                        channels = 1,
                        n_final = 2,
                      color_space = "Lab",
                       n = 2, plotting = FALSE)

  # darkest color first
  rc_obj <- reorder_colors(rc_obj, order(rowMeans(rc_obj$centers)))
  rc_obj$centers <- centers
  saveRDS(rc_obj, file = paste0(seg_folder, names(aligned_images)[i], ".rds"))

  # save and plot
  rc_list[[i]] <- rc_obj
  # plot(rc_obj)
}

# diagnostic PDF
names(rc_list) <- names(aligned_images)
pdf(paste0("_output/init_segmentations_blurred_", Sys.Date(), ".pdf"), width = 12, height = 10)
layout(matrix(1:40, nrow = 10))
for (i in 1:length(rc_list)) {
  par(mar = c(0, 1, 2, 1))
  plotImageArray(brick_to_array(aligned_images[[i]]))
  title(names(rc_list)[i], line = 0)
  par(mar = c(2, 1, 0, 1))
  plot(recoloredImage(rc_list[[i]], "raster"))
}
dev.off()

# save segmentations as pngs
dir.create("_output/segmented_pngs")
for (i in 1:length(rc_list)) {
  x <- constructImage(rc_list[[i]]$pixel_assignments,
                 centers = t(col2rgb(c("black", "white"))/255),
                 background_color = "white")
  png::writePNG(x[,,1:3], target = paste0("_output/segmented_pngs/", names(rc_list)[i], ".png"))
}

# save the whole list of recolorize objects:
saveRDS(rc_list, file = paste0("_rds_files/kmeans_segmented_", Sys.Date(), ".rds"))
