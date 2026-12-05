command -v nvim >/dev/null && alias vim=nvim
# Granted's assume sets AWS credentials in this shell, so it's sourced
# (mise's activation puts its script, not a shim, on PATH).
command -v assume >/dev/null && alias assume='source assume'
