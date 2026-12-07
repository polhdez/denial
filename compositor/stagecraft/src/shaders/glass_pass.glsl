// What the glass and window-glass programs read of a material per pixel,
// pushed per draw (`record::GlassPass`): from the storage buffer, a uniform
// record index still loads each field in the shader's preamble, all in
// flight at once, and the preamble's registers then bound the whole
// shader (one wave on an Adreno 610). Pushed, the driver places them in
// constants with no loads. Names and meanings as in `Glass` (glass.glsl);
// the rarer fields stay there, read through `record`.
layout(push_constant) uniform GlassPass {
  // The material's record, and the window's draw record (window glass).
  uint record;
  // kPassGlass, kPassShaped, kPassColorIdentity, kPassMaterialBounds.
  uint flags;
  float thickness;
  float bevel_width_scale;
  vec4 frost;
  vec4 frost_limits;
  // w: the refractive index.
  vec4 to_material0;
  // w: the refraction depth scale.
  vec4 to_material1;
  vec4 radii;
  vec4 normal_transform;
  // Non-premultiplied tint; w: its strength, clamp(tint_strength * a).
  vec4 tint;
  vec4 interior;
  vec4 color_r;
  vec4 color_g;
  vec4 color_b;
  // xy: half the material's size (a blur's too); zw: the light direction.
  vec4 half_size_light;
  float dispersion;
  float rim_width;
  float rim_falloff;
  float light_intensity;
  float edge_strength;
  float opposite_light_strength;
  float saturation;
  float brightness;
  float opacity;
  uint draw;
  float target_height;
  float alpha_threshold;
} pass;

// Glass rather than a blur's plain frost.
const uint kPassGlass = 1u;
// A blur turned off the target's axes.
const uint kPassShaped = 2u;
// The colour transform is the identity.
const uint kPassColorIdentity = 4u;
// A window material inside the window's own bounds (`Glass::quad`).
const uint kPassMaterialBounds = 8u;
