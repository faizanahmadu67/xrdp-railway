# debianxrdp

A Docker image providing a full XFCE4 desktop over RDP, based on Debian 13 (trixie), with Wine and Firefox ESR preinstalled.

## Build

```bash
docker build -t xrdp .
```

## Run

```bash
docker run -d \
  -p 33890:33890 \
  -v xrdp-root-home:/root \
  --name xrdp-root-wine-audio \
  xrdp
```

- `-p 33890:33890` — exposes the RDP port. xrdp inside the container listens on `33890` (changed from the default `3389`). You can still remap the host side if you want, e.g. `-p 443:33890`, as long as the container-side number stays `33890`.
- `-v xrdp-root-home:/root` — persists the root home directory (Wine prefix, downloaded files, config) across container restarts in a named Docker volume.

If you're running this on a cloud VM (e.g. Oracle Cloud), remember to open `33890/tcp` in both the cloud firewall (Security List/NSG) and the instance's local firewall (`iptables`/`ufw`), same as for any other exposed service.

## Connect

Point any RDP client (Windows Remote Desktop, Remmina, FreeRDP, Microsoft Remote Desktop on Mac) at:

- **Host:** the Docker host's IP address, port `33890` (or whatever you mapped it to)
- **Username:** `root`
- **Password:** `root`

**Change the default password.** The image ships with `root:root` for convenience. For anything beyond local testing, either:

- Rebuild with a different password baked in (`RUN echo "root:yourpassword" | chpasswd` in the Dockerfile), or
- Set it after the container starts: `docker exec -it xrdp-root-wine-audio passwd root`

Do not expose the RDP port directly to the public internet without changing the password and/or putting it behind a VPN or reverse proxy.

## Notes

- Audio is routed through PulseAudio in system mode inside the container. `pulse-client.conf` is copied to `/etc/pulse/client.conf` at build time so apps connect to that system-wide PulseAudio socket instead of trying to spawn their own (which fails in this setup) — this is what makes audio actually work in the RDP session, e.g. Firefox playback or Wine apps with sound.
- 32-bit Wine support (`wine32`) requires `i386` as a foreign architecture, which is already handled in the Dockerfile via `dpkg --add-architecture i386`.
