#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

echo "[1/5] Removing old unsloth from Python 3.14..."
pip uninstall -y unsloth >/dev/null 2>&1 || true

echo "[2/5] Installing Python 3.12 and build tools..."
pkg update -y && pkg upgrade -y
pkg install -y tur-repo
pkg install -y python3.12 curl git nodejs-lts uv clang cmake make rust binutils pkg-config openssl libffi

PY312="$(command -v python3.12 || true)"
if [ -z "$PY312" ]; then
  echo "ERROR: python3.12 was not found after install."
  exit 1
fi
echo "Using: $($PY312 --version) at $PY312"

echo "[3/5] Preparing dummy llama.cpp folder..."
mkdir -p "$HOME/fake-llama-cpp"
echo "[4/5] Downloading and running Unsloth installer (no PyTorch)..."
curl -fsSL https://raw.githubusercontent.com/unslothai/unsloth/main/install.sh -o "$HOME/install.sh"
chmod +x "$HOME/install.sh"

UNSLOTH_NO_TORCH=1 \
UNSLOTH_SKIP_AUTOSTART=1 \
UNSLOTH_PYTHON="$PY312" \
UNSLOTH_LOCAL_LLAMA_CPP_DIR="$HOME/fake-llama-cpp" \
bash "$HOME/install.sh" --no-torch --with-llama-cpp-dir "$HOME/fake-llama-cpp"

echo "[5/5] Creating launcher ~/start-studio.sh..."
cat <<'RUN' > "$HOME/start-studio.sh"
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock || true
exec "$HOME/.unsloth/studio/unsloth_studio/bin/unsloth" studio -H 127.0.0.1 -p 8888
RUN
chmod +x "$HOME/start-studio.sh"

echo "Done! Start anytime with: ~/start-studio.sh"
echo "Then open: http://127.0.0.1:8888"
