# Activate fish config on specific machine

if status is-interactive
    if test -f ~/.config/local/local.fish
        source ~/.config/local/local.fish
        echo "Loaded Local Configurations"
    else
        echo "No Local configuration."
    end
end
