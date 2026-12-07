#ifndef FEATURES_GLSL
#define FEATURES_GLSL
// What a batch of draws may need, as a specialization constant: the
// composer makes one pipeline per set it meets (`record::Draw::features`,
// `record::Glass::features`). A cleared bit removes that code, and with it
// the records' fields only it reads. One program for every case allocates
// registers for the worst of them: on a small Adreno (610), whose register
// file is half the bigger ones', that left one or two waves for every draw,
// which then stalled on each sample. Unspecialized, every feature is on.
layout(constant_id = 0) const uint kFeatures = 0xffffffffu;

// Slices and client textures.
#define FEATURE_SLICE 1u
// Windows: their frame, rounded coverage and content bounds.
#define FEATURE_WINDOW 2u
// At least one clip.
#define FEATURE_CLIP 4u
// More than one clip.
#define FEATURE_CLIPS 8u
// A path clip, tested against its edges.
#define FEATURE_PATH 16u
// An app look, graded through its 3D texture.
#define FEATURE_LOOK 32u
// A presentation's backing strip.
#define FEATURE_STRIP 64u
// A merged window's layer, which covers nothing past its buffer.
#define FEATURE_MERGED 128u
// Glass materials: a refracted, lit surface rather than the plain frost of
// a blur,
#define FEATURE_GLASS 256u
// its dispersion (two more frost samples),
#define FEATURE_DISPERSION 512u
// a blur turned off the target's axes,
#define FEATURE_SHAPED 1024u
// frozen glass's overlay,
#define FEATURE_OVERLAY 2048u
// and a window material's own bounds inside the window (a popup's geometry
// inside its client-drawn shadow).
#define FEATURE_BOUNDS 4096u
// A material's colour transform (tint, saturation, brightness) where it is
// not the identity.
#define FEATURE_COLOR 8192u
// A window's edges: its rounded, antialiased coverage and its frame.
// Cleared, a pipeline draws only a window's interior, past its corners and
// antialiased edges (`record::Draw::interior`), where they do not show.
#define FEATURE_EDGE 16384u

#define HAS(feature) ((kFeatures & (feature)) != 0u)
#endif
