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
  rust
  uv
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-uv-env
)

source $ZSH/oh-my-zsh.sh

# Add kubectl autocompletions and helpers
if [ -x "$(command -v kubectl)" ]; then
  function kw { watch -n1 -t -d kubectl "$@" }
  function kenv { kubectl config use-context eks-${1}-${2} }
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

# Add syntax-highlighting
if [ -x "$(command -v pygmentize)" ]; then
  function ccat { pygmentize -f terminal256 -P style=monokai -g $* }
  function cless { pygmentize -f terminal256 -P style=monokai -g $* | less -R }
fi

# Set up poe
if [ -x "$(command -v poe)" ] && [ ! -f ~/.oh-my-zsh/completions/_poe ]; then
  mkdir -p ~/.oh-my-zsh/completions
  poe _zsh_completion > ~/.oh-my-zsh/completions/_poe
fi

# Common aliases
alias please='sudo $(fc -ln -1)'

# Profile and local overrides
[ -f "$HOME/.zshrc.profile" ] && source "$HOME/.zshrc.profile"
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
