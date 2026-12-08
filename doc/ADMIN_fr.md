BOINC est un démon sans interface : il n'y a pas d'administration web.
Gérez-le avec `boinccmd` via l'interface GUI-RPC sur le port dédié de
l'application.

Le mot de passe GUI-RPC est stocké dans les réglages de l'application :

```bash
sudo yunohost app setting boinc gui_rpc_password
```

Rattacher un projet (remplacez `<password>` et ajustez le port pour
`boinc__2` etc. — vérifiez-le avec `sudo yunohost app setting boinc port`) :

```bash
sudo boinccmd --host localhost --port 36600 --passwd "<password>" \
     --project_attach https://setiathome.berkeley.edu <project_auth_key>
```

Les clés d'autorisation de projet proviennent du site web de chaque projet
après la création d'un compte.

Commandes utiles :

```bash
sudo boinccmd --host localhost --port 36600 --passwd "<password>" --get_state
sudo boinccmd --host localhost --port 36600 --passwd "<password>" --set_run_mode false   # pause
```

Journaux : `/var/log/boinc/boinc.log` et `$data_dir`
(`/home/yunohost.app/boinc`).
