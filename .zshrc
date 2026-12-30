GITSTATUS_LOG_LEVEL=DEBUG

export COLORTERM=truecolor

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
#if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
#  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
#fi

[ "$(hostname)" = 'dhiller-fedora-laptop-2022' ] && [[ -f /usr/lib/python2.7/site-packages/powerline/bindings/zsh/powerline.zsh ]] && . /usr/lib/python2.7/site-packages/powerline/bindings/zsh/powerline.zsh

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load. Optionally, if you set this to "random"
# it'll load a random theme each time that oh-my-zsh is loaded.
# See https://github.com/robbyrussell/oh-my-zsh/wiki/Themes
ZSH_THEME="powerlevel10k/powerlevel10k"

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion. Case
# sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git ssh-agent podman dnf vundle fzf dyff opencode)

source $ZSH/oh-my-zsh.sh

# User configuration

# export TERMINAL='gnome-terminal'

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# ssh
export SSH_KEY_PATH="~/.ssh/id_rsa"

# work dir shortcuts

export PROJECTS="$HOME/Projects"
export GH="$PROJECTS/github.com"
export GHDH="$GH/dhiller"
export KV="$GH/kubevirt.io"
export BB="$PROJECTS/bitbucket.org"
export BBDH="$BB/dhiller"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

alias vi="vim"
alias yamllint="yamllint -d relaxed"
# alias diff="diff -t --color -W $(tput cols) -y"
export EDITOR=vi
alias swagger='podman run --rm -it  --user $(id -u):$(id -g) -e GOPATH=$(go env GOPATH):/go -v $HOME:$HOME -w $(pwd) quay.io/goswagger/swagger'
alias k=kubectl
alias task=go-task
[ -f $GH/dhiller/claude-code-container/run-claude.sh ] && alias run-claude=$GH/dhiller/claude-code-container/run-claude.sh
[ -f $GH/dhiller/claude-code-container-kilo/run-kilo.sh ] && alias run-kilo=$GH/dhiller/claude-code-container-kilo/run-kilo.sh

# utility scripts - add them to path

if [ -f $GHDH/utility-scripts/misc/add_dirs_to_path.sh ]; then
    CWD=$(pwd)
    cd $GHDH/utility-scripts
    export PATH="$PATH:$(bash $GHDH/utility-scripts/misc/add_dirs_to_path.sh)"
    if [ -d $GHDH/kubevirtci-utils/scripts ]; then
        cd $GHDH/kubevirtci-utils/scripts
        export PATH="$PATH:$(bash $GHDH/utility-scripts/misc/add_dirs_to_path.sh)"
    fi 
    cd $CWD
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
[[ -f /home/dhiller/Projects/github.com/zsh-users/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
    source /home/dhiller/Projects/github.com/zsh-users/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh


## fossa analysis

# workaround for fossa complaining about no GOPATH set
function fossa_analyze {
    eval export $(go env | grep GOPATH); fossa analyze; unset GOPATH
}

### kubevirt prow

alias oc_get_prow_jobs='oc get pods -L ''prow.k8s.io/job'' -L ''prow.k8s.io/refs.pull'''
function oc_get_prow_jobs_for_pr {
    if [ "$#" -eq 0 ] || [[ ! "$1" =~ ^[0-9]+$ ]]; then
        echo "PR number required"
        return 1
    fi
    oc_get_prow_jobs -l 'prow.k8s.io/refs.pull='"$@"
}

### disk usage
function showgigs {
    if [ "$#" -eq 0 ]; then
        echo "usage: showgigs file1..."
        return 1
    fi
    du -h --max-depth=1 "$@" | grep -E '^[0-9\.]+G'
}

### docker

# login to docker hub
function docker_login {
    cat $DOCKER_PASSWORD | docker login -u dhiller --password-stdin
}

# login to openshift ci image registry (only when already logged in)
function docker_openshift_login {
    echo $(oc whoami -t) | docker login registry.svc.ci.openshift.org --username $USER --password-stdin
}


# add bin dir to path
[ -d "$HOME/bin" ] && export PATH="$PATH:$HOME/bin"


### KUBEVIRT

# update docker images for kubevirtci

function update_kubevirtci_images {
    (for image in $(jq -r 'to_entries | .[] | .key+.value' $GH/kubevirt.io/kubevirtci/cluster-provision/gocli/images.json); do docker pull kubevirtci/$image; done)
}

### go ###

export GO111MODULE="on"
export GOPRIVATE='*.cee.redhat.com'

# gimme
export PATH="$PATH:$HOME/go/bin"

# krew
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

# add gradle to path
export PATH="$PATH:/opt/gradle/gradle-5.6.4/bin"

# pyenv
if [ -d "$HOME/.pyenv" ]; then
    export PYENV_ROOT="$HOME/.pyenv"
    export PATH="$PYENV_ROOT/bin:$PATH"
fi
if command -v pyenv 1>/dev/null 2>&1; then
    eval "$(pyenv init -)"
    eval "$(pyenv virtualenv-init -)"
fi

function update_kconf {
    export KUBECONFIG=$($GH/kubevirt/kubevirtci/cluster-up/kubeconfig.sh)
}

# include private configuration if present
[ -f "$HOME/.zshrc_private" ] && source "$HOME/.zshrc_private"

alias ksh="./kubevirtci/cluster-up/kubectl.sh"
alias k="kubectl"

function bzl_ti_run() {
    [ -d "$GH/kubernetes/test-infra" ] || exit 1
    cmd="$1"
    shift
    (
        cd $GH/kubernetes/test-infra/
        bazel run --verbose_failures //prow/cmd/${cmd} -- "$@"
    )
}

[ -z "$TMUX" ] && fortune-by-random-char ~/cows/unsubsquirrel.cow
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init -)"
export PATH="$HOME/.rbenv/plugins/ruby-build/bin:$PATH"

eval "$(pyenv virtualenv-init -)"

# leaving this commented since it seems podman changes behaviour if CONTAINER_HOST is set
# alias podman="podman --remote"
# export CONTAINER_HOST=unix:///run/podman/podman.sock

# android command line tools
[ -d "$HOME/android/cmdline-tools" ] && export PATH="$HOME/android/cmdline-tools/bin:$PATH"

# android platform tools
[ -d "$HOME/android/platform-tools" ] && export PATH="$HOME/android/platform-tools:$PATH"

alias pj-on-kind=$GH/kubernetes-sigs/prow/pkg/pj-on-kind.sh
[ -f ~/.ilab-complete.zsh ] && . ~/.ilab-complete.zsh

#[ -z "$TMUX" ] && neofetch

source "$HOME/.local/bin/env"
export PATH="$PATH:$HOME/.local/bin/env"
export PATH="$HOME/.local/bin:$PATH"
eval "$(pyenv virtualenv-init -)"
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init -)"
eval "$(pyenv virtualenv-init -)"
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init -)"

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/home/dhiller/google-cloud-sdk/path.zsh.inc' ]; then . '/home/dhiller/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/home/dhiller/google-cloud-sdk/completion.zsh.inc' ]; then . '/home/dhiller/google-cloud-sdk/completion.zsh.inc'; fi

dyff_completion_dir="$HOME/.oh-my-zsh/custom/plugins/dyff"
if [ ! -d "${dyff_completion_dir}" ]; then mkdir "${dyff_completion_dir}" && dyff completion zsh > "${dyff_completion_dir}/_dyff"; fi


# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/home/dhiller/.pyenv/versions/anaconda3-2025.06-1/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/home/dhiller/.pyenv/versions/anaconda3-2025.06-1/etc/profile.d/conda.sh" ]; then
        . "/home/dhiller/.pyenv/versions/anaconda3-2025.06-1/etc/profile.d/conda.sh"
    else
        export PATH="/home/dhiller/.pyenv/versions/anaconda3-2025.06-1/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<


# VoiceMode - Add bin to PATH for GPU detection workaround
export PATH="$HOME/bin:$PATH"

# opencode
export PATH=$HOME/.opencode/bin:$PATH

# kilo
export PATH=$HOME/.kilo/bin:$PATH

### daily TODO status report

# Print the report generated by todo-status.service (graphical login) once
# per day, on the first interactive shell. While the service is still
# generating a fresh report this falls back to the previous one.
_todo_status_state="${HOME}/.local/state/todo-status"
_todo_status_stamp="${_todo_status_state}/printed-$(date +%Y%m%d)"
if [[ -s "${_todo_status_state}/STATUS.md" && ! -e "${_todo_status_stamp}" ]]; then
    cat "${_todo_status_state}/STATUS.md"
    mkdir -p "${_todo_status_state}"
    touch "${_todo_status_stamp}"
fi
unset _todo_status_state _todo_status_stamp

# setup direnv
# must be at the end of the file
eval "$(direnv hook zsh)"
