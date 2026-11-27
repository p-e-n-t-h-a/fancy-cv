# Shared by the scripts in this folder: `source "$(dirname "$0")/common.sh"`.
# Moves to the repository root and sets:
#   name, version   from typst.toml
#   packages_dir    Typst's local package folder (where @local/... is looked up)

cd "$(dirname "${BASH_SOURCE[0]}")/.."

name=$(sed -n 's/^name *= *"\(.*\)"/\1/p' typst.toml)
version=$(sed -n 's/^version *= *"\(.*\)"/\1/p' typst.toml)

# Same lookup as Typst: $TYPST_PACKAGE_PATH, else <data-dir>/typst/packages
if [[ -n "${TYPST_PACKAGE_PATH:-}" ]]; then
  packages_dir=$TYPST_PACKAGE_PATH
else
  case "$(uname -s)" in
    Darwin) data_dir="$HOME/Library/Application Support" ;;
    MINGW* | MSYS* | CYGWIN*) data_dir=$APPDATA ;;
    *) data_dir=${XDG_DATA_HOME:-$HOME/.local/share} ;;
  esac
  packages_dir="$data_dir/typst/packages"
fi

is_version() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; }

# The development version: what typst.toml and the template say between releases
dev_version=0.0.0

# Latest release tag as a version (e.g. 0.1.0), empty without tags
latest_release() { git tag --list 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname 2>/dev/null | head -n1 | sed 's/^v//'; }

# The versions the README mentions (imports, install paths, clone command,
# install commands)
readme_versions() {
  grep -oE "($name[:/-]|--branch v|install(\.sh)? v)[0-9]+\.[0-9]+\.[0-9]+" README.md | grep -oE '[0-9]+\.[0-9]+\.[0-9]+$' | sort -u
}

# set_version <old> <new> <files…>: replaces the version in typst.toml, imports,
# install paths, archive names, the clone command and install commands
set_version() {
  local old=${1//./\\.} new=$2
  shift 2
  perl -pi -e "s/^version = \"$old\"/version = \"$new\"/; s/($name[:\\/-])$old\\b/\${1}$new/g; s/(--branch v|install(?:\\.sh)? v)$old\\b/\${1}$new/g" "$@"
}
