#!/usr/bin/env bash
# Versão Linux/macOS do convert.ps1: Word (opcional) -> Markdown -> repertoire-data.js -> gap report.
set -euo pipefail
cd "$(dirname "$0")"

echo ">> Iniciando processo de automacao..."

# Passo 1: converte o .docx mais recente de raw_songbook/ (pasta fora do git).
# Sem .docx, pula: arranjos/amores/ fica como está e o resto do build segue.
docx_file=$(ls -t raw_songbook/*.docx 2>/dev/null | grep -v '/~\$' | head -n 1 || true)  # ignora lock do Word (~$x.docx)
if [[ -n "$docx_file" ]]; then
  command -v pandoc >/dev/null || { echo "  [ERROR] pandoc nao encontrado (instale pelo gerenciador de pacotes: pacman, apt, brew...)"; exit 1; }
  echo "  - Arquivo mais recente encontrado: $(basename "$docx_file")"
  pandoc -f docx -t gfm -o raw_songbook/songbook.md "$docx_file"
  (cd scripts && uv run sync_amores_from_word.py)
else
  echo "  - Nenhum .docx em raw_songbook/: pulando sync do Word (arranjos/amores/ mantido)"
fi

# Passo 2: gera os dados do player e o relatório de gaps.
echo ">> Executando scripts Python..."
(cd scripts && uv run compile_repertoire_data.py && uv run repertoire_gaps.py)

echo "** Processo concluido com sucesso! **"
