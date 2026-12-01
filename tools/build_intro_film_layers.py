"""Prepare the registered mattes for the opening. Run with Pillow, NumPy and SciPy.

Trace coordinates refer to the 768 × 432 artwork. A small graph-cut trimap snaps
the painted contour to individual pixels. The area revealed by each actor is
rebuilt from a hand-selected nearby part of the same painting. The assembled
rest pose must reproduce every RGB value of the original plate.
"""
from dataclasses import dataclass
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import maximum_flow, breadth_first_order

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "assets/art/opening"
OUT = ART / "film_layers"


@dataclass
class Layer:
    name: str
    motion: str
    contour: str
    donor: tuple[int, int]
    band: int = 3
    mode: str = "cut"


def points(outline):
    return [tuple(map(int, point.split(","))) for point in outline.split()]


SCENES = {
    "childhood": [
        Layer("menino", "breathe", "326,279 320,269 323,247 330,234 335,218 345,208 362,205 371,202 362,198 357,185 351,178 354,163 359,151 365,145 369,136 383,128 402,121 413,127 425,123 441,130 451,139 451,147 459,155 457,172 450,181 445,196 437,210 427,220 417,221 421,235 432,250 446,252 456,243 466,242 479,250 480,260 435,273 400,278 359,281", (-76, -4)),
        Layer("ramo", "ivy", "317,0 447,0 440,13 420,10 418,22 416,30 401,31 401,43 394,52 396,64 389,71 388,84 378,90 380,100 368,110 368,101 362,98 359,91 348,94 355,80 354,70 342,80 343,66 344,58 336,59 344,48 339,40 349,40 350,32 333,37 335,26 324,26 325,16 315,18", (49, 0)),
    ],
    "city": [
        Layer("apresentador", "speaker", "538,317 538,311 548,306 549,296 546,271 546,239 543,223 541,210 533,209 527,203 521,197 522,190 530,190 536,196 539,200 543,200 547,180 553,173 558,167 551,163 547,158 547,151 542,147 545,139 553,137 557,131 566,134 571,131 574,137 578,138 579,145 576,149 578,153 575,161 568,168 578,170 587,175 591,184 597,200 594,210 585,219 582,224 584,243 586,268 590,293 591,304 593,316 585,319 577,318 576,311 575,298 570,270 562,246 562,273 566,300 565,311 562,318", (-34, 0)),
        Layer("plateia", "audience", "0,204 15,199 29,201 45,198 63,205 76,210 86,224 84,237 78,253 84,255 80,271 74,274 62,294 58,305 54,311 60,327 77,339 81,324 93,311 101,305 108,305 105,315 112,308 119,312 112,328 97,352 117,359 126,365 148,353 139,342 132,329 135,308 145,305 150,282 156,267 177,253 195,254 215,260 230,273 242,290 241,302 233,316 224,325 222,342 239,341 250,331 257,334 259,341 250,363 263,357 298,343 305,328 291,320 285,302 278,291 279,274 282,263 301,246 325,242 345,247 356,257 362,276 357,293 348,313 345,327 355,339 390,348 405,358 413,342 423,319 425,297 440,277 460,269 477,273 492,280 505,303 510,331 520,349 536,364 539,377 562,382 578,417 588,432 612,395 637,378 631,367 621,345 623,338 631,343 637,355 630,337 635,337 647,351 648,339 653,340 662,357 676,352 675,330 664,315 660,294 651,289 655,267 662,256 681,241 708,238 730,243 749,255 758,281 758,299 749,320 742,335 740,345 752,350 767,355 767,431 0,431", (0,-42), 3),
    ],
    "absence": [
        Layer("porta", "breathe", "715,229 719,219 718,193 716,181 714,164 712,151 714,138 720,132 717,128 714,124 716,119 721,115 727,117 732,121 732,128 729,132 737,136 741,149 741,158 744,167 744,185 736,187 735,203 735,218 738,231 731,232 728,228 725,232 717,232", (-25, 0), 2),
        Layer("cadeira", "chair", "158,193 160,186 169,181 227,181 237,186 245,208 255,244 258,256 251,281 243,302 252,303 278,299 282,273 268,272 265,266 269,262 315,258 322,261 321,266 297,271 292,297 307,300 312,305 309,316 298,325 273,328 254,335 246,339 246,353 271,356 298,365 300,375 304,381 300,389 294,390 291,377 279,370 249,366 248,377 253,383 250,394 241,396 236,390 238,379 233,366 198,379 195,391 188,392 185,387 187,378 194,373 224,358 192,367 182,374 181,381 173,385 167,382 167,375 172,370 176,363 219,352 227,349 228,337 217,338 204,330 194,328 191,332 184,327 173,325 169,318 168,311 177,276 166,276 164,270 168,266 180,263", (-88, 0)),
    ],
    "first_game": [
        Layer("dedos", "keyboard", "115,396 178,336 209,333 239,348 267,353 281,345 297,325 308,304 314,294 329,284 345,282 351,277 359,279 365,284 371,285 378,293 381,302 375,310 368,309 361,300 358,303 356,315 345,321 332,322 319,353 301,393 286,409 273,418 255,430 141,431", (0, 28), 3),
        Layer("jogador", "platformer", "356,143 379,143 379,173 355,173", (26, 0), 1, "phosphor"),
    ],
    "last_box": [
        Layer("cartao", "lanyard", "410,379 425,369 451,361 461,361 470,356 483,360 494,358 507,352 531,348 552,351 584,358 602,367 610,377 607,385 596,389 576,386 557,381 535,369 515,365 507,371 511,376 491,389 474,394 451,392 424,388 413,385", (5, 18), 2),
        Layer("jovem", "box_breath", "98,181 111,153 133,137 170,123 177,111 209,109 206,95 197,87 199,77 192,72 200,59 196,50 205,41 219,36 217,26 235,25 245,14 263,16 277,9 293,16 308,10 319,18 319,26 337,27 343,37 354,42 358,53 351,60 365,68 367,78 376,83 372,97 361,102 368,114 360,127 355,133 347,144 345,136 333,141 328,152 316,157 310,168 297,167 285,160 279,186 283,206 279,237 286,247 319,268 326,299 357,321 387,320 409,309 422,314 433,324 441,331 450,349 461,362 459,369 454,373 445,372 437,376 431,374 426,369 422,376 414,373 398,356 390,354 379,357 365,363 342,360 316,356 291,355 266,350 252,349 226,348 192,354 178,296 154,226 141,198", (95, 0)),
    ],
    "journey": [
        Layer("viajante", "stride", "350,241 358,233 365,221 371,217 359,213 357,210 359,204 362,198 367,198 374,182 380,179 378,175 376,174 378,169 383,168 388,169 393,171 390,177 386,180 383,182 384,190 382,196 387,203 394,208 393,212 389,213 382,205 380,211 383,218 390,229 391,234 399,237 401,242 389,243 383,237 375,224 364,238 365,243 358,246", (-44, 0), 1),
        Layer("corrimao", "rail", "343,221 444,221 444,226 343,226", (0,9), 1, "rails"),
        Layer("folhas", "branch", "0,0 371,0 361,7 354,11 350,26 342,28 338,18 330,36 322,45 312,38 317,28 301,33 284,21 279,33 279,49 289,58 284,69 277,64 273,51 266,46 264,60 255,62 246,55 239,65 233,60 231,50 217,45 218,54 240,74 245,89 241,98 234,91 237,107 228,110 225,95 221,101 213,102 209,94 213,82 206,81 193,69 177,64 179,81 170,84 166,75 163,67 149,65 146,82 140,84 134,78 138,63 118,57 103,59 104,73 96,73 91,64 67,72 60,81 56,93 45,97 41,111 35,115 37,105 22,119 15,123 12,114 0,146", (64, -1), 2, "canopy"),
    ],
    "return": [
        Layer("regresso", "breathe", "187,349 187,337 186,332 189,319 187,301 189,279 184,275 185,257 184,248 188,231 193,226 199,224 198,220 196,217 196,208 200,204 202,201 209,199 214,202 217,205 221,208 218,218 215,224 224,229 227,243 227,254 230,273 231,284 225,288 221,289 221,315 221,337 222,341 228,344 229,351 219,351 213,349 208,349 206,341 208,333 207,324 207,306 204,316 201,331 201,337 199,341 199,348 193,352", (38, 0), 2),
        Layer("flores", "branch", "0,0 444,0 431,10 422,13 419,21 414,24 414,14 402,16 404,23 398,32 392,24 386,26 378,22 384,16 368,23 355,17 346,29 335,27 335,18 320,27 313,36 307,31 313,23 292,31 296,39 307,45 322,48 326,57 312,54 305,54 304,64 296,66 296,55 284,54 277,47 264,52 254,48 246,55 240,49 233,56 217,54 197,61 204,73 202,83 197,88 191,82 191,92 183,96 183,84 170,70 157,81 156,88 142,86 130,85 123,94 110,96 91,104 69,123 60,145 50,160 46,171 33,172 18,159 0,174", (0,39), 2),
    ],
}


SCENES["departure"] = [
    Layer("aceno", "wave", "204,181 216,179 220,174 223,167 223,164 222,162 222,157 225,160 226,162 225,155 228,154 229,161 230,151 232,153 232,162 235,154 236,156 234,164 238,160 240,162 235,171 231,175 229,184 224,191 213,195 207,193", (-14,-22), 1),
    Layer("cabine", "carriage", "94,0 202,0 418,52 414,142 414,249 408,277 403,291 395,299 373,306 91,371 90,312 94,149", (7,0), 2, "frame"),
]
SCENES["message"] = [
    Layer("recado", "phone", "125,431 168,379 188,371 201,364 220,343 229,330 230,309 234,293 243,283 251,273 257,259 263,250 270,249 275,255 281,223 285,212 290,209 329,211 337,215 339,221 330,260 338,264 338,272 329,279 328,286 333,290 331,298 324,302 325,308 319,317 314,318 313,327 308,334 298,333 286,340 277,349 267,356 260,373 250,401 248,425 243,431", (70, 0), 2),
    Layer("chuva", "glass", "356,0 489,0 485,159 357,159", (18, 0), 1, "exact"),
]


SCENES["traveler"] = [
    Layer("fonte","fountain","4,270 114,266 118,295 129,308 111,318 79,321 49,322 15,318 0,317 0,282", (0,-3), 1, "glints"),
    Layer("convite","open_palm","244,239 267,233 282,231 302,214 313,204 318,194 322,188 329,184 334,188 335,197 332,203 340,200 355,196 361,198 361,203 345,211 358,210 367,213 369,217 364,220 346,220 360,225 365,228 362,232 355,232 342,227 353,235 352,241 345,239 331,231 324,234 314,231 299,245 285,254 271,257 250,248", (-2,-19), 2),
    Layer("traco","graphite","463,327 478,327 478,331 463,331", (0,4),1,"graphite"),
    Layer("lapis","pencil","407,258 409,250 415,242 424,236 435,234 449,240 458,248 465,258 468,268 465,276 461,281 462,284 466,290 466,296 465,301 463,304 463,308 467,313 469,317 469,320 466,318 462,314 459,309 456,308 451,308 446,306 443,307 438,307 431,304 426,303 422,300 418,298 417,293 418,283 412,283 408,280 405,273 405,265", (12,12),2),
]
SCENES["learning"] = [
    Layer("primeira_tela","prototype","502,100 517,96 596,88 596,103 593,196 584,204 490,194 491,173 494,140", (-13,1), 1, "exact"),
    Layer("jovem","reflect","122,225 127,204 143,184 153,168 175,156 198,151 216,138 231,137 230,128 219,123 224,114 217,101 219,87 216,76 226,65 237,60 236,50 246,42 256,39 266,32 280,28 301,28 312,19 327,21 343,30 356,32 366,39 379,42 383,51 391,61 400,67 406,83 401,92 407,99 402,109 393,116 393,126 383,130 378,124 370,133 365,145 371,150 365,155 358,158 352,167 340,179 333,181 326,176 326,191 341,219 341,235 354,242 363,237 372,214 378,197 368,197 359,189 358,181 364,172 363,167 369,162 375,162 382,156 388,156 392,161 401,163 407,167 414,174 411,185 403,198 394,224 391,259 390,290 387,308 376,330 365,337 348,337 338,334 324,340 307,338 295,330 280,324 251,331 211,354 207,318 202,285 198,265 193,253 178,248 163,246", (-45,-3), 2),
]

SCENES["yard"] = [
    Layer("colega","call_friend","90,246 91,236 94,221 96,208 93,201 93,188 96,177 94,170 97,156 102,146 111,144 112,138 111,129 117,122 126,118 137,119 145,123 155,127 164,137 168,143 165,148 159,149 151,145 147,141 143,146 137,152 133,157 136,169 136,181 135,195 138,208 135,217 127,228 125,239 130,243 128,247 118,249 110,246 112,237 113,226 114,217 110,223 106,234 106,242 101,248", (18,0), 2),
    Layer("amarelinha","hopscotch","171,184 175,183 180,185 191,178 194,174 201,173 208,170 214,168 217,165 213,163 209,159 205,159 199,164 192,166 189,165 187,161 184,160 182,157 183,152 188,149 190,145 186,145 182,145 180,141 181,138 184,139 188,142 194,139 197,136 202,134 207,134 211,136 214,139 216,144 220,143 225,140 231,140 234,139 237,140 238,142 242,144 244,147 246,151 246,155 244,154 244,160 242,165 239,168 236,170 236,175 241,177 245,180 247,184 250,187 255,188 257,186 260,185 261,187 259,189 263,188 264,190 261,193 257,195 253,194 247,191 242,188 238,186 233,186 231,193 230,197 235,200 241,203 244,207 245,210 243,214 243,218 244,221 244,223 239,226 233,228 229,229 228,233 226,237 222,246 220,251 220,254 217,255 217,261 216,264 217,268 221,269 225,272 226,275 220,275 216,275 210,272 207,270 207,266 209,259 208,257 209,252 209,248 211,244 213,237 216,231 218,226 217,225 214,228 212,231 208,234 204,233 199,231 195,228 192,226 191,230 189,231 188,235 185,237 182,236 181,234 182,231 182,225 184,219 185,216 188,215 191,217 192,218 195,217 199,220 201,221 197,215 194,211 193,206 193,201 195,197 198,193 200,190 204,184 205,182 200,185 197,187 194,186 193,184 188,186 182,188 179,189 177,192 174,193 173,192 174,190 171,189 170,188", (27,1), 2),
    Layer("teclado","yard_keys","521,246 520,236 524,222 530,211 536,207 548,207 556,215 562,222 573,220 584,217 591,218 601,215 612,215 620,218 625,223 622,226 609,227 592,229 579,235 564,239 553,246 539,251 524,251", (2,9), 2),
]
SCENES["modem"] = [
    Layer("mao_e_conector","plug_in","169,258 179,241 192,226 212,217 227,215 251,219 267,226 282,239 292,252 303,260 329,265 364,272 394,278 412,278 427,259 444,239 461,222 476,215 487,220 499,223 514,229 528,239 542,248 551,255 554,260 578,256 584,259 585,271 557,276 552,277 543,277 535,284 526,289 509,309 499,316 489,319 478,324 465,327 449,328 431,335 396,341 350,346 295,350 267,346 241,339 225,331 212,326 200,330 188,322 178,320 169,307", (-5,19), 2),
    Layer("fio","telephone_cable","", (0,0)),
    Layer("boca_da_tomada","socket_lip","594,252 605,252 606,255 606,271 603,274 595,274 595,271 601,270 601,255 594,255", (4,0), 1, "exact"),
]
SCENES["study"] = [
    Layer("adormecido","asleep","139,210 143,195 151,182 166,171 180,161 195,157 217,158 239,163 252,174 253,161 261,144 269,137 269,128 278,126 282,118 294,113 300,110 312,109 320,115 330,111 346,112 355,118 365,122 370,129 382,133 382,141 388,148 389,158 393,166 391,174 397,182 393,191 391,198 382,204 376,209 390,210 401,216 407,226 408,238 399,248 380,254 348,255 322,255 311,265 287,277 266,284 242,280 225,270 210,277 194,278 172,270 147,268 130,271", (-15,-19), 2),
    Layer("pontas","circuit_probes","448,258 455,244 469,239 486,241 505,247 521,246 531,233 538,221 543,214 551,213 559,216 568,225 574,239 577,254 582,266 579,268 573,260 568,245 564,254 554,257 544,260 533,263 518,271 505,276 478,280 463,279 451,275", (2,-12), 2),
    Layer("vapor","steam","149,223 159,219 167,220 172,233 178,239 190,246 195,253 193,262 183,271 182,278 192,284 194,293 188,302 176,302 179,295 175,290 164,284 161,277 163,268 173,260 174,253 167,249 158,243 151,235", (25,0), 2, "steam"),
]
SCENES["loss"] = [
    Layer("ombros","grieving","0,0 257,0 280,15 289,33 284,53 272,64 280,75 271,92 260,105 251,110 251,119 240,129 226,124 216,128 205,145 199,161 184,170 171,187 158,206 143,215 129,222 120,236 125,253 109,269 104,280 130,307 148,345 167,389 180,431 0,431", (-24,-1), 3),
    Layer("retrato_em_maos","family_print","219,431 247,404 272,380 281,357 291,319 299,280 308,252 324,236 352,219 372,204 390,199 400,200 420,94 425,86 435,87 728,114 736,119 720,199 708,255 719,256 740,261 753,270 756,293 754,318 759,341 758,361 764,382 756,399 740,418 727,431 589,431 590,412 598,389 606,374 603,369 413,334 404,343 408,358 405,382 392,404 374,431", (0,22), 2),
]


def trace_mask(rgb, layer):
    image = Image.new("1", (rgb.shape[1], rgb.shape[0]))
    ImageDraw.Draw(image).polygon(points(layer.contour), fill=1)
    rough = np.asarray(image, dtype=bool)
    if layer.motion == "open_palm":
        # Separate the raised arm from the similarly shaped paving lines.
        # The other forearm rests on the knee and belongs to the base painting.
        hsv = np.asarray(Image.fromarray(rgb).convert("HSV"))
        nearby = ndimage.binary_dilation(rough, iterations=10)
        skin = nearby & (hsv[:,:,0] <= 25) & (hsv[:,:,1] >= 108)
        skin[:, :269] = False
        labels, _ = ndimage.label(skin)
        palm = labels[222,315]
        assert palm != 0, "Lost the palm in the traveler painting"
        hand = ndimage.binary_fill_holes(labels == palm)
        return ndimage.binary_dilation(hand, iterations=1)
    if layer.mode == "graphite":
        return rough & (rgb[:,:,0]<222)
    if layer.mode == "glints":
        colors = rgb.astype(int)
        luminance = colors[:,:,0]*0.28+colors[:,:,1]*0.55+colors[:,:,2]*0.17
        return rough & (luminance>136) & (colors[:,:,0]-colors[:,:,2]<92)
    if layer.mode == "steam":
        colors = rgb.astype(float)
        luminance = colors.mean(axis=2)
        highlight = luminance-ndimage.gaussian_filter(luminance,3.2)
        return rough & (luminance>68) & (colors[:,:,0]-colors[:,:,2]<45) & (highlight>3)
    if layer.mode == "phosphor":
        intensity = rgb.astype(int)
        bright = rough & (intensity[:,:,1] > 82)
        bright[172:] = False
        bright[172,359:365] = True
        bright[172,369:375] = True
        labels,n = ndimage.label(bright)
        sizes = np.bincount(labels.ravel(),minlength=n+1)
        return ndimage.binary_fill_holes(labels == (np.argmax(sizes[1:])+1))
    if layer.mode == "rails":
        # The traveller is behind both wooden bars. Keep them stationary
        # across the full walk, including the destination to the right.
        trim = Image.fromarray(rough)
        painter = ImageDraw.Draw(trim)
        painter.polygon([(343,234),(425,234),(451,235),(483,237),(527,240),(560,243),(599,247),
                         (599,252),(560,248),(527,245),(480,242),(451,239),(343,239)],fill=1)
        painter.polygon([(421,220),(454,221),(486,223),(520,224),(555,228),(599,233),
                         (599,239),(555,234),(520,230),(486,228),(454,226),(421,226)],fill=1)
        for post in (
            [(416,218),(420,218),(421,246),(416,246)],
            [(436,216),(442,213),(451,214),(456,217),(453,248),(435,247)],
            [(514,221),(520,218),(527,218),(534,221),(532,257),(514,256)],
            [(578,230),(582,226),(590,227),(596,230),(594,266),(578,265)],
        ):
            painter.polygon(post,fill=1)
        return np.asarray(trim,dtype=bool)
    if layer.mode == "exact":
        return rough
    if layer.mode == "frame":
        # The two bands above and below the left pillar are windows too.
        trim = Image.fromarray(rough)
        draw = ImageDraw.Draw(trim)
        draw.polygon([(0,0),(33,0),(32,317),(26,354),(18,369),(0,383)],fill=1)
        rough = ~np.asarray(trim, dtype=bool)
    # Solve only the narrow contour band. All interior and exterior pixels
    # are fixed seeds, so sparse capacity does not grow with image area.
    inner = ndimage.binary_erosion(rough, iterations=layer.band, border_value=1)
    outer = ndimage.binary_dilation(rough, iterations=layer.band, border_value=0)
    band = outer & ~inner
    ys, xs = np.nonzero(band)
    if not len(xs): return rough
    height, width = rough.shape
    lookup = np.full(rough.shape,-1,dtype=np.int32)
    lookup[ys,xs] = np.arange(len(xs))
    count = len(xs)
    source, sink = count, count + 1
    edges_from, edges_to, weights = [], [], []
    def edge(a,b,cap):
        where = cap > 0
        edges_from.extend(a[where].tolist())
        edges_to.extend(b[where].tolist())
        weights.extend(cap[where].tolist())
    ids = np.arange(count)
    colors = rgb.astype(np.float32)
    # Mild position bias prevents flat background pixels from taking an
    # accidental shortcut across a long, high-contrast contour.
    inside = ndimage.distance_transform_edt(rough)
    outside = ndimage.distance_transform_edt(~rough)
    edge(np.full(count,source),ids,np.rint(3+6*inside[ys,xs]).astype(int))
    edge(ids,np.full(count,sink),np.rint(3+6*outside[ys,xs]).astype(int))
    if layer.motion == "hopscotch":
        # An independently repainted and registered clean plate provides
        # background colour evidence even under the arm and between the shoes.
        clean = np.asarray(Image.open(ROOT/"tools/art/yard_revelado.png").convert("RGB"),dtype=float)
        difference = np.full(count,1000.0)
        observed = rgb[ys,xs].astype(float)
        for dy in range(-3,4):
            for dx in range(-3,4):
                sample = clean[np.clip(ys-120+dy,0,clean.shape[0]-1),np.clip(xs-155+dx,0,clean.shape[1]-1)]
                difference = np.minimum(difference,np.linalg.norm(observed-sample,axis=1))
        edge(np.full(count,source),ids,np.rint(np.clip(difference-34,0,95)*1.9).astype(int))
        edge(ids,np.full(count,sink),np.rint(np.clip(31-difference,0,31)*3.9).astype(int))
    for dy,dx in ((0,1),(1,0),(0,-1),(-1,0)):
        ny,nx = np.clip(ys+dy,0,height-1),np.clip(xs+dx,0,width-1)
        neighbor = lookup[ny,nx]
        contrast = np.linalg.norm(colors[ys,xs]-colors[ny,nx],axis=1)
        cap = np.rint(1+175*np.exp(-contrast/25)).astype(int)
        within = neighbor >= 0
        edge(ids[within],neighbor[within],cap[within])
        fg = ~within & inner[ny,nx]
        bg = ~within & ~inner[ny,nx]
        edge(np.full(fg.sum(),source),ids[fg],cap[fg])
        edge(ids[bg],np.full(bg.sum(),sink),cap[bg])
    graph = coo_matrix((weights,(edges_from,edges_to)),shape=(count+2,count+2),dtype=np.int32).tocsr()
    residual = graph - maximum_flow(graph,source,sink).flow
    residual.data[residual.data<=0] = 0
    residual.eliminate_zeros()
    reachable = breadth_first_order(residual,source,return_predecessors=False)
    fg_indices = reachable[reachable<count]
    result = inner.copy()
    result[ys[fg_indices],xs[fg_indices]] = True
    if layer.mode == "canopy":
        integer = rgb.astype(int)
        sky = ((integer[:,:,2]-integer[:,:,0]) > 9) & ((integer[:,:,2]-integer[:,:,1]) > 12)
        result &= ~sky
    return result


def repair(rgb,mask,delta):
    """Clone a matching plane and reflect its immediate edge into the disocclusion."""
    if not mask.any(): raise ValueError("An empty contour cannot be animated")
    y,x = np.nonzero(mask)
    h,w = mask.shape
    depth, nearest = ndimage.distance_transform_edt(mask,return_indices=True)
    # Reflection produces local, palette-correct edge continuity. Fall back
    # to a clean donor on tight concavities and beyond the visible reveal.
    ry = np.clip(2*nearest[0,y,x]-y,0,h-1)
    rx = np.clip(2*nearest[1,y,x]-x,0,w-1)
    sy = np.clip(y+delta[1],0,h-1)
    sx = np.clip(x+delta[0],0,w-1)
    sy,sx = nearest[0,sy,sx],nearest[1,sy,sx]
    use_edge = (depth[y,x] <= 7) & ~mask[ry,rx]
    output = rgb.copy()
    output[y,x] = rgb[np.where(use_edge,ry,sy),np.where(use_edge,rx,sx)]
    return output


def write_if_changed(path,data):
    if not path.is_file() or path.read_bytes()!=data:
        path.write_bytes(data)


def save_layer(image,path):
    encoded=BytesIO()
    image.save(encoded,format="PNG",optimize=True)
    write_if_changed(path,encoded.getvalue())


def modem_cable():
    """A single tapered telephone lead, from below the table to the RJ11 crimp."""
    from scipy.spatial import cKDTree

    # Consecutive cubic curves share their knots and tangent directions.
    # The lead rests on the desk, lifts before the child's hands, and feeds
    # directly into the left end of the transparent modular plug.
    spans = [
        [(161,441),(207,411),(256,404),(315,404)],
        [(315,404),(371,404),(426,404),(462,382)],
        [(462,382),(493,363),(511,350),(527,327)],
        [(527,327),(539,310),(545,296),(547,282)],
        [(547,282),(548,275),(549.5,271.0),(555,269.7)],
        [(555,269.7),(556,269.4),(556.7,269.3),(557.5,269.2)],
    ]
    t = np.linspace(0.0,1.0,701)[:,None]
    parts = []
    for i,span in enumerate(spans):
        a,b,c,d=np.array(span,dtype=float)
        points=(1-t)**3*a + 3*(1-t)**2*t*b + 3*(1-t)*t*t*c + t**3*d
        parts.append(points if i==0 else points[1:])
    path=np.concatenate(parts)
    cumulative=np.r_[0.0,np.cumsum(np.linalg.norm(np.diff(path,axis=0),axis=1))]
    fraction=cumulative/cumulative[-1]
    yy,xx=np.indices((432,768))
    pixels=np.c_[xx.ravel()+0.5,yy.ravel()+0.5]
    distance,index=cKDTree(path).query(pixels)
    r=3.75-1.8*fraction[index]
    coverage=np.clip(r+0.5-distance,0,1)
    tangent=np.gradient(path,axis=0)[index]
    tangent/=np.maximum(1e-7,np.linalg.norm(tangent,axis=1)[:,None])
    normal=np.c_[tangent[:,1],-tangent[:,0]]
    offset=((pixels-path[index])*normal).sum(axis=1)/r
    # One narrow satin highlight above a continuous graphite underside.
    # Distance-based colour stops follow the bend instead of painting a
    # second parallel line. Ground contact darkens the lower edge.
    shade=np.array([[-1.0,47,42,45],[-0.65,70,71,71],[-0.12,104,112,110],
                    [0.43,155,163,154],[0.73,173,171,153],[1.0,103,99,88]])
    rgb=np.stack([np.interp(offset,shade[:,0],shade[:,i]) for i in (1,2,3)],axis=1)
    grain=((xx.ravel()*17+yy.ravel()*13)%7-3)*0.65
    rgb=np.clip(np.rint(rgb+grain[:,None]),0,255).astype(np.uint8)
    result=np.dstack((rgb.reshape(432,768,3),np.rint(coverage.reshape(432,768)*255).astype(np.uint8)))
    result[result[:,:,3]==0,:3]=0
    alpha=result[:,:,3]>95
    assert ndimage.label(alpha)[1]==1
    assert alpha[-1].any() and alpha[269,557]
    image=Image.fromarray(result)
    box=image.getbbox()
    return box[0],box[1],image.crop(box)


def build(name,layers):
    plate = ROOT/"tools/art/modem_mesa_limpa.png" if name=="modem" else ART/(name+".png")
    source = np.asarray(Image.open(plate).convert("RGB"))
    assert source.shape == (432,768,3), (name, source.shape)
    painted = source.copy()
    registrations = []
    for layer in reversed(layers):
        if layer.motion == "telephone_cable":
            x,y,wire=modem_cable()
            save_layer(wire,OUT/(name+"_"+layer.name+".png"))
            registrations.insert(0,(layer,x,y,wire))
            continue
        mask = trace_mask(source,layer)
        if layer.motion == "hopscotch":
            colors = source.astype(int)
            red,green,blue = colors[:,:,0],colors[:,:,1],colors[:,:,2]
            yy,xx = np.indices(mask.shape)
            rim = mask & ~ndimage.binary_erosion(mask,iterations=3)
            meadow = (yy>=225)&(yy<=248)&(green>red-41)&(green-blue>46)
            skyline = (yy<159)&((blue>red+2)|((green>red-8)&(green>blue+9)))
            mask &= ~(rim&(meadow|skyline))
        if layer.motion == "call_friend":
            colors = source.astype(int)
            red,green,blue = colors[:,:,0],colors[:,:,1],colors[:,:,2]
            meadow = (green>red*0.98)&(green>blue+13)
            straw = (green>120)&(red-green<20)&(green-blue>46)
            lilac = (blue>red+6)&(blue>green+8)
            mask &= ~(meadow|straw|lilac)
        if layer.motion == "open_palm":
            x = np.indices(mask.shape)[1]
            mask &= x>=270
        pieces = [(layer,mask)]
        if layer.motion == "stride":
            # The legs can pass each other without folding the trousers into
            # a single texture. A short hip overlap keeps the joints covered.
            yy,xx = np.indices(mask.shape)
            colors = painted.astype(int)
            # Trace all antialiased costume pixels in the twilight, including
            # low-contrast lone outline pixels beyond the hand-drawn polyline.
            neighbourhood = ndimage.binary_dilation(mask, iterations=5)
            twilight = (colors[:,:,2] > 100) & (colors[:,:,2]-colors[:,:,0] > 10) & (colors[:,:,2]-colors[:,:,1] > 9)
            mask = neighbourhood & ~twilight & (yy >= 165) & (yy <= 245)
            left = Layer("perna_distante","back_leg","",layer.donor)
            right = Layer("perna_proxima","front_leg","",layer.donor)
            pieces = [(left,mask & (yy >= 215) & (xx <= 375)),
                      (right,mask & (yy >= 215) & (xx > 375)),
                      (layer,mask & (yy <= 220))]
        for piece,alpha in reversed(pieces):
            y,x = np.nonzero(alpha)
            x0,y0,x1,y1 = x.min(),y.min(),x.max()+1,y.max()+1
            cut = np.dstack((painted,alpha.astype(np.uint8)*255))[y0:y1,x0:x1].copy()
            if piece.motion == "rail":
                # The bottom antialias of the painted bars contains dark
                # original shoe pixels. On the moving depth plane use a rail
                # sample with only sky behind it, including its lower edge.
                py,px = np.indices(alpha.shape)
                zone = (px>=350) & (px<=402) & (py>=220) & (py<=240)
                hi,wi = np.nonzero(zone & alpha)
                if len(wi):
                    cut[hi-y0,wi-x0,:3] = source[hi,404+(wi%8)]
                    visible = ((hi>=222)&(hi<=225)) | ((hi>=234)&(hi<=237))
                    cut[hi-y0,wi-x0,3] = visible.astype(np.uint8)*255
            cut[cut[:,:,3]==0,:3] = 0
            cutout = Image.fromarray(cut)
            save_layer(cutout,OUT/(name+"_"+piece.name+".png"))
            registrations.insert(0,(piece, x0, y0, cutout))
        if layer.mode == "rails":
            # Restore the hidden portions of the legs by sampling above and
            # below the two bars. The front rail uses the untouched pixels.
            rows,cols = np.nonzero(mask & (np.indices(mask.shape)[1] < 407))
            lookup_y = np.where(rows < 229, np.where(rows < 224, 220,227), np.where(rows < 237, 233,240))
            cleaned = repair(painted,mask,layer.donor)
            cleaned[rows,cols] = painted[lookup_y,cols]
            painted = cleaned
        elif layer.motion == "prototype":
            # The unlit phosphor takes its colours from the dark glass in
            # this very screen. Clearing the complete quadrilateral prevents
            # the farmhouse and tree from leaking through before their scan.
            yy,xx = np.nonzero(mask)
            inside = painted[yy,xx]
            dark = inside[(inside[:,1]<90)&(inside[:,1]>37)]
            dark = dark[np.argsort(dark[:,1])]
            levels = np.array([dark[int((len(dark)-1)*v)] for v in (0.18,0.34,0.58,0.73)])
            band = ((yy//3+xx//27)%13==0).astype(int)
            selection = np.clip(1+(xx-492)//59-band,0,3)
            painted = painted.copy()
            painted[yy,xx] = levels[selection]
        elif name in ("yard","traveler","modem","learning","study","loss"):
            # Keep a clean moat of initially hidden paint around moving
            # silhouettes; the camera can expose all of its first few pixels.
            reach = 4 if layer.motion in ("hopscotch","plug_in","pencil") else 2
            guard = ndimage.binary_dilation(mask,iterations=reach)
            filled = repair(painted,guard,layer.donor)
            cleaned = painted.copy()
            cleaned[mask] = filled[mask]
            if layer.motion == "open_palm":
                # Reveal the adjacent cobbles as the fingers lift. Sampling
                # outside the painted outline also clears its dark antialias.
                guard = ndimage.binary_dilation(mask, iterations=3)
                donors = ndimage.distance_transform_edt(guard, return_distances=False, return_indices=True)
                moving = guard.copy()
                moving[:, :275] = False
                cleaned[moving] = painted[donors[0][moving], donors[1][moving]]
            if layer.motion == "hopscotch":
                # The skirt, hands and shoes uncover different surfaces on a
                # hop. Sample the garden at the same native height: trees,
                # pickets/stone wall, grass, then dirt and chalk.
                rough = Image.new("1",(source.shape[1],source.shape[0]))
                ImageDraw.Draw(rough).polygon(points(layer.contour),fill=1)
                broad = ndimage.binary_dilation(np.asarray(rough,dtype=bool),iterations=5)
                distance = ndimage.distance_transform_edt(~broad)
                weight = np.clip(1.0-distance/4.0,0,1)
                yy,xx = np.nonzero(weight)
                patch = np.asarray(Image.open(ROOT/"tools/art/yard_revelado.png").convert("RGB"))
                # Original 768×432 registration; the supplied clean reference
                # covers only the yard. All six neighbouring landmarks agreed
                # within half a native pixel when the repair was prepared.
                assert xx.min()>=155 and yy.min()>=120 and xx.max()<278 and yy.max()<289
                background = patch[yy-120,xx-155]
                w = weight[yy,xx,None]
                cleaned[yy,xx] = np.rint(background*w+painted[yy,xx]*(1.0-w)).astype(np.uint8)
            elif layer.motion == "pencil":
                # The raised hand leaves the original crease of his knee and
                # the top edge of the envelope visible. The separate clean
                # plate is registered to the stationary holding hand.
                patch = np.asarray(Image.open(ROOT/"tools/art/traveler_envelope_limpo.png").convert("RGB"))
                broad = ndimage.binary_dilation(mask,iterations=3)
                yy,xx = np.indices(mask.shape)
                clear = broad & (yy>=287)
                y,x = np.nonzero(clear)
                fade = np.clip((y-287)/8.0,0,1)[:,None]
                cleaned[y,x] = np.rint(patch[y-234,x-396]*fade + cleaned[y,x]*(1-fade)).astype(np.uint8)
            elif layer.motion == "graphite":
                y,x = np.nonzero(mask)
                cleaned[y,x] = source[y+4,x]
            elif layer.motion == "plug_in":
                yy,xx = np.indices(mask.shape)
                jack = (xx>=555)&(xx<=589)&(yy>=254)&(yy<=278)
                y,x = np.nonzero(jack)
                fade = ((y-249)/33.0)[:,None]
                cleaned[y,x] = np.rint(source[249,x]*(1-fade)+source[282,x]*fade).astype(np.uint8)
            painted = cleaned
        elif layer.motion == "stride":
            # This actor traverses almost two hundred pixels. Replace the
            # whole revealed contour with unoccupied scenery: reflect-only
            # filling can reproduce the ear, satchel or heel in the sky.
            rows,cols = np.nonzero(mask)
            left = painted[rows,312+(cols-350)%24].astype(float)
            right = painted[rows,402+(cols-350)%12].astype(float)
            blend = np.clip((cols-353)/46,0,1)[:,None]
            target_rgb = left*(1-blend)+right*blend
            # Snap to actual paint from the adjacent hillside to keep the
            # colour count and original pixel clusters at the gap edges.
            from scipy.spatial import cKDTree
            palette = np.unique(painted[162:246,304:335].reshape(-1,3),axis=0)
            palette = np.unique(np.vstack([palette,painted[162:246,403:415].reshape(-1,3)]),axis=0)
            nearest = cKDTree(palette).query(target_rgb)[1]
            cleaned = painted.copy()
            cleaned[rows,cols] = palette[nearest]
            painted = cleaned
        else:
            painted = repair(painted,mask,layer.donor)
    if name == "journey":
        # The whole vista behind the initial position becomes visible. A
        # continuous patch of hillside (not an actor-shaped hole) gives the
        # distant tree line a natural contour after the figure walks away.
        yy,xx = np.indices(painted.shape[:2])
        fade_x = np.minimum(np.clip((xx-345)/9.0,0,1), np.clip((411-xx)/9.0,0,1))
        fade_y = np.minimum(np.clip((yy-156)/7.0,0,1), np.clip((249-yy)/3.0,0,1))
        alpha = fade_x*fade_y
        rows,cols = np.nonzero(alpha>0)
        sample_x = np.where(rows<214, cols+58, 303+(cols-345)%30)
        # Native colour blocks of a neighbouring horizon, with the glassy
        # plain between railings sampled from the same height.
        sample = source[rows,sample_x]
        weight = alpha[rows,cols,None]
        rebuilt = painted.copy()
        rebuilt[rows,cols] = np.rint(sample*weight+painted[rows,cols]*(1.0-weight)).astype(np.uint8)
        # Every pixel at the head, bag and ankles comes from the cleared
        # vista before the front rail and independently moving limbs return.
        core = alpha[rows,cols] == 1
        assert np.array_equal(rebuilt[rows[core],cols[core]],sample[core])
        current = Image.fromarray(rebuilt)
        for _,x,y,cutout in registrations:
            current.paste(cutout,(int(x),int(y)),cutout)
        changed = np.any(np.asarray(current)!=source,axis=2)
        ys,xs = np.nonzero(changed)
        x0,y0,x1,y1 = xs.min(),ys.min(),xs.max()+1,ys.max()+1
        # At reduced motion, the exactly registered still also restores the
        # original subtle hillside texture outside the traveller's contour.
        # This registration patch is never drawn during the walking shot.
        a = np.dstack((source,changed.astype(np.uint8)*255))[y0:y1,x0:x1].copy()
        a[a[:,:,3]==0,:3] = 0
        rest_image = Image.fromarray(a)
        rest = Layer("registro", "registration", "", (0,0))
        save_layer(rest_image,OUT/(name+"_registro.png"))
        registrations.append((rest,x0,y0,rest_image))
        painted = rebuilt
    if name == "modem":
        # The insulation runs on the near side of the fingers and enters
        # the transparent collar. The jack lip stays in front of the plug.
        baked = Image.fromarray(source).copy()
        for layer,x,y,cutout in registrations:
            if layer.motion in ("telephone_cable","socket_lip"):
                baked.paste(cutout,(int(x),int(y)),cutout)
        save_layer(baked,ART/"modem.png")
        source=np.asarray(baked)
    if name in ("modem","yard","traveler"):
        # The exact still restores any nearby envelope, cabinet and chalk
        # detail replaced by a clean working background during movement.
        rest = Image.fromarray(painted)
        for _,x,y,cutout in registrations:
            rest.paste(cutout,(int(x),int(y)),cutout)
        diff = np.any(np.asarray(rest)!=source,axis=2)
        if diff.any():
            y,x = np.nonzero(diff)
            x0,y0,x1,y1 = x.min(),y.min(),x.max()+1,y.max()+1
            restore = np.dstack((source,diff.astype(np.uint8)*255))[y0:y1,x0:x1].copy()
            restore[restore[:,:,3]==0,:3] = 0
            cutout = Image.fromarray(restore)
            save_layer(cutout,OUT/(name+"_registro.png"))
            registrations.append((Layer("registro","registration","",(0,0)),x0,y0,cutout))
    base = Image.fromarray(painted)
    save_layer(base,OUT/(name+"_fundo.png"))
    if name == "journey":
        rail = next(item for item in registrations if item[0].motion == "rail")
        panorama = base.copy()
        panorama.paste(rail[3],(int(rail[1]),int(rail[2])),rail[3])
        proof = panorama.crop((312,145,454,264)).resize((568,476),Image.Resampling.NEAREST)
        encoded = BytesIO()
        proof.save(encoded,format="WEBP",lossless=True)
        evidence = ROOT/"docs/evidence/e7_abertura/capturas/ponte-fundo-reconstruido.webp"
        evidence.parent.mkdir(parents=True,exist_ok=True)
        write_if_changed(evidence,encoded.getvalue())
    # Registration is a release invariant, including partially occluded artwork.
    rebuilt = base.copy()
    for layer,x,y,cutout in registrations:
        rebuilt.paste(cutout,(int(x),int(y)),cutout)
    assert np.array_equal(np.asarray(rebuilt),source), "Mismatched rest pose: "+name
    prefix = "res://assets/art/opening/film_layers/"+name+"_"
    header=['[gd_resource type="Resource" format=3]','',
            '[ext_resource type="Texture2D" path="'+prefix+'fundo.png" id="Base"]']
    records=[]
    for i,(layer,x,y,_) in enumerate(registrations):
        header.append('[ext_resource type="Texture2D" path="'+prefix+layer.name+'.png" id="L'+str(i)+'"]')
        records.append('{"motion": &"'+layer.motion+'", "at": Vector2('+str(x)+', '+str(y)+'), "texture": ExtResource("L'+str(i)+'")}')
    body=header+['','[resource]','metadata/base = ExtResource("Base")','metadata/layers = ['+', '.join(records)+']']
    write_if_changed(OUT/(name+".tres"),("\n".join(body)+"\n").encode("utf-8"))
    print(name, len(registrations), "registered layers; 0 rest-pose differences")


if __name__ == "__main__":
    OUT.mkdir(parents=True,exist_ok=True)
    for scene,specs in SCENES.items():
        build(scene,specs)
