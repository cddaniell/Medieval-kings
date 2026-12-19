"""Compare captured survey.gd logs. Use pooled samples from all cameras."""
import re,json,statistics
from pathlib import Path
docs=Path(__file__).resolve().parents[2]/"docs"
rows=[]
for size,count in ((960,28),(720,10)):
    for tag,version in [('pre','0.4'),('post','0.5')]:
        log=(docs/f'audit/{tag}{size}.log').read_text()
        frames=[]
        draws=[]
        for data,n in re.findall(r'BENCH \d (\[.*?\]) draws (\d+)',log):
            frames.extend(json.loads(data))
            draws.append(n)
        assert len(frames)==36
        avg=statistics.mean(frames)
        rss=int(re.search(r'RSS KiB (\d+)',log)[1])/1024
        video=max(map(int,re.findall(r'video (\d+)',log)))/1048576
        start=re.search(r'INIT ms (\d+)',log)[1]
        rows.append(f'|{version}|{size}×{size*9//16}|{count}|{1000/avg:.2f}|{1000/max(frames):.2f}|{avg:.1f}|{rss:.1f}|{video:.1f}|{start}|{"/".join(draws)}|')
(docs/'PERFORMANCE_05.md').write_text("""# Ensaio gráfico local · Vale do Trigo

Godot 4.7.2, Compatibility, Mesa llvmpipe em Xvfb, renderização por CPU. Configurações iniciais de cada versão, sem HUD. Três enquadramentos fixos em sequência, cinco quadros de aquecimento e doze amostras por câmera. Média em FPS calculada pelo tempo total. O percentil inferior de 1% com 36 quadros se reduz ao quadro mais lento. Serve apenas de alerta de pico. O vídeo é a estimativa do motor em memória compartilhada. RSS é o pico do processo. Início inclui a criação da cena até o posicionamento e exclui o primeiro desenho.

| Versão | Tamanho | Pessoas | FPS | Pior FPS | ms/quadro | RSS MiB | Vídeo MiB | Início ms | Chamadas por vista |
|---|---|---|---|---|---|---|---|---|---|
"""+"\n".join(rows)+"""

Os ensaios mudam população e resolução juntos. Não isolam o efeito de cada variável. Os tempos de CPU e GPU do viewport em audit/*.log incluem o renderizador por software. Não extrapolar para GPU dedicada. As metas de 30 e 60 FPS continuam abertas. Verificar em hardware físico com sessões longas, V-Sync desativado e câmeras idênticas antes de recomendar requisitos mínimos.

Para repetir, use configurações limpas e execute `godot --audio-driver Dummy -s tests/survey.gd -- /tmp/ensaio 960 demo` ou `720 new` nos dois últimos argumentos. No Linux registre também o pico RSS do processo em KiB. Para o controle, copie o mesmo script para fora do projeto e execute na revisão c191f84. Recrie esta tabela com `python3 tools/studio/report.py`.
""")
print(*rows,sep='\n')
