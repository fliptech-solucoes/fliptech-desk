#!/usr/bin/env bash
# FlipTech Desk: aplica a marca no submódulo libs/hbb_common antes do build.
# O submódulo vem do projeto original, então a troca é feita aqui, no build,
# e não num commit dentro dele.
#
# Variáveis opcionais (segredos do repositório no GitHub):
#   FLIPTECH_SERVER  endereço do seu servidor (IP ou domínio). Vazio: usa o servidor público do RustDesk (só para teste).
#   FLIPTECH_KEY     chave pública do servidor (conteúdo de id_ed25519.pub).
set -euo pipefail

CFG="libs/hbb_common/src/config.rs"
APP_NAME="FlipTechDesk"   # sem espaço: o Windows usa esse nome no serviço e na pasta de instalação

if [ ! -f "$CFG" ]; then
  echo "Não achei $CFG. Faça checkout com submódulos (submodules: recursive)." >&2
  exit 1
fi

grep -q 'RwLock::new("RustDesk".to_owned())' "$CFG" || { echo "Padrão de APP_NAME não encontrado em $CFG" >&2; exit 1; }
sed -i "s/RwLock::new(\"RustDesk\".to_owned())/RwLock::new(\"${APP_NAME}\".to_owned())/" "$CFG"

if [ -n "${FLIPTECH_SERVER:-}" ]; then
  if [ -z "${FLIPTECH_KEY:-}" ]; then
    echo "FLIPTECH_SERVER definido sem FLIPTECH_KEY. Cadastre os dois segredos." >&2
    exit 1
  fi
  case "$FLIPTECH_SERVER$FLIPTECH_KEY" in
    *'"'*|*'\'*|*' '*) echo "Servidor ou chave com caractere inválido." >&2; exit 1 ;;
  esac
  python3 - "$CFG" <<'PY'
import os, re, sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
srv, key = os.environ["FLIPTECH_SERVER"].strip(), os.environ["FLIPTECH_KEY"].strip()
s, n1 = re.subn(r'pub const RENDEZVOUS_SERVERS: &\[&str\] = &\[[^\]]*\];',
                f'pub const RENDEZVOUS_SERVERS: &[&str] = &["{srv}"];', s)
s, n2 = re.subn(r'pub const RS_PUB_KEY: &str = "[^"]*";', f'pub const RS_PUB_KEY: &str = "{key}";', s)
if n1 != 1 or n2 != 1:
    sys.exit("Não consegui trocar servidor e chave em config.rs")
open(p, "w", encoding="utf-8").write(s)
PY
  echo "Servidor FlipTech embutido."
else
  echo "Sem FLIPTECH_SERVER: este build usa o servidor público do RustDesk (só para teste)."
fi

grep -n 'APP_NAME: RwLock\|RENDEZVOUS_SERVERS: \|RS_PUB_KEY: ' "$CFG"
