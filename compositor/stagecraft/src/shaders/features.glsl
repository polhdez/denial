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

#define HAS(feature) ((kFeatures & (feature)) != 0u)
#endif
