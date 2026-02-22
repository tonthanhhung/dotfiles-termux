# Auto-login to proot Ubuntu (skip if already inside, or inside tmux)
if [ -z "$IN_UBUNTU" ] && [ -z "$TMUX" ]; then
  export IN_UBUNTU=1
  _TMUX_FLAG="/data/data/com.termux/files/usr/tmp/.want_tmux"
  rm -f "$_TMUX_FLAG"
  proot-distro login ubuntu
  if [ -f "$_TMUX_FLAG" ]; then
    rm -f "$_TMUX_FLAG"
    unset IN_UBUNTU
    exec tmux
  fi
fi
