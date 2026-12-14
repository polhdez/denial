#version 450
#extension GL_GOOGLE_include_directive : require
precision highp float;
precision highp int;
// A backdrop material: the frost (the Gaussian-blurred scene below it),
// drawn plain for a blur, or refracted and lit through a rounded glass
// surface (glass_shading.glsl). The output is premultiplied and blended
// over the scene: at the surface's antialiased edge that is Impeller's
// mix(scene, material, coverage) for an opaque frost.
#include "features.glsl"
#include "glass.glsl"
#include "clip_coverage.glsl"

layout(set = 1, binding = 0) uniform sampler2D frost_texture;

// The record, pushed per draw: uniform across the draw, so Adreno loads it
// once rather than per pixel (a flat varying index reads the storage buffer
// per pixel).
layout(push_constant) uniform GlassPass {
  uint record;
  float bevel_width_scale;
  float thickness;
  float opacity;
  vec4 radii;
  vec4 interior;
  vec4 normal_transform;
  vec4 half_size_light;
  vec4 frost;
  vec4 frost_limits;
  vec4 to_material0;
} pass;
#define GLASS_PUSH pass

layout(location = 0) in vec2 v_target;
layout(location = 1) in vec3 v_scene;
layout(location = 0) out mediump vec4 frag_color;

#include "glass_shading.glsl"

void main() {
  glass_index = pass.record;
  float clip = 1.0;
  if (HAS(FEATURE_CLIP) && GLASS.clip_count > 0u) {
    clip = clipsCoverage(GLASS.clip_first, GLASS.clip_count, v_scene.xy / v_scene.z);
  }
  // No discard: derivatives stay defined for the whole quad.
  // A turned blur's edge, antialiased over one physical pixel as
  // Impeller's analytic edges; before any branch, it takes derivatives.
  const float bounds =
      HAS(FEATURE_SHAPED) && GLASS.shaped_blur != 0u ? edge(boundsDistance(v_target)) : 1.0;
  // glass_shading.glsl uses explicit textureLod(..., 0.0) and analytic SDFs
  // without derivatives, so pixels clipped out (e.g. outside a WaterReveal
  // path) can skip all frost reads and lighting math safely.
  if (clip <= 0.0 || bounds <= 0.0) {
    frag_color = vec4(0.0);
    return;
  }
  const mediump vec4 material =
      HAS(FEATURE_GLASS) && GLASS.mode == kModeGlass ? glass(v_target) : sampleFrost(v_target);
  // Frozen glass's overlay within the surface, over the faded material;
  // a no-op for every other material.
  if (!HAS(FEATURE_OVERLAY)) {
    frag_color = material * GLASS_PUSH.opacity * clip * bounds;
    return;
  }
  const mediump vec4 raw_overlay = GLASS.overlay;
  const mediump vec4 overlay = raw_overlay * glass_coverage;
  const mediump float mat_op = GLASS.material_opacity;
  const mediump float total_op = GLASS_PUSH.opacity * clip * bounds;
  frag_color = (overlay + material * mat_op * (1.0 - overlay.a)) * total_op;
}
