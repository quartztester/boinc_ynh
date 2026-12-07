BOINC is running but not attached to any project yet. A web dashboard is
available at the app URL (admins only; see the YunoHost portal). Pick projects on
<https://boinc.berkeley.edu/donors>, create an account there, then attach the
client as described in the admin documentation (`ADMIN.md`), using the GUI-RPC
password shown with:

```
sudo yunohost app setting __ID__ gui_rpc_password
```
