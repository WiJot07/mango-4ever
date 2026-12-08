# Building the server image yourself

This fork can run a server image that you build on your own PC from the VMaNGOS source, with our own patches in
[`docker/patches/`](../docker/patches), instead of the published `ghcr.io/mserajnik/vmangos-server` image. It is
needed for talents and changes that the database alone cannot express.

## Build

From the repository root (Docker Desktop running). Measured on Will's PC (16 threads): about 5 minutes, 289 MB image.

```sh
docker build -f docker/server/Dockerfile \
  --build-arg VMANGOS_REVISION=0a4fe13051ef5087e59cf5ca0cda014f69fa9045 \
  --build-arg VMANGOS_FAIL_ON_PATCH_ERROR=1 \
  -t vmangos-server:custom .
```

- `VMANGOS_REVISION` is the VMaNGOS commit. Use the same commit your database image was built from, so server and
  database match. The commit of the image you run is in its `io.github.mserajnik.vmangos-deploy.sources.core.revision`
  label (`docker image inspect <image>`), and the server log prints it on start ("Core revision").
- `VMANGOS_FAIL_ON_PATCH_ERROR=1` stops the build if a `.patch` file does not apply, instead of skipping it.
- Every `*.patch` in `docker/patches/` is applied in file name order. Add our C++ changes there.

## Use

In your `compose.yaml` (not tracked), set the mangosd image line, the one with the `&mangosd-image` anchor, to
`vmangos-server:custom`, then `docker compose up -d mangosd`. realmd and the database keep the published images.

## Roll back

Keep a copy of `compose.yaml` from before the change. Put it back and run `docker compose up -d mangosd`. The published
image stays on disk.

## Updating

A newer VMaNGOS commit means pulling the matching database image, changing `VMANGOS_REVISION`, and rebuilding. If a patch
no longer applies, the build stops and says which one.
