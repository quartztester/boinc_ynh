# Admin documentation

BOINC is a headless daemon: there is no web admin. Manage it with `boinccmd`
over the GUI-RPC interface on the app's dedicated port.

The GUI-RPC password is stored as an app setting:

```bash
sudo yunohost app setting boinc gui_rpc_password
```

Attach to a project (replace `<password>` and adjust the port for `boinc__2`
etc. — check it with `sudo yunohost app setting boinc port`):

```bash
sudo boinccmd --host localhost --port 36600 --passwd "<password>" \
     --project_attach https://setiathome.berkeley.edu <project_auth_key>
```

Project auth keys come from each project's website after creating an account.

Useful commands:

```bash
sudo boinccmd --host localhost --port 36600 --passwd "<password>" --get_state
sudo boinccmd --host localhost --port 36600 --passwd "<password>" --set_run_mode false   # pause
```

Logs: `/var/log/boinc/boinc.log` and `$data_dir` (`/home/yunohost.app/boinc`).
