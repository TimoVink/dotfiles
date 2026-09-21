# Reset PATH
export PATH="$HOME/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games"

# Configure oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"
export ZSH_CUSTOM="$HOME/.dotfiles/oh-my-zsh/custom"

ZSH_DISABLE_COMPFIX=true
ZSH_THEME="powerlevel10k/powerlevel10k"

POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(dir virtualenv)
POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(status command_execution_time time date)
POWERLEVEL9K_PROMPT_ON_NEWLINE=true
POWERLEVEL9K_PROMPT_ADD_NEWLINE=true
POWERLEVEL9K_DATE_FORMAT=%D{%Y-%m-%d}

plugins=(
  git
  kubectl
  npm
  uv
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-uv-env
)

source $ZSH/oh-my-zsh.sh

# Initialize homebrew
if [ -d "/opt/homebrew" ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Add kubectl autocompletions and helpers
if [ -x "$(command -v kubectl)" ]; then
  source <(kubectl completion zsh 2>/dev/null)
  alias k=kubectl
  function kw { watch -n1 -t -d kubectl "$@" }
  function kenv { kubectl config use-context eks-${1}-${2} }

  if [ -d "$HOME/.krew" ]; then
    export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
  fi
fi

# Add aliases for minikube
if [ -x "$(command -v minikube)" ]; then
  function mk { minikube kubectl -- "$@" }
fi

# Add autocompletion and aliases for hashicorp tools
autoload -U +X bashcompinit && bashcompinit
if [ -x "$(command -v terraform)" ]; then
  alias tf=terraform
fi
for tool in vault terraform packer; do
  if [ -x "$(command -v $tool)" ]; then
    complete -o nospace -C "$(which $tool)" $tool
  fi
done

# Set up nvm
if [ -d "$HOME/.nvm" ]; then
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
fi

# Add autocompletion and aliases for the AWS CLI
if [ -x "$(command -v aws)" ]; then
  complete -C "$(which aws_completer)" aws
  function ec2 {
	local attempt=1
	local max_attempt=100
	while (( attempt <= max_attempt )); do
	  aws ssm start-session --target $1 "${@:2}"
	  local status=$?
	  if (( status == 254 )); then
	    echo "Instance not ready (attempt $attempt/$max_attempt)"
	    (( attempt++ ))
	    sleep 10
	  else
	    return $status
	  fi
	done
	echo "Giving up"
	return 254
  }
fi

# If on WSL, add Windows utils to our PATH
if grep -iqE "(Microsoft|WSL)" /proc/version &> /dev/null; then
  export PATH="$PATH:/mnt/c/Windows/System32:/mnt/c/Windows"
  export PATH="$PATH:/mnt/c/Windows/System32/WindowsPowerShell/v1.0"

  DOCKER_DIR="/mnt/c/Program Files/Docker/Docker/resources/bin"
  if [ -d $DOCKER_DIR ]; then
    export PATH="$PATH:$DOCKER_DIR"
  fi

  LOCALAPPDATA=$(wslpath "$(cmd.exe /C "echo %LOCALAPPDATA%" 2>/dev/null | tr -d '\r')")
  VSCODE_DIR1="/mnt/c/Program Files/Microsoft VS Code/bin"
  VSCODE_DIR2="$LOCALAPPDATA/Programs/Microsoft VS Code/bin"
  if [ -d $VSCODE_DIR1 ]; then
    export PATH="$PATH:$VSCODE_DIR1"
  elif [ -d $VSCODE_DIR2 ]; then
    export PATH="$PATH:$VSCODE_DIR2"
  fi
fi

# Set up dotnet tools PATH
if [ -x "$(command -v dotnet)" ]; then
  export PATH="$PATH:$HOME/.dotnet/tools"
fi

# Add syntax-highlighting
if [ -x "$(command -v pygmentize)" ]; then
  function ccat { pygmentize -f terminal256 -P style=monokai -g $* }
  function cless { pygmentize -f terminal256 -P style=monokai -g $* | less -R }
fi

# Set up uv
if [ -x "$(command -v uv)" ]; then
  eval "$(uv generate-shell-completion zsh)"
fi
if [ -x "$(command -v uvx)" ]; then
  eval "$(uvx --generate-shell-completion zsh)"
fi

# Set up poe
if [ -x "$(command -v poe)" ] && [ ! -f ~/.oh-my-zsh/completions/_poe ]; then
  mkdir -p ~/.oh-my-zsh/completions
  poe _zsh_completion > ~/.oh-my-zsh/completions/_poe
fi

# Set up dagster
if [ -d "$HOME/.dagster" ]; then
  export DAGSTER_HOME="$HOME/.dagster"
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

# Common aliases
alias please='sudo $(fc -ln -1)'

# Set default editor
export VISUAL=micro
export EDITOR="$VISUAL"

# Profile and local overrides
[ -f "$HOME/.zshrc.profile" ] && source "$HOME/.zshrc.profile"
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
