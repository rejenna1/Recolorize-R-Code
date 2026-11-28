# Step 0: Landmarking
# The following code initializes a landmarking GUI with StereoMorph, but any
# application that lets you landmark images and save the landmark XY coordinates
# in a text file is fine (I have used ImageJ before, an automated landmarking
# procedure would also work well). You just want to make sure that the inputs
# for the next step are text files with an X and Y coordinate column (see files
# in the landmarks/Landmarks_patternize folder). StereoMorph makes the saving a
# bit easier so I am using it here.

# Load library
library(StereoMorph)


# flatfish ####
image_directory <- "flatfish/_images/"
landmark_directory <- "flatfish/_landmarks/"

if (!dir.exists(landmark_directory)) { dir.create(landmark_directory) }

curves_ref <- matrix(c("head", "premax_ant", "dors_ant",
                       "dorsal", "dors_ant", "dors_post",
                       "caud_pedunc_dors", "dors_post", "caud_dors",
                       "caud_pedunc_vent", "caud_vent", "anal_post",
                       "anal", "anal_post", "anal_ant",
                       "low_jaw", "anal_ant", "ljaw"),
                     ncol = 3, byrow = TRUE)

# launch app
digitizeImages(image.file = image_directory,
               shapes.file = landmark_directory, 
               curves.ref = curves_ref, landmark.color.blur = "yellow", control.point.color.blur = "yellow",
               landmark.color.focus = "yellow", curve.color.blur = "yellow")

# hogfish ####

# Load library
image_directory <- "hogfish/_images/"
landmark_directory <- "hogfish/_landmarks/"

if (!dir.exists(landmark_directory)) { dir.create(landmark_directory) }

landmarks_ref <- c("pectoral_dors", "pectoral_vent", "pelvic_ant")
curves_ref <- matrix(c("head", "premax_ant", "dorsal_fin_ant",
                       "dorsal", "dorsal_fin_ant", "dorsal_fin_post",
                       "caudal_dors", "dorsal_fin_post", "caud_pedunc_dors",
                       "caudal_vent", "caud_pedunc_vent", "anal_post",
                       "anal_fin", "anal_post", "anal_ant",
                       "operculum", "operculum_apex", "interopercle",
                       "midline", "operculum_apex", "caud_pedunc_mid"),
                     ncol = 3, byrow = TRUE)

# launch app
digitizeImages(image.file = image_directory,
               landmarks.ref = landmarks_ref,
               shapes.file = landmark_directory, 
               curves.ref = curves_ref, landmark.color.blur = "yellow", control.point.color.blur = "yellow",
               landmark.color.focus = "yellow", curve.color.blur = "yellow")



