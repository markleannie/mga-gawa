# Original story artwork

Ten original illustrations were generated using the built-in imagegen tool on 2026-10-12. Each illustration is now packaged as lossless WebP at `mobile/flutter_app/assets/stories/story_NNN/cover.webp` (001–010). These are bundled assets; no network image requests or image-generation calls occur in the app.

The images are decorative story artwork. Each story reuses its own illustration on its pages while the narrative awaits human language review. They are not fifty distinct page illustrations or an assertion that the generated scenes occur in the text. Page-specific illustration approval remains part of editorial review. In particular, story_003's panda title conflicts with its snake description, and story_007's title contains an unclear word; these inconsistencies have not been guessed away.

## Prompt for story_001

Use case: illustration-story. Asset type: original cover artwork for an offline Filipino children's reading app, ages 5–8. Create one finished portrait 3:4 illustration, no typography or lettering. Subject: a friendly small turtle with an olive-green patterned shell resting peacefully beside a gentle river, rounded tropical leaves framing the sides, soft warm morning sun. Style: original hand-painted children's picture book watercolor and gouache, subtle paper texture, charming rounded forms, clear silhouette, calm and inviting, sophisticated simple composition. Palette: forest green, mint, warm cream, restrained ochre highlights. Composition: turtle large in the middle of the canvas, keep important features within the central half so artwork works in portrait covers and landscape cropped previews. No branding, watermark, scary elements, text, UI, panels or borders. This is decorative story artwork, not a literal reconstruction of the unreviewed narrative. Return the generated asset suitable for bundling into the project.

## Common prompt for stories 002–010

Use case: illustration-story. Asset type: original finished portrait 3:4 cover illustration for an offline Filipino children's reading app, ages 5–8. Style: original hand-painted picture book watercolor and gouache, subtle paper texture, charming rounded forms, clear silhouette, calm and inviting. Palette: forest green, mint, warm cream, with restrained subject-appropriate ochre, coral, blue or lavender accents. Keep the main subject large and centered, within the central half of the canvas so it also works cropped as a landscape preview. No typography, lettering, numerals, branding, watermark, scary elements, UI, panels or borders. This is decorative story artwork, not a literal reconstruction of an unreviewed narrative. Subject:

## Subject appended for each remaining story

### story_002

A small cozy Filipino family home with a warm illuminated window, two rounded leafy plants and a gently glowing sky. A welcoming family-themed cover, no narrative event implied.

### story_003

A friendly round panda sitting peacefully between green bamboo leaves in a lush little forest, soft sage and mint colors, warm cream muzzle, kind expressive eyes. A title-based decorative motif.

### story_004

Two friendly Filipino children, a boy and his sibling, standing together in a sunny green garden, one offering a small yellow flower to the other. Gentle kindness-themed cover with simple dignified clothing.

### story_005

A young Filipino boy with a small shoulder bag looking at a winding path across layered lush green hills beneath a warm sunrise. Calm exploration-themed cover, no dangerous setting.

### story_006

One beautiful coral-pink flower with a tiny new bud and generous rounded leaves rising from warm earth, cool blue mist and pale golden light behind it, gentle resilience-themed botanical cover.

### story_007

A kind elderly Filipino person with silver hair sitting in a small green garden beside a flowering plant, wearing a simple comfortable cream shirt, gentle respectful portrait with a welcoming smile. Do not invent an object for the unclear word in the story title.

### story_008

A kind Filipino grandfather with round glasses holding a simple blank paper calendar with plain empty squares and no text or numerals, small wooden table and green window plants, warm intergenerational picture book atmosphere.

### story_009

A small wooden staircase of rounded steps continuing toward a winding green path between large tropical leaves, softly glowing golden sky, friendly sense of discovery, no peril or impossible structures.

### story_010

A warm little earthen lantern glowing softly beside a charcoal-colored ceramic bowl and leafy houseplant, deep green twilight backdrop and golden light, gentle home and care motif, no fire danger or illness depiction.

Packaging optimization: lossless WebP reduced the ten covers from 30,392,241 to 21,906,056 bytes (27.9%). Every decoded RGBA pixel was compared against its original PNG. Original PNGs remain in Git history at commit `39f96c7c`. No scenes or colors were altered.
