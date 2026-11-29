#version 450
#extension GL_GOOGLE_include_directive : require
// A backdrop material: the frost (the Gaussian-blurred scene below it),
// drawn plain for a blur, or refracted and lit through a rounded glass
// surface (glass_shading.glsl). The output is premultiplied and blended
// over the scene: at the surface's antialiased edge that is Impeller's
// mix(scene, material, coverage) for an opaque frost.
#include "glass.glsl"
#include "clip_coverage.glsl"

layout(set = 1, binding = 0) uniform sampler2D frost_texture;

// Pushed per draw (`device::GlassPass`): the record, for its clips, and
// its shading, which the driver places in constants with no loads in the
// shader.
layout(push_constant) uniform GlassPass {
  uint record;
  GlassShading shading;
} pass;

layout(location = 0) in vec2 v_target;
layout(location = 0) out vec4 frag_color;

#define GLASS pass.shading
#include "glass_shading.glsl"

void main() {
  const vec3 p = vec3(v_target, 1.0);
  float clip = 1.0;
  if (HAS(FEATURE_CLIP)) {
    const uint record = pass.record;
    const vec3 scene = vec3(dot(glasses[record].scene0.xyz, p), dot(glasses[record].scene1.xyz, p),
                            dot(glasses[record].scene2.xyz, p));
    clip = clipsCoverage(glasses[record].clip_first, glasses[record].clip_count, scene.xy / scene.z);
  }
  // No discard: derivatives stay defined for the whole quad.
  // A turned blur's edge, antialiased over one physical pixel as
  // Impeller's analytic edges; before any branch, it takes derivatives.
  const float bounds =
      HAS(FEATURE_SHAPED) && GLASS.shaped_blur != 0u ? edge(boundsDistance(v_target)) : 1.0;
  const vec4 material =
      HAS(FEATURE_GLASS) && GLASS.mode == kModeGlass ? glass(v_target) : sampleFrost(v_target);
  // Frozen glass's overlay within the surface, over the faded material;
  // a no-op for every other material.
  const vec4 overlay = HAS(FEATURE_OVERLAY) ? GLASS.overlay * glass_coverage : vec4(0.0);
  frag_color = (overlay + material * GLASS.material_opacity * (1.0 - overlay.a)) *
               (GLASS.opacity * clip * bounds);
}
