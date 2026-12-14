"""Make a fully local visual comparison from the two Godot builds."""
from pathlib import Path
from shutil import copy2
from sys import argv

base = Path(__file__).resolve().parents[1]
new = Path(argv[1])
out = Path(argv[2])
out.mkdir(exist_ok=True, parents=True)
sections = [
    ("A estrada da feira", "Caminhada", "Vale-do-Trigo"),
    ("Luzes do acampamento", "Anoitecer", "Anoitecer"),
    ("Entrada no vale", "Menu", "Menu"),
    ("Visão estratégica", "Aldeia", "Mapa"),
    ("No caminho do moinho", "Vale", ""),
    ("O fundador", "Fundador", ""),
    ("A casa camponesa", "Casa", ""),
    ("Pães na vitrine", "Padaria", ""),
    ("A feira do vale", "Feira", ""),
    ("As pás e o trigal", "Moinho", ""),
    ("A travessia", "Ribeira", ""),
    ("Uma nova obra", "Obra", ""),
    ("Opções de imagem", "Preferencias", ""),
    ("Perfil Econômico", "Economico", ""),
]
header = """<!doctype html><html lang="pt-BR"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Kings Medieval · O Vale do Trigo</title>
<style>
*{box-sizing:border-box}body{background:#111d19;color:#efe4c8;margin:0 auto;padding:3rem 4vw;max-width:1700px}
header{max-width:46rem}small,figcaption{color:#ccac69;letter-spacing:.13em;text-transform:uppercase;font:600 12px system-ui}
h1,h2{font:normal clamp(32px,5vw,62px) Georgia,serif;letter-spacing:.01em;margin:.3em 0}
h2{font-size:clamp(23px,3vw,36px);margin-top:1.2em}
p{font:16px/1.6 system-ui;color:#d2d5c7}main,.pair{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:1.5rem}
main{margin-top:3rem;padding-top:1rem;border-top:1px solid #b7985255}
figure{margin:0}figcaption{margin-top:.75rem}img{display:block;width:100%;aspect-ratio:16/9;border:1px solid #b7985266}
a:focus img,a:hover img{border-color:#ffdfa6}a{color:#ecd195}
@media(max-width:850px){main,.pair{grid-template-columns:1fr}body{padding:1.8rem 4vw}}
</style><header><small>Kings Medieval &nbsp; ✦ &nbsp; Arquivo visual</small><h1>O Vale do Trigo</h1>
<p>Compare as versões jogáveis. As imagens vêm diretamente do Godot a 1280 × 720. A nova câmera, a hora e a população podem variar entre os pares. Selecione uma imagem para ver os detalhes.</p>
<p><a href="#detalhes">Ir para os detalhes da vila</a></p></header>"""
parts = [header]
def figure(source, filename, caption):
    copy2(source, out/filename)
    return f'<figure><a href="{filename}"><img loading="lazy" src="{filename}" alt="{caption}"></a><figcaption>{caption}</figcaption></figure>'
for i, (name, key, old) in enumerate(sections):
    if i==4: parts.append('<main id="detalhes">')
    parts.append(f'<section><h2>{name}</h2>')
    if old:
        parts.append('<div class="pair">')
        parts.append(figure(base/"art/references"/(old+".png"),"Anterior-"+old+".png","0.1.0 · The First Settlement"))
    parts.append(figure(new/(key+".png"),key+".png","0.2.0 · The Living Valley" if old else "0.2.0 · "+name))
    if old: parts.append('</div>')
    parts.append('</section>')
parts.append('</main><p>O perfil Médio foi usado nas capturas da edição 0.2.0, exceto na vista identificada como Econômico. As vistas próximas usam câmeras de apresentação na cena do jogo.</p></html>')
(out/"Galeria.html").write_text("".join(parts), encoding="utf-8")
