# R470 → R390 CVE Backport Tracker

**Last updated:** 2026-12-12  
**Target source:** NVIDIA Linux proprietary driver R390.157  
**Current phase:** R470 → R390  
**Current active CVE:** CVE-2023-25515  
**Overall status:** In progress

This is the single source of truth for project scope, workflow, findings, and handoff status. Keep it current after every meaningful CVE milestone. Do not maintain a separate workflow-update document.

---

## 1. Project objective and scope

The current objective is to identify and backport applicable security fixes from the NVIDIA R470 Linux GPU Display Driver into the R390.157 source tree.

**Current scope is R470 → R390 only.** The later R390 → R340 transfer is a separate phase. Do not mix its findings, patches, or status into this tracker until the R470 → R390 phase is finished. Do not jump directly from R470 to R340.

The goal is not to transplant complete R470 release diffs. The release-to-release diffs are evidence and search aids. Investigate each security issue independently and adapt only its relevant fix to R390.

### Scope and evidence rules

- Work on one CVE at a time. Even when two CVEs appear in the same release diff, keep them as separate work items unless evidence proves they share one inseparable fix.
- Finish the current issue's investigation, patch, review, packaging, build, source synchronization, and commit before moving to the next CVE.
- Confirm that the CVE applies to the **Linux GPU Display Driver R470 branch**. Do not accidentally include Windows-only, vGPU guest-only, or vGPU Manager-only issues.
- Do not infer a CVE-to-function mapping from a release version or diff filename alone. Use the NVIDIA bulletin for applicability and the source diff for implementation evidence.
- A release diff can contain security fixes, kernel API compatibility changes, functional changes, and unrelated changes. Classify them separately; do not copy unrelated hunks into a security patch.
- Check whether the relevant function, structure, and execution path exist in R390 before planning a backport.
- Record binary-object changes separately. A textual diff cannot explain changes inside proprietary binary blobs.
- Do not mark a CVE fixed because a patch was drafted, dry-run checked, or applied. Record every package and validation milestone separately.
- Avoid unrelated cleanup and refactoring. Keep each patch narrow and independently reviewable.

---

## 2. Status model and closure criteria

Track each milestone separately:

| Field | Allowed values |
|---|---|
| NVIDIA advisory | Not checked, Checked |
| R470 source diff review | Not started, In progress, Reviewed, Binary-only/unknown |
| R390 mapping | Not checked, Match found, No matching path, Unclear |
| Patch file | Not started, Drafted, Not applicable, Blocked |
| `mpatch -n` dry-run | Not run, Passed, Failed |
| PKGBUILD integration | Not started, Added, Checked |
| `series.resolved` integration | Not started, Added, Checked |
| Local package build | Not run, Passed, Failed |
| Source synchronization (`src` → `patched`) | Not done, Done |
| Git commit (`develop`) | Not done, Committed |

A code backport is **closed** only when:

1. The NVIDIA advisory and R470 source evidence have been reviewed.
2. The R390 mapping and adaptation have been reviewed.
3. A standalone patch file exists and `mpatch -n` passes.
4. The patch is registered in the package PKGBUILD and `series.resolved`.
5. The local package build succeeds.
6. The resulting build `src` tree is synchronized into the corresponding `patched` source tree.
7. The validated changes are committed to the `nvidia-390xx-utils` repository's `develop` branch.

A dry-run is a context/fit check, not an application or build test. Do not infer completion of a later step from an earlier one.

---

## 3. Mandatory patch and package workflow

Follow this exact sequence for every CVE:

1. **Confirm applicability.** Read the official NVIDIA bulletin. Record the vulnerability description, affected product and OS, affected R470 branch, and fixed R470 version. Exclude out-of-scope Windows-only or vGPU-only entries.
2. **Inspect one R470 transition.** Read the relevant per-release diff and identify candidate source hunks. Classify each relevant-looking change as security, compatibility, functional, unrelated, or unresolved/binary.
3. **Map to R390.** Find the corresponding R390 function or code path. Inspect the necessary surrounding code, declarations, structures, callers, and API contracts. Do not assume R470 and R390 source layouts match.
4. **Prepare one standalone patch file.** Adapt only the security-relevant change. Preserve R390-specific types, APIs, and structure layout unless changing them is essential to the fix.
5. **Run an `mpatch` dry-run.** From the target source root, run:
   ```bash
   mpatch -n < "$PATCH"
   ```
   This checks context/fit only and must not modify the source tree. If it reports errors or unexpected hunks, stop and correct the patch.
6. **Integrate through packaging, not by hand.** Once the dry-run is clean, add the patch to the package's PKGBUILD patch list and `series.resolved`, following existing conventions. Do not manually apply the patch to the unpacked `source` tree. Do not use `mpatch -a` as a manual-application step.
7. **Build locally.** Run the established local `nvidia-390xx-utils` package build. Record the actual result. A dry-run is not a build test.
8. **Synchronize the built source.** Only after a successful local build, copy the resulting build `src` contents into the corresponding `patched` source directory, following the established process.
9. **Commit the validated result.** Commit the package/patch changes and synchronized source state to the `nvidia-390xx-utils` repository on its `develop` branch. Do not run Git operations inside `~/NVIDIA-390XX-UTILS` or `~/NVIDIA-470XX-UTILS` build/source working directories; commit from the actual package repository.
10. **Update this tracker.** Record the patch, dry-run, PKGBUILD, series, build, synchronization, and commit statuses separately. Only then move to the next CVE.

### Tooling constraints

- Always use the user's `mpatch` tool for patch checks in this project.
- Never use the traditional GNU `patch` command.
- `mpatch -n` is the required non-mutating dry-run.
- Never ask the user to manually apply a patch to the `source` tree.
- Never use `mpatch -a` as a manual-application step.
- The PKGBUILD and `series.resolved` drive actual patch application during the local package build.
- The user confirms the successful build, then synchronizes build `src` → `patched`, and commits from the actual package repository's `develop` branch.

### Evidence to preserve per CVE

Keep a concise record, not huge terminal dumps:

- Official NVIDIA bulletin URL, vulnerability description, affected product/OS/branch, and fixed R470 version.
- Exact R470 release-diff filename and relevant file/function/hunk.
- Exact R390 target file/function and important type, caller, structure, and API facts.
- Why the change is security-relevant and why it applies to R390.
- R470-only or unrelated changes deliberately excluded, with reasons.
- Patch filename/path and a short description of the adaptation.
- `mpatch -n` result, package integration, build result, source synchronization, and commit.
- Unresolved questions or limitations, especially binary-only differences.
- Do not claim runtime validation unless it was actually performed.

---

## 4. R470 release-diff inventory

The following release pairs and diff files are present in `470CVE/CVE-Diffs/`. The CVE identifiers in filenames are labels, not proof of product/OS applicability. Confirm each issue against its NVIDIA advisory.

| R470 source range | Diff file | CVE group indicated by filename | Current analysis state |
|---|---|---|---|
| 470.42.01 → 470.57.02 | `cve-2021-1093-1095-r470.diff` | CVE-2021-1093, CVE-2021-1094, CVE-2021-1095 | Not started |
| 470.94 → 470.103.01 | `cve-2022-21813-21814-r470.diff` | CVE-2022-21813, CVE-2022-21814 | Not started |
| 470.103.01 → 470.129.06 | `cve-2022-28181-28192-r470.diff` | CVE-2022-28181, CVE-2022-28192 | Not started |
| 470.129.06 → 470.141.03 | `cve-2022-31607-31615-r470.diff` | CVE-2022-31607, CVE-2022-31615 | Not started |
| 470.141.03 → 470.161.03 | `cve-2022-34670-42264-r470.diff` | CVE-2022-34670, CVE-2022-42264 | Not started |
| 470.161.03 → 470.182.03 | `cve-2023-0180-0199-r470.diff` | March 2023 CVE group | CVE-2023-0185 backport closed; other CVEs not yet individually reviewed |
| 470.182.03 → 470.199.02 | `cve-2023-25515-25516-r470.diff` | CVE-2023-25515, CVE-2023-25516 | CVE-2023-25515 is the active work item; CVE-2023-25516 is separate and pending |
| 470.199.02 → 470.223.02 | `cve-2023-31022-r470.diff` | CVE-2023-31022 | Initial source triage only |
| 470.223.02 → 470.239.06 | `cve-2024-0074-42265-r470.diff` | CVE-2024-0074, CVE-2022-42265 | Not started |
| 470.239.06 → 470.256.02 | `cve-2024-0090-0092-r470.diff` | CVE-2024-0090, CVE-2024-0092 | Not started |

### Confirmed R470 Linux CVEs in the March 2023 bulletin

The March 30, 2023 NVIDIA GPU Display Driver bulletin lists the following CVEs for the R470 Linux driver branch:

- CVE-2023-0180
- CVE-2023-0184
- CVE-2023-0185
- CVE-2023-0187
- CVE-2023-0188
- CVE-2023-0189
- CVE-2023-0190
- CVE-2023-0191
- CVE-2023-0194
- CVE-2023-0195
- CVE-2023-0198
- CVE-2023-0199

The filename `cve-2023-0180-0199-r470.diff` is a range-style label; it does not mean every CVE number in that interval affects R470 Linux.

Official bulletin: https://nvidia.custhelp.com/app/answers/detail/a_id/5452

### June 2023 bulletin: CVE-2023-25515 and CVE-2023-25516

The June 27, 2023 NVIDIA bulletin identifies both CVE-2023-25515 and CVE-2023-25516 in the Linux GPU Display Driver branch list, including R470, with 470.199.02 as the fixed R470 version.

Keep the issues separate:

- **CVE-2023-25515:** NVIDIA GPU Display Driver for Windows and Linux; unexpected untrusted data is parsed. The bulletin associates it with CWE-822.
- **CVE-2023-25516:** NVIDIA GPU Display Driver for Linux; an unprivileged user can cause a kernel-mode integer overflow. The bulletin associates it with CWE-190.

Official bulletin: https://nvidia.custhelp.com/app/answers/detail/a_id/5468

---

## 5. Completed backport: CVE-2023-0185

**Status: CLOSED — R470 → R390 backport completed.**

**R470 transition:** 470.161.03 → 470.182.03  
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`  
**Official bulletin:** https://nvidia.custhelp.com/app/answers/detail/a_id/5452  
**R390 target:** NVIDIA 390.157

### Security finding and R390 mapping

The bulletin identifies CVE-2023-0185 as a Linux GPU Display Driver kernel-mode sign-conversion issue and includes it in the R470 Linux branch's fixed-CVE list. The corresponding 470.182.03 source diff contains a change to `nvos_create_alloc()` that strongly matches this problem class. NVIDIA does not publish a direct CVE-to-source-function mapping, so the function association is a **strong candidate**, not a vendor-confirmed mapping.

R390 target file/function: `kernel/nvidia/nv.c` — `nvos_create_alloc()`.

Before the patch, R390 used:

- Prototype: `static nv_alloc_t *nvos_create_alloc(struct pci_dev *, int);`
- Function argument: `int num_pages`
- Page-table size: `unsigned int pt_size`
- Size calculation: `pt_size = num_pages * sizeof(nvidia_pte_t *);`
- Structure field: `nv_alloc_t::num_pages` remains `unsigned int`

Relevant callers:

| Caller | Input type |
|---|---|
| `nv_alias_pages()` | `NvU32 page_cnt` |
| `nv_register_peer_io_mem()` | `NvU64 page_count` |
| `nv_register_user_pages()` | `NvU64 page_count` |
| `nv_alloc_pages()` | `NvU32 page_count` |

The `NvU64` callers passed their values to an `int` parameter, potentially losing information before validation.

### R470 fix pattern and R390 adaptation

The R470 change widens `num_pages` and `pt_size` to `NvU64`, checks multiplication overflow, assigns the page count to `at->num_pages`, and verifies that the value survives narrowing to the R390 `unsigned int` structure field.

The R390 adaptation:

- Changed the declaration and definition of `nvos_create_alloc()` to accept `NvU64 num_pages`.
- Kept R390's `struct pci_dev *` parameter; the separate R470 `struct device *` change was not imported.
- Changed `pt_size` to `NvU64`.
- Preserved `nv_alloc_t::num_pages` as `unsigned int` and validated the narrowing conversion.
- Kept the patch narrowly scoped to `nvos_create_alloc()`.

### Related investigation and exclusions

- R390 `os_alloc_mem(void **address, NvU64 size)` already accepts a 64-bit size and checks conversion to `unsigned long`; large allocations use `nv_vmalloc()` in a sleepable context.
- A separate `NvU32` size in memory-debug tracking/free handling was noticed. No `NV_MEM_LOGGER` definition was found in the searched source files. This is a separate pre-existing concern and was not included in this CVE patch.
- The R470 diff also changes a DRM syncpoint user-copy operation. R390 has no corresponding `put_user`, `copy_to_user`, `postSyncptFd`, `fd_user_ptr`, or equivalent syncpoint/fence path in its `nvidia-drm` / `nvidia-modeset` source. That DRM hunk was correctly excluded.
- The same R470 release diff contains other compatibility/functional changes, including ACPI remove-callback compatibility, simpledrm/screen-info fallback, DRM EDID API compatibility, and build-system changes. They were not imported into this security patch.
- The release diff also changes `nvidia/nv-kernel.o_binary` and `nvidia-modeset/nv-modeset-kernel.o_binary`. Their internal changes cannot be classified from the textual diff. The visible `nvos_create_alloc()` hunk must not be claimed to explain every CVE addressed by that release.

### Patch and package integration

- Patch: `0001-CVE-2023-0185-nvos-create-alloc.patch`
- User-reported patch location: `~/NVIDIA-390XX-UTILS/build/nvidia-390xx-utils/0001-CVE-2023-0185-nvos-create-alloc.patch`
- `mpatch -n`: **Passed**; expected `nvidia/nv.c` hunks were shown without errors.
- PKGBUILD: patch added to the `_debian_patches` list; `pkgrel` changed from 8 to 9 and checksums updated.
- `series.resolved`: patch entry added.

### Local package build validation

The user reported successful local builds for all 10 kernel/configuration targets:

| Kernel/configuration | Reported kernel version | Result |
|---|---|---|
| linux61 normal | 6.1.194-1-MANJARO | Clean |
| linux61 RT | 6.1.193-1-rt73-MANJARO | Clean |
| linux66 normal | 6.6.164-1-MANJARO | Clean |
| linux66 RT | 6.6.163-1-rt85-MANJARO | Clean |
| linux612 normal | 6.12.121-1-MANJARO | Clean |
| linux612 RT | 6.12.119-1-rt25-MANJARO | Clean |
| linux618 normal | 6.18.67-1-MANJARO | Clean |
| linux73 normal | 7.3.8-1-MANJARO | Clean |
| linux74 normal | 7.4.0-rc6-1-MANJARO | Clean |
| linux-next normal | 7.4.0-rc6-next-20261211-1-MANJARO | Clean |

All 10 builds reported: `errors: 0`, `warnings clean: 0`, `suspicious: 0`; all five modules (`nvidia`, `nvidia-drm`, `nvidia-modeset`, `nvidia-uvm`, `nvidia-wq`) were produced and MODPOST completed successfully.

**Source synchronization:** the user explicitly confirmed that the final build `src` contents, including the applied CVE patch, were copied into the corresponding `patched` source tree.

**Commit:** `1aa61c7b313c7e1a7bd7eecbec39c2c3ed8beb4e`  
**Repository:** https://github.com/megvadulthangya/nvidia-390xx-utils  
**Branch:** `develop`  
**Commit message:** `add CVE-2023-0185 patch`

No runtime validation is claimed.

### Final milestone status

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 source diff reviewed for this candidate | Reviewed; mapping remains a strong candidate, not vendor-confirmed |
| R390 function/callers/constraints reviewed | Done |
| Patch file | Drafted and integrated |
| `mpatch -n` dry-run | Passed |
| PKGBUILD integration | Done |
| `series.resolved` integration | Done |
| Local package build | Passed — 10/10 targets |
| `src` → `patched` synchronization | Done |
| Commit to `develop` | Committed |

---

## 6. Active work item: CVE-2023-25515

**Status: ACTIVE — advisory checked; source triage only; no R390 mapping or patch yet.**

**R470 transition:** 470.182.03 → 470.199.02  
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-25515-25516-r470.diff`  
**Official bulletin:** https://nvidia.custhelp.com/app/answers/detail/a_id/5468  
**Fixed R470 version:** 470.199.02

### Confirmed advisory scope

CVE-2023-25515 affects the NVIDIA GPU Display Driver for Windows and Linux. NVIDIA describes the issue as unexpected untrusted data being parsed (CWE-822). The June 2023 bulletin lists CVE-2023-25515 among the CVEs addressed by the R470 Linux driver branch update, fixed in 470.199.02.

The advisory establishes product/OS/branch applicability and the fixed version. It does **not** identify the source function or the exact security-fix hunk.

### Initial R470 diff triage

The 470.182.03 → 470.199.02 diff includes, among other changes:

- VM-flag API compatibility wrappers in `common/inc/nv-mm.h`.
- New kernel API conftests and corresponding `nvidia.Kbuild` / `conftest.sh` updates.
- VM-area flag access changes in `nvidia/nv-mmap.c`.
- DRM callback compatibility changes, including dumb-buffer destroy handling.
- An `nvidia-drm` GEM error-return change from `NULL` to `ERR_PTR(-ENOMEM)`.
- Binary changes in `nvidia-modeset`.

These are initial navigation findings only. **No individual hunk has been confirmed as the CVE-2023-25515 security fix.** Do not assume the `NULL` → `ERR_PTR(-ENOMEM)` change or a VM API compatibility wrapper is the vulnerability fix.

### Current milestone status

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 source diff review | Initial triage only — in progress |
| R390 mapping | Not checked |
| Patch file | Not started |
| `mpatch -n` dry-run | Not run |
| PKGBUILD integration | Not started |
| `series.resolved` integration | Not started |
| Local package build | Not run |
| `src` → `patched` synchronization | Not done |
| Commit to `develop` | Not done |

### Next action

Continue CVE-2023-25515 only: inspect the R470 diff in context, identify the security-relevant source change using evidence, then locate and inspect the corresponding R390 code path. Do not draft a patch until the R470-to-R390 mapping is supported. Do not start CVE-2023-25516 during this work item.

---

## 7. Separate pending work item: CVE-2023-25516

**Status: NOT STARTED — deliberately held until CVE-2023-25515 is closed.**

CVE-2023-25516 is a separate Linux kernel-mode integer-overflow issue (CWE-190) in the June 2023 NVIDIA bulletin. R470 Linux is listed as affected, with 470.199.02 as the fixed version.

It shares the 470.182.03 → 470.199.02 release diff with CVE-2023-25515, but that does not make the two issues one patch or one work item. After CVE-2023-25515 is closed, return to this bulletin and diff and investigate CVE-2023-25516 independently.

---

## 8. Initial triage notes for later groups

These notes are preliminary. They must not interrupt the active CVE-2023-25515 work item.

### 470.199.02 → 470.223.02

Diff: `cve-2023-31022-r470.diff`

The NVIDIA October 2023 bulletin confirms CVE-2023-31022 for R470 Linux, fixed in 470.223.02. It describes a kernel-mode NULL-pointer dereference. The visible source diff contains get-user-pages API adaptation, DMA API changes, DRM symbol checks, and other changes. No specific R390-equivalent security fix has yet been identified.

Official bulletin: https://nvidia.custhelp.com/app/answers/detail/a_id/5491

---

## 9. New-conversation handoff instructions

At the start of a new conversation:

1. Read this tracker first.
2. Respect the **Current phase** and **Current active CVE** above.
3. Continue the active CVE only; do not restart completed investigation or jump to a later diff.
4. Do not begin CVE-2023-25516 until CVE-2023-25515 is closed or explicitly blocked.
5. Do not inspect unrelated source groups until the active item is closed.
6. Ask for local command output only when it is needed to resolve a specific source question. The assistant cannot inspect the user's local source tree directly.
7. Update this document after a meaningful status transition so the next conversation can resume from recorded facts rather than assumptions.

**Current handoff:** R470 → R390; CVE-2023-0185 is closed (10/10 successful local builds, source synchronization done, commit `1aa61c7b313c7e1a7bd7eecbec39c2c3ed8beb4e`). Active work item: CVE-2023-25515; advisory checked, R470 diff triage only, R390 mapping not yet established. CVE-2023-25516 remains separate and pending.
