# boinc — packaging design

BOINC computes science workunits on idle hardware; the property that shapes
this package is a privileged, password-guarded local RPC daemon that a separate
web API must reach with the same secret.

Anything not mentioned below is standard YunoHost boilerplate.

## Lifecycle
- **Install:** apt `boinc-client` (+OpenCL ICD) → random GUI-RPC password into
  settings + `gui_rpc_auth.cfg` ([scripts/install L28-L30](../scripts/install#L28-L30)) →
  build Vue SPA and Python API from pinned sources → two systemd units → nginx
  + dashboard at the app path.
- **Upgrade:** re-extract/rebuild UI+API (ynh_setup_source wipes sources);
  data_dir, settings and `api.env` survive; password is never regenerated.
- **Backup/restore:** archive data_dir, units, logs; `install_dir` (built
  tree) is deliberately NOT archived — restore calls build_web_ui/build_api and
  re-adds the nginx snippet ([scripts/restore L40-L50](../scripts/restore#L40-L50)).

## Decisions
- **Source:** `api` and `ui` are commit-pinned tarballs with
  `autoupdate.strategy = "latest_github_commit"`
  ([manifest.toml L74-L87](../manifest.toml#L74-L87)); boinc-client itself
  arrives via apt, not a source — manifest version tracks upstream client
  release for the autoupdate bot's comparison only.
- **Runtime:** nodejs 18 resource (SPA build only, output is static) +
  `python3-venv` API under gunicorn ([manifest.toml L70-L71](../manifest.toml#L70-L71)).
- **Services:** `boinc` (client daemon) + `boinc-api` (gunicorn, loopback
  port resource) — the API exists because boinc-web-ui speaks REST, not GUI-RPC
  ([conf/systemd.api.service L11](../conf/systemd.api.service#L11)).
- **Storage:** no DB; BOINC state is flat files in data_dir; API client
  registry is in-memory, re-seeded each boot from `api.env`
  ([conf/api_factory.py L62-L86](../conf/api_factory.py#L62-L86)).
- **Auth:** app is SSO-gated (main permission, admins by default); boinc-api
  has no own login, relies on ssowat gate; GUI-RPC password flows
  settings → `gui_rpc_auth.cfg` → `api.env` (600) and must stay in sync.
- **Email:** none.
- **Path:** subdir-capable, but publicPath + VUE_APP_API_URL are baked into
  the bundle, so change_url REBUILDS the SPA ([scripts/change_url L13](../scripts/change_url#L13)).
- **Ports/firewall:** GUI-RPC + API ports are loopback-only resources, no
  exposure, no needs_exposed_ports.
- **Scheduler:** none.
- **Migration:** standard; `test_upgrade_from` registered once older tags exist.
- **Sandboxing:** standard units; app user joins video/render for /dev/dri.
- **Backup:** install_dir out, regeneration on restore (see Lifecycle).
- **Admin-surface:** no config panel; settings `gui_rpc_password`, `port`.

## Don't break
- Headless->web upgrade (commit `3ef603d`, never released/tagged) is NOT
  supported: core provisions the main permission URL before the upgrade script
  runs, and a pre-web install has no domain/path settings to resolve it with
  (core only automagic-covers the full-domain case, resources.py ~L704).
  Hence no `test_upgrade_from` entry for it.
- `--dest public` → `--dest dist` sed ([scripts/_common.sh L20](../scripts/_common.sh#L20)):
  upstream build erases its own index template, breaking every next upgrade.
- `${path%/}/v1` ([scripts/_common.sh L24](../scripts/_common.sh#L24)): without
  the strip, root installs bake protocol-relative `//v1` and the SPA is dead.
- `productionSourceMap: false` sed ([scripts/_common.sh L17](../scripts/_common.sh#L17)):
  webpack OOMs on rebuilds otherwise.
- `chgrp www-data` + `750` ([scripts/_common.sh L31-L32](../scripts/_common.sh#L31-L32)):
  CI `su nobody` read/test fails on `o+rwx`; nginx traversal needs the group.
- nginx snippet is script-owned: restore AND change_url must re-add it
  ([scripts/restore L49-L50](../scripts/restore#L49-L50),
  [scripts/change_url L17-L18](../scripts/change_url#L17-L18)).
- `HttpRpcClient` bridge ([conf/api_factory.py L16-L59](../conf/api_factory.py#L16-L59)):
  boinc_client 1.x speaks the pre-7.17 framing/schema; plain library use 500s.
- Patches apply via `ynh_setup_source`'s `patches/<source_id>/` auto-glob — do
  not re-add a manifest `patch` key (double-apply).
