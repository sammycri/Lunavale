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

Animate with skeleton v3 (beta): animate a sprite along a skeleton you pose, one per frame.

Every frame is drawn from the one reference image, so the character keeps its
identity while the pose is exactly what you send. Use this when you hold a rig
or can derive skeletons; for a stored PixelLab character, animate_character
with a template animation is far less work.
Nothing returns a template clip's keypoints to an API caller, so there is no
library of walk cycles to fetch: derive them from your sprite with `POST
/v2/estimate-skeleton`, bring your own rig (COCO-18 maps straight across, see
`keypoints`), or use animate_character(mode="skeleton-v3"), which poses a
template clip onto a stored character and needs no keypoints at all.

get_image returns exactly len(keypoints) images — the reference frame is not
echoed back. Play them in order.

Limits: sprite max {MAX_DIMENSION}x{MAX_DIMENSION}; {MIN_FRAMES} to {MAX_FRAMES}
frames, each skeleton holding all 18 humanoid joints.

Cost: priced by generation time, which barely moves with length, so every
legal frame count falls in one of three steps — 3 frames = 2 generations,
4 to 14 = 3, 15 = 4.
Generation time: ~3-6 minutes (async). Poll with get_image(job_id).

exec tool declaration:
```ts
declare const tools: { mcp__pixellab__animate_with_skeleton_v3(args: {
  // The motion's short label: 'walk', 'run', 'attack'.
  action: string;
  // What the character LOOKS like, as a noun phrase: 'blonde vampire with a red cape'. Colours, clothing, held items — not the motion, which the skeletons carry.
  description: string;
  // Facing of the sprite (south = towards the camera).
  direction: "south" | "north" | "east" | "west" | "south-east" | "south-west" | "north-east" | "north-west";
  // Base64 PNG of the sprite to animate. Max 256x256. PREFER first_frame_url; MCP clients routinely truncate large inline base64.
  first_frame_base64?: string | null;
  // The skeleton of the pose first_frame is already IN, same 18 joints and labels as `keypoints`. The model redraws that frame first and learns the background key and the colours from the redraw, so a skeleton that does not match the image quietly costs transparency and colour accuracy. This frame is not returned.
  first_frame_keypoints: Array<unknown>;
  // Alternative to first_frame_base64: an https (or data:) URL to the sprite PNG. PREFER THIS. Give one, not both.
  first_frame_url?: string | null;
  // The motion: one skeleton per frame you get back, 3-15 frames. Each is a list of all 18 joints, {"label": "RIGHT KNEE", "x": 0.52, "y": 0.71, "z_index": 9}, with x/y as fractions 0-1 of the image. The 18 labels, exactly (every one required once per frame, order does not matter): NOSE, NECK, RIGHT SHOULDER, RIGHT ELBOW, RIGHT ARM, LEFT SHOULDER, LEFT ELBOW, LEFT ARM, RIGHT HIP, RIGHT KNEE, RIGHT LEG, LEFT HIP, LEFT KNEE, LEFT LEG, RIGHT EYE, LEFT EYE, RIGHT EAR, LEFT EAR. That set and order are OpenPose COCO-18, so `ARM` is the WRIST and `LEG` is the ANKLE (shoulder -> elbow -> ARM, hip -> knee -> LEG) and a COCO-18 pose from an external tool maps across 1:1. LEFT/RIGHT are the character's own sides, not the viewer's: facing `east` the RIGHT limbs are the near ones, mirrored for `west`, near-equal for `south`/`north`. `z_index` is a draw order — any int, default 0; no template prescribes values for it, it is yours. `depth` is optional (0-255, ~128 = the body's centre, higher = nearer the camera); left out, it is taken from the template body for this direction — which is the easier path, since that is where near/far already comes from (a mannequin at side/east runs RIGHT ARM 156 against LEFT ARM 100).
  keypoints: Array<unknown>;
  // True (default) returns the frames on transparency.
  no_background?: boolean;
  // Internal Game Builder project context; the finished image is linked after generation.
  project_id?: string | null;
  // Seed for reproducible generation.
  seed?: number | null;
  // The body a joint's missing `depth` is taken from. A quadruped posed with mannequin depth comes out flat.
  template_id?: "mannequin" | "bear" | "cat" | "dog" | "horse" | "lion";
  // Camera angle the sprite is drawn at. Must match the sprite, or the motion is posed for a different camera.
  view?: "low top-down" | "high top-down" | "side";
}): Promise<CallToolResult>; };
```
