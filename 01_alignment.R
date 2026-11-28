# load libraries
library(recolorize)
library(patternize)
library(raster)

# flatfish ####

# filepaths
landmark_dir <- "flatfish/_landmarks/"
img_dir <- "flatfish/_images/"
mask_path <- "flatfish/PD016_exp_4_RAW_image_mask.txt"
aligned_rds_path <- paste0("flatfish/_rds_files/aligned_flank_", Sys.Date(), ".rds")
img_output_dir <- "flatfish/_output/aligned_body_images/"

# load in original landmarks
stereomorph_landmarks <- StereoMorph::readShapes(landmark_dir,
                                                 fields = c("landmarks.pixel",
                                                            "curves.pixel",
                                                            "curves.control"))

# curve names:
names(stereomorph_landmarks$curves.pixel[[1]])

# how many sliding landmarks per curve:
ncurvepts <- c(3, 10, 3, 3, 10, 3)
geomorph_landmarks <- geomorph::readland.shapes(stereomorph_landmarks,
                                                scaled = FALSE,
                                               nCurvePts = ncurvepts)
landmark_list <- geomorph_landmarks$landmarks

# get alignment
id_list <- names(landmark_list)
image_list <- makeList(IDlist = names(landmark_list),
                       type = "image",
                       prepath = img_dir,
                       extension = ".jpg")

# make mask
body_mask <- read.table(mask_path)
body_dims <- apply(apply(body_mask, 2, range), 2, diff)

# and run alignment
alignedImages <- patternize::alignLan(image_list,
                                      landmark_list,
                                      id_list,
                                      adjustCoords = TRUE,
                                      res = body_dims,
                                      resampleFactor = 1,
                                      transformRef = landmark_list[['PD016_exp_4_RAW_image']],
                                      maskOutline = body_mask,
                                      inverse = FALSE,
                                      cartoonID = 'PD016_exp_4_RAW_image',
                                      plotTransformed = TRUE)
alignedImages <- lapply(alignedImages, raster::flip)
saveRDS(alignedImages, file = aligned_rds_path)

# plot to check:
alignedImages <- readRDS(aligned_rds_path)
layout(matrix(1:4, nrow = 2)); par(mar = rep(0, 4))
for (i in 1:length(alignedImages)) {
  raster::plotRGB(alignedImages[[i]])
  title(names(alignedImages)[i], line = -1, adj = 1, col.main = 'white')
}

# output images
if (!dir.exists(img_output_dir)) { dir.create(img_output_dir) }
for (i in 1:length(alignedImages)) {
  png::writePNG(recolorize::brick_to_array(alignedImages[[i]]),
                paste0(img_output_dir, names(alignedImages)[i], ".png"))
}


# hogfish ####
# filepaths
if (!dir.exists("hogfish/_rds_files/")) {dir.create("hogfish/_rds_files/")}
if (!dir.exists("hogfish/_output/")) {dir.create("hogfish/_output/")}

landmark_dir <- "hogfish/_landmarks/"
img_dir <- "hogfish/_images/"
mask_path <- "hogfish/LM011_mirror_RAW_image_mask.txt"
aligned_rds_path <- paste0("hogfish/_rds_files/aligned_flank_", Sys.Date(), ".rds")
img_output_dir <- "hogfish/_output/aligned_body_images/"

# load in original landmarks
stereomorph_landmarks <- StereoMorph::readShapes(landmark_dir,
                                                 fields = c("landmarks.pixel",
                                                            "curves.pixel",
                                                            "curves.control"))

# curve names:
names(stereomorph_landmarks$curves.pixel[[1]])

# how many sliding landmarks per curve:
ncurvepts <- c(3, 10, 3, 3, 3, 3, 2)
geomorph_landmarks <- geomorph::readland.shapes(stereomorph_landmarks,
                                                scaled = FALSE,
                                                nCurvePts = ncurvepts)
landmark_list <- geomorph_landmarks$landmarks

# get alignment
id_list <- names(landmark_list)
image_list <- makeList(IDlist = names(landmark_list),
                       type = "image",
                       prepath = img_dir,
                       extension = ".jpg")

# make mask
body_mask <- read.table(mask_path)
body_dims <- apply(apply(body_mask, 2, range), 2, diff)

# and run alignment
alignedImages <- patternize::alignLan(image_list,
                                      landmark_list,
                                      id_list,
                                      adjustCoords = FALSE,
                                      res = body_dims,
                                      resampleFactor = 1,
                                      transformRef = landmark_list[['LM011_mirror_RAW_image']],
                                      maskOutline = body_mask,
                                      inverse = FALSE,
                                      cartoonID = 'LM011_mirror_RAW_image',
                                      plotTransformed = TRUE)
alignedImages <- lapply(alignedImages, raster::flip)
saveRDS(alignedImages, file = aligned_rds_path)

# plot to check:
alignedImages <- readRDS(aligned_rds_path)
original_images <- dir(img_dir, full.names = TRUE)
layout(matrix(1:6, nrow = 2)); par(mar = c(0, 1, 0, 1))
for (i in 1:length(alignedImages)) {
  plot(as.raster(jpeg::readJPEG(original_images[i])))
  raster::plotRGB(alignedImages[[i]])
  title(names(alignedImages)[i], line = -1, adj = 1, col.main = 'white')
}

# output images
if (!dir.exists(img_output_dir)) { dir.create(img_output_dir) }
for (i in 1:length(alignedImages)) {
  png::writePNG(recolorize::brick_to_array(alignedImages[[i]]),
                paste0(img_output_dir, names(alignedImages)[i], ".png"))
}
