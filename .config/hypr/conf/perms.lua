local config = {}

function config.setup()
    hl.permission({ binary = "/usr/bin/grim", type = "screencopy", mode = "allow" })
    hl.permission({ binary = "/usr/bin/hyprshutdown", type = "screencopy", mode = "allow" })
    hl.permission({ binary = "/usr/bin/hyprlock", type = "screencopy", mode = "allow" })
    hl.permission({
        binary = "/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland",
        type = "screencopy",
        mode = "allow",
    })
end

return config
