# Dotfile

## Layout

Dendritic flake: `flake-parts` + [`vic/import-tree`](https://github.com/vic/import-tree) recursively imports every `.nix` file under `modules/` (paths containing `/_` are skipped). Leaf modules contribute to `flake.modules.nixos.*` / `flake.modules.homeManager.*` profiles; host/home entrypoints under `modules/configurations/` select those profiles. Per-machine modules live in `modules/hosts/<host>/` and merge into `flake.modules.nixos.<host>`.

## Setup

```sh
git clone https://github.com/snorrwe/dotfiles $HOME/.dotfiles --branch main
cd $HOME/.dotfiles
git submodule update --init --recursive
./install.sh danipc
```

Make sure you have flakes enabled.
In `configuration.nix`

```nix
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

### Updating

My usual workflow is

- Update system proper

  ```sh
  just update
  ```

- Reboot

- Update the rest of the system

  ```sh
  topgrade
  ```

The reason being NVIDIA driver updates. If updating flatpaks and the system in the same session, sometimes the NVIDIA drivers get out of sync and I find that some programs do not tolerate that well.

## Setup on non-Nixos system

- Install Nix
- Configure Nix

    ```ini
    # /etc/nix/nix.conf
    experimental-features = nix-command flakes
    # ...
    ```

- First-time install: `./install-hm.sh`
- After that, updates go through `just hm-apply`

## Setup on macOS

Uses plain home-manager (no nix-darwin / system-level management).

- Install Nix (e.g. via the [Determinate Nix Installer](https://github.com/DeterminateSystems/nix-installer) or the official installer)
- Configure Nix

    ```ini
    # /etc/nix/nix.conf
    experimental-features = nix-command flakes
    ```

- Clone the repo as above
- First-time install: `./install-darwin.sh`
- After that, updates go through `just darwin-apply`

## Adding secrets

See commit 5613beba3186 Setup sccache with the local garage storage

Add the file to ./modules/_secrets/agenix-rules.nix

Use `just edit-secret <name>` to edit its contents

Use it in a nixos module as shown.

## Inputs

Use [tack](https://github.com/manic-systems/tack) to manage inputs. See ./.tack/pins.toml if you want to edit pins by hand.

Otherwise use `tack add` to add a new input and `tack update` (or rather `just update`) to update.

## Build cache

The Linux Home Manager profile installs Kache from `github:kunobi-ninja/kache/stable` and sets `RUSTC_WRAPPER`. Its `~/.config/kache/config.toml` uses the existing S3 bucket and selects the local endpoint on hosts with local networking. The encrypted `s3.local.json` secret supplies credentials at runtime, not in the config or Nix store. Distroboxes and `agent-box` use a local-only Kache config and do not receive S3 credentials. Run `kache doctor` to check the setup; Kache flags the plain-HTTP local endpoint as insecure.

## Agent container (NixOS)

The `enableAgents` feature on NixOS creates a rootless podman container called `agent-box` to run AI agents with some isolation. It bind-mounts `dotfiles.agents.sharedDirectories` and the host Nix store and daemon socket. Both NixOS hosts share this checkout and `~/Projects`; `danipc` also shares `/mnt/data-0`. The launcher uses the current directory as the workdir when it lies inside one of those mounts, and rejects other directories. `agent-box --no-cwd` starts in `/home/agent`. The repo's standalone `homeConfigurations.agent` installs CLI tools and configs into that persistent home; it does not mount the host's Home Manager profile or credentials. Use the command with the same name to enter the container. `agent-box --attach` opens another shell in the running box and leaves its mounts unchanged. Direct commands (including those from `agent-box-export`) source the agent home's `hm-session-vars.sh` so `home.sessionVariables` such as `RUSTC_WRAPPER` apply without a login shell.

On NixOS hosts with agents enabled, `agent-box` mounts the host's Kache store (normally `~/.cache/kache`) read-only at `/run/kache-host` when it exists. Kache checks the box's private writable cache first, then the host store for matching Rust and C/C++ entries. The mount exposes cached artifacts and metadata, not S3 credentials; the host daemon runs outside the mount in `~/.cache/kache-runtime`. This is one-way: the host does not trust the agent's cache automatically. To take a specific build output back, copy it into a shared workspace and review it before running it on the host.

For the first rollout, stop the old host daemon with `kache daemon stop` before switching configurations (stop its user service too if installed). After switching, start it with `kache daemon start`, then recreate the box. If you already switched, target the old daemon with `KACHE_RUNTIME_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/kache" kache daemon stop`; remove any stale `daemon.sock` and `daemon.ctl` from the old store only after confirming the old daemon is stopped. The launcher skips the mount while those sockets exist. Use `agent-box --no-cwd --mounts` to check the mount and `agent-box --no-cwd -- kache stats --json` to check `readonly_hits` after a matching build. Keep the host daemon running: Kache skips a WAL-mode index without both SQLite sidecar files.

A normal launch leaves a running box alone when its configuration has changed. Stop it with `podman stop agent-box` (and `agent-box-gui` if used), then run `agent-box` again. Recreation preserves the home volume and discards root-filesystem changes, including manually installed Fedora packages. The Wayland directory mount changes only the `agent-box-gui` label. After updating, stop that box if it is running; `agent-box` can keep running. The next launch from a Wayland session recreates `agent-box-gui`.

The host Nix daemon socket is shared so Nix builds use the host store. A read-only socket mount does not restrict daemon requests: the host daemon's user permissions still apply. Writable workspaces can be modified or deleted by the agent. Boxes use pasta, and `agent-box-egress` rejects new connections from the `agent-box` group to private, link-local, and Tailscale addresses. Public internet egress stays open. A raw `podman start` leaves pasta in the user's normal group, so that filter misses it. A live `WAYLAND_DISPLAY` socket selects `agent-box-gui`, which bind-mounts a directory of hardlinks to that socket and no other host runtime file, so clients can open windows on the host compositor. `--no-gui` and a session without a display use `agent-box` and do not mount it. A missing display is not an error. Treat this as isolation for routine agent work, not as a GUI security sandbox.
