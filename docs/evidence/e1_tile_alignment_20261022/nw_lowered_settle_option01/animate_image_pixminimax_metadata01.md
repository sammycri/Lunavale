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

Animate with text (PixMiniMax): animate any image from a motion description.

Works on a loose sprite — unlike animate_character / animate_object, which
need an id of something PixelLab generated. Same inputs as animate_image;
frame counts are multiples of four, capped by the frame's longer side (see Limits).

get_image returns frame_count + 1 images: index 0 is your input frame
unchanged, then the generated ones. Play them in order.

Examples:
- animate_image_pixminimax(first_frame_url=<png>, description="walking forward", frame_count=8)
- pin the ending: animate_image_pixminimax(first_frame_base64=<open>,
    last_frame_base64=<closed>, description="chest lid closing", frame_count=4)
- short prompt, expanded for you: animate_image_pixminimax(first_frame_url=<png>,
    description="shooting a bow", direction="south", enhance_prompt=True)

Caption fields (subject_description, initial_pose, view, direction) left out
are read off the image by an AI model, which can decline some requests; the
job then fails asking you to send them yourself.

Beta, every plan.
Limits: frame max 256x256; 4 to 40 frames in multiples of 4 at any size.

Cost: priced by generation time, which follows the UPSCALED canvas the model
works on — x4 up to 64px, x2 up to 128px, x1 above (longer side). So 64, 128
and 256 all price identically, and each is the MOST expensive size in its
neighbourhood. At 64/128/256: 4-8 frames = 1 generation, 12-16 = 2, 20-24 = 3,
28 = 4, 32-36 = 5, 40 = 6.
Four pixels over the step is ~3x cheaper on a long clip: 40 frames costs 6 at
128x128 and 2 at 132x132 (likewise 64x64 -> 68x68). Splitting helps too — four
8-frame calls cost 4 where one 32-frame call costs 5.
Generation time: ~1-6 minutes (async). Poll with get_image(job_id).

Powered by MiniMax H3.

exec tool declaration:
```ts
declare const tools: { mcp__pixellab__animate_image_pixminimax(args: {
  // The motion (e.g. 'walking forward', 'flame flickering', 'chest opening'). Describe movement, not appearance.
  description: string;
  // Facing of the sprite (south = towards the camera), the model's facing caption field. Omit to have it read from the image.
  direction?: "south" | "north" | "east" | "west" | "south-east" | "south-west" | "north-east" | "north-west";
  // True rewrites a short description ('shooting a bow') as PixMiniMax's action caption before generating (+0.05 generations); the rewritten text is returned.
  enhance_prompt?: boolean;
  // Base64 PNG to animate — the first frame. Max 256x256. PREFER first_frame_url; MCP clients routinely truncate large inline base64.
  first_frame_base64?: string | null;
  // Alternative to first_frame_base64: an https (or data:) URL to the first frame PNG. PREFER THIS. Give one, not both.
  first_frame_url?: string | null;
  // Frames to generate, a multiple of 4 from 4 to 40 at any size up to 256x256. 4 for idle loops, 8 for walk/run, 16+ for complex actions.
  frame_count?: number;
  // The pose the first frame is in (e.g. 'standing upright with the sword lowered'). Omit to have it read from the image.
  initial_pose?: string | null;
  // Optional final frame, same size as the first, to pin where the motion ends.
  last_frame_base64?: string | null;
  // Alternative to last_frame_base64: an https (or data:) URL to the final frame PNG. Give one, not both.
  last_frame_url?: string | null;
  // True (default) returns the frames on transparency; an opaque input is cut out of its first frame before animating. False keeps an opaque backdrop.
  no_background?: boolean;
  // Internal Game Builder project context; the finished image is linked after generation.
  project_id?: string | null;
  // Seed for reproducible generation.
  seed?: number | null;
  // What the first frame shows, one noun phrase (e.g. 'a knight in silver plate armour'). Omit to have it read from the image.
  subject_description?: string | null;
  // Camera view of the sprite, the model's view caption field. Omit to have it read from the image.
  view?: "low top-down" | "high top-down" | "side";
}): Promise<CallToolResult>; };
```
