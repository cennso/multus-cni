# Multus CNI fork of Cennso

This is a fork of [k8snetworkplumbingwg/multus-cni](https://github.com/k8snetworkplumbingwg/multus-cni).
The default branch `cennso` holds only the tasks to maintain this fork ([mise.toml](mise.toml)) and the Dockerfile of our image. The code is on the other branches:

| Branch or tag | Content |
|---|---|
| `master`, `v*` | Mirror of upstream, updated with `mise run sync`. Never commit to them. |
| `cennso-v<version>` | An upstream release with our patches |
| `v<version>-cennso.<n>` | A release of ours, built with `mise run build` |
| `fix/*` | A patch on top of `master`, proposed upstream as a pull request |

The upstream GitHub workflows are disabled in this fork; nothing runs in GitHub Actions.

## Patches

| Patch | Upstream |
|---|---|
| `podRequestTimeoutMs` option and `--pod-request-timeout-ms` flag: timeout for each request for the pod to the API server | [#1461](https://github.com/k8snetworkplumbingwg/multus-cni/issues/1461) |

## Make a release

You need Docker with buildx, sudo for the tests, and `docker login registry.cennso.com` with push rights.

1. Run `mise run sync` to get the upstream tag.
2. Create `cennso-v<version>` from the upstream tag `v<version>`, cherry-pick the patches with `git cherry-pick -x`, and push the branch.
3. Run `mise run test cennso-v<version>`.
4. Run `mise run build-dev cennso-v<version>`. It pushes `registry.cennso.com/cennso-dev/external/k8snetworkplumbingwg/multus-cni:v<version>-dev-<commit>` for amd64 and arm64. Test it on a Core Cluster.
5. Tag the tested commit `v<version>-cennso.1` and push the tag.
6. Run `mise run build v<version>-cennso.1`. It pushes `registry.cennso.com/cennso/external/k8snetworkplumbingwg/multus-cni:<tag>` for amd64 and arm64 and prints the digest.

A pushed tag is never rebuilt. To change a release, make a new `-cennso.<n+1>` tag.

Drop a patch once upstream releases it.
