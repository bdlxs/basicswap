#!/bin/bash
# Installs BasicSwap with BXL and BTC light wallets, for Linux x86_64. Unofficial beta, not audited.
#   ./bxl/install.sh [folder]      default folder: ~/bxl-swap
set -eu; umask 077
src=$(cd "$(dirname "$0")/.." && pwd); dir=${1:-$HOME/bxl-swap}
[ "$(uname -sm)" = "Linux x86_64" ] || { echo "Only Linux x86_64 has been tested."; exit 1; }
[ "$(id -u)" != 0 ] || { echo "Do not run this as root."; exit 1; }
[ ! -e "$dir" ] || { echo "$dir already exists, nothing was changed."; exit 1; }
miss=""; for c in python3 gcc g++ pkg-config gpg; do command -v $c > /dev/null || miss="$miss $c"; done
python3 -c 'import venv, ensurepip' 2> /dev/null || miss="$miss python3-venv"
[ -z "$miss" ] || { echo "Missing:$miss"
  echo "Debian/Ubuntu: sudo apt install python3-venv libpython3-dev gnupg pkg-config gcc g++ libc-dev"; exit 1; }

cat <<'T'

  BETA - NOT AUDITED. No swap has ever been made with real coins using this BXL version.
  A defect can lose your coins for good, and nobody can refund you.
  Never put in more than you accept to lose: 0.0001 BTC per swap at most is advised.

T
read -rp "Type YES to continue: " r; [ "$r" = YES ] || exit 1
ask() { # ask VARIABLE "what for"
  local a b; read -rsp "Choose a password for $2: " a; echo; read -rsp "Again: " b; echo
  [ -n "$a" ] && [ "$a" = "$b" ] || { echo "Empty or different passwords."; exit 1; }
  printf -v "$1" %s "$a"
}
ask p1 "the wallet"
ask p2 "the web page (another one, it is less protected)"
[ "$p1" != "$p2" ] || { echo "Use two different passwords."; exit 1; }

trap '[ $? = 0 ] || echo "Not finished. Look at the error above; delete $dir before trying again."' EXIT
mkdir -p "$dir"; python3 -m venv "$dir/venv"; pip="$dir/venv/bin/pip --disable-pip-version-check -q"
echo "Installing (a few minutes)..."
(cd "$src" && $pip install -r requirements-build.txt --require-hashes &&
  $pip install -r requirements.txt --require-hashes --no-build-isolation && $pip install --no-build-isolation .)
echo "Creating the wallets. Write the recovery phrase on paper: it is shown only once."
# The web password is read from stdin, to stay out of the process list
printf '%s\n' "$p2" | WALLET_ENCRYPTION_PWD="$p1" "$dir/venv/bin/basicswap-prepare" --mainnet --datadir="$dir/data" \
  --withcoin=bitcoin,bdlxs --btc-mode=electrum --client-auth-password
# Most of Particl's own seed addresses did not answer on 28 December 2026
sed -i '1i addnode=147.93.130.110:51738\naddnode=[2a03:b0c0:3:e0::a0:9001]:51738' "$dir/data/particl/particl.conf"
cat > "$dir/start.sh" <<T
#!/bin/bash
# Ctrl+C stops it. Never stop it during a swap: refunds are only made while it runs.
echo "Open http://127.0.0.1:12700 in a browser"
exec "$dir/venv/bin/basicswap-run" --datadir="$dir/data"
T
chmod 700 "$dir/start.sh"
echo; echo "Done. Start with: $dir/start.sh"
