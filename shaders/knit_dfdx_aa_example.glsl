// MIT educational excerpt for a WebGL2 / GLSL ES 3.00 fragment shader.
// The host shader supplies its version directive, main function and output.
precision highp float;

in vec3 vWorldPos;
in vec3 vWorldNormal;
in vec2 vFabricUv;

uniform float uDenier;   // Example range: 8.0 to 60.0 denier.
uniform vec2 uKnitFreq;  // Example: vec2(180.0, 260.0) repeats per UV unit.

float proceduralKnitCoverage(vec2 uv, float denier) {
    const float tau = 6.2831853;
    vec2 p = uv * uKnitFreq;
    vec2 footprint = max(fwidth(p), vec2(1e-4));
    float wale = 0.5 + 0.5 * cos(tau * p.x);
    float course = 0.5 + 0.5 * cos(tau * (p.y + 0.25 * sin(tau * p.x)));
    float rawGrid = max(wale, course);

    float detailWeight = clamp(1.0 - max(footprint.x, footprint.y) * 0.85, 0.0, 1.0);
    float baseDensity = clamp((denier - 4.0) / 70.0, 0.10, 0.88);
    float fineCoverage = clamp(baseDensity + (rawGrid - 0.5) * 0.35, 0.05, 0.96);
    return mix(baseDensity, fineCoverage, detailWeight);
}

vec3 perturbMicroNormal(vec3 worldPos, vec3 N, float scalarField, float bumpStrength) {
    vec3 dpdx = dFdx(worldPos);
    vec3 dpdy = dFdy(worldPos);
    vec3 across = cross(dpdy, N);
    vec3 along = cross(N, dpdx);
    float det = dot(dpdx, across);
    vec3 gradient = across * dFdx(scalarField) + along * dFdy(scalarField);
    gradient *= sign(det) / max(abs(det), 1e-10);
    return normalize(N - gradient * bumpStrength);
}
