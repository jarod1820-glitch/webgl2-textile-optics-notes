# WebGL2 Real-Time Textile Optics & 90 Hz Cloth Physics Notes

These notes accompany Tug Theory, an interactive textile studio built with WebGL2 and Three.js r174 for desktop and mobile browsers. The two small examples illustrate how to advance a cloth solver on a fixed clock and how to reduce shimmer in a procedural knit as the camera moves.

![ACES studio lighting and 4.2× close-ups of knit and lace](https://playtugtheory.com/assets/guides/macro-aces-studio.webp)

## Studio and technical documentation

| Resource | What it covers |
| --- | --- |
| [Interactive WebGL2 studio](https://playtugtheory.com/) | Three free fabric pulls and camera, lighting, denier and zoom controls. The full studio also offers cutting and directional airflow. |
| [3D cloth simulator overview](https://playtugtheory.com/simulator/) | Studio controls and browser capabilities. |
| [Cloth cutting and 90 Hz wind guide](https://playtugtheory.com/cloth-cutting/) | Scissor paths, airflow around a pleated hem and local surface drying. |
| [Browser, Blender and CLO 3D comparison](https://playtugtheory.com/compare/) | Differences in workflow and scope between a browser studio, desktop design tools and WebGL cloth demos. |
| [8D–60D denier and textile optics](https://playtugtheory.com/materials/) | How the simulated weave and light transmission vary with denier. |
| [Technical architecture](https://playtugtheory.com/tech/) | Filmic lighting, UV surface maps and synthesized Web Audio effects. |

## A fixed clock for cloth and airflow

At 90 Hz, each solver step advances the simulation by 1/90 of a second. A 60 Hz display supplies about one and a half steps of elapsed time per frame. The accumulator spends whole steps and retains the fraction for the next frame. Quarter-speed playback scales incoming elapsed time by 0.25 while retaining the integration interval. A frame-time clamp and a step limit bound catch-up work after a stall. Input sampling and time discarded during stalls still affect the resulting trajectory.

[JavaScript fixed-step example](./examples/fixed_step_90hz.js)

## Filtering procedural knit detail

At close range, individual strands span several pixels. When the camera pulls back, multiple strands can fall in the same pixel. The fragment shader estimates the footprint of the continuous pattern coordinates with `fwidth`, then fades the contrast of the grid toward a denier-dependent base coverage. A second helper uses `dFdx` and `dFdy` of the surface position and scalar coverage to perturb a lighting normal. Fading the fine detail also reduces flicker in its highlights.

The [GLSL ES 3.00 example](./shaders/knit_dfdx_aa_example.glsl) supplies two fragment-shader functions. In a WebGL2 fragment shader, call `proceduralKnitCoverage(vFabricUv, uDenier)`, then pass that coverage and the normalized world-space normal to `perturbMicroNormal`. The host supplies the varyings, uniforms, lighting and fragment output. The example maps denier to an illustrative coverage value.

![8D, 20D, 40D and 60D knit under the same lighting](https://playtugtheory.com/assets/guides/denier-8d-60d.webp)

## UV surface fields at 24 Hz

The studio uses RGBA `DataTexture` maps of 256 × 384 texels for each leg and 256 × 192 for the skirt. They track surface properties such as wetness, gloss and droplet detail in fabric coordinates, so a patch follows the mesh as it deforms. Active droplet updates target 24 Hz. A dryer hit locates the affected area in UV space and reduces wetness locally.

![Oil sheen, wet fabric, different cuts and four studio lighting setups](https://playtugtheory.com/assets/guides/oil-shine-cuts-lighting.webp)

## A 98 ms room response for synthesized sounds

Web Audio generates a short room impulse response for the nearfield foley. The 98 ms duration corresponds to 4,704 frames per channel at a 48 kHz sample rate. Metallic scissor transients, filtered blower noise and fabric friction can share that room response while retaining their own source timbres.

![Four poses, cuff folds, scissor cuts and airflow tools](https://playtugtheory.com/assets/guides/garter-poses-tools.webp)

## License

The MIT license in `LICENSE` covers the technical documentation and the two educational code examples in this repository. The externally hosted images and the interactive studio are outside the scope of this license.
