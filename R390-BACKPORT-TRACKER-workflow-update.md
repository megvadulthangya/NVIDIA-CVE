# Tracker update — package-based patch workflow

This update is intended for the existing `R390-BACKPORT-TRACKER.md` in the root of `megvadulthangya/NVIDIA-CVE`.

## 1. Add these rules under the scope / R390 adaptation constraints

- Always use `mpatch`; do not use the traditional GNU `patch` command in this project.
- `mpatch -n` is a dry-run/context check only. It displays the proposed changes and does not modify the source tree.
- A clean `mpatch -n` run is the point at which the patch moves to package integration. Do **not** manually apply the patch to the `source` tree.
- Do not use `mpatch -a` as a manual-application step. Actual source changes must be produced through the established PKGBUILD and `series.resolved` package-build workflow.

## 2. Replace the status model with this table

| Field | Allowed values |
|---|---|
| Advisory | Not checked, Checked |
| R470 source review | Not started, In progress, Reviewed, Binary-only/unknown |
| R390 mapping | Not checked, Match found, No matching path, Unclear |
| Patch file | Not started, Drafted, Not applicable, Blocked |
| `mpatch -n` dry-run | Not run, Passed, Failed |
| PKGBUILD integration | Not started, Added, Checked |
| `series.resolved` integration | Not started, Added, Checked |
| Local package build | Not run, Passed, Failed |
| Source synchronization (`src` → `patched`) | Not done, Done |
| Git commit (`develop`) | Not done, Committed |

A CVE backport is closed only after the dry-run passes, the patch is registered in the PKGBUILD and `series.resolved`, the local package build succeeds, the built `src` contents are synchronized into the `patched` tree, and the validated result is committed to the `nvidia-390xx-utils` repository's `develop` branch. Record each milestone separately; never infer a later step from an earlier one.

## 3. Replace the active CVE-2023-0185 status table and next action

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 source diff reviewed | Partially reviewed |
| R390 function and callers located | Match found |
| R390 type/structure constraints checked | Checked |
| Patch file drafted | Done — `0001-CVE-2023-0185-nvos-create-alloc.patch` |
| `mpatch -n` dry-run | Passed — expected `nvidia/nv.c` hunks shown, no error reported |
| PKGBUILD integration | Not yet |
| `series.resolved` integration | Not yet |
| Local package build | Not run |
| `src` → `patched` synchronization | Not done |
| Commit to `nvidia-390xx-utils` `develop` | Not done |

Patch location reported by the user: `~/NVIDIA-390XX-UTILS/build/nvidia-390xx-utils/0001-CVE-2023-0185-nvos-create-alloc.patch`.

**Next action:** add this patch to the PKGBUILD and `series.resolved` following the package's existing conventions, then run the local package build. Do not manually apply it to the source tree. Do not move to the next CVE until this item is closed or explicitly blocked.

## 4. Replace the per-CVE workflow section with this sequence

1. **Confirm applicability.** Read the official NVIDIA bulletin. Record the CVE description, affected product/OS, affected R470 branch, and fixed R470 version. Exclude out-of-scope Windows-only or vGPU-only entries.
2. **Inspect one R470 transition.** Read only the relevant per-release diff and identify candidate source hunks. Classify relevant-looking changes as security, compatibility, functional, or unresolved/binary.
3. **Map to R390.** Find the corresponding R390 function or code path. Inspect only the necessary surrounding code, declarations, structures, callers, and API contracts.
4. **Prepare one standalone patch file.** Adapt only the security-relevant change. Preserve R390-specific types, APIs, and structure layout unless a change is essential to the fix. Record the patch filename and location.
5. **Run an `mpatch` dry-run.** From the target source root, run `mpatch -n < "$PATCH"`. This checks context/fit only and must not modify the source tree. If it reports errors or unexpected hunks, stop and correct the patch. Do not use GNU `patch`.
6. **Integrate through packaging, not by hand.** Once the dry-run is clean, add the patch to the package's PKGBUILD and `series.resolved`, following the existing conventions. Do not manually apply the patch to the `source` directory; do not use `mpatch -a` as a manual application step.
7. **Build locally.** Run the established local `nvidia-390xx-utils` package build. Record the actual command and result. A dry-run is not a build test.
8. **Synchronize the built source.** Only after a successful local build, copy the contents of the build's `src` directory into the corresponding `patched` source directory, following the user's established process.
9. **Commit the validated result.** Commit the package/patch changes to the `nvidia-390xx-utils` repository on its `develop` branch. Do not run Git operations inside `~/NVIDIA-390XX-UTILS` or `~/NVIDIA-470XX-UTILS` build/source working directories; commit from the actual package repository.
10. **Update this tracker.** Record patch, dry-run, PKGBUILD, series, build, synchronization, and commit status separately. Only then move to the next CVE.

## 5. Replace the current handoff line

**Current handoff:** R470 → R390; active candidate CVE-2023-0185; standalone patch drafted and `mpatch -n` dry-run passed. It has not yet been added to the PKGBUILD / `series.resolved`, built locally, synchronized from `src` to `patched`, or committed to `nvidia-390xx-utils` `develop`.

## 6. Important project-specific reminder

The patch is not applied manually to the unpacked source tree. The dry-run validates that it fits; package metadata registers it; the local PKGBUILD build applies it as part of the build. After a successful build, the user synchronizes `src` into `patched` and commits the validated package changes on `develop`.
