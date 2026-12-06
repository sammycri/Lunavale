"""Dual 256-swatch banks; the spare bit of the field label picks the bank.

Two R/G bytes per illustrated pixel. Scale in shader space matches the
large source pixel clusters. Palette lookups have no decompression phase
at mount time. Silhouette sprites are kept at native resolution.
"""
import numpy as np
from PIL import Image
from palcos import X,Y,N
DIM=(round(X/1.34),round(Y/1.34))

def reduce(plate):
    sampled=plate.resize(DIM,N)
    field=np.array(sampled)
    tones=field[...,:3]
    label=field[...,3] & 254
    # Separate the ink into ranges of value, never x/y or gameplay masks.
    value=np.einsum('...c,c->...',tones,[.23,.66,.11])
    second=value>np.median(value)
    bank=np.zeros((2,256,3),dtype=np.uint8)
    ids=np.empty_like(label)
    for row in (0,1):
        pick=second if row else ~second
        pixels=tones[pick]
        grid=np.ascontiguousarray(pixels).reshape(-1,1,3)
        swatches=Image.fromarray(grid).quantize(colors=256,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
        cols=np.array(swatches.getpalette()).reshape(-1,3)
        bank[row,:len(cols)]=cols
        ids[pick]=np.asarray(swatches).ravel()
    weights=label|second.astype('uint8')
    encoded=np.stack((ids,weights,np.zeros_like(ids)),axis=-1)
    preview=bank[(weights&1),ids,:]
    return Image.fromarray(encoded),Image.fromarray(bank),Image.fromarray(preview).resize((X,Y),N)

