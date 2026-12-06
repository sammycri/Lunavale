"""Physical cues for the four earlier gatherings."""
from pathlib import Path
import argparse
from oficios_som import build

def wicker(a,v):
    a.rub(.0,.068,.28,'cloth')
    a.creak(.028,.138,.68,291-v*24,-.23)
    a.grain(.046,.119,29,635,4560,.49)
    a.pin(.104,.12,.61)
    return .232,-13.9,1.41

def basket_short(a,v):
    a.board(.0,.62,.75+.13*v)
    a.creak(.031,.094,.52,241)
    a.board(.084,.14,1.06)
    a.grain(.016,.139,23,576,4280,.38)
    return .205,-12.0,1.37

def basket(a,v):
    a.creak(.002,.103,.55,248)
    a.rub(.048,.297,.16,'cloth')
    a.grain(.23,.143,11,545,3470,.28)
    a.board(.384,.71,.75+.12*v)
    a.board(.437,.13,1.08)
    return .567,-12.1,1.34

def lantern(a,_):
    a.rub(.0,.116,.48,'pen',.84)
    a.click(.052,.55,745,5230,.009)
    a.fabric(.085,.228,.18,.83)
    a.modes(.215,(611,1487,2311,3528),(.041,.058,.039,.013),(.63,.51,.48,.27),.36)
    return .43,-13.2,1.49

def book(a,_):
    a.board(.0,.31,.82)
    a.creak(.003,.105,.51,199)
    a.rub(.067,.171,.21,'paper')
    a.bend(.129,.22,1.11)
    return .263,-13.62,1.45

def sketch(a,v):
    a.click(.001,.33,860,4390,.005)
    a.rub(.001,.079,.46,'pen')
    a.rub(.082,.042,.29,'pen',.5)
    a.rub(.153,.099+v*.018,.42,'pen',.44)
    a.bend(.221,.11,1.42)
    return .306,-13.23,1.40

def seedling(a,_):
    a.rub(.0,.123,.22,'cloth')
    a.grain(.01,.127,21,733,5640,.55)
    a.bend(.092,.28,1.34)
    a.fabric(.074,.154,.21,.37)
    return .234,-13.88,1.42

def plant_short(a,v):
    a.rub(.0,.113,.30,'wood')
    a.board(.012,.21,.73)
    a.grain(.0,.123,24,516,4620,.45)
    a.grain(.063,.066,16,779,3280,.32)
    a.board(.014,.46,.62+.057*v)
    return .166,-12.26,1.44

def plant(a,v):
    a.fabric(.0,.224,.19,.37)
    a.grain(.16,.191,15,1065,5230,.28)
    a.rub(.282,.183,.29,'wood')
    a.grain(.321,.171,23,523,3687,.40)
    a.board(.399,.53,.68+.035*v)
    return .554,-12.37,1.44

CASES=[('roots_plant_short',plant_short,1),('fair_place_short',basket_short,1),('fair_pick',wicker,2),('fair_place',basket,2),('lights_light',lantern,1),
       ('vigil_book',book,1),('vigil_record',sketch,2),('roots_receive',seedling,1),
       ('roots_plant',plant,2)]

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('folder',type=Path)
    ap.add_argument('records',type=Path)
    p=ap.parse_args()
    build(p.folder,p.records,CASES)

