# Load a dotenv file into the current Nushell environment.
export def --env load-dotenv [file: path = ".env"] {
    open $file | load-env
}

export def 'register-plugins' [] {
    for plugin_dir in $env.NU_PLUGIN_DIRS {
        for plugin_path in (ls $"($plugin_dir)/nu_plugin_*").name {
            plugin add $plugin_path
        }
    }
}

export def 'build-plugins' [] {
    let curdir = pwd
    let plugin_dir = $env.NU_PLUGIN_DIRS.0
    cd $plugin_dir
    cargo build --release
    cd $curdir
    register-plugins
}

export def 'install-default-plugins' [] {
    [
      nu_plugin_inc
      nu_plugin_polars
      # nu_plugin_gstat
      nu_plugin_formats
      nu_plugin_query
    ] | each { cargo install $in --locked } | ignore
}

export def 'start-lab-session' [
    --session-name (-s): string = "lab"
] {
    let task_id = pueue add -p ghostty -e zellij attach --index 0 -c $session_name
    zellij attach --index 0 -c $session_name
    pueue kill $task_id
    pueue rm $task_id
}

