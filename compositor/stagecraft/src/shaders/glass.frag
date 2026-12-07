#version 450
#extension GL_GOOGLE_include_directive : require
// A backdrop material: the frost (the Gaussian-blurred scene below it),
// drawn plain for a blur, or refracted and lit through a rounded glass
// surface (glass_shading.glsl). The output is premultiplied and blended
// over the scene: at the surface's antialiased edge that is Impeller's
// mix(scene, material, coverage) for an opaque frost.
#include "glass.glsl"
#include "glass_pass.glsl"
#include "clip_coverage.glsl"

layout(set = 1, binding = 0) uniform sampler2D frost_texture;

layout(location = 0) in vec2 v_target;
layout(location = 0) out vec4 frag_color;

#include "glass_shading.glsl"

void main() {
  // The clips and overlay are rare: read from the record.
  const uint record = pass.record;
  float clip = 1.0;
  if (HAS(FEATURE_CLIP) && glasses[record].clip_count > 0u) {
    const vec3 p = vec3(v_target, 1.0);
    const vec3 scene = vec3(dot(glasses[record].scene0.xyz, p), dot(glasses[record].scene1.xyz, p),
                            dot(glasses[record].scene2.xyz, p));
    clip = clipsCoverage(glasses[record].clip_first, glasses[record].clip_count,
                         scene.xy / scene.z);
  }
  // No discard: derivatives stay defined for the whole quad.
  // A turned blur's edge, antialiased over one physical pixel as
  // Impeller's analytic edges; before any branch, it takes derivatives.
  const float bounds =
      HAS(FEATURE_SHAPED) && (GLASS.flags & kPassShaped) != 0u ? edge(boundsDistance(v_target))
                                                                : 1.0;
  const vec4 material = HAS(FEATURE_GLASS) && (GLASS.flags & kPassGlass) != 0u
                            ? glass(v_target)
                            : sampleFrost(v_target);
  if (!HAS(FEATURE_OVERLAY)) {
    frag_color = material * (GLASS.opacity * clip * bounds);
    return;
  }
  // Frozen glass's overlay within the surface, over the faded material;
  // a no-op for every other material.
  const vec4 overlay = glasses[record].overlay * glass_coverage;
  frag_color = (overlay + material * glasses[record].material_opacity * (1.0 - overlay.a)) *
               (GLASS.opacity * clip * bounds);
}
