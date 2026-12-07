#!/bin/bash

#=================================================
# COMMON VARIABLES AND CUSTOM HELPERS
#=================================================

build_web_ui() {
    local pp="/"
    [ "$path" != "/" ] && pp="$path/"

    ynh_setup_source --source_id=ui --dest_dir="$install_dir/ui"
    chown -R "$app:$app" "$install_dir"

    # upstream hardcodes production publicPath "/boinc-ui/" in vue.config.js
    sed -i "s|\"/boinc-ui/\"|\"$pp\"|" "$install_dir/ui/vue.config.js"
    # prod sourcemaps blow up webpack on rebuilds and are useless to admins
    sed -i "s|transpileDependencies: true,|transpileDependencies: true,\n  productionSourceMap: false,|" "$install_dir/ui/vue.config.js"
    # upstream builds with --dest public, wiping its own public/index.html
    # template on every build so later upgrades fail; build into dist/ instead
    sed -i "s|--dest public|--dest dist|" "$install_dir/ui/package.json"

    # VUE_APP_API_URL is baked at build time; nginx proxies <path>/v1 to the API
    # ${path%/} matters: path="/" would otherwise bake protocol-relative "//v1"
    local api_url="${path%/}/v1"
    # npm/webpack chatter on stderr is harmless but trips CI's warning checks
    (cd "$install_dir/ui" && ynh_exec_as_app env "PATH=$nodejs_dir:$PATH" "HOME=/tmp" "VUE_APP_API_URL=$api_url" npm ci --no-audit --no-fund --cache "$install_dir/.npm-cache" 2>&1)
    (cd "$install_dir/ui" && ynh_exec_as_app env "PATH=$nodejs_dir:$PATH" "HOME=/tmp" "VUE_APP_API_URL=$api_url" npm run build 2>&1)
    rm -rf "$install_dir/.npm-cache"
    # nginx (www-data) must traverse install_dir to the alias target, but the
    # dir must stay closed to "others": grant traversal via the www-data group
    chgrp www-data "$install_dir" "$install_dir/ui" "$install_dir/ui/dist"
    chmod 750 "$install_dir" "$install_dir/ui" "$install_dir/ui/dist"
}

build_api() {
    ynh_setup_source --source_id=api --dest_dir="$install_dir/api"
    chown -R "$app" "$install_dir"
    ynh_config_add --template="api_factory.py" --destination="$install_dir/api_factory.py"

    if [ ! -x "$install_dir/venv/bin/pip" ]; then
        python3 -m venv "$install_dir/venv"
    fi
    chown -R "$app" "$install_dir"
    ynh_exec_as_app env "HOME=/tmp" "$install_dir/venv/bin/pip" install --quiet --no-input "$install_dir/api" "boinc-client==1.9.0" "gunicorn==23.0.0"
}

# EnvironmentFile for the API unit; carries the GUI-RPC password (mode 600)
write_api_env() {
    cat > "$install_dir/api.env" <<EOF
BOINC_DEFAULT_NAME=$app
BOINC_DEFAULT_RPC_HOST=127.0.0.1
BOINC_DEFAULT_RPC_PORT=$port
BOINC_DEFAULT_RPC_PASSWORD=***
EOF
    chown "$app:$app" "$install_dir/api.env"
    chmod 600 "$install_dir/api.env"
}
