#!/usr/bin/env bash
# Download third-party KiCad symbol/footprint/3D libraries into ./<name>/
set -euo pipefail
cd "$(dirname "$0")"

PROXY="${KICAD_LIBS_PROXY:-socks5h://127.0.0.1:1084}"
export GIT_TERMINAL_PROMPT=0

# 直连失败时回退到代理，返回需要使用的 git 命令前缀
pick_git() {
	local url=$1
	if timeout 20 git ls-remote --exit-code "$url" HEAD >/dev/null 2>&1; then
		GIT=(git)
	else
		echo "direct network failed, retry via $PROXY: $url" >&2
		GIT=(git -c "http.proxy=$PROXY" -c "https.proxy=$PROXY")
	fi
}

# sync_repo <dir> <url> <branch> [sparse dirs...]
sync_repo() {
	local dir=$1 url=$2 branch=$3
	shift 3
	pick_git "$url"
	if [ -d "$dir/.git" ]; then
		"${GIT[@]}" -C "$dir" fetch --depth 1 origin "$branch"
		"${GIT[@]}" -C "$dir" checkout -f -B "$branch" FETCH_HEAD
	else
		local -a opts=(--depth 1 --branch "$branch")
		if [ "$#" -gt 0 ]; then
			opts+=(--filter=blob:none --sparse)
		fi
		"${GIT[@]}" clone "${opts[@]}" "$url" "$dir"
	fi
	if [ "$#" -gt 0 ]; then
		"${GIT[@]}" -C "$dir" sparse-checkout init --cone
		"${GIT[@]}" -C "$dir" sparse-checkout set "$@"
	fi
	echo "[ok] $dir"
}

# 社区转换版 Adafruit 库（Adafruit 官方无 KiCad 仓库）
sync_repo adafruit https://github.com/enkhbold470/adafruit-kicad-pcm.git main
sync_repo sparkfun https://github.com/sparkfun/SparkFun-KiCad-Libraries.git main
sync_repo seeed https://github.com/Seeed-Studio/OPL_Kicad_Library.git master
# Olimex 仓库的 Old/ 目录是历史旧版，只取当前组件、封装和 3D 模型
sync_repo olimex https://github.com/OLIMEX/KiCAD.git master \
	KiCAD_Components KiCAD_Footprints
sync_repo digikey https://github.com/Digi-Key/digikey-kicad-library.git master

# Olimex 封装普遍用 ${KISYS3DMOD}/xxx 引用自带的 OLIMEX_3Dmodels，
# KISYS3DMOD 要留给官方 3D 库，因此把实际存在的模型改到 ${OLIMEXFOOTPATH} 下
python3 - <<'PY'
import re
from pathlib import Path

root = Path('olimex/KiCAD_Footprints')
models = root / 'OLIMEX_3Dmodels'
if models.is_dir():
    files = [p for p in models.rglob('*') if p.is_file()]
    by_rel = {p.relative_to(models).as_posix() for p in files}
    by_low = {}
    for p in files:
        by_low.setdefault(p.name.lower(), []).append(p.relative_to(models).as_posix())
    pat = re.compile(r'\(model\s+(?:"([^"]*)"|([^\s\)]+))')

    def map_model(rest):
        if rest in by_rel:
            return rest
        hits = by_low.get(Path(rest).name.lower(), [])
        return hits[0] if len(hits) == 1 else None

    fixed = 0
    for fp in root.rglob('*.kicad_mod'):
        text = fp.read_text(encoding='utf-8')

        def repl(m):
            nonlocal fixed
            quoted, bare = m.group(1), m.group(2)
            val = quoted if quoted is not None else bare
            if not val.startswith('${KISYS3DMOD}/'):
                return m.group(0)
            rel = map_model(val[len('${KISYS3DMOD}/'):])
            if rel is None:
                return m.group(0)
            new = '${OLIMEXFOOTPATH}/OLIMEX_3Dmodels/' + rel
            fixed += 1
            if quoted is not None or any(c.isspace() for c in new):
                return f'(model "{new}"'
            return f'(model {new}'

        new = pat.sub(repl, text)
        if new != text:
            fp.write_text(new, encoding='utf-8')
    print(f'[ok] olimex 3D model refs rewritten: {fixed}')
PY
