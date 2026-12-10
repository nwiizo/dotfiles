# Main fish configuration. This file is symlinked directly by scripts/link.sh.

# Only execute this file once per shell.
set -q __nwiizo_fish_config_sourced; and return
set -g __nwiizo_fish_config_sourced 1

# Critical init
if not test -d (pwd) 2>/dev/null
    builtin cd $HOME 2>/dev/null; or builtin cd /
end

set -g fish_greeting

# Use XDG defaults only when the caller has not supplied a location.
test -n "$XDG_CONFIG_HOME"; or set -gx XDG_CONFIG_HOME "$HOME/.config"
test -n "$XDG_DATA_HOME"; or set -gx XDG_DATA_HOME "$HOME/.local/share"
test -n "$XDG_STATE_HOME"; or set -gx XDG_STATE_HOME "$HOME/.local/state"
test -n "$XDG_CACHE_HOME"; or set -gx XDG_CACHE_HOME "$HOME/.cache"

# Editors
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx KUBE_EDITOR nvim

# Locale
set -gx LANG en_US.UTF-8

# Man pages
set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"

set -gx HOMEBREW_NO_ANALYTICS 1
set -gx HOMEBREW_NO_ENV_HINTS 1
set -gx HOMEBREW_AUTO_UPDATE_SECS 3600
set -gx HOMEBREW_UPGRADE_GREEDY 1

# PATH
# Atuin is retired; drop the standalone path inherited from older shells.
set -gx PATH (string match -v -- "$HOME/.atuin/bin" $PATH)
fish_add_path --path $HOME/.cargo/bin
fish_add_path --path $HOME/.krew/bin
fish_add_path --path $HOME/go/bin
if test -n "$VIRTUAL_ENV"
    fish_add_path --path --move "$VIRTUAL_ENV/bin"
else if test -n "$CONDA_PREFIX"
    fish_add_path --path --move "$CONDA_PREFIX/bin"
else
    fish_add_path --path /opt/homebrew/opt/python/bin /opt/homebrew/opt/python/libexec/bin
end

# The empty entry keeps the system search paths available.
set -q MANPATH; or set -gx MANPATH ''
contains -- /opt/homebrew/share/man $MANPATH; or set -gpx MANPATH /opt/homebrew/share/man
set -q INFOPATH; or set -gx INFOPATH ''
contains -- /opt/homebrew/share/info $INFOPATH; or set -gpx INFOPATH /opt/homebrew/share/info

# Machine-specific environment overrides must also apply to `fish -c` and Fish
# scripts. Interactive-only work in this file must guard itself.
test -f "$__fish_config_dir/local.fish"; and source "$__fish_config_dir/local.fish"

# mise and direnv hooks are initialized from conf.d. The remainder is interactive-only.
status is-interactive; or return

# Abbreviations: navigation
abbr --add -- - 'cd -'

# Abbreviations: git
abbr --add --description='Run Git' -- g git
abbr --add --description='Stage selected paths' -- ga 'git add'
abbr --add --description='Stage all changes' -- gaa 'git add --all'
abbr --add --description='Commit with a diff in the editor' -- gc 'git commit -v'
abbr --add --description='Write a commit message inside quotes' --set-cursor -- gcm "git commit -m '%'"
abbr --add --description='Check out a branch or restore paths' -- gco 'git checkout'
abbr --add --description='Create and switch to a branch' -- gcb 'git checkout -b'
abbr --add --description='Push commits to a remote' -- gp 'git push'
abbr --add --description='Fetch and integrate remote changes' -- gpl 'git pull'
abbr --add --description='Show working tree status' -- gst 'git status'
abbr --add --description='Show unstaged changes' -- gd 'git diff'
abbr --add --description='Show one-line commit history' -- gl 'git log --oneline'
abbr --add --description='Amend the last commit without editing its message' -- gf 'git commit --amend --no-edit'
abbr --add --description='Stash tracked changes' -- gs 'git stash'
abbr --add --description='Apply and remove the latest stash' -- gsp 'git stash pop'
abbr --add --description='List stashes' -- gsl 'git stash list'
abbr --add --description='Reapply commits on another base' -- grb 'git rebase'
abbr --add --description='Apply selected commits' -- gcp 'git cherry-pick'
abbr --add --description='Show the last change to each line' -- gbl 'git blame'
abbr --add --description='Clone a repository' -- gcl 'git clone'
abbr --add --description='Show remote URLs' -- grv 'git remote -v'
abbr --add --description='Manage Git worktrees' -- gwt 'git worktree'
abbr --add --description='List worktrees and their branches' -- gwl 'git worktree list'
abbr --add --description='Create a separate working directory' -- gwa 'git worktree add'
if test "$HERDR_ENV" = 1; and test -n "$HERDR_PANE_ID"
    abbr --add --description='Open a checked-out branch in its Herdr workspace' -- hwt 'herdr worktree open --cwd "$PWD" --focus --branch'
end

# Abbreviations: Docker
abbr --add --description='Run Docker' -- d docker
abbr --add --description='Manage Compose services' -- dc 'docker compose'
abbr --add --description='Create and start Compose services' -- dcu 'docker compose up'
abbr --add --description='Stop and remove Compose containers and networks' -- dcd 'docker compose down'
abbr --add --description='List running containers' -- dps 'docker ps'
abbr --add --description='Follow Compose service logs' -- dcl 'docker compose logs -f'
abbr --add --description='Restart Compose services' -- dcr 'docker compose restart'
abbr --add --description='Build Compose service images' -- dcb 'docker compose build'
abbr --add --description='Remove unused Docker data after confirmation' -- dsp 'docker system prune'
abbr --add --description='Remove unused Docker data and all unused images without confirmation' -- dspunsafe 'docker system prune --all --force'

# Abbreviations: Kubernetes
abbr --add --description='Run kubectl' -- k kubectl
abbr --add --description='List pods' -- kgp 'kubectl get pods'
abbr --add --description='List services' -- kgs 'kubectl get svc'
abbr --add --description='List deployments' -- kgd 'kubectl get deploy'
abbr --add --description='Switch Kubernetes context' -- kctx 'kubectl config use-context'
abbr --add --description='Set the namespace for the current context' -- kns 'kubectl config set-context --current --namespace'
abbr --add --description='Follow pod logs' -- kl 'kubectl logs -f'
abbr --add --description='Run an interactive command in a container' -- ke 'kubectl exec -it'
abbr --add --description='Show resource details and events' -- kd 'kubectl describe'
abbr --add --description='Apply manifests from a file or directory' -- ka 'kubectl apply -f'
abbr --add --description='Delete Kubernetes resources' -- kdel 'kubectl delete'
abbr --add --description='List nodes' -- kgn 'kubectl get nodes'
abbr --add --description='Forward local ports to a pod' -- kpf 'kubectl port-forward'
abbr --add --description='Show pod CPU and memory usage' -- ktp 'kubectl top pods'
abbr --add --description='Show node CPU and memory usage' -- ktn 'kubectl top nodes'

# Abbreviations: AI tools
# ローカル例外: この c/cx 設定では「短いaliasは安全な既定にする」規約を無視し、permission bypassで起動する。
abbr --add -- c 'claude --dangerously-skip-permissions'
# cl, not cc: cc is the system C compiler and must stay reachable.
abbr --add -- cl claude
abbr --add -- cr 'claude --resume'
abbr --add -- clp 'claude -p'
abbr --add -- cplan 'claude --permission-mode plan'
abbr --add -- cbare 'claude --bare'
abbr --add -- csafe 'claude --safe-mode'
abbr --add -- cdoc 'claude doctor'
abbr --add -- cagents 'claude agents'
abbr --add -- cultra 'claude ultrareview'

# cctx changes the account for the next plain `claude` invocation.
if command -sq cctx
    command cctx --shell-init fish | source
end
abbr --add -- cx 'codex --dangerously-bypass-approvals-and-sandbox'
abbr --add -- cxs 'codex --sandbox workspace-write --ask-for-approval on-request'
abbr --add -- cxro 'codex --sandbox read-only'
abbr --add -- cxe 'codex exec'
# ローカル例外（利用者の了承、2026-11-10）: co は c/cx と同じく全権限を許可して起動する。
abbr --add -- co 'copilot --yolo'
abbr --add -- cxel 'codex exec resume --last'
abbr --add -- cxr 'codex resume'
abbr --add -- cxrl 'codex resume --last'
abbr --add -- cxrev 'codex review --uncommitted'
abbr --add -- cxdoc 'codex doctor'
abbr --add -- cxm 'codex mcp list'
abbr --add -- actx ai_context
abbr --add -- actxc 'ai_context | pbcopy'
abbr --add -- arv ai_review
abbr --add -- acm ai_commit_msg
abbr --add -- apr ai_pr

# Abbreviations: agent-assisted development
abbr --add -- ast ast-grep
if type -q cargo-binstall
    abbr --add --description='Install a Rust CLI from a release binary' -- cinstall 'cargo binstall'
end
abbr --add --description='Re-run a command when files change' -- awatch ai_watch
abbr --add -- wx watchexec

# Abbreviations: editor / TUI
abbr --add -- v nvim
abbr --add -- vi nvim
abbr --add -- vim nvim
abbr --add -- lg lazygit

# Abbreviations: misc productivity
# Rust-powered replacements stay interactive and visibly expand before running,
# so scripts retain the native command interfaces.
abbr --add -- cat bat
abbr --add -- grep rg
abbr --add -- ls 'eza --icons --group-directories-first'
abbr --add -- find fd
abbr --add -- du dust
abbr --add -- sed sd
abbr --add -- ps procs
abbr --add -- top btm
abbr --add -- ping gping
abbr --add -- http xh
abbr --add -- hex hexyl
abbr --add -- bench hyperfine
abbr --add -- b bat
abbr --add -- l 'eza --icons --group-directories-first'
abbr --add -- reload 'exec fish'
abbr --add --description='Start a shell without persistent history' -- private 'fish --private'
abbr --add -- myip 'curl -s ifconfig.me'
abbr --add -- listening 'lsof -iTCP -sTCP:LISTEN -n -P'

# Abbreviations: Television shortcuts
abbr --add --description='Find files and directories with a preview' -- ff '__tv_complete paths'
abbr --add --description='Browse Git commits with a diff preview' -- fgl '__tv_complete git-log'
abbr --add --description='Pick changed files with a diff preview' -- fgs '__tv_complete git-diff'
abbr --add --description='Search running processes' -- fp '__tv_complete processes'
abbr --add --description='Inspect shell variables' -- fv '__tv_variables (set --show | psub) (set --names | psub)'
abbr --add --description='Select and switch a local Git branch' -- gb git_tv_branch
abbr --add --description='Select a Kubernetes context' -- kc kubectl_tv_ctx
abbr --add --description='Run a command in a selected container' -- de docker_tv_exec
abbr --add --description='Find a ghq repository and change directory' -- repo git_tv_ghq

# Fish supplies the base palette. Keep the local syntax and pager contrasts.
fish_config theme choose catppuccin-mocha --color-theme=dark
set -g fish_color_builtin 89dceb
set -g fish_color_function b4befe
set -g fish_color_error f38ba8 --bold
set -g fish_color_param cdd6f4
set -g fish_color_option fab387
set -g fish_color_selection --background=45475a
set -g fish_color_search_match --background=45475a
set -g fish_color_autosuggestion 9399b2
set -g fish_color_valid_path --underline
set -g fish_pager_color_progress cdd6f4 --background=45475a
set -g fish_pager_color_prefix cba6f7 --bold
set -g fish_pager_color_description a6adc8
set -g fish_pager_color_selected_background --background=45475a
set -g fish_pager_color_selected_prefix cba6f7 --bold
set -g fish_pager_color_selected_completion cdd6f4
set -g fish_pager_color_selected_description bac2de

# fish-abbreviation-tips
if functions -q __abbr_tips_init
    set -g ABBR_TIPS_REGEXES \
        '(^(\w+\s+)+(-{1,2})\w+)(\s\S+)' \
        '(^(\s?(\w-?)+){3}).*' \
        '(^(\s?(\w-?)+){2}).*' \
        '(^(\s?(\w-?)+){1}).*'
    set -g ABBR_TIPS_PROMPT '\n💡 \e[1m{{ .abbr }}\e[0m => {{ .cmd }}'

    function __nwiizo_abbr_tips_lazy_init --on-event fish_postexec
        functions --erase __nwiizo_abbr_tips_lazy_init
        __abbr_tips_init
    end
end

# Prompt configuration
set -g fish_transient_prompt 1
set -g __fish_git_prompt_show_informative_status 0
set -g __fish_git_prompt_showdirtystate yes
set -g __fish_git_prompt_showuntrackedfiles yes
set -g __fish_git_prompt_showstashstate yes
set -g __fish_git_prompt_showupstream informative
set -g __fish_git_prompt_char_dirtystate '!'
set -g __fish_git_prompt_char_stagedstate '+'
set -g __fish_git_prompt_char_untrackedfiles '?'
set -g __fish_git_prompt_char_stashstate '≡'
set -g __fish_git_prompt_char_upstream_ahead '⇡'
set -g __fish_git_prompt_char_upstream_behind '⇣'
set -g __fish_git_prompt_char_upstream_diverged '⇕'
set -g __fish_git_prompt_char_upstream_equal ''
set -g __fish_git_prompt_char_stateseparator ''
set -g __fish_git_prompt_showcolorhints yes
set -g __fish_git_prompt_color_branch cba6f7 --bold
set -g __fish_git_prompt_color_upstream eba0ac
set -g __fish_git_prompt_color_dirtystate eba0ac
set -g __fish_git_prompt_color_stagedstate a6e3a1
set -g __fish_git_prompt_color_untrackedfiles eba0ac
set -g __fish_git_prompt_color_stashstate 74c7ec
set -g __fish_git_prompt_color_merging f9e2af
set -g __fish_git_prompt_color_cleanstate a6e3a1

# Tool integrations
if type -q zoxide
    __nwiizo_cached_init zoxide zoxide init fish --no-cmd
    # Keep zoxide's ranking/hooks, with Television's autoloaded zi picker.
    alias z __zoxide_z
    complete --erase --command z
    complete --command z --no-files --arguments '(__tv_z_complete)'
end
# Worktrunk's Fish wrapper lets `wt switch` change this shell's directory.
command -q wt; and __nwiizo_cached_init worktrunk wt config shell init fish
# Keep native Git completion and the version-matched Herdr and Worktrunk completions.
set -gx CARAPACE_EXCLUDES git,herdr,wt
type -q carapace; and __nwiizo_cached_init carapace-excluding-git-herdr-wt carapace _carapace fish
