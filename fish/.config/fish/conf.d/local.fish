# Activate fish config on specific machine
#

# Mac Studio M5 Workstation
if status is-interactive
    if test -f ~/.config/local/ai.fish
        source ~/.config/local/ai.fish
        echo "Loaded machine-specific AI configuration."
    else
        echo "AI configuration file not found."
    end
end
