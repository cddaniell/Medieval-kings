"""Offline audit of exported fabric seams. No Blender or third-party packages needed."""
from pathlib import Path
import json
import math
import struct


def audit(file):
    data = file.read_bytes()
    end = 20 + struct.unpack_from('<I', data, 12)[0]
    model = json.loads(data[20:end])
    primitive = model['meshes'][0]['primitives'][0]
    names = [model['nodes'][n]['name'] for n in model['skins'][0]['joints']]

    def read(key):
        a = model['accessors'][primitive['attributes'][key]]
        v = model['bufferViews'][a['bufferView']]
        fmt = struct.Struct('<' + a['type'][-1] + {5121:'B',5123:'H',5126:'f'}[a['componentType']])
        start = end + 8 + v.get('byteOffset', 0) + a.get('byteOffset', 0)
        for i in range(a['count']):
            yield fmt.unpack_from(data, start + i*v.get('byteStride', fmt.size))

    points = {}
    seams = set()
    for pos, color, joints, weights in zip(*map(read, ('POSITION','COLOR_0','JOINTS_0','WEIGHTS_0')), strict=True):
        assert all(math.isfinite(x) for x in pos) and abs(sum(weights)-1)<1e-5, file
        if not .30 <= pos[1] <= 1.045:
            continue
        binding = {names[j]: round(w,6) for j,w in zip(joints,weights) if w>0}
        if not all(k.startswith(('Hips','Drape','Edge','Thigh')) for k in binding):
            continue
        prior, pigment = points.setdefault(pos,(binding,color))
        if pigment != color:
            assert prior == binding, (file, pos, prior, binding)
            seams.add(pos)
    if file.stem not in ('martim','gil'):
        assert seams, file
    print(file.stem, len(seams))
    return len(seams)


if __name__ == '__main__':
    files = sorted((Path(__file__).resolve().parents[1]/'assets/characters').glob('*.glb'))
    assert len(files)==15
    print('Total de posições compartilhadas entre cores com pesos iguais',sum(map(audit,files)))
