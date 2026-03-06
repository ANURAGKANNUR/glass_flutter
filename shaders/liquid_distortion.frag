#version 460 core
#include <flutter/runtime_effect.glsl>

// Engine-provided (do not set from Dart)
uniform vec2 u_size;
uniform sampler2D u_texture;

// Custom uniforms (set from Dart) — order defines float indices 2+
uniform float u_distortion_strength;  // 0.0–1.0, lens bulge intensity
uniform float u_chromatic_strength;  // 0.0–5.0, RGB separation at edges
uniform float u_corner_radius;       // pixels
uniform float u_tint;                 // 0.0–1.0, e.g. 0.9 = 10% darken
uniform float u_blur_radius;          // pixels, 0 = off, 1.5–3 = frosted

out vec4 fragColor;

vec2 toUV(vec2 coord) {
  vec2 uv = coord / u_size;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return uv;
}

vec3 sampleBackdrop(vec2 coord) {
  return texture(u_texture, toUV(coord)).rgb;
}

// 5x5 Gaussian blur for frosted glass (subtle when u_blur_radius small)
vec3 sampleBlurredBackdrop(vec2 coord, float radiusPx) {
  if (radiusPx <= 0.0) return sampleBackdrop(coord);
  vec3 acc = vec3(0.0);
  float wSum = 0.0;
  float sigma = radiusPx * 0.6;
  for (int dy = -2; dy <= 2; dy++) {
    for (int dx = -2; dx <= 2; dx++) {
      vec2 offset = vec2(float(dx), float(dy)) * radiusPx;
      float d = length(vec2(dx, dy));
      float w = exp(-0.5 * (d * d) / (sigma * sigma));
      acc += sampleBackdrop(coord + offset) * w;
      wSum += w;
    }
  }
  return acc / wSum;
}

// Signed distance for rounded rectangle (p = point, b = half-size, r = corner radius)
float sdfRoundedRect(vec2 p, vec2 b, float r) {
  vec2 d = abs(p) - b + vec2(r);
  return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)) - r;
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 halfSize = u_size * 0.5;
  vec2 glassCoord = fragCoord - halfSize;
  float size = min(u_size.x, u_size.y);
  float radius = max(0.0, min(u_corner_radius, size * 0.5));

  // Inside glass: negative; outside: positive
  float sdf = sdfRoundedRect(glassCoord, halfSize - vec2(radius), radius);
  float inversedSDF = -sdf / size;

  if (inversedSDF < 0.0) {
    // Outside glass: pass through backdrop
    vec2 uv = fragCoord / u_size;
#ifdef IMPELLER_TARGET_OPENGLES
    uv.y = 1.0 - uv.y;
#endif
    fragColor = texture(u_texture, uv);
    return;
  }

  // Edge-heavy lens: more distortion near border (subtle bend like real glass)
  float distFromCenter = 1.0 - clamp(inversedSDF / 0.35, 0.0, 1.0);
  float distortion = (1.0 - sqrt(1.0 - pow(distFromCenter, 2.0))) * u_distortion_strength;

  vec2 normalizedGlassCoord = length(glassCoord) > 0.0001
    ? normalize(glassCoord)
    : vec2(0.0, 0.0);
  vec2 offset = distortion * normalizedGlassCoord * halfSize;
  vec2 glassColorCoord = fragCoord - offset;

  // Frosted blur then chromatic at edges
  float blurPx = max(0.0, u_blur_radius);
  float edge = smoothstep(0.0, 0.04, inversedSDF) * u_chromatic_strength;
  vec2 shift = normalizedGlassCoord * edge;
  vec3 glassColor = vec3(
    sampleBlurredBackdrop(glassColorCoord - shift, blurPx).r,
    sampleBlurredBackdrop(glassColorCoord, blurPx).g,
    sampleBlurredBackdrop(glassColorCoord + shift, blurPx).b
  );

  glassColor *= u_tint;
  fragColor = vec4(glassColor, 1.0);
}
