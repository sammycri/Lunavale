"""Small indexed pigments. Seasons share the silhouettes and painted marks."""
from PIL import Image,ImageColor
import numpy as np

SPAN = {
    'grass':(0,47),'leaf':(48,79),'soil':(80,111),'lime':(112,143),
    'slate':(144,159),'wood':(160,175),'water':(176,207),
    'bank':(208,231),'flower':(232,255)
}
MEADOW = [
    '2e5353 487458 6b8854 8ca052 b8c064 e7dc8d',
    '2a5958 347666 52975e 7eab55 b1cb60 ebe087',
    '43535c 6f6952 95815a b99c5e d8b96b f4dca4',
    '535b69 787d84 989d95 b7bcac d1cbbb e4dcc9',
]
STRANDS = [
    '314f4e 4a7351 769450 9daf52 d4d462 f7e697',
    '274e50 3d7560 71a052 b4c94f dabf56 f1dc88',
    '6a4c49 8a6958 bf7750 d79951 eabd61 f4dc8c',
    '686471 8e8990 b6b3a8 d9cfae efe5bf f9efce',
]
STONE = '675e59 9b876c be9e78 e0bd8f f2d2a1 ffebc1'
BASE = {
    'soil':'594e50 86675a a98768 c99e70 d9b789 edd6a8',
    'lime': STONE,
    'slate':'4c5c62 617675 8c9b96 b6b5a3 d5cdb2 f0dfb9',
    'wood':'3a4551 69534a 936551 b58460 d9a875 f8d799',
    'water':'213957 265369 337884 479899 73bcb1 c6dfcb',
    'bank':'40535c 607573 898c71 b79e78 d6c192 e9dfa8',
    'flower':'825f68 a88685 e79896 f4b2a4 f9dc98 ffe39e'
}
GLAZE = {
    'farm':(5,2,-2),'town':(0,0,0),'forest':(-30,-12,3),
    'grove':(-7,4,2),'lake':(-8,1,6),'marsh':(-31,-16,5),'stone':(3,-7,4)
}

def ink(material, level):
    low,high=SPAN[material]
    return max(low,min(high,round(low+(high-low)*level)))

def inks(material, field):
    low,high=SPAN[material]
    return np.clip(np.rint(low+(high-low)*field),low,high).astype(np.uint8)

def gradient(stops,n,delta):
    ramp=np.array([ImageColor.getrgb('#'+hex) for hex in stops.split()],dtype=np.float32)
    x=np.linspace(0,len(ramp)-1,n)
    rgb=np.stack([np.interp(x,np.arange(len(ramp)),ramp[:,c]) for c in range(3)],-1)
    return np.rint(np.clip(rgb+delta,0,255)).astype(np.uint8)

def palette(region):
    out=np.empty((4,256,3),np.uint8)
    for s in range(4):
        materials=BASE|{'grass':MEADOW[s],'leaf':STRANDS[s]}
        if region=='lake':
            materials['water']='144962 086b86 048da0 24adae 77d2be d1e4bd'
            materials['bank']='50636a 8a8570 b69d75 d5b482 ead49b f7e2ad'
        if region in ['marsh','lake']:
            materials['wood']='372d3a 664539 91603e b58046 d8a35d f5c981'
        if region=='marsh':
            materials['water']='173541 1b4b56 286570 378286 75a293 c6cd95'
            materials['bank']='345955 4c635b 708063 95946b b3ac75 d5c78a'
        if region=='grove':
            materials['lime']='685468 92786c b59a7d dcbd8f f5d69e ffeab4'
            materials['slate']='324351 4a5b6e 807496 ac8fbc ceacd8 f5dcf1'
        if region=='stone':
            materials['lime']='625766 917a75 b89e86 dfba91 f1ce9e ffebc5'
            materials['slate']='3b4252 50536c 737889 9a9ca9 b9bdba ece2cf'
            # There is no water in this region. Reserve this range for
            # the shale face, including its blue-violet deep fractures.
            materials['water']='312f44 524c62 746781 9584a3 bfb0c0 eadfdb'
        if s==3:
            materials.update({'lime':'505c6d 74778a 9a97a2 c0bac0 d9d3ce f6e6ce',
                              'soil':'6d6066 887d85 a39392 c0b3ad d7d3cf e8e5d8',
                              'water':'2f4663 466184 5c889b 7ea5b7 b4cccc e0e8db',
                              'flower':'849aaa 94a3af c6cdd6 e3e5de f2ebdb fdf3d9'})
        for material,stops in materials.items():
            a,b=SPAN[material]
            shift=np.array(GLAZE[region],np.float32) if material in ('leaf','grass') else np.zeros(3)
            if s>=2:shift*=0.5
            out[s,a:b+1]=gradient(stops,b-a+1,shift)
    return out


def plate(indices,pal,season):
    return Image.fromarray(pal[season,indices])
