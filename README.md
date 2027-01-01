# hyades-web

Static website for [hyades.sh](https://hyades.sh) (Constellation by Hyades), built with Astro and Tailwind CSS.

## Local development

```sh
npm install
npm run dev      # http://localhost:4321
npm run build    # outputs static site to dist/
npm run preview  # preview dist/ locally
```

## Deploy to EC2 (`hyades-caddy`)

Every push to `main` builds the static site in GitHub Actions and publishes `hyades-web-dist.tar.gz` under the rolling
`latest` release (no SSH keys or secrets required in GitHub).

### One-time server setup

1. Point DNS `A` records for `hyades.sh` (`@`) and `www.hyades.sh` (`www`) to your server IP.
2. Add the volume mount to `hyades-caddy` in `~/headscale/docker-compose.yaml`:

```yaml
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - ~/hyades-web/dist:/srv/hyades-web:ro
      - caddy_data:/data
      - caddy_config:/config
```

3. Append `deploy/Caddyfile.snippet` to `~/headscale/Caddyfile` (keeping your existing `mesh.hyades.sh` block).
4. Pull the latest build on the server and recreate `hyades-caddy` once:

```sh
curl -fsSL https://raw.githubusercontent.com/hyades-sh/hyades-web/main/deploy/pull-ec2.sh | sh
cd ~/headscale && docker compose up -d --force-recreate hyades-caddy
```

### Future updates

Push to `main`, wait ~25s for the GitHub Action to finish, then run on the server (no container restart needed):

```sh
curl -fsSL https://raw.githubusercontent.com/hyades-sh/hyades-web/main/deploy/pull-ec2.sh | sh
```
