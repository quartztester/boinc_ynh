BOINC is running but not attached to any project yet. Open the web dashboard
at the app URL (YunoHost login, admins by default) — the local client is
already listed and selected. Go to **Project List** and add the projects you
want this machine to work on: create an account on a project from
<https://boinc.berkeley.edu/donors>, then paste its URL and account key into
"Add Project". Tasks then download automatically and appear under **Tasks**.

Prefer the CLI? Attach with `boinccmd` as described in the admin
documentation (`ADMIN.md`), using the GUI-RPC password shown with:

```
sudo yunohost app setting __ID__ gui_rpc_password
```
