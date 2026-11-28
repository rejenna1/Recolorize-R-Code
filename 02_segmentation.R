library(patternize)
library(recolorize)
library(sf)

# read in aligned images
aligned_images <- readRDS("_rds_files/aligned_flank_2025-02-01.rds")

# make a folder for segmentations
seg_folder <- "_rds_files/init_segmentations/"
if (!dir.exists(seg_folder)) { dir.create(seg_folder) }

# create an empty vector
rc_list <- vector("list", length(aligned_images))

# make centers
centers <- rbind(rep(0.1, 3), rep(0.9, 3))

# general segmentation code options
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
  
  # segment out the darkest color first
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
  
#Perform color segmentation for hogfish photos
#working directory is /Users/rejanapullarkat/Downloads/schweikert_pullarkat_hogfish_flatfish 3/hogfish/_output/aligned_body_images
getwd()
image_raster <- "/Users/rejanapullarkat/Downloads/schweikert_pullarkat_hogfish_flatfish 5/hogfish/_output/aligned_body_images/LM25004_shrimp_annotated_image.png"
image <-brick_to_array(image_raster)
dim(image)
  
  rc_obj <- recolorize(image_raster, bins = 18, 
                       color_space = "Lab")
  rc_obj2 <- recluster (rc_obj, n_final = 3)
  
  #this is the same as above(do this for hogfish):
rc_obj <-recolorize2(image_raster,
                     bins = 12, color_space = "Lab",
                     n_final = 2)
  
layout(matrix(1:10, nrow = 2, byrow = TRUE))
par(mar = c(0, 0, 2, 0))
  # 'overlay' is not always the clearest option, but it is usually the prettiest:
layers <- splitByColor(rc_obj, plot_method = "overlay")
  
  # layers is a list of matrices, which we can just plot:
for (i in 1:length(layers)) {
  plotImageArray(layers[[i]], main = i)
}
#generate matrix with number assignments for analysis
View(rc_obj$pixel_assignments)

#Save Recolorize processed hogfish images in external folder
library(arrow)
library(rio)
write_feather(as.data.frame(rc_obj$pixel_assignments), "rc_obj$pixel_assignments")
df <- read_feather("rc_obj$pixel_assignments")
my_matrix <- as.matrix(df)
export(my_matrix, "my_matrix_LM25004_shrimp_annotated.csv")


#Perform color segmentation for flounder photos
# working directory is /Users/rejanapullarkat/Downloads/schweikert_pullarkat_hogfish_flatfish 3/flatfish/_output/aligned_body_images
img <-"/Users/rejanapullarkat/Downloads/schweikert_pullarkat_hogfish_flatfish 3/flatfish/_output/aligned_body_images/PD024_exp_4_RAW_image.png" 
rc <- recolorize2(img,bins = 22, n_final = 3, plotting = TRUE)
#> 
#> Using 2^3 = 8 total bins
layout(matrix(1:10, nrow = 2, byrow = TRUE))
par(mar = c(0, 0, 2, 0))
# 'overlay' is not always the clearest option, but it is usually the prettiest:
layers <- splitByColor(rc, plot_method = "overlay")

# layers is a list of matrices, which we can just plot:
for (i in 1:length(layers)) {
  plotImageArray(layers[[i]], main = i)
}

#generate matrix with number assignments for analysis
rc$pixel_assignments
View(rc$pixel_assignments)

#Save Recolorize processed flounder images in external folder
library(arrow)
library(rio)
write_feather(as.data.frame(rc$pixel_assignments), "rc$pixel_assignments")
df <- read_feather("rc$pixel_assignments")
my_matrix <- as.matrix(df)
export(my_matrix, "my_matrix_PD024exp4.csv")

saveRDS(rc_list, file = paste0("_rds_files/flatfish_matrix_", Sys.Date(), ".rds"))

