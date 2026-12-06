"""Replay a trusted local SNES copy, collecting PCM exclusively in a scratch folder.
Only the report made by analisar.py belongs in the project. No sound device is opened.
"""
import argparse
import ctypes as c
from collections import Counter
import hashlib
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
root = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.insert(0,str(root.parent/'chrono'))
from replay import machine, selected, V, I, S

class Geometry(c.Structure):
    _fields_ = [('base_w',c.c_uint),('base_h',c.c_uint),('max_w',c.c_uint),
                ('max_h',c.c_uint),('aspect',c.c_float)]
class Timing(c.Structure):
    _fields_ = [('fps',c.c_double),('sample_rate',c.c_double)]
class AV(c.Structure):
    _fields_ = [('geometry',Geometry),('timing',Timing)]

IDLE = {
    'entrada': 240, 'fonteL1':20,'shop12':20,'raceIntro2':20,'robotCombat':32,
    'robotMoney':20,'drinkFast':20,'danceMain1':60, 'tentInside':90,'tentMenu':20,
    'tent10Act1':20,'poseA':20,'eighty2':20,'rescue3':20,'roomAll':20,
    'stageMain':60,'teleFlash':20,'marTele':20,'gateE':20,'leap6':20
}
# Contrast the control sequence leading to the named frame with doing nothing
# for the same length of time from the same previous checkpoint.
ACTIONS = ['fonteL1','shop12','armbuy','gongA','collision','robotCombat',
           'drinkFast','danceRoundX','tenWin1','mimicPrize','rescue3',
           'teleFlash','marTele','gateE']

class Grab:
    def __init__(self, game):
        self.content=None
        def pair(left,right):
            if self.content is not None:
                self.content.append(bytes(I(left))+bytes(I(right)))
        def batch(buf,count):
            if self.content is not None:
                self.content.append(c.string_at(buf,4*count))
            return count
        self.cb_pair = c.CFUNCTYPE(None,I,I)(pair)
        self.cb_batch = c.CFUNCTYPE(S,V,S)(batch)
        game.core.retro_set_audio_sample(self.cb_pair)
        game.core.retro_set_audio_sample_batch(self.cb_batch)
        a=AV()
        game.core.retro_get_system_av_info(c.byref(a))
        self.rate=a.timing.sample_rate
        self.fps=a.timing.fps
    def run(self, fn):
        self.content=[]
        fn()
        pcm=np.frombuffer(b''.join(self.content),dtype='<i2').reshape(-1,2)
        self.content=None
        if pcm.size<2 or np.max(np.abs(pcm.astype(float))) == 0:
            # silence at the portal is possible
            if pcm.size<2: raise RuntimeError('No PCM')
        return pcm

def capture(cfg):
    output=cfg.scratch.resolve()
    project=root.parents[3]
    if output==project or project in output.parents:
        raise ValueError('A saída de áudio da referência deve ficar fora do projeto.')
    output.mkdir(parents=True,exist_ok=False)
    manifest=json.loads((root.parent/'chrono/percurso.json').read_text(encoding='utf8'))
    data=cfg.game.read_bytes()
    for role,blob in [('source',data),('core',cfg.core.read_bytes())]:
        if hashlib.sha256(blob).hexdigest()!=manifest[role+'_sha256']:
            raise RuntimeError(role+' version mismatch')
    nodes=dict(enumerate(manifest['nodes'],1))
    route=selected(nodes,set(IDLE)|set(ACTIONS))
    pending=Counter(nodes[i]['parent'] for i in route)
    states={}
    checks=0
    prev=0
    recordings=[]
    action_starts={}
    with machine(cfg.core.resolve(),data) as game:
        grab=Grab(game)
        for idx in route:
            row=nodes[idx]
            parent=row['parent']
            if parent!=prev or row['reset']:
                game.restore(states[parent])
            pending[parent]-=1
            if not pending[parent]:
                states.pop(parent,None)
            names=row.get('rgb256x224_sha256',{})
            if set(names).intersection(ACTIONS): action_starts[idx]=game.save()
            frames=game.frames
            game.play(row['buttons'])
            dur=game.frames-frames
            for key,digest in names.items():
                if hashlib.sha256(game.image().tobytes()).hexdigest()!=digest:
                    raise RuntimeError(f'Scene {key} mismatch')
                checks+=1
                if key in IDLE:
                    recordings.append(('idle',key,game.save(),None,round(IDLE[key]*grab.fps)))
                if key in ACTIONS:
                    for group in ('key','control','again'):
                        recordings.append((group,key,action_starts[idx],
                                      row['buttons'] if group!='control' else '.'+str(dur),
                                      round(6*grab.fps)))
            if pending[idx]:states[idx]=game.save()
            prev=idx
        report=dict(rate=grab.rate,fps=grab.fps,checked_images=checks,segments={})
        for group,key,state,seq,frames in recordings:
            game.restore(state)
            def run():
                if seq: game.play(seq)
                game.advance(0,frames)
            clip=grab.run(run)
            label=group+'_'+key
            np.save(output/(label+'.npy'),clip)
            report['segments'][label]=dict(pcm_samples=len(clip),seconds=round(len(clip)/grab.rate,3))
    (output/'summary.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
    print(grab.rate,grab.fps,checks,len(recordings))

if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('core',type=Path)
    ap.add_argument('game',type=Path)
    ap.add_argument('scratch',type=Path)
    capture(ap.parse_args())

