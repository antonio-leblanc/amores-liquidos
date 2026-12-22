# Amores Líquidos & Carnaval — Player & Partituras

Player de música + partituras em texto (solfejo) pra estudar o repertório de fanfarra/bloco. Site estático no GitHub Pages: <http://antonioleblanc.com/amores-liquidos/>.

Dois repertórios:

1. **Amores Líquidos** — arranjos extraídos do Songbook oficial (Word) pra `arranjos/amores/`.
2. **Carnaval** — arranjos novos escritos à mão em Markdown em `arranjos/carnaval/`. É onde está o trabalho hoje (ver `docs/gap-report.md`).

## Como funciona

```
playlists/*.yml  ─┐
arranjos/**/*.md ─┼─> scripts/compile_repertoire_data.py ─> repertoire-data.js ─> index.html
music/*.mp3      ─┘
```

- **Fonte da verdade**: `playlists/amores.yml` e `playlists/carnaval.yml` (`Songs`, `Playlists`, e `Medleys` no Amores).
- **Slug** é a chave de tudo: `music/{slug}.mp3`, `arranjos/{repertorio}/{slug}/{instrumento}.md`.
- Instrumentos: `sax_alto.md` (Eb), `trombone.md` (C), `trompete___tenor.md` (Bb) — ou `trompete.md` / `sax_tenor.md` separados.
- `repertoire-data.js` é **gerado**: não editar à mão.

## Fluxo de trabalho

Setup (uma vez): `uv` instalado; `pandoc` só se for sincronizar o Word.

```bash
./convert.sh          # Linux/macOS
.\convert.ps1         # Windows (exige o .docx; não gera o gap report)
```

O `convert.sh`:

1. Se houver `.docx` em `raw_songbook/` (pasta fora do git), converte com pandoc e recria `arranjos/amores/` do zero. Sem `.docx`, pula esse passo.
2. Regera `repertoire-data.js` e `docs/gap-report.md` (músicas sem partitura, partituras sem música, mp3s órfãos).

**Rode depois de qualquer mudança em `playlists/`, `arranjos/` ou `music/`** — senão o site não enxerga.

### Adicionar material

- **Áudio**: `music/{slug}.mp3`.
- **Arranjo Carnaval**: `arranjos/carnaval/{slug}/{instrumento}.md`.
- **Playlist/Medley**: editar o YAML. `cd scripts && uv run repertoire_gaps.py --fix-orphans` põe mp3s fora de playlist no `Songs:` do Carnaval em ordem alfabética.
- **Transposição** (experimental, via Gemini, precisa de `GEMINI_API_KEY` em `scripts/.env`): `cd scripts && uv run transpose_melody.py {slug}` gera os outros instrumentos a partir de um. Usa `prompts/especialista_amores.md` como contexto.

### Rodar local

```bash
python -m http.server 8000     # ou: npx http-server .
```

### Testes

```bash
cd scripts && uv run --with pytest pytest -q
```

## Estrutura

```
index.html               # app: escolhe template desktop ou mobile (breakpoint 768px)
js/app-init.js           # monta o template e carrega o front certo
style.css                # base + temas por playlist (desktop e mobile)
script.js                # front desktop (duas colunas)
js/mobile-home.js + css/mobile-home.css   # front mobile (Home / Lista / Partitura)
js/audio-player.js, js/melody-viewer.js, js/playlist-ui.js   # módulos compartilhados
repertoire-data.js       # GERADO
playlists/               # YAML (fonte da verdade)
arranjos/amores|carnaval # partituras .md
music/                   # mp3
prompts/                 # prompt do especialista de arranjos (fonte única)
scripts/                 # Python (uv): sync Word, compile, gaps, transposição
docs/                    # visão, todo, ideias, gap report
convert.sh / convert.ps1 # build
```

## Para agentes de IA

- Protocolo em `AGENTS.md`.
- Não editar `repertoire-data.js`, `docs/gap-report.md` nem `arranjos/amores/` à mão: são gerados.
- Os dois fronts (desktop e mobile) são usados de verdade: mudança de UI precisa funcionar nos dois.
