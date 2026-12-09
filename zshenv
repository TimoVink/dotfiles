# Reset PATH
export PATH="$HOME/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games"

# Initialize homebrew
if [ -d "/opt/homebrew" ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Add krew to PATH for kubectl plugins
if [ -d "$HOME/.krew" ]; then
  export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
fi

# If on WSL, add Windows utils to our PATH
if grep -iqE "(Microsoft|WSL)" /proc/version &> /dev/null; then
  export PATH="$PATH:/mnt/c/Windows/System32:/mnt/c/Windows"
  export PATH="$PATH:/mnt/c/Windows/System32/WindowsPowerShell/v1.0"

  DOCKER_DIR="/mnt/c/Program Files/Docker/Docker/resources/bin"
  if [ -d "$DOCKER_DIR" ]; then
    export PATH="$PATH:$DOCKER_DIR"
  fi

  VSCODE_DIR="/mnt/c/Program Files/Microsoft VS Code/bin"
  if [ ! -d "$VSCODE_DIR" ]; then
    VSCODE_DIR="$(wslpath "$(cmd.exe /C "echo %LOCALAPPDATA%" 2>/dev/null | tr -d '\r')")/Programs/Microsoft VS Code/bin"
  fi
  if [ -d "$VSCODE_DIR" ]; then
    export PATH="$PATH:$VSCODE_DIR"
  fi
fi

# Set up dotnet tools PATH
if [ -x "$(command -v dotnet)" ]; then
  export PATH="$PATH:$HOME/.dotnet/tools"
fi

# Set up Go
if [ -d /usr/local/go/bin ]; then
  export PATH="/usr/local/go/bin:$PATH"
fi
if [ -d "${GOPATH:-$HOME/go}/bin" ]; then
  export PATH="$PATH:${GOPATH:-$HOME/go}/bin"
fi

# Set up rust
if [ -d "$HOME/.cargo" ]; then
  export PATH="$HOME/.cargo/bin:$PATH"
fi

# Set up opencode
if [ -d "$HOME/.opencode/bin" ]; then
  export PATH="$HOME/.opencode/bin:$PATH"
fi

# Set up snowflake cli
if [ -d "$HOME/.local/share/snowflake-cli/bin" ]; then
  export PATH="$HOME/.local/share/snowflake-cli/bin:$PATH"
fi

# Set up dagster
if [ -d "$HOME/.dagster" ]; then
  export DAGSTER_HOME="$HOME/.dagster"
fi

# Set up claude
if [ -x "$(command -v claude)" ]; then
  export CLAUDE_CODE_MAX_OUTPUT_TOKENS=128000
fi

# Set up beads
if [ -x "$(command -v bd)" ]; then
  export BEADS_DIR="$HOME/beads/.beads"
fi

# Opt out of telemetry
export DO_NOT_TRACK=1

# Use system certificates in python and node based tools
if [ -f /etc/ssl/certs/ca-certificates.crt ]; then
  export OPENSSL_CONF=/usr/lib/ssl/openssl.cnf
  export REQUESTS_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt
  export HTTPLIB2_CA_CERTS=/etc/ssl/certs/ca-certificates.crt
  export NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt
  export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
fi

# Set default editor
export VISUAL=micro
export EDITOR="$VISUAL"

# Profile and local overrides
[ -f "$HOME/.zshenv.profile" ] && source "$HOME/.zshenv.profile"
[ -f "$HOME/.zshenv.local" ] && source "$HOME/.zshenv.local"
