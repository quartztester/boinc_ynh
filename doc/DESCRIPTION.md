BOINC (Berkeley Open Infrastructure for Network Computing) lets your server
donate its idle computing power to distributed scientific projects: searching
for extraterrestrial intelligence (SETI@home), protein folding (Rosetta),
climate modelling, medical research, and many more.

This package runs the BOINC core client as a dedicated daemon under the app's
own user and data directory, with an optional web dashboard (boinc-web-ui) for
viewing projects, tasks and messages and attaching to new projects. Projects
can also be attached with `boinccmd` (see the admin documentation). GPU tasks
are picked up automatically when a vendor driver is installed on the server.
