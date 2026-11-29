#!/usr/bin/env bash
# Inventário somente leitura da faxina local: worktrees, branches e stashes.
# Uso: inventario.sh <pasta-temporaria> [base]  (rodar na raiz do repositório; base padrão: origin/HEAD, ou origin/main)
# Saída: linhas separadas por TAB, com o tipo na primeira coluna.
#   WT      caminho  branch  sujos  commits_fora_base  pr  nao_enviados  tamanho  horas_sem_uso  veredito
#   BR      branch  commits_fora_base  pr  nao_enviados  ultimo_commit  veredito
#   STASH   indice  data  branch_origem  resumo  arquivos  pr_da_branch
#   SUJO    caminho  linha_do_status
# Vereditos: SEGURO (nada se perde), REVISAR (pode haver trabalho único), EM_USO (branch de worktree),
# RECENTE (worktree mexido há menos de 12 horas, possivelmente com uma sessão aberta).
set -u

tmp="${1:?informe uma pasta temporária}"
mkdir -p "$tmp"

git fetch -q origin --prune 2>/dev/null
base="${2:-$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/main)}"
raiz=$(git rev-parse --show-toplevel)

: > "$tmp/prs.tsv"
if command -v gh >/dev/null 2>&1; then
  gh pr list --state all --limit 5000 --json number,state,headRefName,headRefOid \
    --jq '.[] | [.headRefName, .state, .headRefOid, .number] | @tsv' > "$tmp/prs.tsv" 2>/dev/null
fi

estado_pr() {
  awk -F'\t' -v b="$1" '$1 == b { print $2 " #" $4 }' "$tmp/prs.tsv" | sort | tail -1
}

contido_em_pr() {
  local ref="$1" nome="$2" oid
  for oid in $(awk -F'\t' -v b="$nome" '$1 == b { print $3 }' "$tmp/prs.tsv"); do
    git cat-file -e "$oid" 2>/dev/null || continue
    [ "$(git rev-list --count "$oid..$ref")" = 0 ] && return 0
  done
  return 1
}

nao_enviados() {
  local ref="$1" nome="$2"
  if git rev-parse -q --verify "refs/remotes/origin/$nome" >/dev/null; then
    git rev-list --count "origin/$nome..$ref"
  else
    echo "sem_remoto"
  fi
}

veredito() {
  local ref="$1" nome="$2" sujos="$3" fora pend
  fora=$(git rev-list --count "$base..$ref")
  pend=$(nao_enviados "$ref" "$nome")
  if [ "$sujos" != 0 ]; then echo REVISAR; return; fi
  if [ "$fora" = 0 ] || [ "$pend" = 0 ]; then echo SEGURO; return; fi
  if [ -n "$nome" ] && contido_em_pr "$ref" "$nome"; then echo SEGURO; return; fi
  if [ -n "$(git branch -r --contains "$ref" 2>/dev/null | head -1)" ]; then echo SEGURO; return; fi
  echo REVISAR
}

git worktree list --porcelain | awk '/^worktree /{ sub(/^worktree /, ""); print }' | while read -r wt; do
  [ "$wt" = "$raiz" ] && continue
  # A data do index é lida antes de qualquer status, porque o status reescreve o index.
  gd=$(git -C "$wt" rev-parse --absolute-git-dir)
  mt=$(stat -f %m "$gd/index" 2>/dev/null || stat -c %Y "$gd/index" 2>/dev/null || stat -f %m "$gd/HEAD" 2>/dev/null || stat -c %Y "$gd/HEAD")
  horas=$(( ($(date +%s) - mt) / 3600 ))
  ramo=$(git -C "$wt" symbolic-ref --short -q HEAD || true)
  sujos=$(git --no-optional-locks -C "$wt" status --porcelain | wc -l | tr -d ' ')
  git --no-optional-locks -C "$wt" status --porcelain | sed "s#^#SUJO	$wt	#"
  fora=$(git -C "$wt" rev-list --count "$base..HEAD")
  pr=""; pend="detached"
  if [ -n "$ramo" ]; then
    pr=$(estado_pr "$ramo")
    pend=$(nao_enviados "$(git -C "$wt" rev-parse HEAD)" "$ramo")
  fi
  tam=$(du -sh "$wt" 2>/dev/null | cut -f1)
  v=$(veredito "$(git -C "$wt" rev-parse HEAD)" "$ramo" "$sujos")
  [ "$horas" -lt 12 ] && v=RECENTE
  printf 'WT\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$wt" "${ramo:-(detached)}" "$sujos" "$fora" "${pr:--}" "$pend" "$tam" "$horas" "$v"
done

atual=$(git branch --show-current)
git for-each-ref refs/heads --format='%(refname:short)' | while read -r b; do
  [ "origin/$b" = "$base" ] && continue
  [ "$b" = "$atual" ] && continue
  # A referência completa evita a ambiguidade de uma branch com o mesmo nome de uma pasta (como `docs`).
  ref="refs/heads/$b"
  fora=$(git rev-list --count "$base..$ref")
  pr=$(estado_pr "$b")
  pend=$(nao_enviados "$ref" "$b")
  data=$(git log -1 --format='%ad %s' --date=short "$ref" -- | cut -c1-90)
  if git worktree list --porcelain | grep -qx "branch $ref"; then
    v=EM_USO
  else
    v=$(veredito "$ref" "$b" 0)
  fi
  printf 'BR\t%s\t%s\t%s\t%s\t%s\t%s\n' "$b" "$fora" "${pr:--}" "$pend" "$data" "$v"
done

n=$(git stash list | wc -l | tr -d ' ')
i=0
while [ "$i" -lt "$n" ]; do
  s="stash@{$i}"
  origem=$(git log -1 -g --format=%gs "$s" | sed -E 's/^(WIP on|On) ([^:]+):.*/\2/')
  data=$(git log -1 --format=%cd --date=short "$s")
  resumo=$(git stash show --shortstat "$s" 2>/dev/null | tail -1 | sed 's/^ *//')
  arqs=$(git stash show --name-only "$s" 2>/dev/null | head -5 | tr '\n' ' ')
  pr=$(estado_pr "$origem")
  printf 'STASH\t%s\t%s\t%s\t%s\t%s\t%s\n' "$i" "$data" "$origem" "$resumo" "$arqs" "${pr:--}"
  i=$((i + 1))
done