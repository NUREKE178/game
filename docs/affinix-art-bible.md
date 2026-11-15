# AFFINIX art bible — Moss & Ember

## Intent
A quiet, lived-in woodland viewed like a miniature stage: cool moss and slate, warm earth and lantern light. A limited pixel-art language, not an assortment of illustrations. Shape and placement carry the story; texture is restrained.

## Non-negotiable production rules
- **Projection:** top-down, approximately three-quarter view; show object fronts and some top surfaces. No perspective convergence or photorealistic camera effects.
- **Pixel grid:** 16 world pixels per terrain cell; one texture pixel per world unit. Assets and characters use nearest-neighbour sampling at integer source resolution; no smooth vector edges or fractional asset scaling. Camera scaling may be used for the display as a whole.
- **Scale and anchor:** 32 world-pixel tall person, mature trees roughly 56–72 pixels, cabin about 80×64 pixels; ground-contact origin is at the object's feet. All actors and tall objects share Y-sorting.
- **Contour:** one-pixel dark coloured outline for foliage and props; two only for major architectural silhouettes. No black outlines. Inside forms use colour shapes, not outlines around every mark.
- **Light:** soft daylight from upper left; highlights on upper/left planes, darker colours toward lower/right. No baked hard spotlight.
- **Shadow:** quiet cool green/grey ground contact ellipse, short and offset down-right. Never pure black; UI and art should not paint competing shadows.
- **Materials:** grass is matte and grouped in small blades, foliage in overlapping broad clusters, stone in simple planar facets, wood in sparse long grain, water in short horizontal glints, sand in low-contrast flecks. Avoid noise and excessive single-pixel confetti.
- **Palette anchors:** ink `#30463d`; deep foliage `#395e4a`; leaf shadow `#4d7455`; leaf base `#638b62`; leaf light `#91ad79`; grass `#799970`; soil `#ad9b76`; sand `#d2c5a0`; water `#6e9b9b`; stone `#899b8e`; wood `#8a6c4e`; warm accent `#c98269`; cream `#e9dfbf`. Biomes may shift these anchors modestly, but retain shared ink and value hierarchy.
- **Animation:** discrete, drawn poses on the same pixel grid; foot contact stays stable. Ambient movement is subtle. Do not flip a single pose as a substitute for independently drawn directions.

## Composition rules
Protect readable routes and interaction space. Use intentional clusters, open breathing room, asymmetric silhouettes and focal landmarks; do not carpet the scene with evenly spaced particles or objects. Environmental groups should suggest history: logs near mature trees, a quiet shore rest spot, clustered shoreline reeds and mushrooms in shaded damp pockets. Decorations are non-interactive unless explicitly connected to existing mechanics. Maintain stable resource IDs for existing saves.

## Quality gate
Review at the intended 1280×720 viewport, including movement, overlap, shoreline collision and all six regions. Reject sprites with mismatched projection, unshared hues, inconsistent pixel size/outline, inconsistent light, obvious texture seams, visible generator artifacts or unreadable silhouettes. Inspect the whole scene, not only isolated files. Check accessibility/contrast and performance. Record any section that has not had a real renderer-backed visual playtest; procedural drawings are not automatically production-approved.

## Current scope and known gaps
This bible is the target for incremental conversion of the existing project. Some legacy UI, buildings, animals and effects may still need a dedicated pass. A source-only or headless test does not constitute full-resolution visual approval. No claim of professional final quality should be made without an interactive visual review and iteration.
