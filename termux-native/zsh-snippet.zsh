# Auto-login to proot Ubuntu (skip if already inside, or inside tmux)
# NOTE: This must be at the VERY TOP of ~/.zshrc, before powerlevel10k prompt
if [[ -z "$IN_UBUNTU" && -z "$TMUX" ]]; then
  export IN_UBUNTU=1
  _TMUX_FLAG="/data/data/com.termux/files/usr/tmp/.want_tmux"
  rm -f "$_TMUX_FLAG"
  proot-distro login ubuntu
  # If fish's tmux function dropped the flag, start tmux now (back in native Termux)
  if [[ -f "$_TMUX_FLAG" ]]; then
    rm -f "$_TMUX_FLAG"
    unset IN_UBUNTU
    exec tmux
  fi
fi
