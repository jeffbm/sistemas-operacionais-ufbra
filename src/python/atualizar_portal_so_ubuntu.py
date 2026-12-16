#!/usr/bin/env python3
"""Atualiza somente HTML público em docs; não executa git commit/push."""
from pathlib import Path
from html import escape
import re, sys, argparse

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--repo', default='.', help='Raiz do repositório')
p.add_argument('--aplicar', action='store_true', help='Sem esta opção, apenas mostra o plano')
a=p.parse_args(); root=Path(a.repo).expanduser().resolve(); docs=root/'docs'; scripts=root/'scripts'
if not (root/'.git').exists() or not (docs/'index.html').is_file() or not scripts.is_dir(): sys.exit('ERRO: informe a raiz do repositório com .git, docs/index.html e scripts/.')
base='https://github.com/jeffbm/sistemas-operacionais-ufbra/blob/main/scripts/'
raw='https://raw.githubusercontent.com/jeffbm/sistemas-operacionais-ufbra/main/scripts/'
rows=[
('Fundamentos dos sistemas operacionais','Quem manda nessa bagunça?','SO administra CPU, memória, arquivos e dispositivos. Kernel é o núcleo; shell interpreta comandos; GUI permite interação gráfica. Multiprogramação mantém tarefas disponíveis; multicore permite execução simultânea.','Identifique o sistema, a versão do núcleo e processos reais. Compare uname -r e /etc/os-release; no Windows, CIM e Get-Process.','O kernel é a mesma coisa que a interface gráfica? Não.'),
('Arquitetura e componentes','O cozinheiro, a bancada e o armário','CPU executa instruções; RAM mantém dados ativos; SSD guarda dados persistentes. Drivers intermedeiam dispositivos. DMA transfere dados sem a CPU copiar cada unidade; interrupções notificam eventos. Linux é monolítico modular; Windows NT é usualmente classificado como híbrido.','Observe núcleos, memória, armazenamento e carga limitada de CPU. DMA é explicado por modelo conceitual.','CPU alta significa travamento? Não: observe duração, contexto e resposta.'),
('Virtualização e sistemas de arquivos','Um PC dentro do PC','Hospedeiro executa o hipervisor; convidado roda na VM. VirtualBox é tipo 2. GPT/MBR descrevem partições; NTFS, ext4, FAT32 e exFAT organizam arquivos. Caminho absoluto parte da raiz; relativo parte do diretório atual.','Crie, copie, mova e leia arquivos de laboratório. Compare permissões POSIX e ACL do Windows. Em diretórios, x permite travessia; 770 = rwxrwx---; 660 = rw-rw----.','Por que 760 em um diretório impede a travessia pelo grupo? Falta x.'),
('Processos e estados de execução','Esperando não é estar morto!','Programa é código; processo é uma instância em execução. PID identifica o processo; PPID identifica o pai. Estados clássicos: novo, pronto, executando, bloqueado e terminado. Troca de contexto salva e restaura estado de execução.','Observe processos temporários e PIDs; no Ubuntu, suspenda e retome somente o processo de teste. SIGSTOP não equivale a espera por E/S.','Após concluir E/S, o processo retorna a pronto, não necessariamente à execução.'),
('Algoritmos de escalonamento','A fila do café','FCFS: ordem de chegada; SJF: menor duração entre prontos; SRTF: menor tempo restante, preemptivo; RR: fila com quantum; prioridade: preferência por classe/valor. Retorno=C−A; espera=C−A−B; resposta=F−A, onde A=chegada, B=duração, C=conclusão e F=primeiro início.','Observe processos concorrentes e prioridades reais; compare modelos didáticos dos cinco algoritmos, diagramas de Gantt e médias.','Quantum muito pequeno aumenta trocas de contexto; muito grande aproxima RR de FCFS.'),
('Threads, concorrência e sincronização','Dois funcionários, uma planilha','Threads compartilham recursos do processo e possuem contexto próprio. Concorrência é progresso sobreposto; paralelismo é simultaneidade. Mutex protege seção crítica; semáforo controla permissões; deadlock é espera circular que impede progresso.','Compile e execute DemoThreads.java; observe atualização perdida, sincronização, semáforos e deadlock controlado. Pthreads e OpenMP complementam no Ubuntu.','contador++ não é necessariamente atômico: envolve leitura, cálculo e gravação.'),
('Gerenciamento de memória','A bancada tem endereço','MMU traduz endereços; TLB guarda traduções recentes. Página virtual e quadro físico têm tamanho correspondente. Página=quociente inteiro do endereço pelo tamanho; deslocamento=resto; endereço físico=quadro×tamanho+deslocamento. TLB miss não implica page fault. FIFO substitui a mais antiga; LRU a menos recentemente usada.','Compare free -h, vmstat e indicadores Windows; simule paginação e FIFO/LRU. Swap em uso isoladamente não comprova thrashing.','RAM livre e disponível são iguais? Não: disponível inclui recursos recuperáveis estimados.'),
('Administração, segurança e diagnóstico','Reiniciar e rezar?','Investigue sintoma, evidência, hipótese, teste e validação. Diferencie espaço ocupado de atividade de E/S. Menor privilégio limita acessos; logs registram eventos; backup permite recuperação; hash compara integridade.','Observe CPU, RAM, discos, processos, usuários, serviços e logs. Compare hashes SHA-256 de arquivos fictícios antes e depois de uma alteração.','Disco ativo a 95% significa disco cheio? Não: são indicadores distintos.')]
css='''<style> .so-public{display:block!important;width:auto;min-width:0;font:16px/1.6 system-ui,sans-serif;color:#18382d;background:#f4f8f5;padding:clamp(16px,3vw,32px);border:1px solid #cbded2;border-radius:14px;margin:24px auto;max-width:1100px;box-sizing:border-box;text-align:left} .so-public *{box-sizing:border-box} .so-public h1,.so-public h2,.so-public h3{color:#075b38;line-height:1.2;margin:1em 0 .5em} .so-public a{color:#075b38;text-decoration:underline} .so-public .so-grid{display:grid!important;width:100%;grid-template-columns:repeat(auto-fit,minmax(min(100%,290px),1fr));gap:14px} .so-public article{background:white;border:1px solid #cbded2;padding:18px;border-radius:10px;min-width:0;overflow-wrap:anywhere} .so-public pre{white-space:pre-wrap;overflow-wrap:anywhere;background:#14392c;color:white;padding:12px;border-radius:6px} .so-public nav{display:flex!important;flex-wrap:wrap;gap:14px;margin:16px 0} .so-public small{color:#476256} .so-public li{margin:6px 0} .so-public .so-hero{background:#075b38;color:white;border-radius:10px;padding:24px} .so-public .so-hero h1,.so-public .so-hero h2{color:white} .so-public.so-home{margin:0 0 20px;max-width:none;padding:18px 20px} .so-public.so-home h2{margin:0 0 10px} .so-public.so-home nav{margin:12px 0 0} .so-public.so-home nav a{display:inline-block;background:#075b38;color:#fff;padding:9px 14px;border-radius:6px;text-decoration:none} .so-public.so-home p{margin:0} .so-public .so-grid article{width:auto;max-width:none;margin:0} @media(max-width:640px){.so-public{margin:12px auto;padding:14px}.so-public.so-home nav a{flex:1 1 100%;text-align:center}} </style>'''
missing=[]
def links(names):
    out=[]
    for name,desc in names:
        if not (scripts/name).is_file(): missing.append(name); out.append(f'<li>{escape(name)} — {escape(desc)} <small>(arquivo não localizado nesta cópia)</small></li>'); continue
        out.append(f'<li><strong>{escape(name)}</strong> — {escape(desc)}. <a href="{base+name}">Ver código</a> · <a href="{raw+name}">Abrir arquivo</a></li>')
    return '<ul>'+''.join(out)+'</ul>'
def nav(prefix): return f'<nav aria-label="Navegação de revisão"><a href="{prefix}index.html">Início</a><a href="{prefix}scripts/index.html">Scripts didáticos</a><a href="{prefix}resumo/index.html">Resumo das oito aulas</a><a href="{prefix}scripts/index.html#revisao">Revisão final</a></nav>'
def card(i, prefix, detail=True):
    n=f'{i:02}'; title,hook,summary,practice,question=rows[i-1]; sh=f'demo_aula{n}.sh'; bat=f'demo_aula{n}_windows.bat'; ps=f'demo_aula{n}_windows.ps1'
    names=[(sh,'Demonstração interativa em Bash para Ubuntu LTS'),(bat,'Inicializador para Windows')]
    if i!=6: names.append((ps,'Implementação PowerShell; mantenha junto do BAT'))
    else: names += [('DemoThreads.java','Experimentos Java de threads e sincronização'),('demo_pthreads.c','Threads POSIX e mutex em C'),('demo_openmp.c','Paralelismo e reduction em C')]
    dep={5:'Ubuntu: Python 3, procps e util-linux. Windows: PowerShell 5.1.',6:'JDK 11+; Ubuntu: GCC/build-essential para os exemplos C opcionais.',7:'Ubuntu: Python 3 e procps. Windows: PowerShell 5.1.',8:'Ubuntu: ferramentas padrão, procps e util-linux; systemd/journalctl quando disponíveis. Windows: PowerShell 5.1.'}.get(i,'Ubuntu: ferramentas padrão do Ubuntu. Windows: PowerShell 5.1.')
    return f'<article id="aula{n}"><h3><a href="{prefix}aula{n}/index.html">Aula {n} — {escape(title)}</a></h3><strong>{escape(hook)}</strong><p>{escape(summary)}</p>'+ (f'<p><b>Na prática:</b> {escape(practice)}</p>{links(names)}<p><b>Requisitos:</b> {escape(dep)}</p><pre>Ubuntu: bash {sh}\nWindows: .\\{bat}</pre>' if detail else '')+f'<p><b>Fixação:</b> {escape(question)}</p></article>'
def wrap(body,home=False): return css+'<div class="so-public'+(' so-home' if home else '')+'">'+body+'</div>'
def page(title,body): return '<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>'+escape(title)+'</title></head><body>'+wrap(body)+'</body></html>\n'
intro='''<p><strong>Ambiente Linux adotado:</strong> Ubuntu Desktop LTS, inclusive como convidado no VirtualBox. <a href="https://ubuntu.com/download/desktop">Página oficial do Ubuntu</a>. Windows 10/11 permanece como alternativa para os scripts Windows.</p><p>Clone o repositório uma vez e entre em scripts. Para atualizar uma cópia existente, use git pull --ff-only origin main a partir da raiz, após conferir git status.</p><pre>git clone https://github.com/jeffbm/sistemas-operacionais-ufbra.git
cd sistemas-operacionais-ufbra/scripts</pre><p>Execute os comandos de cada aula a partir dessa pasta. No Windows, mantenha BAT e PS1 juntos; os exemplos Java e C também devem permanecer no diretório. Não use privilégios administrativos sem necessidade. Os scripts são demonstrações, não ferramentas para alterar configurações reais.</p>'''
review='<article id="revisao"><h2>Revisão final — Operação Sobrevivência</h2><p>Menu interativo para revisar as oito aulas, com perguntas, exemplos e demonstrações. Escolha 1–8, T para todas ou 0 para sair.</p>'+links([('revisao_so.sh','Revisão em Bash'),('revisao_so_windows.bat','Inicializador Windows'),('revisao_so_windows.ps1','Revisão em PowerShell')])+ '<pre>Ubuntu: bash revisao_so.sh\nWindows: .\\revisao_so_windows.bat</pre></article>'
updates={docs/'scripts/index.html':page('Scripts didáticos | UFBRA',nav('../')+'<div class="so-hero"><h1>Scripts didáticos</h1>Ubuntu LTS e Windows</div>'+intro+'<div class="so-grid">'+''.join(card(i,'../') for i in range(1,9))+'</div>'+review),docs/'resumo/index.html':page('Resumo do curso | UFBRA',nav('../')+'<div class="so-hero"><h1>Resumo do curso</h1>Oito aulas • conceitos e perguntas de fixação</div><div class="so-grid">'+''.join(card(i,'../',False) for i in range(1,9))+'</div>')}
start='<!-- UFBRA-SO-PUBLIC-START -->'; end='<!-- UFBRA-SO-PUBLIC-END -->'
card_start='<!-- UFBRA-SO-CARD-START -->'; card_end='<!-- UFBRA-SO-CARD-END -->'
def augment(path,body,home=False):
    if not path.is_file(): sys.exit(f'ERRO: página existente ausente: {path}; nenhum arquivo foi gravado.')
    s=path.read_text(encoding='utf-8-sig')
    for first,last in [(start,end),(card_start,card_end)]:
        s=re.sub(re.escape(first)+r'.*?'+re.escape(last)+r'\n?', '', s, flags=re.S)
    s=re.sub(r'</(?:h|ht|htm|html|b|bo|bod|body)$', '', s.rstrip(), flags=re.I)
    block=start+wrap(body,home)+end+'\n'
    if home:
        # Uniformiza apenas a identificação geral do ambiente no cabeçalho.
        s=re.sub(r'<header\b[^>]*>.*?</header\s*>', lambda m: re.sub(r'(?i)\bUbuntu(?: Desktop)?[ \t]+\d{2}\.\d{2}(?:\.\d+)?[ \t]+LTS\b','Ubuntu LTS',m.group(0)), s, flags=re.I|re.S)
        # Os cartões originais ficam intactos; acrescenta só um atalho em cada aula.
        def add_shortcut(m):
            article=m.group(0)
            lesson=re.search(r'href=["\'](?:\./)?aula(0[1-8])/index\.html["\']',article,re.I)
            if not lesson: return article
            extra=card_start+f'<a href="scripts/index.html#aula{lesson.group(1)}">Scripts da aula</a>'+card_end
            return re.sub(r'</article\s*>$',lambda _: extra+'</article>',article,flags=re.I)
        s=re.sub(r'<article\b[^>]*>.*?</article\s*>',add_shortcut,s,flags=re.I|re.S)
        # A navegação fica no início do conteúdo, antes da grade original.
        m=re.search(r'<main\b[^>]*>',s,re.I) or re.search(r'</header\s*>',s,re.I) or re.search(r'<body\b[^>]*>',s,re.I)
        if m:
            s=s[:m.end()]+'\n'+block+s[m.end():].lstrip('\n')
        else:
            sys.exit(f'ERRO: não localizei a abertura do conteúdo em {path}; nenhum arquivo foi gravado.')
    else:
        m=re.search(r'</body\s*>',s,re.I) or re.search(r'</html\s*>',s,re.I) or re.search(r'</main\s*>',s,re.I)
        if m: s=s[:m.start()].rstrip()+'\n'+block+s[m.start():]
        else: s=s.rstrip()+'\n'+block
    if not re.search(r'</html\s*>\s*$',s,re.I): s=s.rstrip()+'\n</html>'
    updates[path]=s.rstrip()+'\n'
augment(docs/'index.html','<h2>Estude, pratique e revise</h2><p>Escolha o material de apoio para Ubuntu LTS ou Windows.</p><nav aria-label="Materiais de apoio"><a href="scripts/index.html">Scripts didáticos</a><a href="resumo/index.html">Resumo das oito aulas</a><a href="scripts/index.html#revisao">Revisão final</a></nav>',home=True)
for i in range(1,9): augment(docs/f'aula{i:02}/index.html',nav('../')+card(i,'../'))
# Padroniza referências textuais nas páginas HTML, sem alterar URLs ou imagens embutidas.
# Referências históricas, links antigos e conteúdo incorporado são sinalizados para revisão.
legacy = re.compile(r"(?i)\bKali(?:[ \t]+Linux)?\b")
def normalize_text(text):
    # Preserve tags, scripts, styles, URLs and embedded data; normalize only plain visible text.
    parts = re.split(r'(<script\b[^>]*>.*?</script\s*>|<style\b[^>]*>.*?</style\s*>|<!--.*?-->|<[^>]+>)', text, flags=re.I|re.S)
    for j in range(0, len(parts), 2):
        parts[j] = re.sub(r'(?i)Ubuntu\s*[/–-]\s*Kali(?: Linux)?', 'Ubuntu', parts[j])
        parts[j] = re.sub(r'https?://[^\s<>]+|\bKali(?:[ \t]+Linux)?\b', lambda m: m.group(0) if m.group(0).lower().startswith(('http://','https://')) else 'Ubuntu', parts[j], flags=re.I)
    return ''.join(parts)
residual = []
for path in sorted(set(docs.rglob('*.html')) | set(updates)):
    before = updates.get(path)
    if before is None: before = path.read_text(encoding='utf-8-sig')
    after = normalize_text(before)
    if after != before: updates[path] = after
    if legacy.search(after): residual.append(path.relative_to(root))
if residual:
    print('AVISO: referências antigas em links, atributos, scripts ou metadados (revisão manual):')
    for path in residual: print('  ', path)
print('Atenção: PDFs, DOCX, PPTX e imagens incorporadas não são alterados; revise materiais antigos separadamente.')
for path, content in updates.items():
    unchanged = path.exists() and path.read_text(encoding='utf-8-sig') == content
    print(('SEM ALTERAÇÃO' if unchanged else 'ATUALIZAR' if path.exists() else 'CRIAR'),path.relative_to(root))
if missing: print('AVISO — scripts ausentes:',', '.join(sorted(set(missing))))
if not a.aplicar: print('Simulação: nada foi escrito. Use --aplicar para gravar.'); sys.exit(0)
for path,content in updates.items():
    if path.exists() and path.read_text(encoding='utf-8-sig')==content: continue
    path.parent.mkdir(parents=True,exist_ok=True); path.write_text(content,encoding='utf-8')
print('Concluído. Confira git diff e git status antes de publicar. Nenhum commit ou push foi executado.')
