PixelLab AI-powered pixel art generation service.

Use of this service is subject to PixelLab's Terms of Service:
https://pixellab.ai/termsofservice

This MCP server provides programmatic access to generate:
- Characters with multiple directional views
- Character animations
- Isometric tiles
- Top-down tilesets for game maps
- Sidescroller tilesets for platformer games

All generation operations are non-blocking and return job IDs for status tracking.
Requires PixelLab subscription (with credit fallback support).

**Pixel tools (free, exact, you are the artist)**: one command line, pixelart_workbench(argv=[...]), inspects, edits, draws and animates pixel art by your own decisions; combine it with the AI tools above. Start with pixelart_workbench(argv=['describe', 'start'], mode='low'|'high') — low acts directly with few tokens, high plans out loud and reviews every frame. Animated effects (spells, hits, explosions, auras): vfx_workbench(argv=['describe', 'start']) — same ids, exports to the user's My effects.

**Git access**: Clone and push game project source code with standard git.
Use `list_projects` to see your projects and their git clone URLs.

Edit an image with a text instruction on the Pixen model (fast, 1 generation).

Returns YOUR image edited — pose, composition and pixel style are preserved
and only what you asked for changes.

Pick between the two edit tools:
- edit_image_pixen — this one; 1 generation, ~10-40s, ONE frame, input max
  256px per side and output max 256x256 in AREA. The default for a single
  sprite.
- edit_image — pro quality, 10-25 generations, ~30-90s, edits up to 16
  frames consistently in one call, accepts a reference image and inputs up
  to 512px. Worth it for animation frames, a character's directions, or when
  pixen's result isn't good enough.

Sizes: the input is capped PER SIDE at 256 (crop an oversized source —
never rescale pixel art); the output is capped by AREA at 256x256 =
65,536px, so 128x512 is fine but 320x320 is not. Output defaults to the
input's size. BOTH sides of both must be multiples of 4 — a 63x222 sprite
is rejected; pad it with transparent pixels to 64x224 first (padding keeps
the pixel grid, rescaling destroys it). Need a bigger canvas? edit_image
takes inputs up to 512.

Cost: 1 generation. Generation time: ~10-40 seconds (async).
Poll with get_image(job_id).

exec tool declaration:
```ts
declare const tools: { mcp__pixellab__edit_image_pixen(args: {
  // What to change (e.g. 'give him a red cape', 'make the armor gold'). Same 1-500 bound the v2 endpoint enforces — an empty one would queue a job and spend a generation with nothing to edit towards.
  description: string;
  // Output height, a multiple of 4. Defaults to the input image's height.
  height?: number | null;
  // Base64 PNG to edit. Max 256px per side, both sides multiples of 4 (pad with transparent pixels, never rescale). PREFER image_url — MCP clients routinely truncate large inline base64.
  image_base64?: string | null;
  // Alternative to image_base64: an https (or data:) URL to the PNG to edit. PREFER THIS for anything but a tiny sprite. Give one, not both.
  image_url?: string | null;
  // Background handling. Default (unset) follows the input: a transparent input stays transparent, an opaque one stays opaque.
  no_background?: boolean | null;
  // Internal Game Builder project context; the finished image is linked after generation.
  project_id?: string | null;
  // Seed for reproducible generation.
  seed?: number | null;
  // Output width, a multiple of 4. Output AREA must be at most 256x256 (65,536px), so 128x512 is fine but 320x320 is not. Defaults to the input image's width. The model re-renders at this size — it does not rescale.
  width?: number | null;
}): Promise<CallToolResult>; };
```
