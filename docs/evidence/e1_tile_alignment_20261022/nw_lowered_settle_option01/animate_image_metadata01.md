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

Animate any image from a text description of the motion.

Works on a loose sprite — unlike animate_character / animate_object, which
need an id of something PixelLab generated.

get_image returns frame_count + 1 images: index 0 is your input frame
unchanged, then the generated ones. Play them in order.

Examples:
- animate_image(first_frame_base64=<png>, action="walking forward", frame_count=8)
- pin the ending: animate_image(first_frame_base64=<open>, last_frame_base64=<closed>,
                                action="chest lid closing", frame_count=6)

Limits: frame max 256x256, and width x height x frame_count <= 524288 — so a
256x256 frame allows 8 frames, a 64x64 frame allows all 16.

Cost scales with total pixels (a 64x64 8-frame animation is 1 generation, a
128x128 16-frame one is 4). Generation time: ~30-180 seconds (async).
Poll with get_image(job_id).

exec tool declaration:
```ts
declare const tools: { mcp__pixellab__animate_image(args: {
  // The motion (e.g. 'walking forward', 'flame flickering', 'chest opening'). Describe movement, not appearance.
  action: string;
  // Base64 PNG to animate — the first frame. Max 256x256. PREFER first_frame_url; MCP clients routinely truncate large inline base64.
  first_frame_base64?: string | null;
  // Alternative to first_frame_base64: an https (or data:) URL to the first frame PNG. PREFER THIS. Give one, not both.
  first_frame_url?: string | null;
  // Frames to generate — must be EVEN. 4 for idle loops, 8 for walk/run, 16 for complex actions. Large frames allow fewer frames.
  frame_count?: number;
  // Optional final frame, same size as the first, to pin where the motion ends (interpolation instead of open-ended animation).
  last_frame_base64?: string | null;
  // Alternative to last_frame_base64: an https (or data:) URL to the final frame PNG. Give one, not both.
  last_frame_url?: string | null;
  // Background handling. Default (unset) follows the first frame: a transparent sprite animates on transparency, an opaque image stays opaque.
  no_background?: boolean | null;
  // Internal Game Builder project context; the finished image is linked after generation.
  project_id?: string | null;
  // Seed for reproducible generation.
  seed?: number | null;
}): Promise<CallToolResult>; };
```
