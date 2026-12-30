# Multus CNI fork of Cennso

This is a fork of [k8snetworkplumbingwg/multus-cni](https://github.com/k8snetworkplumbingwg/multus-cni).
The default branch `cennso` holds only the workflows of this fork. The code is on the other branches:

| Branch or tag | Content |
|---|---|
| `master`, `v*` | Mirror of upstream, updated by the Sync workflow every 6 hours. Never commit to them. |
| `cennso-v<version>` | An upstream release with our patches |
| `v<version>-cennso.<n>` | A release of ours, built by the Build workflow |
| `fix/*` | A patch on top of `master`, proposed upstream as a pull request |

Sync also disables the upstream workflows, so only Sync and Build run here.

## Patches

| Patch | Upstream |
|---|---|
| `podRequestTimeoutMs` option and `--pod-request-timeout-ms` flag: timeout for each request for the pod to the API server | [#1461](https://github.com/k8snetworkplumbingwg/multus-cni/issues/1461) |

## Make a release

1. Create `cennso-v<version>` from the upstream tag `v<version>` and cherry-pick the patches with `git cherry-pick -x`.
2. Tag it `v<version>-cennso.1` and push the branch and the tag.
3. Run the Build workflow with the tag. It pushes `registry.cennso.com/cennso/external/k8snetworkplumbingwg/multus-cni:<tag>`.

Drop a patch once upstream releases it.
