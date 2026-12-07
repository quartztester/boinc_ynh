<h1>
  <img src="logos/boinc.png" width="32px" alt="Logo of BOINC">
  BOINC, packaged for YunoHost
</h1>

Donate computing time to distributed scientific research projects

[![🌐 Official app website](https://img.shields.io/badge/Official_app_website-darkgreen?style=for-the-badge)](https://boinc.berkeley.edu)
[![Version: 7.20.5~ynh4](https://img.shields.io/badge/Version-7.20.5~ynh4-darkgreen?style=for-the-badge)](https://apps.yunohost.org/catalog)

<div align="center">
<a href="https://apps.yunohost.org/catalog"><img height="100px" src="https://github.com/YunoHost/yunohost-artwork/raw/refs/heads/main/badges/neopossum-badges/badge_more_info_on_the_appstore.svg"/></a>
<a href="https://github.com/quartztester/boinc_ynh/issues"><img height="100px" src="https://github.com/YunoHost/yunohost-artwork/raw/refs/heads/main/badges/neopossum-badges/badge_report_an_issue.svg"/></a>
</div>

## 📦 Description

BOINC (Berkeley Open Infrastructure for Network Computing) lets your server
donate its idle computing power to distributed scientific projects: SETI@home,
Rosetta, climate modelling, medical research, and many more.

This package runs the BOINC core client as a dedicated daemon with a web
dashboard ([boinc-web-ui](https://github.com/SplinterHead/boinc-web-ui) +
[boinc-api](https://github.com/SplinterHead/boinc-api)): the machine's own
client is registered and selected automatically, so after install you open the
dashboard straight onto the live view and pick projects under **Project List**.
GPU tasks are picked up when a vendor driver is present on the server.

### Screenshots

![Client info](doc/screenshots/client_info.png)
![Project list](doc/screenshots/project_list.png)

## 🛠️ Developer info

🛠️ Upstream BOINC repository: <https://github.com/BOINC/boinc>

- Packaging issues: <https://github.com/quartztester/boinc_ynh/issues>
- [YunoHost packaging docs](https://doc.yunohost.org/en/dev/packaging/)
- Validate changes with [package_check](https://github.com/YunoHost/package_check) (this repo is not yet in the catalog, so no hosted CI runs)

## ❤️ Contributing

- If you're a user of this app, ask for help on the [YunoHost forum](https://forum.yunohost.org/).
- Report packaging bugs via the issue link above.
- Translation help is always appreciated: <https://translate.yunohost.org/>

The packaging is distributed under the [GNU GPL v3](LICENSE) license; BOINC
itself is LGPL-3.0-or-later.
