# Documentation d'administration

BOINC s'administre via le tableau de bord web (ci-dessous) ou avec `boinccmd`
sur l'interface GUI-RPC au port dédié de l'application.

Le mot de passe GUI-RPC est stocké dans un réglage de l'application :

```bash
sudo yunohost app setting boinc gui_rpc_password
```

S'attacher à un projet (remplacez `<password>` ; pour `boinc__2` etc.,
utilisez le port de `sudo yunohost app setting boinc port` sous la forme
`localhost:<port>`) :

```bash
sudo boinccmd --host localhost:36600 --passwd "<password>" \
     --project_attach https://setiathome.berkeley.edu <project_auth_key>
```

Les clés de compte proviennent du site web de chaque projet, après création
d'un compte.

Commandes utiles :

```bash
sudo boinccmd --host localhost:36600 --passwd "<password>" --get_state
sudo boinccmd --host localhost:36600 --passwd "<password>" --set_run_mode false   # pause
```

Journaux : `/var/log/boinc/boinc.log`, `/var/log/boinc/boinc-api.log` et
`$data_dir` (`/home/yunohost.app/boinc`).

## Tableau de bord web

Le tableau de bord web (voir `yunohost app info boinc` pour son URL)
(boinc-web-ui + boinc-api) affiche projets, tâches, transferts et messages, et
permet de s'attacher à de nouveaux projets. Une connexion YunoHost est
requise (administrateurs par défaut). Le client local s'enregistre au
démarrage (via `api.env` à côté des sources) et est sélectionné pour vous — le
tableau de bord s'ouvre directement dessus. Si vous changez le mot de passe
GUI-RPC, relancez `yunohost app upgrade boinc` pour le régénérer.

### Choisir ce sur quoi la machine travaille

Ouvrez le tableau de bord et allez dans **Project List** (menu de gauche) —
c'est là que vous choisissez pour quels projets la machine calcule :

1. Créez un compte sur le site d'un projet (liste sur
   <https://boinc.berkeley.edu/donors>) et copiez sa clé de compte.
2. Dans **Project List**, cliquez sur **Add Project**, saisissez l'URL du
   projet (par ex. `https://setiathome.berkeley.edu`) et la clé de compte.
3. Les unités de travail (« tâches ») se téléchargent alors automatiquement et
   apparaissent dans **Tasks** ; suspendre/reprendre par projet depuis la même
   liste.

## Calcul GPU

Le paquet n'inclut pas de pilotes GPU. Le client détecte les GPU
NVIDIA/AMD/Intel au démarrage grâce au pilote constructeur installé sur le
serveur (ICD OpenCL et, pour NVIDIA, NVML/`nvidia-smi`), et l'utilisateur de
l'application appartient aux groupes `video`/`render` pour l'accès à
`/dev/dri`. Installez le pilote vous-même, puis relancez l'application :

```bash
sudo yunohost app restart boinc
```

Vérifier la détection :

```bash
sudo boinccmd --host localhost:36600 --passwd "$(sudo yunohost app setting boinc gui_rpc_password)" --get_host_info | grep -i gpu
```

Chaque GPU détecté est listé par `--get_host_info` ; les projets offrent alors
des tâches GPU dans leurs préférences web.
