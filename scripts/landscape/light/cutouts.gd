extends Resource
## Packed data prepared from the definitive sprite art; see the matching
## builder in docs/evidence/e8_festivais/paisagem/luz/siluetas.gd.
## A caster keeps the silhouette, sampled once every three source pixels.
## Panes keep their exact pixels and a crop transform into the full facade.
@export_storage var shapes:Texture2D
@export_storage var outlines:Dictionary[String,Rect2i]
@export_storage var glass:Texture2D
@export_storage var masks:Dictionary[String,Rect2i]
@export_storage var planes:Dictionary[String,Rect2]

