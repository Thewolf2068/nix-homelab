# CI/CD

Renovate (every 6h) -> PR -> Build (arm64) -> merge -> Deploy to `oracle`.

## One-time setup
1. Deploy key: `ssh-keygen -t ed25519 -N "" -f deploy_key`. Add `deploy_key.pub`
   to `root.openssh.authorizedKeys.keys` in `modules/users.nix` and deploy once by hand.
2. GitHub > Settings > Environments > `production`: restrict to `main`, add secrets
   - `DEPLOY_SSH_KEY`: contents of `deploy_key` (then delete the local file)
   - `DEPLOY_HOST`: server IP or hostname
   - `DEPLOY_KNOWN_HOSTS`: output of `ssh-keyscan -t ed25519 <host>`; compare it
     with the `oracle` key in `secrets/secrets.nix`
3. Fine-grained PAT for this repo only, read/write on Contents, Pull requests,
   Issues, Workflows, Commit statuses. Save as repository secret `RENOVATE_TOKEN`.
4. Protect `main`: require a PR and the `build` check for everyone except yourself.
5. Run the Renovate workflow manually. The first PRs pin the image digests.

## Merge policy
Automatic: flake.lock refresh (Mondays), minor/patch/digest updates.
Manual: majors, RomM, MariaDB, Compressatorium.

## Rollback
`ssh root@<host> nixos-rebuild switch --rollback`, then revert the commit.
This does not roll back application data or database migrations.
