# Fish shell configuration
# Adapted from tonthanhhung/dotfiles

if status is-interactive
    # ===========================================
    # PATH Configuration
    # ===========================================
    fish_add_path $HOME/.local/bin
    fish_add_path $HOME/.opencode/bin
    fish_add_path $HOME/.bun/bin
    fish_add_path $HOME/.cargo/bin
    fish_add_path /usr/local/bin

    # ===========================================
    # Environment Variables
    # ===========================================
    set -gx LANG en_US.UTF-8
    set -gx LC_ALL en_US.UTF-8
    set -gx EDITOR nvim

    # Load secrets from separate file (not tracked in git)
    if test -f ~/.config/fish/secrets.fish
        source ~/.config/fish/secrets.fish
    end

    # ===========================================
    # Starship Prompt
    # ===========================================
    if type -q starship
        starship init fish | source
    end

    # ===========================================
    # Aliases
    # ===========================================
    # general
    alias vim nvim
    alias vi nvim

    # git (oh-my-zsh style aliases)
    alias g git
    alias ga 'git add'
    alias gaa 'git add --all'
    alias gapa 'git add --patch'
    alias gb 'git branch --sort=-committerdate'
    alias gba 'git branch -a'
    alias gbd 'git branch -d'
    alias gbD 'git branch -D'
    alias gc 'git commit -v'
    alias gc! 'git commit -v --amend'
    alias gca 'git commit -v -a'
    alias gca! 'git commit -v -a --amend'
    alias gcam 'git commit -a -m'
    alias gcmsg 'git commit -m'
    alias gcan! 'git commit -v -a --no-edit --amend'
    alias gcann! 'git commit -v -a --date=now --no-edit --amend'
    alias gcn! 'git commit -v --no-edit --amend'
    alias gcb 'git checkout -b'
    alias gcm 'git checkout main'
    alias gco 'git checkout'
    alias gcp 'git cherry-pick'
    alias gd 'git diff'
    alias gds 'git diff --staged'
    alias gdca 'git diff --cached'
    alias gf 'git fetch'
    alias gfa 'git fetch --all --prune'
    alias gl 'git pull'
    alias glog 'git log --oneline --decorate --graph'
    alias gloga 'git log --oneline --decorate --graph --all'
    alias glol "git log --graph --pretty='%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
    alias glola "git log --graph --pretty='%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --all"
    alias gm 'git merge'
    alias gp 'git push'
    alias gpf 'git push --force-with-lease'
    alias gpl 'git pull'
    alias gr 'git remote'
    alias grb 'git rebase'
    alias grba 'git rebase --abort'
    alias grbc 'git rebase --continue'
    alias grbi 'git rebase -i'
    alias grh 'git reset HEAD'
    alias grhh 'git reset HEAD --hard'
    alias grs 'git restore'
    alias grss 'git restore --staged'
    alias gss 'git status -s'
    alias gst 'git status'
    alias gsta 'git stash push'
    alias gstaa 'git stash apply'
    alias gstd 'git stash drop'
    alias gstl 'git stash list'
    alias gstp 'git stash pop'
    alias gsw 'git switch'
    alias gswc 'git switch -c'
    alias gpr 'git pull --rebase'
    alias ghp 'gh pr view --web'

    # tools
    alias oc opencode
    if type -q rg
        alias rgclj "rg --type-add 'clj:*.clj' --type clj"
    end

    # eza aliases (if available, otherwise fallback to ls)
    if type -q eza
        alias ls "eza --icons --git"
        alias ll "eza -l --icons --git"
        alias l "eza -l --icons --git"
        alias la "eza -a --icons --git"
    end

    # ===========================================
    # fzf.fish keybindings
    # Ctrl+R = history, Ctrl+F = files, Ctrl+Alt+P = processes, Ctrl+G = git branches
    # ===========================================
    if type -q fzf_configure_bindings
        fzf_configure_bindings --history=\cr --directory=\cf --processes=\e\cp
    end

    # Custom keybinding for interactive git branch switching
    if type -q fzf
        function __fzf_git_branch
            set current_branch (git branch --show-current 2>/dev/null)
            set local_branches (git for-each-ref --sort=-committerdate --format='%(refname:short)' refs/heads/)
            set remote_branches (git for-each-ref --sort=-committerdate --format='%(refname:short)' refs/remotes/origin/ | sed 's|origin/||')

            set target_branch (begin; printf '%s\n' $local_branches; printf '%s\n' $remote_branches; end | \
                awk '!seen[$0]++' | \
                fzf --height=40% --layout=reverse --border --preview='git log --oneline --graph --color=always origin/{} 2>/dev/null || git log --oneline --graph --color=always {}' \
                --preview-window=right:60% --header="Current branch: $current_branch" \
                --prompt="Branch> ")

            if test -n "$target_branch"
                commandline -r "git checkout $target_branch"
                commandline -f execute
            end
        end

        bind \cg __fzf_git_branch
    end

    # ===========================================
    # Custom Functions
    # ===========================================
    alias .. 'cd ..'
    function __dots_nav
        set -l dots (string length $argv[1])
        cd (string repeat -n $dots ../)
    end
    alias ... '__dots_nav ..'
    alias .... '__dots_nav ...'
    alias ..... '__dots_nav ....'

end

abbr --add ro rpm-ostree
abbr -a lg lazygit
