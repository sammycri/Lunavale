extends SceneTree
## S four-material source/gallery ONLY. No Main, damage, reward or publication.
const Source=preload("res://scripts/review/sword_s_material_source01.gd")
const FREEZE="res://docs/evidence/e1_sword_S_materials_20261031/source_freeze02.json"
var output := ""
var capture := false
var checks := 0
var failures: Array[String] = []
var source: RefCounted
var pins: Dictionary = {}
var before: Dictionary = {}
var rows: Array[Dictionary] = []
var PNG: Array[Dictionary] = []
var previews: Array[Texture2D] = []
var preview_images: Array[Image] = []
var focus_armed := false
var focus_lost := false
var readbacks: Array[Dictionary]=[]
var color_audits: Array[Dictionary]=[]
class Actor extends Node2D:
    var source: RefCounted
    var pose: Dictionary = {}
    var rendered: bool=false
    func _draw() -> void:
        draw_rect(Rect2(0,0,96,112),Color("1c2e2a"))
        rendered=source.draw_pose(self,pose)
class Board extends Node2D:
    var previews: Array[Texture2D] = []
    var page := 0
    func _draw() -> void:
        draw_rect(Rect2(0,0,1280,960),Color("1c2e2a"))
        draw_string(ThemeDB.fallback_font,Vector2(12,24),"S sword / own four-material source / no Main or publication",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
        for index: int in range(12):
            var key: int=page*3+index/4
            var tier: int=index%4
            var x: int=tier*320
            var y: int=50+(index/4)*300
            draw_string(ThemeDB.fallback_font,Vector2(x+6,y+22),"K%d / %s / %dms"%[key,Source.TIERS[tier],Source.START_MS[key]],HORIZONTAL_ALIGNMENT_LEFT,308,16,Color("eddfbe"))
            draw_texture_rect(previews[key*4+tier],Rect2(x,y+52,96,112),false)
            draw_texture_rect(previews[key*4+tier],Rect2(x+112,y+42,192,224),false)
            draw_string(ThemeDB.fallback_font,Vector2(x+6,y+290),"Native47 / literal nearest2x",HORIZONTAL_ALIGNMENT_LEFT,308,13,Color("b2c1b7"))
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
    checks+=1
    if not ok:failures.append(label);push_error(label)
func hashes() -> Dictionary:
    var result: Dictionary={}
    for path: String in pins:result[path]=FileAccess.get_sha256(path)
    result[FREEZE]=FileAccess.get_sha256(FREEZE)
    return result
func remap_paths(value: Variant,mapping: Dictionary) -> Variant:
    if value is Dictionary:
        var result: Dictionary={}
        for key: Variant in value:result[key]=remap_paths(value[key],mapping)
        return result
    if value is Array:
        var result: Array=[]
        for member: Variant in value:result.append(remap_paths(member,mapping))
        return result
    if value is String:return mapping.get(value,value)
    return value
func focus_out() -> void:
    if not focus_armed:return
    focus_lost=true
    var file:=FileAccess.open(output+"/focus_abort01.json",FileAccess.WRITE)
    if file!=null:file.store_string(JSON.stringify({"reason":"Actual source-gallery focus loss, no reset/reacquire","readbacks":readbacks},"\t"));file.close()
    quit(2)
func run() -> void:
    for arg: String in OS.get_cmdline_user_args():
        if arg=="--capture" and not capture:capture=true
        elif arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
        else:quit(2);return
    if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):quit(2);return
    if capture and DisplayServer.get_name()=="headless":quit(2);return
    if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
    var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
    if not freeze is Dictionary or not freeze.get("pins") is Dictionary:quit(2);return
    pins=freeze.pins;before=hashes()
    for path: String in pins:check(before[path]==pins[path],"Source pin "+path)
    source=Source.new()
    check(source.valid and source.material_valid,"Source base/material loader valid: "+source.error)
    if not failures.is_empty():finish();return
    check(source.loads==1 and source.base.loads==1 and source.material_loads==1 and source.textures.size()==46,"One base/still/material load,46 strong textures with31 base shared")
    var resource_ids: Dictionary={}
    for path: String in source.textures:resource_ids[path]=source.textures[path].get_instance_id()
    for feet: Vector2 in [Vector2(48,80),Vector2(215.125,330.375),Vector2(100.75,462.125)]:
        for key: int in range(9):
            var original: Dictionary=source.prepare_key(key,feet)
            for tier: int in range(4):
                var prepared: Dictionary=source.prepare_key_tier(key,feet,tier)
                check(prepared.get("valid",false),"Native own S material prepare "+str([feet,key,tier]))
                check(remap_paths(prepared,_mapping(key,tier))==original,"Only equipment path differs; full body/rig/F32 transform exact "+str([key,tier]))
                rows.append({"key":key,"tier":tier,"feet":feet,"valid":prepared.get("valid",false),"geometry_body_clock_literal":true})
    for elapsed: float in [0.0,.119999,.12,.120001,.214999,.215,.279999,.28,.329999,.33,.34]:
        var original: Dictionary=source.prepare(elapsed,Vector2(48,80))
        for tier: int in range(4):
            var prepared: Dictionary=source.prepare_tier(elapsed,Vector2(48,80),tier)
            check(prepared.get("valid",false) and remap_paths(prepared,_mapping(int(prepared.frame),tier))==original,"Inherited source clock/full pose exact, only texturepath changes")
    for tier: Variant in [-1,4,.5,true]:check(not source.prepare_key_tier(0,Vector2.ZERO,tier).valid,"Unapproved tier selector refused")
    for key: Variant in [-1,9,.5,true]:check(not source.prepare_key_tier(key,Vector2.ZERO,0).valid,"Unapproved source key selector refused")
    check(not source.prepare_key_tier(4,Vector2.INF,0).valid and not source.prepare_key_tier(4,Vector2.ZERO,0,0).valid and not source.prepare_tier(NAN,Vector2.ZERO,0).valid,"Invalid feet/density/clock preserve base refusal")
    _audit_materials()
    for path: String in resource_ids:check(source.textures[path].get_instance_id()==resource_ids[path],"Finite strong resource identity stable "+path)
    check(source.material_loads==1 and source.loads==1 and source.textures.size()==46,"No per-prepare IO/cache growth")
    if capture and failures.is_empty():await capture_source()
    finish()
func _mapping(key: int,tier: int) -> Dictionary:
    var mapping: Dictionary={}
    if tier>0:
        var view: String=Source.KEY_VIEWS[key]
        mapping[str(source.material_data.gear_paths[Source.TIERS[tier]][view])]=str(source.material_data.starter_paths[view])
    return mapping
func _audit_materials() -> void:
    for tier: String in ["copper","iron","lunar"]:
        var colors: Dictionary={}
        for name: String in source.material_data.base_palette:
            var old_hex: String=str(source.material_data.base_palette[name]).trim_prefix("#")
            var updated_hex: String=str(source.material_data.styles[tier].get(name,source.material_data.base_palette[name])).trim_prefix("#")
            colors[old_hex]=updated_hex
        for view: String in Source.VIEWS:
            var old_path: String=source.material_data.starter_paths[view];var path: String=source.material_data.gear_paths[tier][view]
            var old: Image=source.texture(old_path).get_image();old.convert(Image.FORMAT_RGBA8)
            var updated: Image=source.material_images[path];var alpha_ok: bool=true;var colors_ok: bool=true;var changed: int=0
            for y: int in range(40):
                for x: int in range(40):
                    var a: Color=old.get_pixel(x,y);var b: Color=updated.get_pixel(x,y)
                    alpha_ok=alpha_ok and a.a==b.a
                    var expected: String=str(colors.get(a.to_html(true),a.to_html(true)))
                    if a.a>0:colors_ok=colors_ok and b.to_html(true)==expected
                    if a.a>0 and a!=b:changed+=1
            check(alpha_ok and colors_ok and changed>0,"One batch material artifact exact official palette/alpha "+tier+":"+view)
            color_audits.append({"tier":tier,"view":view,"alpha_exact":alpha_ok,"official_opaque_palette_exact":colors_ok,"changed_opaque_RGBA_pixels":changed,"transparent_RGB_is_importer_data_not_art_authority":true,"geometry_or_body_changed":false})
func capture_source() -> void:
    root.size=Vector2i(1280,960);root.content_scale_size=Vector2i(1280,960);root.title="Lunavale - S sword material source DEBUG"
    root.focus_exited.connect(focus_out)
    var stable:=0
    for tick: int in range(120):
        if tick%30==0:DisplayServer.window_move_to_foreground();root.grab_focus()
        await process_frame
        stable=stable+1 if DisplayServer.window_is_focused() else 0
        if stable>=8:break
    check(stable>=8,"Stable source-gallery focus")
    if stable<8:return
    focus_armed=true
    for key: int in range(9):
        for tier: int in range(4):
            var viewport:=SubViewport.new();viewport.size=Vector2i(96,112);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
            var actor:=Actor.new();actor.source=source;actor.pose=source.prepare_key_tier(key,Vector2(48,80),tier);actor.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;viewport.add_child(actor);root.add_child(viewport)
            for tick: int in range(3):await process_frame
            await RenderingServer.frame_post_draw
            var image: Image=viewport.get_texture().get_image();image.convert(Image.FORMAT_RGBA8)
            var focused: bool=not focus_lost and DisplayServer.window_is_focused()
            var foreground: int=0;var bg: Color=image.get_pixel(0,0)
            for y: int in range(image.get_height()):
                for x: int in range(image.get_width()):
                    if image.get_pixel(x,y)!=bg:foreground+=1
            check(actor.rendered and focused and foreground>100,"Actual nonempty material/body commands drawn with focused readback")
            readbacks.append({"key":key,"tier":tier,"rendered":actor.rendered,"focused":focused,"foreground_pixels":foreground,"canvas":[96,112]})
            var path: String=output+"/K%d_%s_native47.png"%[key,Source.TIERS[tier]]
            check(image.get_size()==Vector2i(96,112) and image.save_png(path)==OK,"Native source image "+path)
            PNG.append({"path":path,"sha256":FileAccess.get_sha256(path)});preview_images.append(image);previews.append(ImageTexture.create_from_image(image));viewport.queue_free();await process_frame
    for page_index: int in range(3):
        var board:=Board.new();board.page=page_index;board.previews=previews;board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;root.add_child(board)
        for tick: int in range(3):await process_frame
        await RenderingServer.frame_post_draw
        var image: Image=root.get_texture().get_image();image.convert(Image.FORMAT_RGBA8)
        check(not focus_lost and DisplayServer.window_is_focused(),"Focused complete material board")
        check(image.get_size()==Vector2i(1280,960),"Full material board bounds")
        for index: int in range(12):
            var key: int=page_index*3+index/4;var tier: int=index%4;var x: int=tier*320;var y: int=50+(index/4)*300
            var original: Image=preview_images[key*4+tier]
            check(image.get_region(Rect2i(x,y+52,96,112)).get_data()==original.get_data(),"Literal native1x board pair")
            var scaled: Image=original.duplicate();scaled.resize(192,224,Image.INTERPOLATE_NEAREST)
            check(image.get_region(Rect2i(x+112,y+42,192,224)).get_data()==scaled.get_data(),"Literal nearest2x board pair")
        var path: String=output+"/page_%d_four_materials.png"%(page_index+1)
        check(image.save_png(path)==OK,"Save complete material board");PNG.append({"path":path,"sha256":FileAccess.get_sha256(path)});board.queue_free();await process_frame
    check(not focus_lost and DisplayServer.window_is_focused(),"All readbacks focused")
    focus_armed=false
func finish() -> void:
    var after:=hashes()
    check(after==before,"All source bytes unchanged")
    var report: Dictionary={"schema":"lv_sword_S_four_material_source_gallery01","checks":checks,"failures":failures,"rows":rows,"color_audits":color_audits,"readbacks":readbacks,"PNG":PNG,"capture":capture,"focus_lost":focus_lost,"before":before,"after":after,"scope":"S source body/clock/grips literal across4materials. Gallery sampling not Main fluency/damage/AI/normal certification.","Main_executed":false,"normal_publication":false,"E1_complete":false}
    var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
    print(JSON.stringify({"checks":checks,"failures":failures.size(),"prepares":rows.size(),"PNGs":PNG.size()}));quit(0 if failures.is_empty() else 1)
