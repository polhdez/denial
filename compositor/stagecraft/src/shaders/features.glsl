#ifndef FEATURES_GLSL
#define FEATURES_GLSL
// What a batch of draws may need, as a specialization constant: the
// composer makes one pipeline per set it meets (`record::Draw::features`).
// A cleared bit removes that code, and with it the varyings only it reads.
// One program for every case allocates registers for the worst of them:
// on a small Adreno (610) that left two waves for a plain slice, which then
// stalled on each sample. Unspecialized, every feature is on.
layout(constant_id = 0) const uint kFeatures = 0xffffffffu;

// Slices and client textures.
#define FEATURE_SLICE 1u
// Windows: their frame, rounded coverage and content bounds.
#define FEATURE_WINDOW 2u
// At least one clip, the first from the varyings.
#define FEATURE_CLIP 4u
// More than one clip: the rest from the clip buffer.
#define FEATURE_CLIPS 8u
// A path clip, tested against its edges.
#define FEATURE_PATH 16u
// An app look, graded through its 3D texture.
#define FEATURE_LOOK 32u
// A presentation's backing strip.
#define FEATURE_STRIP 64u
// A merged window's layer, which covers nothing past its buffer.
#define FEATURE_MERGED 128u
// Glass materials (`record::Glass::features`): a refracted, lit surface
// rather than the plain frost of a blur,
#define FEATURE_GLASS 256u
// its dispersion (two more frost samples),
#define FEATURE_DISPERSION 512u
// a blur turned off the target's axes,
#define FEATURE_SHAPED 1024u
// and frozen glass's overlay.
#define FEATURE_OVERLAY 2048u
// A draw's edges: for glass, its bevel, refraction and rim, which need most
// of its registers; for a window, its rounded, antialiased coverage and its
// frame. Cleared, a pipeline draws only an interior, where these do not
// show: a glass surface's flat, fully covered middle, as its tinted frost
// (`record::Glass::interior`), or a window's surface past its corners and
// antialiased edges (`record::Draw::interior`).
#define FEATURE_EDGE 4096u

#define HAS(feature) ((kFeatures & (feature)) != 0u)
#endif
