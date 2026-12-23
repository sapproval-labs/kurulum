#!/bin/bash
# Mac side of the Sapproval setup when Claude runs it (/kurulum:kur, or MAC.md pasted into the Code tab). One short step
# per call and no question on the terminal: Claude asks the user, macOS' own windows ask for the password.
#   mac.sh               what is ready; last line "EKSIK: git node claude" or "EKSIK: yok"
#   mac.sh git           opens Apple's window for the command line tools (Git)
#   mac.sh node          downloads the official Node.js package and opens it in Installer
#   mac.sh claude        installs the claude command line with Anthropic's own script
#   mac.sh kur <kod>     runs kur.js next to this file and opens the settings screen
# Must run on macOS' own bash 3.2. The Terminal setup is another file: installer/kurulum-mac.sh.

MIN_NODE_MAJOR=22
MIN_NODE_MINOR=19
NODE_DIST='https://nodejs.org/dist/latest-v24.x'

die() { echo "HATA: $1"; exit 1; }

# /usr/bin/git only offers to install the command line tools until they are there: asking it would open that window.
git_ok() {
  local g
  g="$(command -v git)" || return 1
  if [ "$g" = /usr/bin/git ] && ! xcode-select -p >/dev/null 2>&1; then return 1; fi
  git --version >/dev/null 2>&1
}

node_ok() {
  local v major minor
  v="$(node --version 2>/dev/null)" || return 1
  v="${v#v}"
  major="${v%%.*}"
  minor="${v#*.}"
  minor="${minor%%.*}"
  case "$major$minor" in ''|*[!0-9]*) return 1 ;; esac
  [ "$major" -gt "$MIN_NODE_MAJOR" ] || { [ "$major" -eq "$MIN_NODE_MAJOR" ] && [ "$minor" -ge "$MIN_NODE_MINOR" ]; }
}

macos_ok() {
  local v major minor
  v="$(sw_vers -productVersion 2>/dev/null)"
  major="${v%%.*}"
  minor="${v#*.}"
  minor="${minor%%.*}"
  case "$major" in ''|*[!0-9]*) return 0 ;; esac
  case "$minor" in ''|*[!0-9]*) minor=0 ;; esac
  [ "$major" -gt 13 ] || { [ "$major" -eq 13 ] && [ "$minor" -ge 5 ]; }
}

check() {
  local need=''
  if git_ok; then echo '✓ Git'; else echo '- Git yok'; need="$need git"; fi
  if node_ok; then echo "✓ Node.js $(node --version)"; else echo "- Node.js yok ya da eski (en az $MIN_NODE_MAJOR.$MIN_NODE_MINOR gerekli)"; need="$need node"; fi
  if command -v claude >/dev/null 2>&1; then echo '✓ Claude Code komut satırı'; else echo '- Claude Code komut satırı yok'; need="$need claude"; fi
  echo "EKSIK:${need:- yok}"
}

install_git() {
  if git_ok; then echo '✓ Git zaten kurulu'; return; fi
  xcode-select --install >/dev/null 2>&1
  echo 'PENCERE: Apple penceresi açıldı. "Yükle"ye basın; indirme birkaç dakika sürer.'
}

# The official package of nodejs.org, checked against its published sha256. It stays in the temporary folder: Installer
# still reads it after this script ends.
install_node() {
  local line sum name dir
  if node_ok; then echo '✓ Node.js zaten kurulu'; return; fi
  line="$(curl -fsSL "$NODE_DIST/SHASUMS256.txt" | grep '\.pkg$' | head -n 1)"
  sum="${line%% *}"
  name="${line##* }"
  case "$name" in node-v*.pkg) ;; *) die 'Node.js indirilemedi. İnternet bağlantınızı kontrol edin.' ;; esac
  dir="$(mktemp -d "${TMPDIR:-/tmp}/sapproval-node.XXXXXX")" || die 'Geçici klasör oluşturulamadı.'
  curl -fsSL -o "$dir/$name" "$NODE_DIST/$name" || die 'Node.js indirilemedi. İnternet bağlantınızı kontrol edin.'
  if [ "$(shasum -a 256 "$dir/$name" | cut -d ' ' -f 1)" != "$sum" ]; then
    rm -rf "$dir"
    die 'İndirilen Node.js dosyası doğrulanamadı; açılmadı.'
  fi
  open "$dir/$name" || die 'Node.js kurulum penceresi açılamadı.'
  echo 'PENCERE: Node.js kurulum penceresi açıldı. Adımları geçin; Mac parolanızı o pencereye yazın.'
}

install_claude() {
  local dir
  if command -v claude >/dev/null 2>&1; then echo '✓ Claude Code komut satırı zaten kurulu'; return; fi
  dir="$(mktemp -d "${TMPDIR:-/tmp}/sapproval-claude.XXXXXX")" || die 'Geçici klasör oluşturulamadı.'
  curl -fsSL https://claude.ai/install.sh -o "$dir/install.sh" || die 'Claude Code indirilemedi. İnternet bağlantınızı kontrol edin.'
  /bin/bash "$dir/install.sh" || die 'Claude Code kurulamadı.'
  rm -rf "$dir"
  hash -r
  command -v claude >/dev/null 2>&1 || die 'Claude Code kuruldu ama bulunamadı.'
  echo '✓ Claude Code komut satırı kuruldu'
}

main() {
  local here
  [ "$(uname -s)" = Darwin ] || die 'Bu bilgisayar Mac değil.'
  macos_ok || die "macOS $(sw_vers -productVersion) desteklenmiyor; macOS 13.5 veya üstü gerekir."
  # A session started before the programs were installed does not have their folders on PATH.
  export PATH="$HOME/.local/bin:$PATH:/usr/local/bin:/opt/homebrew/bin"
  here="$(cd "$(dirname "$0")" && pwd)"
  case "${1:-}" in
    '') check ;;
    git) install_git ;;
    node) install_node ;;
    claude) install_claude ;;
    kur) shift; node_ok || die 'Node.js yok ya da eski.'; node "$here/kur.js" --ayarlar "$@" ;;
    *) die "Bilinmeyen adım: $1" ;;
  esac
}

main "$@"
