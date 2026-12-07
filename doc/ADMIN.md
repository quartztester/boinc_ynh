# Admin documentation

BOINC runs as a daemon managed through the web dashboard (below) or with
`boinccmd` over the GUI-RPC interface on the app's dedicated port.

The GUI-RPC password is stored as an app setting:

```bash
sudo yunohost app setting boinc gui_rpc_password
```

Attach to a project (replace `<password>`; for `boinc__2` etc. use the port from
`sudo yunohost app setting boinc port` as `localhost:<port>`):

```bash
sudo boinccmd --host localhost:36600 --passwd "<password>" \
     --project_attach https://setiathome.berkeley.edu <project_auth_key>
```

Project auth keys come from each project's website after creating an account.

Useful commands:

```bash
sudo boinccmd --host localhost:36600 --passwd "<password>" --get_state
sudo boinccmd --host localhost:36600 --passwd "<password>" --set_run_mode false   # pause
```

Logs: `/var/log/boinc/boinc.log`, `/var/log/boinc/boinc-api.log` and
`$data_dir` (`/home/yunohost.app/boinc`).

## Web dashboard

The web dashboard (see `yunohost app info boinc` for its URL) (boinc-web-ui + boinc-api) shows projects,
tasks, transfers, messages and lets you attach to new projects. It requires a
YunoHost login (admins by default). The local client registers itself at startup
(via `api.env` next to the sources) and is selected for you — the dashboard
opens directly on it. If you change the GUI-RPC password, re-run
`yunohost app upgrade boinc` to regenerate it.

### Choosing what the machine works on

Open the dashboard and go to **Project List** (left menu) — that is where you
pick which research projects the machine computes for:

1. Create an account on a project's website (list at
   <https://boinc.berkeley.edu/donors>) and copy its account key.
2. In **Project List**, click **Add Project**, enter the project URL (e.g.
   `https://setiathome.berkeley.edu`) and the account key.
3. Work units ("tasks") for that project then download automatically and appear
   under **Tasks**; pause/resume per project from the same list.

## GPU computing

The package ships no GPU drivers. The client detects NVIDIA/AMD/Intel GPUs at
startup through the vendor driver installed on the server (OpenCL ICD and, for
NVIDIA, NVML/`nvidia-smi`), and the app user is in the `video`/`render` groups
for `/dev/dri` access. Install the driver yourself, then restart the app:

```bash
sudo yunohost app restart boinc
```

Verify detection:

```bash
sudo boinccmd --host localhost:36600 --passwd "$(sudo yunohost app setting boinc gui_rpc_password)" --get_host_info | grep -i gpu
```

Each detected GPU is listed by `--get_host_info`; projects then offer GPU tasks
in their web preferences.
