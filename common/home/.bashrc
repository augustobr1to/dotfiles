# Omarchy environment (OMARCHY_PATH + PATH), needed even for non-interactive shells
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

# My tool paths, also for non-interactive shells (scripts, agents)
[[ -r ~/.config/bash/env.sh ]] && source ~/.config/bash/env.sh

# If not running interactively, don't do anything else (leave this above the rc source)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
source "$OMARCHY_PATH/default/bash/rc"

# My aliases and functions, on top of Omarchy's
for file in ~/.config/bash/aliases.sh ~/.config/bash/functions.sh; do
  [[ -r $file ]] && source "$file"
done
unset file
