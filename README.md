# terminus-unraid

Single-container Terminus for Unraid. Wraps the official `ghcr.io/usetrmnl/terminus` image and adds Postgres + Valkey (localhost only) and a supervisor script. No fork; the app is untouched.

Install: in Unraid, Docker -> Add Container -> Template URL: the raw link to `unraid/terminus.xml`
(or copy it to `/boot/config/plugins/dockerMan/templates-user/`). Set API_URI to `http://<unraid-ip>:2300`.

Everything persistent lives in the one `/config` mapping:
`postgres/<major>/`, `valkey/`, `uploads/`, `fonts/`, `app_secret`. Back that folder up.

Updates: a daily workflow rebuilds when the upstream `latest` digest changes; Unraid's update check then offers the new image.
Pin a version: build with `--build-arg UPSTREAM_TAG=<version>`.
Postgres: major version is fixed per image (`PG_MAJOR`, default 17). Changing it needs a dump/restore; the container refuses to start rather than touch old data.
