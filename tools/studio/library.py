"""Kings Medieval Asset Studio. Offline inventory, locked CC0 downloads and local search."""
import argparse, hashlib, json, subprocess, struct
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[2]
lock=root/'docs/polyhaven.json'
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def inventory():
    index=[]
    for p in sorted((root/'assets').rglob('*')):
        if p.suffix not in ('.glb','.png','.jpg','.svg','.ttf','.wav','.ogg'):continue
        item=dict(id=str(p.relative_to(root)),category=p.parent.name,format=p.suffix[1:],size=p.stat().st_size,sha256=digest(p))
        if p.suffix in ('.png','.jpg'):
            im=Image.open(p)
            item.update(resolution=im.size,rgba_bytes=im.width*im.height*4)
        if p.suffix=='.glb':
            b=p.read_bytes()
            data=json.loads(b[20:20+struct.unpack_from('<I',b,12)[0]])
            item['meshes']={m['name']:sum(data['accessors'][t['indices']]['count']//3 for t in m['primitives']) for m in data['meshes']}
            item['bones']=[len(s['joints']) for s in data.get('skins',[])]
        item['rights']='docs/polyhaven.json' if p.parent.name=='pbr' else ('assets/interface/LICENSE.txt' if p.suffix=='.ttf' else 'Kings Medieval • original')
        index.append(item)
    return index
def main():
    a=argparse.ArgumentParser()
    a.add_argument('--search')
    a.add_argument('--restore',action='store_true')
    opt=a.parse_args()
    library=json.loads(lock.read_text())
    if opt.search:
        print([x['id'] for x in library if opt.search.lower() in str(x).lower()])
        return
    for entry in library:
        if entry['license']!='CC0-1.0': raise ValueError(entry['id'])
        for m in entry['maps']:
            if Path(m['file']).name != m['file'] or not m['file'].endswith('.jpg'): raise ValueError(m['file'])
            p=root/'assets/pbr'/m['file']
            if not p.is_file() and opt.restore:
                if not m['url'].startswith('https://dl.polyhaven.org/file/ph-assets/Textures/'): raise ValueError(m['url'])
                p.parent.mkdir(parents=True,exist_ok=True)
                tmp=p.with_suffix('.tmp')
                subprocess.run(['curl','-fsS','--max-time','60',m['url'],'-o',str(tmp)],check=True)
                if digest(tmp)!=m['sha256']:raise ValueError(p)
                tmp.replace(p)
            if digest(p)!=m['sha256']: raise ValueError(p)
    files=inventory()
    hashes={}
    for row in files:
        if row['sha256'] in hashes:print('Duplicado',row['id'],hashes[row['sha256']])
        hashes[row['sha256']]=row['id']
    (root/'docs/assets.json').write_text(json.dumps(files,ensure_ascii=False,indent=2))
if __name__=='__main__':main()
