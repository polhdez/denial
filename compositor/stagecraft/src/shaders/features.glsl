#ifndef FEATURES_GLSL
#define FEATURES_GLSL
// What a batch of draws may need, as a specialization constant: the
// composer makes one pipeline per set it meets (`record::Draw::features`,
// `record::Glass::features`). A cleared bit removes that code. One program
// for every case allocates registers for the worst of them: on a small
// Adreno (610), whose register file is half the bigger ones', that leaves
// one or two waves for every draw. Unspecialized, every feature is on.
layout(constant_id = 0) const uint kFeatures = 0xffffffffu;

#define FEATURE_SLICE 1u
#define FEATURE_WINDOW 2u
// At least one clip; more than one; a path clip; a rounded one.
#define FEATURE_CLIP 4u
#define FEATURE_CLIPS 8u
#define FEATURE_PATH 16u
#define FEATURE_RRECT 32u
// Any colour grade or app look (WIN_PARAMS.w != 0).
#define FEATURE_GRADE 64u
// A presentation's backing strip; a window frame (content inside bounds).
#define FEATURE_STRIP 128u
#define FEATURE_CONTENT 256u
// Glass rather than a blur's plain frost; its dispersion; a colour
// transform that is not the identity; a turned blur; frozen glass's overlay;
// a window material's own bounds (a popup's geometry inside its shadow).
#define FEATURE_GLASS 512u
#define FEATURE_DISPERSION 1024u
#define FEATURE_COLOR 2048u
#define FEATURE_SHAPED 4096u
#define FEATURE_OVERLAY 8192u
#define FEATURE_BOUNDS 16384u

#define HAS(feature) ((kFeatures & (feature)) != 0u)
#endif
