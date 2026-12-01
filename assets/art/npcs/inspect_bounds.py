"""Read-only raster inspection; writes rectangle metadata, never changes images."""
from pathlib import Path
import json
import numpy as np
from PIL import Image
from scipy import ndimage

root = Path(__file__).parent
for path in sorted(root.glob('*_v2.png')):
    alpha = np.array(Image.open(path).getchannel('A'))
    labels, count = ndimage.label(alpha > 100)
    objects = ndimage.find_objects(labels)
    boxes = []
    for i, obj in enumerate(objects):
        if obj is None:
            continue
        y, x = obj
        area = int(np.count_nonzero(labels[obj] == i+1))
        if area < 3000:
            continue
        boxes.append([x.start, y.start, x.stop-x.start, y.stop-y.start])
    boxes.sort(key=lambda b: (int((b[1]+b[3]/2)/256), b[0]))
    print(path.name, len(boxes), boxes)
