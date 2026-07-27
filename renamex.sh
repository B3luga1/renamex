renamex() {
  local do_lower=0 do_hyph=0 do_deacc=0 do_fix=0 add_date=0 dry=0 version=""
  
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -l|--lower) do_lower=1; shift;;
      -H|--hyphenate) do_hyph=1; shift;;
      -d|--deaccent) do_deacc=1; shift;;
      -s|--fix-seps) do_fix=1; shift;;
      -D|--date) add_date=1; shift;;
      -V|--version)
        if [[ -n "$2" && "$2" != -* ]]; then
          version="$2"; shift 2
        else
          echo "[error] -V|--version requiere un valor (ej. -V v1)"; return 1
        fi
        ;;
      -n|--dry-run) dry=1; shift;;
      -h|--help)
        cat <<'HELP'
renamex [opciones]
  -l, --lower         Minúsculas (UTF-8)
  -H, --hyphenate     Espacios → guiones (colapsa/recorta)
  -d, --deaccent      Quitar acentos (á→a, ñ→n)
  -s, --fix-seps      Normalizar separadores
  -D, --date          Añadir _YYYY-MM-DD (mtime)
  -V, --version vN    Añadir _vN (ej. _v1)
  -n, --dry-run       Vista previa (no cambia)
HELP
        return 0;;
      *) echo "[warn] opción desconocida: $1"; return 2;;
    esac
  done

  # Por defecto: minúsculas + guiones + fix
  if [[ $do_lower$do_hyph$do_fix$do_deacc$add_date == 00000 ]]; then
    do_lower=1; do_hyph=1; do_fix=1
  fi

  # Guardar opciones previas de shopt para no alterar el entorno
  local old_nullglob=$(shopt -p nullglob)
  local old_dotglob=$(shopt -p dotglob)
  shopt -s nullglob dotglob

  # Patrón de exclusión para proteger repositorios Git y archivos de sistema
  local skip_re='^(\.git|\.github|\.gitignore|\.gitattributes|\.gitmodules|node_modules|\.svn|\.hg)$'

  for f in *; do
    [[ "$f" == "." || "$f" == ".." ]] && continue
    [[ -e "$f" ]] || continue
    [[ "$f" =~ $skip_re ]] && continue   # Protege directorios/archivos de Git
    [[ -f "$f" ]] || continue           # Solo procesa archivos (protege carpetas)

    new="$f"

    # 1) Espacios → guiones
    if [[ $do_hyph -eq 1 ]]; then
      new=$(printf '%s' "$new" | sed -E 's/[[:space:]]+/-/g')
    fi

    # 2) Quitar acentos (vía iconv)
    if [[ $do_deacc -eq 1 ]]; then
      new=$(printf '%s' "$new" | iconv -f UTF-8 -t ASCII//TRANSLIT 2>/dev/null || printf '%s' "$new")
    fi

    # 3) Pasado a minúsculas nativo en Bash (ultrarrápido)
    if [[ $do_lower -eq 1 ]]; then
      new="${new,,}"
    fi

    # 4) Normalizar separadores
    if [[ $do_fix -eq 1 ]]; then
      new=$(printf '%s' "$new" | sed -E '
        s/-{2,}/-/g;                 # --- → -
        s/_-+/-/g; s/-+_/-/g;         # _- o -_ → -
        s/_+/_/g;                     # __ → _
        s/^-+//; s/-+$//;             # recorta guiones en bordes
        s/^_+//; s/_+$//;             # recorta underscores en bordes
      ')
    fi

    # 5) Añadir _YYYY-MM-DD y/o _vN antes de la extensión
    if [[ $add_date -eq 1 || -n "$version" ]]; then
      if [[ "$new" == *.* && "$new" != .* ]]; then
        base="${new%.*}"; ext="${new##*.}"
      else
        base="$new"; ext=""
      fi

      if [[ $add_date -eq 1 ]]; then
        d=$(date -r "$f" +%F 2>/dev/null)
        [[ -z "$d" ]] && d=$(date +%F)
        base="${base}_${d}"
      fi
      if [[ -n "$version" ]]; then
        base="${base}_${version}"
      fi

      if [[ -n "$ext" && "$ext" != "$new" ]]; then
        new="${base}.${ext}"
      else
        new="${base}"
      fi
    fi

    [[ "$new" == "$f" ]] && continue

    # Evitar sobrescritura creando copias progresivas (_dup1, _dup2...)
    target="$new"
    if [[ -e "$target" ]]; then
      i=1
      if [[ "$new" == *.* && "$new" != .* && -f "$f" ]]; then
        base="${new%.*}"; ext="${new##*.}"
        while [[ -e "${base}_dup${i}.${ext}" ]]; do ((i++)); done
        target="${base}_dup${i}.${ext}"
      else
        while [[ -e "${new}_dup${i}" ]]; do ((i++)); done
        target="${new}_dup${i}"
      fi
      echo "[warn] existe '$new' → usando '$(basename -- "$target")'"
    fi

    if [[ $dry -eq 1 ]]; then
      printf '[preview] %s -> %s\n' "$f" "$target"
    else
      mv -v -- "$f" "$target"
    fi
  done

  # Restaurar estado previo del shell
  eval "$old_nullglob"
  eval "$old_dotglob"
}
