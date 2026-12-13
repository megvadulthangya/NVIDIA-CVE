# R470 → R390 CVE Backport Tracker

**Last updated:** 2026-12-13  
**Target source:** NVIDIA Linux proprietary driver R390.157  
**Current phase:** R470 → R390  
**Current active CVE:** CVE-2023-31022  
**Deferred CVEs:** CVE-2023-25515, CVE-2023-25516  
**Overall status:** In progress

This is the single source of truth for project scope, workflow, findings, and handoff status. Do not maintain a separate workflow-update document.

---

## 1. Project objective and scope

Identify and backport NVIDIA R470 Linux GPU Display Driver security fixes that can reasonably be adapted to R390.157 as **source-level patches**, without requiring changes to opaque proprietary components.

**Current scope is R470 → R390 only.** The later R390 → R340 transfer is a separate phase. Do not mix its findings, patches, or status into this tracker until the R470 → R390 phase is finished. Do not jump directly from R470 to R340.

This is a practical source-backport project, not an attempt to reproduce every R470 release change or reverse-engineer proprietary binaries. Prioritize security fixes whose implementation can be understood from available source diffs and adapted independently to R390. It is not necessary to force a patch for every CVE.

### Scope and evidence rules

- Work on one CVE at a time. Keep CVEs separate even when they share a release diff, unless evidence proves they share one inseparable fix.
- Complete the investigation and either **backport** the issue or explicitly **defer** it with a reason before moving to another CVE. A deferred issue is not a fixed issue.
- Confirm that the CVE applies to the **Linux GPU Display Driver R470 branch**. Exclude Windows-only, vGPU guest-only, and vGPU Manager-only issues.
- Do not infer a CVE-to-function mapping from a release version or diff filename alone. Use the NVIDIA advisory to establish applicability and the source diff to establish implementation evidence.
- Use a source-first filter: prioritize visible C/C/header changes that plausibly address the advisory's vulnerability class. Distinguish security changes from kernel API compatibility, build-system maintenance, and unrelated functional work.
- Check whether the relevant function, structure, and execution path exist in R390 before planning a backport.
- Do not reverse-engineer `.o_binary` files, generate bulk symbol inventories, or produce full disassemblies. A binary change is only a note that the release changed an opaque component; it is not a reason to start binary analysis.
- If the reviewed source diff contains no credible source-level candidate and pursuing the issue would require proprietary-binary analysis or speculation, record **no suitable source-level candidate identified** and defer the CVE.
- Deferral does not mean the vulnerability is fixed, not applicable, absent from R390, or proven to exist only in a proprietary binary.
- Do not mark a CVE fixed because a patch was drafted, dry-run checked, or applied. Record every package and validation milestone separately.
- Avoid unrelated cleanup and refactoring. Keep each patch narrow and independently reviewable.

---

## 2. Status model and closure criteria

| Field | Allowed values |
|---|---|
| NVIDIA advisory | Not checked, Checked |
| R470 source diff review | Not started, In progress, Reviewed |
| Source-level suitability | Not assessed, Candidate identified, No suitable source-level candidate identified, Deferred |
| R390 mapping | Not checked, Match found, No matching path, Unclear, Not pursued |
| Patch file | Not started, Drafted, Not applicable, Blocked |
| `mpatch -n` dry-run | Not run, Passed, Failed, Not applicable |
| PKGBUILD integration | Not started, Added, Checked, Not applicable |
| `series.resolved` integration | Not started, Added, Checked, Not applicable |
| Local package build | Not run, Passed, Failed, Not applicable |
| Source synchronization (`src` → `patched`) | Not done, Done, Not applicable |
| Git commit (`develop`) | Not done, Committed, Not applicable |

A source-level backport is **closed as completed** only when the advisory and source evidence have been reviewed, the R390 mapping and adaptation are reviewed, a standalone patch passes `mpatch -n`, the patch is registered in PKGBUILD and `series.resolved`, the local package build succeeds, build `src` is synchronized to `patched`, and the validated changes are committed to the `nvidia-390xx-utils` repository's `develop` branch.

An issue may instead be **deferred** when no credible source-level candidate is found, the R390 path is absent, or the available evidence suggests that a safe source-only backport cannot be made. Deferral is a triage outcome only, not a security fix.

A dry-run is a context/fit check, not an application or build test. Do not infer completion of a later step from an earlier one.

---

## 3. Mandatory patch and package workflow

Follow this source-first sequence for every CVE:

1. **Confirm applicability.** Read the official NVIDIA advisory. Record the vulnerability description, affected product and OS, affected R470 branch, and fixed R470 version. Exclude out-of-scope issues.
2. **Screen the release diff.** Inspect the relevant R470 transition's textual source changes. Identify only plausible security-related C/C/header changes. Classify them as security candidate, compatibility/build maintenance, unrelated functional change, or unresolved.
3. **Apply a practical backportability test.** Ask whether the source change plausibly addresses the stated vulnerability, whether the corresponding R390 code path exists, and whether the fix can be adapted independently without changing opaque proprietary components.
4. **Defer unsuitable candidates early.** If the visible source diff offers no credible source-level candidate and pursuing the issue would require proprietary-binary analysis or speculation, record the reason and defer the CVE. Do not create large symbol/disassembly reports.
5. **Map a credible candidate to R390.** Inspect only the necessary surrounding code, declarations, structures, callers, and API contracts. Do not assume R470 and R390 source layouts match.
6. **Prepare one standalone patch file.** Adapt only the security-relevant change. Preserve R390-specific types, APIs, and structure layout unless changing them is essential to the fix.
7. **Run an `mpatch` dry-run** from the target source root:
   ```bash
   mpatch -n < "$PATCH"
   ```
   This checks context/fit only and must not modify the source tree. If it reports errors or unexpected hunks, stop and correct the patch.
8. **Integrate through packaging, not by hand.** Once the dry-run is clean, add the patch to the package PKGBUILD patch list and `series.resolved`, following existing conventions. Do not manually apply the patch to the unpacked `source` tree. Do not use `mpatch -a` as a manual-application step.
9. **Build locally.** Run the established local `nvidia-390xx-utils` package build. Record the actual result. A dry-run is not a build test.
10. **Synchronize and commit.** After a successful local build, synchronize build `src` → `patched`, then commit the validated package changes to the `nvidia-390xx-utils` repository's `develop` branch. Do not run Git operations inside `~/NVIDIA-390XX-UTILS` or `~/NVIDIA-470XX-UTILS` build/source working directories.
11. **Update this tracker.** Record each milestone and its evidence. Only then move to the next CVE.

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
- Exact R470 release-diff filename and relevant source file/function/hunk, if identified.
- Why a change is considered a security candidate rather than compatibility/build maintenance.
- Exact R390 target file/function and important type, caller, structure, and API facts, if a candidate maps to R390.
- R470-only or unrelated changes deliberately excluded, with reasons.
- Patch filename/path and a short description of the adaptation.
- `mpatch -n` result, package integration, build result, source synchronization, and commit.
- Unresolved questions or limitations.
- Do not claim runtime validation unless it was actually performed.

---

## 4. R470 release-diff inventory

The following release pairs and diff files are present in `470CVE/CVE-Diffs/`. CVE identifiers in filenames are labels, not proof of product/OS applicability. Confirm each issue against its NVIDIA advisory.

| R470 source range | Diff file | CVE group indicated by filename | Current analysis state |
|---|---|---|---|
| 470.42.01 → 470.57.02 | `cve-2021-1093-1095-r470.diff` | CVE-2021-1093, CVE-2021-1094, CVE-2021-1095 | Not started |
| 470.94 → 470.103.01 | `cve-2022-21813-21814-r470.diff` | CVE-2022-21813, CVE-2022-21814 | Not started |
| 470.103.01 → 470.129.06 | `cve-2022-28181-28192-r470.diff` | CVE-2022-28181, CVE-2022-28192 | Not started |
| 470.129.06 → 470.141.03 | `cve-2022-31607-31615-r470.diff` | CVE-2022-31607, CVE-2022-31615 | Not started |
| 470.141.03 → 470.161.03 | `cve-2022-34670-42264-r470.diff` | CVE-2022-34670, CVE-2022-42264 | Not started |
| 470.161.03 → 470.182.03 | `cve-2023-0180-0199-r470.diff` | March 2023 CVE group | CVE-2023-0185 backport closed; other CVEs not yet individually reviewed |
| 470.182.03 → 470.199.02 | `cve-2023-25515-25516-r470.diff` | CVE-2023-25515, CVE-2023-25516 | Both deferred: no suitable source-level candidate identified in the reviewed text diff |
| 470.199.02 → 470.223.02 | `cve-2023-31022-r470.diff` | CVE-2023-31022 | Active: initial source triage only |
| 470.223.02 → 470.239.06 | `cve-2024-0074-42265-r470.diff` | CVE-2024-0074, CVE-2022-42265 | Initial source triage only; CVE-to-hunk mapping unresolved |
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

## 6. Deferred work item: CVE-2023-25515

**Status: DEFERRED — no suitable source-level candidate identified in the reviewed R470 text diff.**

**R470 transition:** 470.182.03 → 470.199.02  
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-25515-25516-r470.diff`  
**Official bulletin:** https://nvidia.custhelp.com/app/answers/detail/a_id/5468  
**Fixed R470 version:** 470.199.02

CVE-2023-25515 affects the NVIDIA GPU Display Driver for Windows and Linux. NVIDIA describes the issue as unexpected untrusted data being parsed (CWE-822). The June 2023 bulletin lists R470 Linux among the affected branches and 470.199.02 as the fixed R470 version. The advisory does not identify the source function or exact security-fix hunk.

### Source-first review performed

The textual 470.182.03 → 470.199.02 diff was reviewed. The relevant visible changes identified were:

- `vm_flags` wrappers and their use in VM-area code: Linux kernel API compatibility for the const `vm_flags` change.
- `dumb_destroy` conftest and conditional callback handling: DRM API compatibility.
- The `nvidia-drm` GEM `NULL` → `ERR_PTR(-ENOMEM)` change in `__nv_drm_gem_nvkms_memory_prime_get_sg_table()`: a callback error-return behavior change, but no evidence links it to CVE-2023-25515.
- The release diff also reports changes to opaque `.o_binary` objects. Their internals were deliberately not reverse-engineered.

The visible source changes reviewed do not provide a credible, CVE-correlated source-level patch candidate. The `NULL` → `ERR_PTR(-ENOMEM)` hunk is not treated as the security fix without supporting evidence.

### Triage decision

**Decision: DEFER.** No R390 mapping or patch will be attempted on the current evidence.

This is not a claim that the CVE is fixed, not applicable to R390, or necessarily binary-only. The available evidence is insufficient to identify a suitable source-level backport.

### Milestone status

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 textual source diff reviewed | Reviewed for source-level candidates |
| Source-level suitability | No suitable source-level candidate identified |
| R390 mapping | Not pursued |
| Patch file | Not started — deferred |
| `mpatch -n` dry-run | Not applicable |
| PKGBUILD / `series.resolved` integration | Not applicable |
| Local package build | Not run |
| `src` → `patched` synchronization | Not applicable |
| Commit to `develop` | Not applicable |

Do not mark this CVE as fixed. Revisit only if new source-level evidence becomes available.

---

## 7. Deferred work item: CVE-2023-25516

**Status: DEFERRED — no suitable source-level candidate identified in the reviewed R470 text diff.**

**R470 transition:** 470.182.03 → 470.199.02  
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-25515-25516-r470.diff`  
**Official bulletin:** https://nvidia.custhelp.com/app/answers/detail/a_id/5468  
**Fixed R470 version:** 470.199.02

The June 2023 NVIDIA bulletin identifies CVE-2023-25516 as a Linux GPU Display Driver kernel-mode integer-overflow issue (CWE-190), affecting the R470 Linux branch and fixed in 470.199.02.

### Source-first review performed

The textual 470.182.03 → 470.199.02 diff was screened for changes involving integer arithmetic, size calculations, bounds checks, and validation.

The visible source changes reviewed were primarily:

- Linux VM API compatibility changes for the `vm_flags` interface.
- DRM API compatibility changes for the `dumb_destroy` callback.
- A GEM callback error-return change from `NULL` to `ERR_PTR(-ENOMEM)`, with no established relationship to integer overflow.

No credible source-level change addressing the CVE's integer-overflow problem was identified in the reviewed text diff. Opaque `.o_binary` objects were deliberately not reverse-engineered.

### Triage decision

**Decision: DEFER.** No R390 mapping or patch will be attempted on the current evidence.

This is not a claim that the vulnerability is fixed, not applicable to R390, or proven to exist only in proprietary binaries. It means only that the available textual source diff has not provided a suitable source-level backport candidate.

### Milestone status

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 textual source diff reviewed | Reviewed for source-level candidates |
| Source-level suitability | No suitable source-level candidate identified |
| R390 mapping | Not pursued |
| Patch file | Not started — deferred |
| `mpatch -n` dry-run | Not applicable |
| PKGBUILD / `series.resolved` integration | Not applicable |
| Local package build | Not run |
| `src` → `patched` synchronization | Not applicable |
| Commit to `develop` | Not applicable |

Do not mark this CVE as fixed. Revisit only if new source-level evidence becomes available.

---

## 8. Active work item: CVE-2023-31022

**Status: ACTIVE — advisory checked; initial source triage only; no R390 mapping or patch yet.**

**R470 transition:** 470.199.02 → 470.223.02  
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-31022-r470.diff`  
**Official bulletin:** https://nvidia.custhelp.com/app/answers/detail/a_id/5491  
**Fixed R470 version:** 470.223.02

### Confirmed advisory scope

The October 2023 NVIDIA bulletin identifies CVE-2023-31022 as a kernel-mode NULL-pointer dereference affecting the R470 Linux GPU Display Driver branch, fixed in 470.223.02.

### Initial R470 source triage

The 470.199.02 → 470.223.02 textual diff changes several areas:

- `common/inc/nv-mm.h` and multiple GUP call sites: Linux `get_user_pages()` / `get_user_pages_remote()` API compatibility changes.
- `nvidia/nv.c`: PCI DMA API calls are converted to the corresponding generic DMA API.
- `nvidia-drm/nvidia-drm-drv.c`: DRM PRIME helper handling changes because helpers are no longer exported by newer kernels.
- `nvidia-uvm/uvm_ce_test.c`: semaphore reduction test values are adjusted.
- Additional UVM call sites are updated for the GUP API changes.
- The release diff also reports changes to opaque `.o_binary` objects; their internals are outside this project's scope.

These are initial triage observations. The GUP and DMA changes appear to be API compatibility work, and the test change is not by itself evidence of a NULL-pointer security fix. **No individual source hunk has yet been confirmed as the CVE-2023-31022 fix.**

### Current milestone status

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 source diff review | Initial source triage only — in progress |
| Source-level suitability | Not assessed |
| R390 mapping | Not checked |
| Patch file | Not started |
| `mpatch -n` dry-run | Not run |
| PKGBUILD integration | Not started |
| `series.resolved` integration | Not started |
| Local package build | Not run |
| `src` → `patched` synchronization | Not done |
| Commit to `develop` | Not done |

### Next action

Continue the source-first review of CVE-2023-31022. Inspect only plausible NULL-pointer-related source changes in the R470 text diff, establish whether any hunk is actually security-relevant, and then check the corresponding R390 code path. Do not start a patch based only on the release version or advisory description. If no credible source-level candidate is found, defer the CVE. Do not inspect proprietary binary internals.

---

## 9. Later work queue: 2024 release transition

### 470.223.02 → 470.239.06

**Diff:** `cve-2024-0074-42265-r470.diff`  
**Official bulletin:** https://nvidia.custhelp.com/app/answers/detail/a_id/5520  
**R470 fixed version:** 470.239.06

The February 28, 2024 NVIDIA bulletin covers the following distinct CVEs for the R470 Linux driver branch:

- **CVE-2024-0074:** out-of-bounds memory access after the end of a buffer (CWE-788).
- **CVE-2022-42265:** kernel-mode integer overflow (CWE-190).

Keep these CVEs as separate work items.

#### Initial R470 source triage

The 470.223.02 → 470.239.06 diff contains these relevant-looking source changes:

- `nvidia/os-mlock.c`: removes `get_io_pages()` and the `page_array` output path; `os_lookup_user_io_memory()` now uses `get_io_ptes()` exclusively.
- `nvidia/nv-mmap.c`: changes a NUMA-related memory-mapping condition.
- `nvidia-peermem/nvidia-peermem.c`: introduces `NV_MEM_CONTEXT_MAGIC` markers and validates the memory context in the P2P free callback.

These changes have not been conclusively mapped to either CVE.

#### Initial R390 comparison

- R390.157 has no separate `nvidia-peermem/` directory.
- R390 does contain `nvidia/nv-p2p.c` and `nvidia/nv-p2p.h`, but these must not be assumed equivalent to the missing PeerDirect client module.
- R390 `nvidia/os-mlock.c` contains `os_lookup_user_io_memory()`, but its implementation differs from both R470 versions.
- R390 already lacks `get_io_pages()` and the `page_array` parameter. It uses its own per-page PFN iteration.
- The security relevance of the `os-mlock.c`, `nv-mmap.c`, and PeerDirect changes remains unresolved.

**Current assessment:** preliminary triage only. No confirmed CVE-to-hunk mapping, no completed R390 security mapping, and no patch. Do not mark either CVE fixed or deferred yet. Revisit them when they reach the active position in the project queue.

Do not investigate proprietary binary objects or generate bulk symbol/disassembly reports.

---

## 10. New-conversation handoff instructions

At the start of a new conversation:

1. Read this tracker first.
2. Respect the **Current phase** and **Current active CVE** above.
3. Continue the active CVE only; do not restart completed investigation or jump to a later diff.
4. Treat deferred issues as unresolved, not fixed. Revisit them only if new source-level evidence appears or the project scope changes.
5. Do not inspect later CVE groups until the active item is completed or deferred.
6. Ask for local command output only when it is needed to resolve a specific, narrowly defined source question. Prefer concise, bounded output; never request bulk symbol tables, full disassembly, huge terminal dumps, or large pasted logs.
7. Do not reverse-engineer proprietary `.o_binary` files for this source-backport project.
8. Keep the project's practical goal in view: select security fixes that can reasonably be backported from visible R470 source changes into R390 without requiring proprietary-component modifications.
9. Update this document after a meaningful status transition so the next conversation can resume from recorded facts rather than assumptions.

**Current handoff:** R470 → R390. CVE-2023-0185 is closed (10/10 successful local builds, source synchronization done, commit `1aa61c7b313c7e1a7bd7eecbec39c2c3ed8beb4e`). CVE-2023-25515 and CVE-2023-25516 are deferred because their reviewed R470 text diff did not provide credible source-level candidates; neither is marked fixed. The active work item is CVE-2023-31022: advisory checked, R470 source triage started, R390 mapping not yet established. The 2024 CVE group is later in the queue and remains preliminary.
