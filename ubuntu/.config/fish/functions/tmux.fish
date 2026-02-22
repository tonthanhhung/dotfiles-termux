function tmux --wraps tmux --description 'tmux: attach to native Termux tmux, or start one via proot escape'
    if test -n "$TMUX"
        # Already inside tmux - pass through to the wrapper
        command tmux $argv
    else
        # Not in tmux: drop flag and exit proot so native Termux zsh picks it up
        # The .zshrc will see the flag and run `exec tmux`
        touch /data/data/com.termux/files/usr/tmp/.want_tmux
        echo "Starting tmux... (exiting proot)"
        exit
    end
end
