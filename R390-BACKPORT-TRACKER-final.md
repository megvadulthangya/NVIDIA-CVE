# R470 → R390 CVE Backport Tracker

**Last updated:** 2026-12-14  
**Target source:** NVIDIA Linux proprietary driver R390.157  
**Current phase:** R470 → R390  
**Current active CVE:** CVE-2023-25516 — R390 code-path investigation
**Previously deferred, now unresolved:** CVE-2023-25516  
**Overall status:** In progress

This is the single source of truth for project scope, workflow, findings, and handoff status. Do not maintain a separate workflow-update document.

---

## 1. Project objective and scope

Identify and backport NVIDIA R470 Linux GPU Display Driver security fixes that can reasonably be adapted to R390.157 as **source-level patches**, without requiring changes to opaque proprietary components.

**Current scope is R470 → R390 only.** The later R390 → R340 transfer is a separate phase. Do not mix its findings, patches, or status into this tracker until the R470 → R390 phase is finished. Do not jump directly from R470 to R340.

This is a practical source-backport project, not an attempt to reproduce every R470 release change or reverse-engineer proprietary binaries. Prioritize security fixes whose implementation can be understood from available source diffs and adapted independently to R390.

It is not necessary to force a patch for every CVE. A CVE may already be fixed in the target R390 release, may not affect the R390 branch, or may not have an identifiable source-level fix in the available source code.

### Scope and evidence rules

- Work on one CVE at a time.
- Keep CVEs separate even when they share a release diff, unless evidence proves they share one inseparable fix.
- Confirm that the CVE applies to the **Linux GPU Display Driver R470 branch**.
- Separately confirm whether the CVE applies to the **R390 Linux branch**. Do not assume that R470 applicability implies R390 applicability.
- Use the NVIDIA advisory's branch-specific CVE lists and fixed-version tables when available.
- Do not infer a CVE-to-function mapping from a release version or diff filename alone.
- Use the advisory to establish applicability and the source diff to establish implementation evidence.
- Use a source-first filter: prioritize visible C/C/header changes that plausibly address the advisory's vulnerability class.
- Distinguish security changes from kernel API compatibility, build-system maintenance, and unrelated functional work.
- Check whether the relevant function, structure, and execution path exist in R390 before planning a backport.
- Do not assume that a similarly named or structurally similar R390 function is necessarily the affected R470 code path.
- Verify input types, data flow, size limits, validation, and caller behavior before concluding that a candidate is vulnerable.
- Do not reverse-engineer `.o_binary` files, generate bulk symbol inventories, or produce full disassemblies.
- A binary change is only a note that the release changed an opaque component; it is not a reason to start binary analysis.
- Do not mark an issue as `DEFERRED` merely because an initial text-diff scan did not immediately reveal an obvious fix.
- Do not mark an issue as `CLOSED` without evidence that the target branch is not affected, that the target release already contains the fix, or that the required backport and validation have actually been completed.
- Deferral does not mean the vulnerability is fixed, not applicable, absent from R390, or proven to exist only in a proprietary binary.
- Do not mark a CVE fixed because a patch was drafted, dry-run checked, or applied. Record every package and validation milestone separately.
- Avoid unrelated cleanup and refactoring. Keep each patch narrow and independently reviewable.

### Correction of previous triage decisions

Some CVEs were previously assigned `DEFERRED` or `CLOSED` before their corresponding R390 execution paths and relevant source changes had been adequately investigated.

Those premature classifications are not accepted as validated conclusions.

Unless a CVE has a documented, completed investigation in this tracker, its previous preliminary status must not be treated as a final decision.

The following distinction is important:

- **CVE-2023-0185:** genuinely completed; its patch, package integration, local builds, source synchronization, and commit are documented below.
- **CVE-2022-34670:** closed; NVIDIA lists R390.157 as the fixed release. Its investigation is documented in section 6.
- **CVE-2023-0198:** investigated; deferred as source-level backport. Its findings are documented in section 7.
- **CVE-2023-0189:** investigated; deferred for the current source-level backport project because no corresponding R390 Tegra NVHOST / syncpoint / out-fence path was identified. R390 vulnerability status remains unresolved.
- **CVE-2023-0180:** investigated; deferred for the current source-level backport project because no CVE-specific R470 source hunk was mapped to an R390 implementation. A possible EDID buffer-size validation issue was observed, but its relationship to this CVE remains unconfirmed. R390 vulnerability status remains unresolved.
- **CVE-2023-0184:** investigated; deferred for the current source-level backport project because the reviewed R470 transition contains no mapped NVKMS source fix and the relevant nvKmsIoctl() implementation is not present in the inspected open-source C/header files. R390 vulnerability status remains unresolved.
- **CVE-2023-0187:** investigated; deferred for the current source-level backport project because no CVE-specific R470 C/header fix was identified and the reviewed NVKMS path reaches the opaque nvKmsIoctl() implementation. Other inventoried ioctl entry points were not exhaustively audited. R390 vulnerability status remains unresolved.
- **CVE-2023-0188:** investigated; deferred for the current source-level backport project because no CVE-specific R470 C/header fix was identified. Debian lists the R390 legacy-390xx 390.157-17 package as vulnerable. A separate possible EDID-buffer overread in R390's DRM connector code was identified, but the same return-copy sequence is present in R470.161.03 and R470.182.03 and has not been mapped to this CVE. R390 vulnerability status remains unresolved.
- **CVE-2023-0190:** investigated; deferred for the current source-level backport project because the reviewed R470 transition contains no verifiable CVE-specific C/header fix. R390's ACPI remove callback dereferences `device->driver_data` without a NULL check, but the inspected add/remove lifecycle did not establish a reachable NULL dereference; a separate notifier install/uninstall cleanup asymmetry was retained as an unrelated review candidate. NVIDIA does not list R390 in the March 2023 Linux branch table, while Debian lists legacy-390xx 390.157-17 as vulnerable. R390 vulnerability status remains unresolved.
- **CVE-2023-0191:** investigated; deferred for an independent CVE-specific patch. The R390 `nvos_create_alloc()` page-table count/size mismatch is a strong candidate for the advisory's out-of-bounds-access class, and the relevant guards are already present in the completed CVE-2023-0185 backport. NVIDIA does not publish a direct function-to-CVE mapping; R390 vulnerability status remains unresolved.
- **CVE-2023-25515:** deferred as a source-level backport after the bounded visible-source investigation in section 23. R390 vulnerability status remains unresolved.
- **CVE-2023-25516:** previous deferral decision withdrawn; remains unresolved and is the next active item.
- Other CVEs with only preliminary diff screening remain unresolved or not yet individually reviewed.

Do not turn preliminary observations into final security conclusions.

---

## 2. Status model and closure criteria

| Field | Allowed values |
|---|---|
| NVIDIA advisory | Not checked, Checked |
| R470 source diff review | Not started, In progress, Reviewed |
| Source-level suitability | Not assessed, Candidate identified, No suitable source-level candidate identified, Unresolved |
| R390 applicability | Not checked, Affected, Not listed as affected, Unclear |
| R390 mapping | Not checked, Match found, No matching path, Unclear, Not pursued |
| Existing R390 fix verification | Not checked, In progress, Verified present, Not found, Unclear |
| Patch file | Not started, Drafted, Not applicable, Blocked |
| `mpatch -n` dry-run | Not run, Passed, Failed, Not applicable |
| PKGBUILD integration | Not started, Added, Checked, Not applicable |
| `series.resolved` integration | Not started, Added, Checked, Not applicable |
| Local package build | Not run, Passed, Failed, Not applicable |
| Source synchronization (`src` → `patched`) | Not done, Done, Not applicable |
| Git commit (`develop`) | Not done, Committed, Not applicable |

A source-level backport is **closed as completed** only when:

1. The advisory and source evidence have been reviewed.
2. R390 applicability and the corresponding code path have been investigated.
3. The R390 adaptation is understood.
4. A standalone patch passes `mpatch -n`.
5. The patch is registered in PKGBUILD and `series.resolved`.
6. The local package build succeeds.
7. Build `src` is synchronized to `patched`.
8. The validated changes are committed to the `nvidia-390xx-utils` repository's `develop` branch.

A CVE may also be closed without creating a patch when the source-level investigation verifies that the target release already contains the required vendor fix.

An issue may be **deferred** when the investigation establishes that no suitable source-level backport can reasonably be made, the relevant R390 path is absent, or the available evidence is insufficient to proceed without proprietary-binary analysis or speculation.

Deferral is a triage outcome only, not a security fix.

A dry-run is a context/fit check, not an application or build test. Do not infer completion of a later step from an earlier one.

### Bounded investigation rule

After the advisory and relevant R470 textual diff have been screened, limit each CVE to **three targeted source-inspection rounds**. Stop earlier when two consecutive rounds produce no credible candidate or lead only to an opaque proprietary implementation. Do not expand into unrelated subsystems merely to exhaustively inventory them.

At the limit, record the paths actually inspected, the negative findings, and the unresolved boundary. If no source-level candidate is supported, defer only the source-level backport, keep vulnerability applicability unresolved unless authoritative evidence settles it, and move to the next CVE. Every investigation block must end with either a concrete candidate and patch plan or a documented no-go decision.

---

## 3. Mandatory patch and package workflow

Follow this source-first sequence for every CVE:

1. **Confirm applicability.**
   Read the official NVIDIA advisory. Record the vulnerability description, affected product and OS, affected R470 branch, affected R390 branch if listed, and fixed versions.

2. **Screen the release diff.**
   Inspect the relevant R470 transition's textual source changes. Identify only plausible security-related C/C/header changes. Classify them as security candidate, compatibility/build maintenance, unrelated functional change, or unresolved.

3. **Check the fixed-version context.**
   Determine whether the target R390 release is already listed by NVIDIA as fixed. If it is, investigate the existing R390 source before considering a new patch.

4. **Apply a practical backportability test.**
   Ask whether the source change plausibly addresses the stated vulnerability, whether the corresponding R390 code path exists, and whether the fix can be adapted independently without changing opaque proprietary components.

5. **Map a credible candidate to R390.**
   Inspect only the necessary surrounding code, declarations, structures, callers, and API contracts. Do not assume R470 and R390 source layouts match.

6. **Verify the actual data flow.**
   Follow the relevant values from their input or caller through validation and use. Check integer widths, signedness, bounds, allocation sizes, and any narrowing conversions. Do not infer a vulnerability merely from a type that looks smaller.

7. **Prepare one standalone patch file only when justified.**
   Adapt only the security-relevant change. Preserve R390-specific types, APIs, and structure layout unless changing them is essential to the fix.

8. **Run an `mpatch` dry-run** from the target source root:

   ```bash
   mpatch -n < "$PATCH"
   ```

This checks context/fit only and must not modify the source tree. If it reports errors or unexpected hunks, stop and correct the patch.

9. **Integrate through packaging, not by hand.**\
   Once the dry-run is clean, add the patch to the package PKGBUILD patch list and `series.resolved`, following existing conventions. Do not manually apply the patch to the unpacked `source` tree. Do not use `mpatch -a` as a manual-application step.
10. **Build locally.**\
    Run the established local `nvidia-390xx-utils` package build. Record the actual result. A dry-run is not a build test.
11. **Synchronize and commit.**\
    After a successful local build, synchronize build `src` → `patched`, then commit the validated package changes to the `nvidia-390xx-utils` repository's `develop` branch. Do not run Git operations inside `~/NVIDIA-390XX-UTILS` or `~/NVIDIA-470XX-UTILS` build/source working directories.
12. **Update this tracker.**\
    Record each milestone and its evidence. Only then move to the next CVE.

### **Tooling constraints**

- Always use the user's `mpatch` tool for patch checks in this project.
- Never use the traditional GNU `patch` command.
- `mpatch -n` is the required non-mutating dry-run.
- Never ask the user to manually apply a patch to the `source` tree.
- Never use `mpatch -a` as a manual-application step.
- The PKGBUILD and `series.resolved` drive actual patch application during the local package build.
- The user confirms the successful build, then synchronizes build `src` → `patched`, and commits from the actual package repository's `develop` branch.

### **Evidence to preserve per CVE**

Keep a concise record, not huge terminal dumps:

- Official NVIDIA bulletin URL, vulnerability description, affected product/OS/branch, and fixed versions.
- Whether R390 is explicitly included in the advisory's affected-branch list.
- Exact R470 release-diff filename and relevant source file/function/hunk, if identified.
- Why a change is considered a security candidate rather than compatibility/build maintenance.
- Exact R390 target file/function and important type, caller, structure, and API facts, if a candidate maps to R390.
- Existing R390 fix evidence, if the target version is already listed as fixed.
- R470-only or unrelated changes deliberately excluded, with reasons.
- Patch filename/path and a short description of the adaptation.
- `mpatch -n` result, package integration, build result, source synchronization, and commit.
- Unresolved questions or limitations.
- Do not claim runtime validation unless it was actually performed.

## **4. R470 release-diff inventory**

The following release pairs and diff files are present in `470CVE/CVE-Diffs/`.

CVE identifiers in filenames are labels, not proof of product/OS applicability. Confirm each issue against its NVIDIA advisory.

| R470 source range       | Diff file                        | CVE group indicated by filename             | Current analysis state                                                          |
| ----------------------- | -------------------------------- | ------------------------------------------- | ------------------------------------------------------------------------------- |
| 470.42.01 → 470.57.02   | `cve-2021-1093-1095-r470.diff`   | CVE-2021-1093, CVE-2021-1094, CVE-2021-1095 | Not started                                                                     |
| 470.94 → 470.103.01     | `cve-2022-21813-21814-r470.diff` | CVE-2022-21813, CVE-2022-21814              | Not started                                                                     |
| 470.103.01 → 470.129.06 | `cve-2022-28181-28192-r470.diff` | CVE-2022-28181, CVE-2022-28192              | Not started                                                                     |
| 470.129.06 → 470.141.03 | `cve-2022-31607-31615-r470.diff` | CVE-2022-31607, CVE-2022-31615              | Not started                                                                     |
| 470.141.03 → 470.161.03 | `cve-2022-34670-42264-r470.diff` | CVE-2022-34670, CVE-2022-42264 | CVE-2022-34670 closed: upstream fixed in R390.157; no additional backport. Exact source mapping unresolved. CVE-2022-42264 is not listed for R390 Linux |
| 470.161.03 → 470.182.03 | `cve-2023-0180-0199-r470.diff` | March 2023 CVE group | CVE-2023-0185 backport closed; CVE-2023-0180, CVE-2023-0184, CVE-2023-0187, CVE-2023-0188, and CVE-2023-0190 investigated and deferred; CVE-2023-0189 and CVE-2023-0198 deferred; remaining CVEs not individually reviewed |
| 470.182.03 → 470.199.02 | `cve-2023-25515-25516-r470.diff` | CVE-2023-25515, CVE-2023-25516              | Preliminary source screening only; both unresolved; previous deferral withdrawn |
| 470.199.02 → 470.223.02 | `cve-2023-31022-r470.diff`       | CVE-2023-31022                              | Preliminary source triage only; unresolved; not currently active                |
| 470.223.02 → 470.239.06 | `cve-2024-0074-42265-r470.diff`  | CVE-2024-0074, CVE-2022-42265               | Preliminary source triage only; both unresolved                                 |
| 470.239.06 → 470.256.02 | `cve-2024-0090-0092-r470.diff`   | CVE-2024-0090, CVE-2024-0092                | Not started                                                                     |

### **November 2022 bulletin: R390 and R470 Linux applicability**

Official bulletin:

[https://nvidia.custhelp.com/app/answers/detail/a_id/5415](https://nvidia.custhelp.com/app/answers/detail/a_id/5415?utm_source=chatgpt.com)

The NVIDIA November 2022 bulletin lists the following CVEs for the R390 Linux driver branch:

- CVE-2022-34670
- CVE-2022-34674
- CVE-2022-34675
- CVE-2022-34677
- CVE-2022-34680
- CVE-2022-42257
- CVE-2022-42258
- CVE-2022-42259

The same bulletin lists CVE-2022-34670 and CVE-2022-42264 for R470 Linux.

**Important distinction:**

- CVE-2022-34670 affects both R470 and R390 Linux.
- CVE-2022-42264 is listed for R470 Linux but is not included in the bulletin's R390 Linux branch list.
- CVE-2022-42264 is a separate vulnerability and must not be conflated with CVE-2022-34670.
- The presence of both identifiers in the same R470 diff filename does not establish that they share a fix.

The bulletin identifies:

- R470 fixed version for CVE-2022-34670: **470.161.03**
- R390 fixed version for CVE-2022-34670: **390.157**

The target source version for this project is R390.157. Therefore, the active investigation must verify the fix already expected to be present in that release before considering a new patch.

### **Confirmed R470 Linux CVEs in the March 2023 bulletin**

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

Only CVE-2023-0185 has a completed backport documented in this tracker. CVE-2023-0180, CVE-2023-0184, CVE-2023-0187, CVE-2023-0188, CVE-2023-0189, CVE-2023-0190, and CVE-2023-0198 have been investigated and deferred as source-level backports; their R390 vulnerability status remains unresolved where stated in their individual sections. The other CVEs must be reviewed individually.

Official bulletin:

[https://nvidia.custhelp.com/app/answers/detail/a_id/5452](https://nvidia.custhelp.com/app/answers/detail/a_id/5452?utm_source=chatgpt.com)

### **June 2023 bulletin: CVE-2023-25515 and CVE-2023-25516**

The June 27, 2023 NVIDIA bulletin identifies both CVE-2023-25515 and CVE-2023-25516 in the Linux GPU Display Driver branch list, including R470, with 470.199.02 as the fixed R470 version.

Keep the issues separate:

- **CVE-2023-25515:** NVIDIA GPU Display Driver for Windows and Linux; unexpected untrusted data is parsed. The bulletin associates it with CWE-822.
- **CVE-2023-25516:** NVIDIA GPU Display Driver for Linux; an unprivileged user can cause a kernel-mode integer overflow. The bulletin associates it with CWE-190.

Previous preliminary deferral decisions for these CVEs have been withdrawn. Neither is currently considered fixed or finally deferred.

Official bulletin:

[https://nvidia.custhelp.com/app/answers/detail/a_id/5468](https://nvidia.custhelp.com/app/answers/detail/a_id/5468?utm_source=chatgpt.com)

## **5. Completed backport: CVE-2023-0185**

**Status: CLOSED — R470 → R390 backport completed.**

**R470 transition:** 470.161.03 → 470.182.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5452](https://nvidia.custhelp.com/app/answers/detail/a_id/5452?utm_source=chatgpt.com)\
**R390 target:** NVIDIA 390.157

### **Security finding and R390 mapping**

The bulletin identifies CVE-2023-0185 as a Linux GPU Display Driver kernel-mode sign-conversion issue and includes it in the R470 Linux branch's fixed-CVE list.

The corresponding 470.182.03 source diff contains a change to `nvos_create_alloc()` that strongly matches this problem class. NVIDIA does not publish a direct CVE-to-source-function mapping, so the function association is a **strong candidate**, not a vendor-confirmed mapping.

R390 target file/function: `kernel/nvidia/nv.c` — `nvos_create_alloc()`.

Before the patch, R390 used:

- Prototype: `static nv_alloc_t *nvos_create_alloc(struct pci_dev *, int);`
- Function argument: `int num_pages`
- Page-table size: `unsigned int pt_size`
- Size calculation: `pt_size = num_pages * sizeof(nvidia_pte_t *);`
- Structure field: `nv_alloc_t::num_pages` remains `unsigned int`

Relevant callers:

| Caller                      | Input type         |
| --------------------------- | ------------------ |
| `nv_alias_pages()`          | `NvU32 page_cnt`   |
| `nv_register_peer_io_mem()` | `NvU64 page_count` |
| `nv_register_user_pages()`  | `NvU64 page_count` |
| `nv_alloc_pages()`          | `NvU32 page_count` |

The `NvU64` callers passed their values to an `int` parameter, potentially losing information before validation.

### **R470 fix pattern and R390 adaptation**

The R470 change widens `num_pages` and `pt_size` to `NvU64`, checks multiplication overflow, assigns the page count to `at->num_pages`, and verifies that the value survives narrowing to the R390 `unsigned int` structure field.

The R390 adaptation:

- Changed the declaration and definition of `nvos_create_alloc()` to accept `NvU64 num_pages`.
- Kept R390's `struct pci_dev *` parameter; the separate R470 `struct device *` change was not imported.
- Changed `pt_size` to `NvU64`.
- Preserved `nv_alloc_t::num_pages` as `unsigned int` and validated the narrowing conversion.
- Kept the patch narrowly scoped to `nvos_create_alloc()`.

### **Related investigation and exclusions**

- R390 `os_alloc_mem(void **address, NvU64 size)` already accepts a 64-bit size and checks conversion to `unsigned long`; large allocations use `nv_vmalloc()` in a sleepable context.
- A separate `NvU32` size in memory-debug tracking/free handling was noticed. No `NV_MEM_LOGGER` definition was found in the searched source files. This is a separate pre-existing concern and was not included in this CVE patch.
- The R470 diff also changes a DRM syncpoint user-copy operation. R390 has no corresponding `put_user`, `copy_to_user`, `postSyncptFd`, `fd_user_ptr`, or equivalent syncpoint/fence path in its `nvidia-drm` / `nvidia-modeset` source. That DRM hunk was correctly excluded.
- The same R470 release diff contains other compatibility/functional changes, including ACPI remove-callback compatibility, simpledrm/screen-info fallback, DRM EDID API compatibility, and build-system changes. They were not imported into this security patch.
- The release diff also changes `nvidia/nv-kernel.o_binary` and `nvidia-modeset/nv-modeset-kernel.o_binary`. Their internal changes cannot be classified from the textual diff. The visible `nvos_create_alloc()` hunk must not be claimed to explain every CVE addressed by that release.

### **Patch and package integration**

- Patch: `0001-CVE-2023-0185-nvos-create-alloc.patch`
- User-reported patch location: `~/NVIDIA-390XX-UTILS/build/nvidia-390xx-utils/0001-CVE-2023-0185-nvos-create-alloc.patch`
- `mpatch -n`: **Passed**; expected `nvidia/nv.c` hunks were shown without errors.
- PKGBUILD: patch added to the `_debian_patches` list; `pkgrel` changed from 8 to 9 and checksums updated.
- `series.resolved`: patch entry added.

### **Local package build validation**

The user reported successful local builds for all 10 kernel/configuration targets:

| Kernel/configuration | Reported kernel version           | Result |
| -------------------- | --------------------------------- | ------ |
| linux61 normal       | 6.1.194-1-MANJARO                 | Clean  |
| linux61 RT           | 6.1.193-1-rt73-MANJARO            | Clean  |
| linux66 normal       | 6.6.164-1-MANJARO                 | Clean  |
| linux66 RT           | 6.6.163-1-rt85-MANJARO            | Clean  |
| linux612 normal      | 6.12.121-1-MANJARO                | Clean  |
| linux612 RT          | 6.12.119-1-rt25-MANJARO           | Clean  |
| linux618 normal      | 6.18.67-1-MANJARO                 | Clean  |
| linux73 normal       | 7.3.8-1-MANJARO                   | Clean  |
| linux74 normal       | 7.4.0-rc6-1-MANJARO               | Clean  |
| linux-next normal    | 7.4.0-rc6-next-20261211-1-MANJARO | Clean  |

All 10 builds reported: `errors: 0`, `warnings clean: 0`, `suspicious: 0`; all five modules (`nvidia`, `nvidia-drm`, `nvidia-modeset`, `nvidia-uvm`, `nvidia-wq`) were produced and MODPOST completed successfully.

**Source synchronization:** the user explicitly confirmed that the final build `src` contents, including the applied CVE patch, were copied into the corresponding `patched` source tree.

**Commit:** `1aa61c7b313c7e1a7bd7eecbec39c2c3ed8beb4e`\
**Repository:** [https://github.com/megvadulthangya/nvidia-390xx-utils](https://github.com/megvadulthangya/nvidia-390xx-utils?utm_source=chatgpt.com)\
**Branch:** `develop`\
**Commit message:** `add CVE-2023-0185 patch`

No runtime validation is claimed.

### **Final milestone status**

| Item                                         | Status                                                             |
| -------------------------------------------- | ------------------------------------------------------------------ |
| NVIDIA advisory checked                      | Checked                                                            |
| R470 source diff reviewed for this candidate | Reviewed; mapping remains a strong candidate, not vendor-confirmed |
| R390 function/callers/constraints reviewed   | Done                                                               |
| Patch file                                   | Drafted and integrated                                             |
| `mpatch -n` dry-run                          | Passed                                                             |
| PKGBUILD integration                         | Done                                                               |
| `series.resolved` integration                | Done                                                               |
| Local package build                          | Passed — 10/10 targets                                             |
| `src` → `patched` synchronization            | Done                                                               |
| Commit to `develop`                          | Committed                                                          |

## 6. Completed: CVE-2022-34670

**Status: CLOSED — upstream-fixed in R390.157; no additional backport required.**

- NVIDIA lists R390.157 as the fixed version for CVE-2022-34670.
- Debian's changelog confirms that the upstream R390.157 release addresses this CVE.
- R470.161.03 changes `pages` from `unsigned int` to `NvU64` in `nvidia_mmap_numa()`.
- R390.157 uses a structurally different PPC64LE mapping implementation.
- The remaining R390 `unsigned int pages` was investigated, but no evidence established that it represents an unfixed instance of this CVE.
- The exact source-level implementation of the upstream fix in R390.157 remains unidentified.

**Decision:** No additional patch will be created. The CVE is closed based on the vendor's fixed-version information, not on an independently identified source hunk.

## **7. Investigated work item: CVE-2023-0198**

**Status: DEFERRED — no suitable source-level backport candidate identified in R390.**

**R470 transition:** 470.161.03 → 470.182.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5452](https://nvidia.custhelp.com/app/answers/detail/a_id/5452?utm_source=chatgpt.com)

### **R470 findings**

NVIDIA's 470.182.03 release notes describe an under-allocation in a reallocation of tracking structures in the virtual address space allocation code path.

The visible R470 source diff contains the `nvos_create_alloc()` change, which is already associated with the separate CVE-2023-0185 backport. It must not be assumed to also fix CVE-2023-0198.

The release diff also changes `nvidia/nv-kernel.o_binary`. However, the exact relationship between this binary change and CVE-2023-0198 has not been established.

### **R390 source investigation**

The following R390 interfaces were inspected:

- `nvUvmInterfaceAddressSpaceCreate()`
- `nvUvmInterfaceMemoryAllocFB()`
- `nvUvmInterfaceMemoryAllocSys()`

They forward VA-space and allocation parameters to:

- `rm_gpu_ops_address_space_create()`
- `rm_gpu_ops_memory_alloc_fb()`
- `rm_gpu_ops_memory_alloc_sys()`

The corresponding declarations are in `common/inc/nv.h`. The actual implementations are not present in the inspected open-source kernel-module source.

No corresponding `realloc` / `reallocate` implementation or directly backportable tracking-structure allocation was identified in the R390 C and header files.

### **Applicability and limitations**

NVIDIA's March 2023 Linux branch list names R470 and R450, but not R390. The bulletin nevertheless warns that earlier unsupported branches may also be affected.

Debian's security tracker lists the R390 390.157 package as vulnerable. Therefore, this investigation does not establish that R390 is unaffected or fixed.

### **Decision**

No patch created.

The available evidence does not support a source-level R390 backport without modifying or reverse-engineering opaque proprietary RM code.

This item is deferred for the current source-level backport project. Its vulnerability status in R390 remains unresolved.

### **Milestone status**

| Item                                     | Status                                                                    |
| ---------------------------------------- | ------------------------------------------------------------------------- |
| NVIDIA advisory checked                  | Checked                                                                   |
| R470 textual source diff                 | Reviewed                                                                  |
| Source-level suitability                 | No suitable source-level candidate identified                             |
| R390 applicability                       | Unclear; not listed in March 2023 Linux branch list, but Debian tracker lists R390 390.157 as vulnerable |
| R390 mapping                             | No matching path in inspected open-source kernel-module source            |
| Existing R390 fix verification           | Not established                                                           |
| Patch file                               | Not applicable                                                            |
| `mpatch -n` dry-run                      | Not applicable                                                            |
| PKGBUILD / `series.resolved` integration | Not applicable                                                            |
| Local package build                      | Not applicable                                                            |
| `src` → `patched` synchronization        | Not applicable                                                            |
| Commit to `develop`                      | Not applicable                                                            |

## **8. Investigated work item: CVE-2023-0189**

**Status: DEFERRED — no suitable source-level R390 backport candidate identified; R390 vulnerability status remains unresolved.**

**R470 transition:** 470.161.03 → 470.182.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5452](https://nvidia.custhelp.com/app/answers/detail/a_id/5452?utm_source=chatgpt.com)\
**Fixed R470 version:** 470.182.03

### **Advisory and R470 source findings**

The March 2023 NVIDIA bulletin identifies CVE-2023-0189 as a Linux GPU Display Driver kernel-mode issue (CWE-822). The R470 Linux branch is listed, with 470.182.03 as the fixed version. R390 is not named in the bulletin's branch list; the bulletin cautions that earlier unsupported releases may also be affected. Debian's security tracker lists the R390 390.157 package as vulnerable.

The R470 transition contains a change in `nvidia-drm/nvidia-drm-modeset.c` from `put_user(fd, plane_state->fd_user_ptr)` to `copy_to_user(plane_state->fd_user_ptr, &fd, sizeof(fd))`.

The related out-fence path is conditional on `NV_LINUX_NVHOST_H_PRESENT` and `CONFIG_TEGRA_GRHOST`. The `fd_user_ptr` is populated through the DRM plane atomic-property path and is later used to return the post-syncpoint file descriptor. However, the exact relationship between this hunk and CVE-2023-0189 has not been established. `put_user()` is itself a checked user-space access helper, so the helper substitution alone is not proof of the security fix.

### **R390 source investigation**

The R390.157 source was searched for the corresponding Tegra NVHOST, syncpoint, and out-fence path. No matching implementation or references to `postSyncptFd`, `fd_user_ptr`, `NV_LINUX_NVHOST_H_PRESENT`, or `CONFIG_TEGRA_GRHOST` were found in the relevant `nvidia-drm` / `nvidia-modeset` sources.

No corresponding R390 source path was identified to which the R470 change could be adapted.

### **Decision and limitations**

No patch created. The exact CVE-to-hunk mapping remains unconfirmed, and the R390 source investigation found no matching implementation. Therefore, no suitable source-level backport can currently be justified.

This item is deferred for the current source-level backport project only. This is not a finding that R390 is unaffected or fixed; its vulnerability status remains unresolved.

### **Milestone status**

| Item                                     | Status                                                                    |
| ---------------------------------------- | ------------------------------------------------------------------------- |
| NVIDIA advisory checked                  | Checked                                                                   |
| R470 textual source diff                 | Reviewed                                                                  |
| Source-level suitability                 | No suitable source-level candidate identified                             |
| R390 applicability                       | Unclear; not listed in the bulletin's branch list, but Debian lists R390 390.157 as vulnerable |
| R390 mapping                             | No matching Tegra NVHOST / syncpoint / out-fence path identified          |
| Existing R390 fix verification           | Not established                                                           |
| Patch file                               | Not applicable                                                            |
| `mpatch -n` dry-run                      | Not applicable                                                            |
| PKGBUILD / `series.resolved` integration | Not applicable                                                            |
| Local package build                      | Not applicable                                                            |
| `src` → `patched` synchronization        | Not applicable                                                            |
| Commit to `develop`                      | Not applicable                                                            |

## **9. Investigated work item: CVE-2023-0180**

**Status: DEFERRED — no CVE-specific R470 source fix has been mapped to a backportable R390 source path. R390 vulnerability status remains unresolved.**

**R470 transition:** 470.161.03 → 470.182.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5452](https://nvidia.custhelp.com/app/answers/detail/a_id/5452)\
**Fixed R470 version:** 470.182.03

### **Advisory and applicability**

NVIDIA identifies CVE-2023-0180 as an out-of-bounds read in a Linux GPU Display Driver kernel-mode layer handler (CWE-125, CVSS 7.1). The March 2023 bulletin lists the issue for the Linux R470 and R450 branches, with 470.182.03 and 450.236.01 respectively as fixed versions. R390 is not named in the branch table; NVIDIA notes that earlier software branches may also be affected. Debian's security tracker lists `nvidia-graphics-drivers-legacy-390xx` version 390.157-17 as vulnerable.

### **R470 source review**

The 470.161.03 → 470.182.03 diff was reviewed. The `nvidia-drm/nvidia-drm-connector.c` EDID hunk adapts access to `connector->override_edid` for a DRM API change. This does not establish an out-of-bounds-read fix.

The EDID return-copy sequence using `pDetectParams->edid.bufferSize` is unchanged between R470.161.03 and R470.182.03. It therefore cannot be identified as the CVE-specific source fix in this transition.

Other visible changes include ACPI callback compatibility, screen-info fallback, page-table allocation size validation (investigated separately under CVE-2023-0185), DRM/build compatibility changes, and conftest updates. No CVE-2023-0180-to-hunk mapping was established. The changed `.o_binary` files are opaque and are not reverse-engineered.

### **R390 source investigation**

R390's `common/inc/nvkms-kapi.h` defines `NVKMS_KAPI_EDID_BUFFER_SIZE` as 2048. The `edid.bufferSize` member is `NvU16`, while `edid.buffer` is a fixed 2048-byte array.

In `nvidia-drm/nvidia-drm-connector.c`, after `nvKms->getDynamicDisplayInfo()` returns, the connected-display path checks `bufferSize` only for nonzero before allocating `nv_connector->edid` and copying `bufferSize` bytes from the fixed-size `pDetectParams->edid.buffer`. There is no explicit `bufferSize <= sizeof(pDetectParams->edid.buffer)` check immediately before this copy.

This is a potential out-of-bounds read if KMS returns a size greater than 2048. However, the implementation behind `getDynamicDisplayInfo()` was not found in the inspected open-source C/header files. `nvKmsKapiGetFunctionsTable()` obtains the function table through `nvKmsKapiGetFunctionsTableInternal()`, whose implementation was not found in the inspected source. The investigation did not establish that an oversized value can actually be returned or that this path is the defect described by CVE-2023-0180.

The same EDID return-copy sequence is present unchanged in R470.161.03 and R470.182.03.

### **Decision and limitations**

No CVE-specific R390 patch was created. The EDID size-bound check is a separate hardening candidate that may warrant independent review, but it is not established as the CVE-2023-0180 fix and must not be presented as a CVE backport.

CVE-2023-0180 is deferred for the current source-level R470 → R390 backport project because no verifiable CVE-specific source hunk has been mapped to an R390 implementation. This does not establish that R390 is unaffected or fixed; its vulnerability status remains unresolved.

### **Milestone status**

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 textual source diff | Reviewed; no CVE-specific source hunk identified |
| Source-level suitability | No verifiable CVE-specific backport candidate |
| R390 applicability | Not listed in NVIDIA's branch table; Debian lists 390.157-17 as vulnerable |
| R390 mapping | Potential EDID size-bound issue identified; KMS origin and CVE mapping unverified |
| Existing R390 fix verification | Not established |
| Patch file | Not applicable |
| `mpatch -n` dry-run | Not applicable |
| PKGBUILD / `series.resolved` integration | Not applicable |
| Local package build | Not applicable |
| `src` → `patched` synchronization | Not applicable |
| Commit to `develop` | Not applicable |

## **10. Investigated work item: CVE-2023-0184**

**Status: DEFERRED — no verifiable CVE-specific source-level R390 backport candidate identified; R390 vulnerability status remains unresolved.**

**R470 transition:** 470.161.03 → 470.182.03\\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`\\
**Official bulletin:** [NVIDIA March 2023 bulletin](https://nvidia.custhelp.com/app/answers/detail/a_id/5452)\\
**Debian security tracker:** [CVE-2023-0184](https://security-tracker.debian.org/tracker/CVE-2023-0184)\\
**Fixed R470 version:** 470.182.03

### **Advisory and applicability**

NVIDIA identifies CVE-2023-0184 as a kernel-mode layer handler issue affecting the Linux and Windows GPU Display Driver, classified as CWE-822 (Untrusted Pointer Dereference), with CVSS 8.8. The NVIDIA Linux branch table lists R470, with 470.182.03 as the fixed version, but does not list R390. Debian's security tracker lists the R390 390.157-17 package as vulnerable. Therefore, this investigation does not establish that R390 is unaffected or fixed.

### **R470 source review**

The 470.161.03 → 470.182.03 textual diff was reviewed for the NVKMS path. The visible implementations of `nvkms_copyin()` and `nvkms_copyout()` in `nvidia-modeset/nvidia-modeset-linux.c`, together with `nvKmsNvU64ToPointer()` and `nvKmsNvU64AddressIsSafe()` in `nvidia-modeset/nvkms-ioctl.h`, are unchanged between the two R470 source snapshots. These files are not changed in the textual R470 release diff.

The wrappers perform user-memory access through `copy_from_user()` and `copy_to_user()`. `nvKmsNvU64AddressIsSafe()` checks whether converting the `NvU64` address to `NvUPtr` would lose bits; it does not itself validate that the address refers to accessible memory.

The ioctl path forwards the address and size to `nvKmsIoctl()`, but the implementation of that handler is not present in the inspected open-source C/header files. The release diff changes opaque `.o_binary` components, including `nvidia-modeset/nv-modeset-kernel.o_binary`, but no evidence maps those binary changes specifically to CVE-2023-0184. They are not reverse-engineered in this project.

### **R390 source investigation**

R390.157 contains the same visible `nvkms_copyin()` / `nvkms_copyout()` wrapper pattern and the same `NvU64`-to-pointer conversion and width-preservation check. The ioctl forwarding path likewise reaches `nvKmsIoctl()`, whose implementation was not found in the inspected open-source C/header files.

The inspected source therefore does not expose the internal handler logic needed to establish whether the untrusted-pointer condition described by the advisory exists in R390 or how the R470 fix was implemented. The wrapper code alone is not evidence of a vulnerable dereference: the actual user-memory copies use the kernel's checked `copy_from_user()` / `copy_to_user()` helpers.

### **Decision and limitations**

No patch was created. The reviewed R470 transition contains no confirmed CVE-specific NVKMS source hunk that can be mapped to R390. Proceeding would require assumptions about the internal `nvKmsIoctl()` implementation or analysis of opaque binary components, neither of which is justified within this source-level backport project.

CVE-2023-0184 is therefore deferred for the current R470 → R390 source-level backport project only. This does not establish that R390 is unaffected or fixed; its vulnerability status remains unresolved.

### **Milestone status**

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 textual source diff | Reviewed; no CVE-specific NVKMS C/header hunk identified |
| Source-level suitability | No verifiable source-level backport candidate identified |
| R390 applicability | Not listed in NVIDIA's branch table; Debian lists R390 390.157-17 as vulnerable |
| R390 mapping | `nvKmsIoctl()` implementation not present in inspected open-source C/header files |
| Existing R390 fix verification | Not established |
| Patch file | Not applicable |
| `mpatch -n` dry-run | Not applicable |
| PKGBUILD / `series.resolved` integration | Not applicable |
| Local package build | Not applicable |
| `src` → `patched` synchronization | Not applicable |
| Commit to `develop` | Not applicable |

## **11. Investigated work item: CVE-2023-0187**

**Status: DEFERRED — no verifiable CVE-specific source-level R390 backport candidate identified in the reviewed paths. Other inventoried ioctl entry points were not exhaustively audited. R390 vulnerability status remains unresolved.**

**R470 transition:** 470.161.03 → 470.182.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`\
**Official bulletin:** [NVIDIA March 2023 bulletin](https://nvidia.custhelp.com/app/answers/detail/a_id/5452)\
**Debian security tracker:** [CVE-2023-0187](https://security-tracker.debian.org/tracker/CVE-2023-0187)\
**Fixed R470 version:** 470.182.03

### **Advisory and applicability**

NVIDIA describes CVE-2023-0187 as an out-of-bounds read in a kernel-mode layer handler in the Windows and Linux GPU Display Driver, potentially leading to denial of service (CWE-125, CVSS 6.1). The March 30, 2023 bulletin lists CVE-2023-0187 in the R470 Linux branch's addressed-CVE list and identifies 470.182.03 as the fixed R470 version. The bulletin does not list the CVE for the R450 or R390 Linux branches. NVIDIA notes that earlier software branch releases may also be affected, so the absence of R390 from the branch table is not evidence that R390.157 is unaffected.

The Debian CVE tracker currently has no status row for `nvidia-graphics-drivers-legacy-390xx` under this CVE. That omission does not establish that the R390 branch is unaffected or fixed. The Debian page records fixed versions for other NVIDIA source packages, including the R470 branch.

### **R470 source review**

The 470.161.03 → 470.182.03 textual diff was reviewed. It contains no identified CVE-2023-0187-specific C/header hunk in the visible NVKMS ioctl path. The `nvidia/nv.c` change to `nvos_create_alloc()` was separately associated with CVE-2023-0185. The `nvidia/os-interface.c` change to `os_get_screen_info()` adds a fallback for generic system framebuffers and is a kernel/system-framebuffer compatibility change, not an identified out-of-bounds-read fix. The DRM EDID change is also an API compatibility adaptation, while the `nvidia-drm-modeset.c` user-pointer change was investigated separately under CVE-2023-0189.

The diff changes opaque `nvidia/nv-kernel.o_binary` and `nvidia-modeset/nv-modeset-kernel.o_binary` objects. No evidence maps either binary change specifically to CVE-2023-0187. These objects are not reverse-engineered in this source-level backport project.

### **R390 source investigation**

The R390 `nvidia_ioctl()` path in `nvidia/nv.c` was reviewed. The wrapper allocates and copies the argument buffer using the supplied `arg_size`; the `NV_ESC_IOCTL_XFER_CMD` path checks the transfer-structure size and enforces `NV_ABSOLUTE_MAX_IOCTL_SIZE`. The reviewed fixed-command handlers include their own size checks where they read the corresponding structures. `NV_ESC_QUERY_DEVICE_INTR` has no visible structure-size check, but its shown field operations write `intrStatus` and `status`; this alone does not demonstrate the out-of-bounds read described by CVE-2023-0187. Other commands are forwarded to `rm_ioctl()`, whose implementation is not present in the inspected C/header source.

The NVKMS path was also examined as a possible kernel-mode layer handler. `nvkms_ioctl()` validates the outer `NvKmsIoctlParams` ioctl size, copies the outer structure from user space, and forwards its inner `cmd`, `address`, and `size` through `nvkms_ioctl_common()` to `nvKmsIoctl()`. The structure uses `NvU32` for `cmd` and `size`, and `NvU64` for `address`. The common wrapper checks the open-instance state and locking, but the actual `nvKmsIoctl()` implementation is not present in the inspected open-source C/header files.

The visible `nvkms_copyin()` and `nvkms_copyout()` callbacks check that converting the `NvU64` address to `NvUPtr` does not lose bits, then use the kernel's checked `copy_from_user()` / `copy_to_user()` helpers. The address-width check does not itself establish that an address is accessible, but the actual user-memory access is performed by those checked helpers. No additional C/header call sites for these callbacks were found beyond their definitions/declarations; the internal NVKMS implementation that consumes them is not visible.

A broader ioctl-entry-point search also identified NVLink, UVM, DRM, and frontend ioctl handlers. Those alternative paths were inventoried but were not individually audited for this CVE. Their existence is therefore retained as an explicit limitation; the NVKMS and `nvidia_ioctl()` findings must not be generalized into proof that every R390 kernel-mode handler was examined.

### **Decision and limitations**

No patch was created. The reviewed R470 transition contains no verifiable CVE-2023-0187-specific C/header fix that can be mapped to R390. The examined NVKMS path reaches the opaque `nvKmsIoctl()` implementation, and the general RM ioctl path reaches the opaque `rm_ioctl()` implementation. The changed `.o_binary` components cannot be assigned to this CVE without unsupported inference. Continuing toward a patch would require identifying the responsible internal handler or auditing additional paths; no source-level change is justified by the evidence collected so far.

CVE-2023-0187 is therefore deferred for the current R470 → R390 source-level backport project only. This does not establish that R390 is unaffected or fixed; its vulnerability status remains unresolved. The alternative NVLink, UVM, DRM, and frontend ioctl paths remain possible subjects for a separately targeted investigation if new evidence points to them.

### **Milestone status**

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 textual source diff | Reviewed; no CVE-specific visible C/header hunk identified |
| Source-level suitability | No verifiable source-level backport candidate identified in the reviewed paths |
| R390 applicability | Not listed in NVIDIA's Linux branch table; Debian tracker has no legacy-390xx status row; unresolved |
| R390 mapping | NVKMS `nvKmsIoctl()` and RM `rm_ioctl()` implementations not present in inspected open-source C/header files; other ioctl paths not fully audited |
| Existing R390 fix verification | Not established |
| Patch file | Not applicable |
| `mpatch -n` dry-run | Not applicable |
| PKGBUILD / `series.resolved` integration | Not applicable |
| Local package build | Not applicable |
| `src` → `patched` synchronization | Not applicable |
| Commit to `develop` | Not applicable |

## **12. Investigated work item: CVE-2023-0188**

**Status: DEFERRED — no verifiable CVE-specific source-level R390 backport candidate identified in the reviewed R470 transition. Debian lists the R390 legacy-390xx package as vulnerable; the exact vulnerable implementation and CVE-to-hunk mapping remain unresolved.**

**R470 transition:** 470.161.03 → 470.182.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`\
**Official bulletin:** [NVIDIA March 2023 bulletin](https://nvidia.custhelp.com/app/answers/detail/a_id/5452)\
**Debian security tracker:** [CVE-2023-0188](https://security-tracker.debian.org/tracker/CVE-2023-0188)\
**Fixed R470 version:** 470.182.03

### **Advisory and applicability**

NVIDIA describes CVE-2023-0188 as an out-of-bounds read in a kernel-mode layer handler in the Windows and Linux GPU Display Driver, which may lead to denial of service. The bulletin classifies the issue as CWE-119 with CVSS 3.1 base score 5.5 (AV:L/AC:L/PR:L/UI:N/S:U/C:N/I:N/A:H). The March 30, 2023 Linux branch table lists CVE-2023-0188 for R470 and R450; the R470 fixed version is 470.182.03. R390 is not named in the branch-specific table. NVIDIA cautions that earlier software branch releases may also be affected, so the omission does not establish that R390.157 is unaffected.

The Debian Security Tracker lists `nvidia-graphics-drivers-legacy-390xx` version `390.157-17` as vulnerable and the source package as unfixed. `390.157-17` is the Debian package version, not a separate NVIDIA upstream driver release. This is evidence of an R390 vulnerability assessment by Debian, but it does not identify the defective function or the vendor's fix implementation.

### **R470 source review**

The 470.161.03 → 470.182.03 textual diff was reviewed. No visible C/header hunk could be confidently mapped to the CWE-119 out-of-bounds-read issue. The `nvidia/nv.c` `nvos_create_alloc()` size-validation change was already investigated and backported under CVE-2023-0185. The ACPI callback changes, `os_get_screen_info()` framebuffer fallback, DRM EDID API adaptation, and build/conftest changes are compatibility or build changes, not established CVE-2023-0188 fixes. The `nvidia-drm/nvidia-drm-modeset.c` user-pointer change is a copy-to-user path and has not been mapped to this out-of-bounds-read CVE.

The R470 transition changes opaque `nvidia/nv-kernel.o_binary` and `nvidia-modeset/nv-modeset-kernel.o_binary` objects. No evidence maps either binary change specifically to CVE-2023-0188. These objects are not reverse-engineered in this source-level backport project.

### **R390 source investigation**

R390 defines `NVKMS_KAPI_EDID_BUFFER_SIZE` as 2048 in `common/inc/nvkms-kapi.h`. `NvKmsKapiDynamicDisplayParams.edid.buffer` is a fixed `NvU8[2048]` array, while `edid.bufferSize` is an `NvU16` and can represent values greater than 2048. The `getDynamicDisplayInfo()` API documentation describes the structure as in/out display, EDID, and connection parameters, but the inspected declaration does not document a separate maximum for the returned `bufferSize`; the fixed array itself establishes the storage capacity.

In `nvidia-drm/nvidia-drm-connector.c`, `__nv_drm_detect_encoder()` first zeroes the complete `pDetectParams` structure. For a user-provided EDID override, it checks `edid->length <= sizeof(pDetectParams->edid.buffer)` before copying into the fixed array. It then calls `nvKms->getDynamicDisplayInfo()`. On the non-override return path, if the display is connected and `edid.bufferSize` is nonzero, the code allocates `edid.bufferSize` bytes and copies that many bytes from the fixed 2048-byte `edid.buffer` without checking `edid.bufferSize <= sizeof(edid.buffer)`. If KMS returns a value greater than 2048, the source read in this `memcpy()` extends beyond the fixed EDID array.

The `bufferSize` field is `NvU16`, so its type does not itself enforce the 2048-byte capacity. A source search in the inspected `nvidia-drm`, `nvidia-modeset`, and `common` trees found no other visible `edid.bufferSize` consumer or upper-bound validation beyond the override-input check. The connector detection callback reaches `__nv_drm_connector_detect_internal()`, which iterates possible encoders and invokes `__nv_drm_detect_encoder()`; the DRM connector `.detect` callback forwards to that internal function. This establishes the normal connector-detection call path, but does not by itself prove attacker control over an oversized KMS return value.

The implementation behind `nvKms->getDynamicDisplayInfo()` was not found in the inspected open-source C/header files. Therefore the investigation has not established whether the internal KMS implementation can return `bufferSize > 2048`, whether it independently enforces the array capacity, or whether an unprivileged user can cause such a return value.

### **Separate EDID hardening candidate — not mapped to this CVE**

The same EDID return-copy sequence was checked in both R470.161.03 and R470.182.03. Both versions allocate using `pDetectParams->edid.bufferSize` and copy that many bytes from the fixed `pDetectParams->edid.buffer`; neither version adds the missing upper-bound check in this transition. Consequently, this R390 boundary-validation concern is not an identifiable source hunk from the reviewed R470 fix transition and must not be presented as the CVE-2023-0188 backport. Preserve it as a separate hardening candidate for independent review. Do not silently fold it into this CVE's status or patch queue.

### **Decision and limitations**

No CVE-specific patch was created. The reviewed R470 transition contains no verifiable visible C/header fix that can be mapped to the R390 implementation. The EDID return-copy path contains a concrete missing upper-bound check in the visible R390 connector code, but the same sequence exists in both reviewed R470 versions, and the internal KMS producer is not visible. The EDID issue is therefore a separate hardening candidate, not a demonstrated CVE-2023-0188 fix. The proprietary binary changes cannot be assigned to this CVE without unsupported inference.

CVE-2023-0188 is deferred for the current R470 → R390 source-level backport project only. This does not establish that R390 is unaffected or fixed. Debian lists the R390 legacy-390xx 390.157-17 package as vulnerable; the exact vulnerable implementation and CVE-specific fix remain unidentified.

### **Milestone status**

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 textual source diff | Reviewed; no verifiable CVE-2023-0188-specific visible C/header hunk identified |
| Source-level suitability | No verifiable CVE-specific backport candidate identified |
| R390 applicability | NVIDIA does not list R390 in the branch table; Debian lists legacy-390xx 390.157-17 as vulnerable |
| R390 mapping | Potential EDID source overread found in `nvidia-drm/nvidia-drm-connector.c`; KMS producer behavior and CVE mapping unverified |
| Existing R390 fix verification | Not established |
| Patch file | Not applicable; EDID boundary check retained as a separate hardening candidate |
| `mpatch -n` dry-run | Not applicable |
| PKGBUILD / `series.resolved` integration | Not applicable |
| Local package build | Not applicable |
| `src` → `patched` synchronization | Not applicable |
| Commit to `develop` | Not applicable |

## **13. Investigated work item: CVE-2023-0190**

**Status: DEFERRED — no verifiable CVE-specific source-level R390 backport candidate identified in the reviewed R470 transition or inspected R390 ACPI paths. Debian lists the R390 legacy-390xx package as vulnerable; the exact vulnerable implementation and CVE-to-hunk mapping remain unresolved.**

**R470 transition:** 470.161.03 → 470.182.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`\
**Official bulletin:** [NVIDIA March 2023 bulletin](https://nvidia.custhelp.com/app/answers/detail/a_id/5452)\
**Debian security tracker:** [CVE-2023-0190](https://security-tracker.debian.org/tracker/CVE-2023-0190)\
**Fixed R470 version:** 470.182.03

### **Advisory and applicability**

NVIDIA describes CVE-2023-0190 as a NULL pointer dereference in the kernel-mode layer of the Linux GPU Display Driver, potentially leading to denial of service. The bulletin classifies the issue as CWE-476 with a CVSS 3.1 base score of 5.5 (AV:L/AC:L/PR:L/UI:N/S:U/C:N/I:N/A:H). The March 30, 2023 Linux branch table lists CVE-2023-0190 for R470 and R450; it does not list R390. The R470 fixed version is 470.182.03. The absence of R390 from the branch table does not by itself establish that R390.157 is unaffected.

The Debian Security Tracker currently lists `nvidia-graphics-drivers-legacy-390xx` version `390.157-17` as vulnerable and the source package as unfixed. `390.157-17` is a Debian package version, not a separate NVIDIA upstream driver release. This is evidence of Debian's R390 vulnerability assessment, but it does not identify the defective function or the vendor's fix implementation.

### **R470 source review**

The 470.161.03 → 470.182.03 textual diff was reviewed across its visible C/header changes. No hunk was identified as a CVE-2023-0190-specific NULL pointer dereference fix:

- `nvidia/nv-acpi.c`: the remove callback prototypes, registration, and return handling were adjusted for Linux ACPI API differences. The hunk does not add a NULL check or change `device->driver_data` handling.
- `nvidia/nv.c`: `nvos_create_alloc()` changes the page-count parameter width and adds multiplication-overflow and narrowing checks. This change was already investigated and backported under CVE-2023-0185; it is not reassigned to CVE-2023-0190.
- `nvidia/os-interface.c`: `os_get_screen_info()` gains a fallback to `screen_info` when no registered framebuffer provides the required data, including the `SYSFB_SIMPLEFB` case. This is framebuffer/kernel compatibility handling, not an identified NULL-dereference fix.
- `nvidia-drm/nvidia-drm-connector.c`: the `override_edid` handling is adapted for differing DRM APIs; no CVE-specific NULL fix was identified.
- `nvidia-drm/nvidia-drm-drv.c`: the code stops explicitly setting the currently unused `dev->mode_config.fb_base` field to zero.
- `nvidia-drm/nvidia-drm-modeset.c`: `put_user()` is replaced with `copy_to_user()` for the syncpoint file-descriptor result. This is a user-copy/error-return change, not an identified NULL pointer fix; the different return conventions were not treated as a CVE mapping.
- The remaining conftest/Kbuild changes are build or API-compatibility changes.

The transition also changes opaque `.o_binary` objects. Their contents are outside this source-level backport project's scope and are not used to infer a CVE-to-function mapping. A limited one-function `rm_acpi_notify()` disassembly comparison was briefly performed during this investigation, but it did not establish a CVE-specific fix and is not treated as security evidence. No further binary disassembly or reverse engineering is planned.

### **R390 source investigation**

The R390 ACPI path was examined as a possible source-level route for the reported kernel-mode NULL dereference. In `nvidia/nv.c`, `nv_acpi_init()` is called when the device's usage count transitions from zero on the first open, and `nv_acpi_uninit()` is called when the count returns to zero on the last close. The uninitialization path unregisters the ACPI driver before the subsequent RM client cleanup.

In `nvidia/nv-acpi.c`, `nv_acpi_add()` allocates the stack and `nv_acpi_t` object before assigning `device->driver_data`. If either allocation fails, it returns an error before assigning that field. After assigning `device->driver_data`, the function logs failures from `_DOS` evaluation or notification-handler installation but still returns success. Thus, the inspected add path does not show a post-assignment error return that would leave a successfully bound device with an intentionally cleared `driver_data` pointer.

`nv_acpi_remove()` obtains `pNvAcpiObject` from `device->driver_data` and dereferences it without a NULL check. This is an unchecked pointer use in the visible code, but the inspected normal add/remove lifecycle does not establish a path that invokes the remove callback with a NULL `driver_data`. The missing check alone is therefore not sufficient to attribute this code to CVE-2023-0190.

A separate notifier path was also inspected. `nv_install_notifier()` allocates an `nv_acpi_t` context and passes it as the notification handler's data argument, but does not assign that context to `device->driver_data`. `nv_uninstall_notifier()` instead retrieves its object from `device->driver_data`. This is an apparent install/uninstall bookkeeping asymmetry that may prevent the separately allocated notifier context from being removed and freed through that helper, depending on the device state. It is retained as a separate ACPI cleanup/lifetime review candidate, not as a demonstrated NULL dereference or a CVE-2023-0190 fix.

The visible C/header search did not identify call sites for `nv_acpi_methods_init()` and `nv_acpi_methods_uninit()`. Their exact invocation order relative to `nv_acpi_uninit()` therefore remains unverified from the inspected open-source source. No claim is made that the notifier asymmetry reaches `nv_acpi_remove()` or triggers the reported CVE.

### **Decision and limitations**

No CVE-specific patch was created. The reviewed R470 transition contains no verifiable visible C/header fix that can be mapped to the inspected R390 ACPI path. The unchecked `device->driver_data` dereference in `nv_acpi_remove()` was examined, but a reachable NULL state was not established through the normal add/remove sequence. The separate notifier install/uninstall asymmetry remains an independent cleanup concern. NVIDIA does not list R390 in the March 2023 Linux branch table, while Debian lists the R390 legacy-390xx package as vulnerable. The exact vulnerable kernel-mode handler and vendor fix remain unidentified.

CVE-2023-0190 is deferred for the current R470 → R390 source-level backport project only. This does not establish that R390 is unaffected or fixed. No patch should be created from the ACPI observations without additional evidence connecting them to the CVE. The opaque binary changes are not reverse-engineered as part of this project.

### **Milestone status**

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 textual source diff | Reviewed; no verifiable CVE-2023-0190-specific visible C/header hunk identified |
| Source-level suitability | No verifiable CVE-specific backport candidate identified |
| R390 applicability | NVIDIA does not list R390 in the March 2023 Linux branch table; Debian lists legacy-390xx 390.157-17 as vulnerable |
| R390 mapping | ACPI add/remove path inspected; unchecked `driver_data` dereference found but no reachable NULL state established; notifier cleanup asymmetry retained separately |
| Existing R390 fix verification | Not established |
| Patch file | Not applicable; no justified CVE-specific source patch identified |
| `mpatch -n` dry-run | Not applicable |
| PKGBUILD / `series.resolved` integration | Not applicable |
| Local package build | Not applicable |
| `src` → `patched` synchronization | Not applicable |
| Commit to `develop` | Not applicable |

## **14. Investigated work item: CVE-2023-0191**

**Status: DEFERRED for an independent CVE-specific backport — the identified `nvos_create_alloc()` candidate is already covered by the completed CVE-2023-0185 backport, but the direct CVE-to-function mapping is not vendor-confirmed. R390 vulnerability status remains unresolved.**

**R470 transition:** 470.161.03 → 470.182.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff`\
**Official bulletin:** [NVIDIA March 2023 bulletin](https://nvidia.custhelp.com/app/answers/detail/a_id/5452)\
**Debian security tracker:** [CVE-2023-0191](https://security-tracker.debian.org/tracker/CVE-2023-0191)\
**Fixed R470 version:** 470.182.03

### **Advisory and applicability**

NVIDIA describes CVE-2023-0191 as an out-of-bounds access in a kernel-mode layer handler of the NVIDIA GPU Display Driver for Windows and Linux. The issue may lead to denial of service or data tampering. The bulletin classifies it as CWE-119 with a CVSS 3.1 base score of 7.1. The March 30, 2023 Linux branch table lists R470 and R450 for this CVE; it does not list R390. The fixed R470 version is 470.182.03. The absence of R390 from the table does not by itself establish that R390.157 is unaffected.

The Debian Security Tracker lists the R390 legacy-390xx driver as vulnerable and the source package as unfixed. This is evidence of Debian's R390 vulnerability assessment, but it does not identify the defective function or establish the vendor's exact fix implementation.

### **R470 source review**

The visible C/header changes in the 470.161.03 → 470.182.03 transition were reviewed. The `nvidia/nv.c` change to `nvos_create_alloc()` is a strong source-level candidate for the page-table allocation/count mismatch described below. It widens the page-count and allocation-size calculations, checks multiplication overflow, and verifies that the page count survives storage in the narrower structure field.

This is the same visible hunk already adapted for CVE-2023-0185 in section 5. NVIDIA does not publish a direct CVE-to-function mapping, so the shared `nvos_create_alloc()` relationship is a candidate, not a vendor-confirmed attribution. The release's opaque `.o_binary` changes are not reverse-engineered and are not used to infer a mapping.

### **R390 source investigation**

The inspected R390 callers pass 64-bit page counts into `nvos_create_alloc()`. The target structure in `common/inc/nv-linux.h` declares:

```c
unsigned int   num_pages;
nvidia_pte_t **page_table;
```

The original R390 function accepted `int num_pages` and calculated `pt_size` as `unsigned int`. Its callers subsequently iterate over the original `page_count` while indexing `at->page_table`. A large 64-bit count could therefore be narrowed before allocation, while the allocation-size calculation could also lose high bits or overflow. That mismatch is consistent with an out-of-bounds page-table access risk.

The already completed CVE-2023-0185 backport changes the function parameter and `pt_size` to `NvU64`, checks the multiplication result for overflow, and verifies that the requested page count is representable by `nv_alloc_t::num_pages` before the table is used. If the count cannot be represented, allocation fails rather than returning a table whose recorded capacity is smaller than the caller's requested count.

The code shown by the R390 source inspection confirms that the relevant structure field is `unsigned int` and that `page_table` is an array of page-entry pointers. The source change therefore addresses the identified count/size mismatch on this path. This does not independently validate every caller-owned array or prove that this is the specific handler implicated by NVIDIA's advisory.

### **Decision and limitations**

No additional CVE-2023-0191 patch should be created for `nvos_create_alloc()`: the candidate hardening is already present in `0001-CVE-2023-0185-nvos-create-alloc.patch`, whose package integration, local builds, source synchronization, and commit are recorded in section 5.

For the independent CVE-2023-0191 work item, the decision is `DEFERRED`. The identified R390 page-table allocation/count path is covered by the existing backport, but NVIDIA has not confirmed that this function is the CVE's vulnerable handler, and the evidence does not establish that every possible CVE-2023-0191 path is fixed. R390's overall vulnerability status remains unresolved; do not mark this CVE `CLOSED` or `FIXED`.

### **Milestone status**

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 textual source diff | Reviewed; `nvos_create_alloc()` identified as a strong candidate, not a vendor-confirmed mapping |
| Source-level suitability | Candidate identified; its mitigation is already included in the CVE-2023-0185 backport |
| R390 applicability | NVIDIA does not list R390 in the March 2023 Linux branch table; Debian lists legacy-390xx as vulnerable/unfixed |
| R390 mapping | 64-bit page-count callers, 32-bit `nv_alloc_t::num_pages`, and caller-side page-table indexing verified |
| Existing R390 fix verification | Candidate mitigation present in the completed CVE-2023-0185 backport; no complete CVE fix proven |
| Patch file | Not applicable; no duplicate CVE-2023-0191 patch |
| `mpatch -n` dry-run | Covered by the CVE-2023-0185 patch validation |
| PKGBUILD / `series.resolved` integration | Covered by the CVE-2023-0185 integration |
| Local package build | Covered by the CVE-2023-0185 build validation |
| `src` → `patched` synchronization | Done under CVE-2023-0185 |
| Commit to `develop` | Covered by CVE-2023-0185 commit `1aa61c7b313c7e1a7bd7eecbec39c2c3ed8beb4e` |

Do not duplicate the `nvos_create_alloc()` patch or treat this candidate-path mitigation as proof that the full CVE-2023-0191 vulnerability is resolved.

## **15. Unresolved work item: CVE-2023-25515**

**Status: UNRESOLVED — Debian tracks legacy-390xx 390.157-17 as vulnerable/unfixed, supporting R390 applicability; the exact R390 code path and CVE-to-hunk mapping remain unresolved.**

**R470 transition:** 470.182.03 → 470.199.02\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-25515-25516-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5468](https://nvidia.custhelp.com/app/answers/detail/a_id/5468?utm_source=chatgpt.com)\
**Fixed R470 version:** 470.199.02

CVE-2023-25515 affects the NVIDIA GPU Display Driver for Windows and Linux.

NVIDIA describes the issue as unexpected untrusted data being parsed (CWE-822). Its June 2023 Linux branch table lists R535, R525, R470, and R450, but does not name R390. The bulletin cautions that earlier software branch releases may also be affected.

The Debian Security Tracker lists `nvidia-graphics-drivers-legacy-390xx` version `390.157-17` as **vulnerable** and records the unstable source package as **unfixed**. Debian bug [#1039680](https://bugs.debian.org/1039680) tracks CVE-2023-25515 and CVE-2023-25516 against the legacy-390xx package; it records the issue as found in version `390.48-4` and carries the `security`, `upstream`, and `wontfix` tags.

This is downstream package-status evidence supporting R390 applicability. It does not identify the defective R390 function, establish a CVE-to-hunk mapping, or prove that the visible R470 NVKMS PRIME hunk is the fix.

**References:** [NVIDIA June 2023 bulletin](https://nvidia.custhelp.com/app/answers/detail/a_id/5468) · [Debian Security Tracker](https://security-tracker.debian.org/tracker/CVE-2023-25515) · [Debian bug #1039680](https://bugs.debian.org/1039680)

### **Preliminary source review**

The textual 470.182.03 → 470.199.02 diff was screened.

The visible changes identified included:

- `vm_flags` wrappers and their use in VM-area code: Linux kernel API compatibility for the const `vm_flags` change.
- `dumb_destroy` conftest and conditional callback handling: DRM API compatibility.
- The `nvidia-drm` GEM `NULL` → `ERR_PTR(-ENOMEM)` change in `__nv_drm_gem_nvkms_memory_prime_get_sg_table()`: a callback error-return behavior change, but no evidence currently links it to CVE-2023-25515.
- Changes to opaque `.o_binary` objects, whose internals are deliberately outside the scope of this project.

The visible source changes reviewed so far do not establish a CVE-to-hunk mapping.

The `NULL` → `ERR_PTR(-ENOMEM)` hunk must not be treated as the security fix without supporting evidence.

### **R390 NVKMS PRIME path check**

The corresponding R390 source was inspected:

- `nvidia-drm/nvidia-drm-gem-nvkms-memory.c` exists, but `nv_gem_nvkms_memory_ops` registers only `.free`; it does not register `.prime_get_sg_table`.
- The generic `nv_drm_gem_prime_get_sg_table()` dispatcher invokes `ops->prime_get_sg_table` only when that callback is non-NULL. Otherwise, it returns `ERR_PTR(-ENOTSUPP)`.
- R390 has a separate `.prime_get_sg_table` implementation for user-memory GEM objects in `nvidia-drm-gem-user-memory.c`. This is a different object type and does not provide an NVKMS callback.

Therefore, the R470 change in `__nv_drm_gem_nvkms_memory_prime_get_sg_table()` has no directly corresponding R390 NVKMS callback to which it can be ported. Do not add a new callback or alter the generic dispatcher based on this hunk alone.

This finding excludes only a direct backport of that specific NVKMS callback change. It does not establish that R390 is unaffected by CVE-2023-25515, and it does not prove that the hunk is the CVE fix.

### **R390 userspace-memory GEM import path check**

The separate user-memory path was inspected to determine whether it provides an analogous untrusted-pointer path:

- `NVIDIA_GEM_IMPORT_USERSPACE_MEMORY` is registered to `nv_drm_gem_import_userspace_memory_ioctl()` with `DRM_RENDER_ALLOW | DRM_UNLOCKED`.
- Its UAPI structure contains `uint64_t size`, `uint64_t address`, and `uint32_t handle`. The ioctl uses `DRM_IOWR(..., struct ...)`, which encodes the structure size in the ioctl command.
- The handler requires a page-aligned size, calculates `pages_count`, and calls `nv_drm_lock_user_pages()` to pin the userspace pages.
- `nv_drm_lock_user_pages()` uses `NV_GET_USER_PAGES`; negative and short pin results are rejected, and partially pinned pages are released. `nv_drm_calloc()` checks allocation-size multiplication overflow.
- The user-memory GEM PRIME callback passes the pinned pages to `nv_drm_prime_pages_to_sg()`. This is separate from the NVKMS PRIME callback.

The inspected NVIDIA code passes the userspace address to GUP rather than directly dereferencing it. This reviewed path therefore does not, by itself, demonstrate the CWE-822 condition described by the advisory.

Two type-width details were observed but are not CVE findings:

- `pages_pinned` is stored in `int`, while the GUP API return type may be wider, depending on the kernel API.
- `pages_count` is `unsigned long` but is passed to `nv_drm_prime_pages_to_sg()`, whose `nr_pages` parameter is `unsigned int`.

These are separate range/type-width questions. No exploitability or CVE relationship has been established from the current inspection.

### **R390 DRM ioctl compatibility check**

The userspace-memory ioctl is registered in `nv_drm_ioctls[]`. The driver's `nv_drm_fops` specifies `.unlocked_ioctl = drm_ioctl` but has no `.compat_ioctl`; the scoped search also found no `compat_ioctl` implementation in `nvidia-drm/`.

The UAPI command uses `DRM_IOWR` with the userspace-memory structure. Since `DRM_IOWR` encodes `sizeof(struct)`, the fixed-width fields alone do not establish identical 32-bit and 64-bit ioctl command/layout behavior. No 32-bit layout or compat execution test has been performed.

Treat the missing explicit compat handler and the unverified 32-bit ABI as a separate compatibility question. This observation does not demonstrate CWE-822 and must not be attributed to CVE-2023-25515.

### **Current assessment**

A previous `DEFERRED` classification was premature and is withdrawn.

The R470 text diff and the corresponding R390 NVKMS PRIME callback path have now been inspected. The reviewed R470 `NULL` → `ERR_PTR(-ENOMEM)` change has no direct R390 NVKMS counterpart. The separate R390 user-memory GEM import path was also inspected: it pins userspace pages through GUP, and no direct unchecked userspace-pointer dereference was identified in the reviewed functions. The DRM file-operations structure has no explicit `.compat_ioctl`, and the 32-bit ioctl ABI remains a separate, untested compatibility question. NVIDIA's branch table omits R390 but warns that earlier branches may also be affected; Debian tracks legacy-390xx 390.157-17 as vulnerable/unfixed. This supports R390 package applicability, but no visible C/header hunk has been confirmed as the CVE-2023-25515 fix, and the exact vulnerable R390 code path remains unidentified.

This CVE is neither marked fixed nor finally deferred.

### **Milestone status**

| Item                                     | Status                                    |
| ---------------------------------------- | ----------------------------------------- |
| NVIDIA advisory checked                  | Checked                                   |
| R470 textual source diff                 | Preliminary review performed              |
| Source-level suitability                 | Unresolved                                |
| R390 NVKMS PRIME path                    | Checked; no corresponding NVKMS callback  |
| R390 user-memory import path              | Checked; GUP pinning; no direct unchecked pointer dereference identified |
| DRM ioctl / compat path                   | Checked; no explicit compat handler; 32-bit ABI remains untested       |
| R390 applicability                       | Affected according to Debian package tracking; NVIDIA table omits R390 but warns earlier branches may also be affected |
| R390 code-path / CVE-to-hunk mapping     | Unresolved; no affected function or source fix identified     |
| Existing R390 fix verification           | Not found; Debian lists legacy-390xx 390.157-17 as vulnerable/unfixed |
| Patch file                               | Not started                               |
| `mpatch -n` dry-run                      | Not run                                   |
| PKGBUILD / `series.resolved` integration | Not started                               |
| Local package build                      | Not run                                   |
| `src` → `patched` synchronization        | Not done                                  |
| Commit to `develop`                      | Not done                                  |

Do not mark this CVE as fixed or deferred based on the preliminary review.

## **16. Unresolved work item: CVE-2023-25516**

**Status: UNRESOLVED — preliminary R470 source screening performed; no completed R390 code-path investigation.**

**R470 transition:** 470.182.03 → 470.199.02\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-25515-25516-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5468](https://nvidia.custhelp.com/app/answers/detail/a_id/5468?utm_source=chatgpt.com)\
**Fixed R470 version:** 470.199.02

The June 2023 NVIDIA bulletin identifies CVE-2023-25516 as a Linux GPU Display Driver kernel-mode integer-overflow issue (CWE-190), affecting the R470 Linux branch and fixed in 470.199.02.

### **Preliminary source review**

The textual 470.182.03 → 470.199.02 diff was screened for changes involving:

- Integer arithmetic.
- Size calculations.
- Bounds checks.
- Validation.
- Kernel API compatibility.

The visible source changes reviewed so far were primarily:

- Linux VM API compatibility changes for the `vm_flags` interface.
- DRM API compatibility changes for the `dumb_destroy` callback.
- A GEM callback error-return change from `NULL` to `ERR_PTR(-ENOMEM)`, with no established relationship to integer overflow.
- Changes to opaque `.o_binary` objects, which are not being reverse-engineered.

No individual source hunk has yet been confirmed as the CVE-2023-25516 fix.

### **Current assessment**

A previous `DEFERRED` classification was premature and is withdrawn.

The current evidence is limited to preliminary R470 text-diff screening. The relevant R390 code path has not been individually investigated.

This CVE is neither marked fixed nor finally deferred.

### **Milestone status**

| Item                                     | Status                                    |
| ---------------------------------------- | ----------------------------------------- |
| NVIDIA advisory checked                  | Checked                                   |
| R470 textual source diff                 | Preliminary review performed              |
| Source-level suitability                 | Unresolved                                |
| R390 applicability                       | Not yet established in this investigation |
| R390 mapping                             | Not checked                               |
| Patch file                               | Not started                               |
| `mpatch -n` dry-run                      | Not run                                   |
| PKGBUILD / `series.resolved` integration | Not started                               |
| Local package build                      | Not run                                   |
| `src` → `patched` synchronization        | Not done                                  |
| Commit to `develop`                      | Not done                                  |

Do not mark this CVE as fixed or deferred based on the preliminary review.

## **17. Unresolved work item: CVE-2023-31022**

**Status: UNRESOLVED — initial R470 source triage only; no confirmed security hunk or R390 mapping.**

**R470 transition:** 470.199.02 → 470.223.02\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-31022-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5491](https://nvidia.custhelp.com/app/answers/detail/a_id/5491?utm_source=chatgpt.com)\
**Fixed R470 version:** 470.223.02

### **Confirmed advisory scope**

The October 2023 NVIDIA bulletin identifies CVE-2023-31022 as a kernel-mode NULL-pointer dereference affecting the R470 Linux GPU Display Driver branch, fixed in 470.223.02.

### **Initial R470 source triage**

The 470.199.02 → 470.223.02 textual diff changes several areas:

- `common/inc/nv-mm.h` and multiple GUP call sites: Linux `get_user_pages()` / `get_user_pages_remote()` API compatibility changes.
- `nvidia/nv.c`: PCI DMA API calls are converted to the corresponding generic DMA API.
- `nvidia-drm/nvidia-drm-drv.c`: DRM PRIME helper handling changes because helpers are no longer exported by newer kernels.
- `nvidia-uvm/uvm_ce_test.c`: semaphore reduction test values are adjusted.
- Additional UVM call sites are updated for the GUP API changes.
- The release diff also reports changes to opaque `.o_binary` objects; their internals are outside this project's scope.

These are initial triage observations.

The GUP and DMA changes appear to be API compatibility work, and the test change is not by itself evidence of a NULL-pointer security fix.

**No individual source hunk has yet been confirmed as the CVE-2023-31022 fix.**

### **Current assessment**

The initial source triage is not a final suitability decision.

The relevant R390 code path has not been established, and the issue has not been individually investigated to completion.

Do not mark this CVE as fixed or deferred.

### **Milestone status**

| Item                              | Status                                    |
| --------------------------------- | ----------------------------------------- |
| NVIDIA advisory checked           | Checked                                   |
| R470 source diff review           | Initial source triage only                |
| Source-level suitability          | Unresolved                                |
| R390 applicability                | Not yet established in this investigation |
| R390 mapping                      | Not checked                               |
| Patch file                        | Not started                               |
| `mpatch -n` dry-run               | Not run                                   |
| PKGBUILD integration              | Not started                               |
| `series.resolved` integration     | Not started                               |
| Local package build               | Not run                                   |
| `src` → `patched` synchronization | Not done                                  |
| Commit to `develop`               | Not done                                  |

## **18. Separate issue: CVE-2022-42264**

**Status: OUTSIDE THE CURRENT R390 BACKPORT QUEUE — not listed in NVIDIA's R390 Linux branch CVE list in the November 2022 bulletin.**

**R470 transition:** 470.141.03 → 470.161.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2022-34670-42264-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5415](https://nvidia.custhelp.com/app/answers/detail/a_id/5415?utm_source=chatgpt.com)

NVIDIA describes CVE-2022-42264 as an out-of-range pointer-offset issue in the Linux GPU Display Driver kernel mode layer (CWE-823).

The November 2022 bulletin includes CVE-2022-42264 in the R470 Linux branch list, but it is not included in the same bulletin's R390 Linux branch CVE list.

Therefore, it is not currently part of the R390 backport work queue.

### **Important separation**

The R470 release diff contains offset and length validation changes, including checks involving:

- `IS_REG_OFFSET()`
- `IS_FB_OFFSET()`
- `IS_UD_OFFSET()`
- `IS_IMEM_OFFSET()`

These changes must not be automatically assigned to CVE-2022-34670.

CVE-2022-42264 and CVE-2022-34670 are separate vulnerabilities with different advisory descriptions.

No R390 patch is planned for CVE-2022-42264 under the current scope.

## **19. Preliminary work queue: 2024 release transition**

### **470.223.02 → 470.239.06**

**Diff:** `cve-2024-0074-42265-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5520](https://nvidia.custhelp.com/app/answers/detail/a_id/5520?utm_source=chatgpt.com)\
**R470 fixed version:** 470.239.06

The February 28, 2024 NVIDIA bulletin covers the following distinct CVEs for the R470 Linux driver branch:

- **CVE-2024-0074:** out-of-bounds memory access after the end of a buffer (CWE-788).
- **CVE-2022-42265:** kernel-mode integer overflow (CWE-190).

Keep these CVEs as separate work items.

### **Preliminary R470 source triage**

The 470.223.02 → 470.239.06 diff contains these relevant-looking source changes:

- `nvidia/os-mlock.c`: removes `get_io_pages()` and the `page_array` output path; `os_lookup_user_io_memory()` now uses `get_io_ptes()` exclusively.
- `nvidia/nv-mmap.c`: changes a NUMA-related memory-mapping condition.
- `nvidia-peermem/nvidia-peermem.c`: introduces `NV_MEM_CONTEXT_MAGIC` markers and validates the memory context in the P2P free callback.

These changes have not been conclusively mapped to either CVE.

### **Preliminary R390 comparison**

- R390.157 has no separate `nvidia-peermem/` directory.
- R390 does contain `nvidia/nv-p2p.c` and `nvidia/nv-p2p.h`, but these must not be assumed equivalent to the missing PeerDirect client module.
- R390 `nvidia/os-mlock.c` contains `os_lookup_user_io_memory()`, but its implementation differs from both R470 versions.
- R390 already lacks `get_io_pages()` and the `page_array` parameter. It uses its own per-page PFN iteration.
- The security relevance of the `os-mlock.c`, `nv-mmap.c`, and PeerDirect changes remains unresolved.

### **Current assessment**

This is preliminary triage only.

There is no confirmed CVE-to-hunk mapping and no completed R390 security mapping.

Neither CVE is marked fixed or deferred.

Do not investigate proprietary binary objects or generate bulk symbol/disassembly reports.

## **20. Later work queue: 2024 release transition**

### **470.239.06 → 470.256.02**

**Diff:** `cve-2024-0090-0092-r470.diff`

The following CVEs are indicated by the diff filename:

- CVE-2024-0090
- CVE-2024-0092

No individual source-level investigation is recorded here yet.

Do not infer CVE-to-hunk mappings from the filename. Confirm each issue against the official NVIDIA advisory and review each CVE separately when it reaches the active position in the queue.

## **21. New-conversation handoff instructions**

At the start of a new conversation:

1. Read this tracker first.
2. Respect the **Current phase** and **Current active CVE** above.
3. Continue the active CVE only; do not restart completed investigation or jump to a later diff.
4. Treat unresolved issues as unresolved. Do not turn preliminary screening into a final `DEFERRED` or `CLOSED` classification.
5. Treat CVE-2023-0185 as completed, based on the documented patch, 10 successful local builds, source synchronization, and commit.
6. Do not inspect later CVE groups until the active item is completed or deferred.
7. Ask for local command output only when it is needed to resolve a specific, narrowly defined source question.
8. Prefer concise, bounded output; never request bulk symbol tables, full disassembly, huge terminal dumps, or large pasted logs.
9. Do not reverse-engineer proprietary `.o_binary` files for this source-backport project.
10. Keep the project's practical goal in view: select security fixes that can reasonably be backported from visible R470 source changes into R390 without requiring proprietary-component modifications.
11. Update this document after a meaningful status transition so the next conversation can resume from recorded facts rather than assumptions.

### **Current handoff**

R470 → R390.

**CVE-2022-34670 is closed.** NVIDIA lists R390.157 as the fixed release. No additional backport was created; the exact source-level implementation remains unidentified.

CVE-2023-0185 is also closed: 10/10 successful local builds, source synchronization completed, commit `1aa61c7b313c7e1a7bd7eecbec39c2c3ed8beb4e`.

CVE-2023-0189 is deferred for the current source-level backport project. The R470 diff contains a Tegra NVHOST out-fence pointer change (`put_user()` → `copy_to_user()`), but no corresponding NVHOST/syncpoint/out-fence implementation was found in the R390.157 source. The exact CVE-to-hunk relationship is unconfirmed. No patch has been created. Its vulnerability status in R390 remains unresolved.

CVE-2023-0198 is deferred as a source-level backport. The R470 diff contains an `nvos_create_alloc()` change already associated with CVE-2023-0185, and a change to `nvidia/nv-kernel.o_binary` whose relationship to CVE-2023-0198 is not established. The R390 open-source kernel-module source does not contain the corresponding `realloc`/`reallocate` implementation. NVIDIA's March 2023 Linux branch list does not name R390, but Debian's security tracker lists R390 390.157 as vulnerable. No patch was created. Its vulnerability status in R390 remains unresolved.

CVE-2023-0180 is deferred for the current source-level backport project. The R470.161.03 → R470.182.03 diff contains no confirmed CVE-specific source hunk. R390 has a potential EDID buffer-size validation issue after `getDynamicDisplayInfo()`, but the KMS implementation and CVE relationship were not established. The same return-copy sequence is unchanged in both reviewed R470 versions. No CVE-specific patch was created; R390 vulnerability status remains unresolved.

CVE-2023-0184 is deferred for the current source-level backport project. The visible NVKMS user-pointer wrappers are unchanged across the reviewed R470 transition; the ioctl forwarding path reaches an internal `nvKmsIoctl()` implementation that is not present in the inspected open-source C/header files. The release diff changes opaque `.o_binary` components, but no CVE-specific mapping was established. No patch was created; R390 vulnerability status remains unresolved.

CVE-2023-0187 is deferred for the current source-level backport project. The R470 transition contains no identified CVE-specific C/header hunk; the reviewed R390 `nvidia_ioctl()` and NVKMS wrappers forward further processing to opaque `rm_ioctl()` / `nvKmsIoctl()` implementations. The visible NVKMS user-copy callbacks use `copy_from_user()` / `copy_to_user()` after checking pointer-width preservation. Other inventoried NVLink, UVM, DRM, and frontend ioctl paths were not individually audited. No patch was created; R390 vulnerability status remains unresolved.

CVE-2023-0188 is deferred for the current source-level backport project. Debian lists the R390 legacy-390xx 390.157-17 package as vulnerable. The R390 DRM connector contains a possible EDID source overread if KMS returns a `bufferSize` greater than the fixed 2048-byte buffer, but the same return-copy sequence is present in R470.161.03 and R470.182.03 and is not mapped to this CVE. The KMS producer and CVE relationship remain unverified. Keep this EDID boundary-check concern as a separate hardening candidate. No CVE-specific patch was created; R390 vulnerability status and exact fix remain unresolved.

CVE-2023-0190 is deferred for the current R470 → R390 source-level backport project. The NVIDIA March 2023 Linux branch table lists R470 and R450, not R390; Debian lists `nvidia-graphics-drivers-legacy-390xx` 390.157-17 as vulnerable/unfixed. The R470.161.03 → R470.182.03 visible C/header diff contains no verified CVE-specific NULL-dereference fix. The R390 ACPI `nv_acpi_remove()` callback dereferences `device->driver_data` without a NULL check, but the inspected successful `nv_acpi_add()` path assigns it before returning success and no reachable NULL state was established. The separate `nv_install_notifier()` / `nv_uninstall_notifier()` bookkeeping asymmetry is retained as an independent cleanup candidate, not attributed to this CVE. No CVE-specific patch was created; R390 vulnerability status and exact fix remain unresolved.

CVE-2023-0191 is deferred for an independent CVE-specific backport. The R390 `nvos_create_alloc()` page-table count/size mismatch is a strong candidate for the advisory's out-of-bounds-access class; the 64-bit multiplication and narrowing guards are already present in the completed CVE-2023-0185 backport. NVIDIA does not map CVE-2023-0191 directly to this function, so the CVE remains unresolved in R390.

CVE-2023-25515 remains unresolved. The R390 NVKMS PRIME path was checked: the NVKMS GEM ops register no `prime_get_sg_table` callback, so the R470 `__nv_drm_gem_nvkms_memory_prime_get_sg_table()` change has no direct R390 NVKMS counterpart. The generic dispatcher returns `ERR_PTR(-ENOTSUPP)` when the callback is absent. R390's separate user-memory GEM import path was also inspected: the ioctl is registered with `DRM_RENDER_ALLOW | DRM_UNLOCKED`, the handler pins userspace pages through `NV_GET_USER_PAGES`, and the reviewed functions did not reveal a direct unchecked userspace-pointer dereference. `nv_drm_calloc()` checks multiplication overflow; the `int pages_pinned` and `unsigned long`-to-`unsigned int` page-count conversions remain separate type-width questions, not established CVE findings. The driver's `nv_drm_fops` has `.unlocked_ioctl = drm_ioctl` but no explicit `.compat_ioctl`; the `DRM_IOWR` command encodes the structure size, and 32-bit ABI layout/compat execution has not been tested. Record this as a separate compatibility question, not as evidence for CWE-822. NVIDIA's June 2023 Linux branch table omits R390 but warns that earlier branches may also be affected. Debian Security Tracker lists legacy-390xx 390.157-17 as vulnerable/unfixed, and Debian bug #1039680 tracks these CVEs against the legacy-390xx package with `wontfix` status. This supports R390 package applicability but does not identify the vulnerable function or the vendor fix. The exact R390 code path and CVE-to-hunk mapping remain unresolved. CVE-2023-25516 remains unresolved. The previous deferral decisions for both CVEs remain withdrawn.

CVE-2023-31022 and the 2024 CVE group remain preliminary or unreviewed.

**CVE-2023-25515 status update (2026-12-14):** Deferred for the current source-level backport after the bounded review in section 23. This does not establish that R390 is unaffected; its vulnerability status remains unresolved.

**Next active item:** CVE-2023-25516 — investigate independently; do not transfer CVE-2023-25515 assumptions or findings to it.

## **22. Separate R390 source-review candidate: `NV_ESC_QUERY_DEVICE_INTR` size validation**

**Status: OPEN REVIEW CANDIDATE — the R390 minimum-size check is absent; the zero-size fault path is conditional; no CVE attribution is established.**

This is a separate source-review finding, not a CVE work item. Do not associate it with CVE-2023-25515, CVE-2023-25516, or another CVE without independent evidence.

### **R390 source evidence**

- `common/inc/nv.h` defines `nv_ioctl_query_device_intr` with two `NvU32` members (`intrStatus` and `status`), so `sizeof(*query_intr)` is 8 bytes in the inspected x86_64 build.
- In `nvidia/nv.c`, `nvidia_ioctl()` sets `arg_size` from `_IOC_SIZE(cmd)`. For `NV_ESC_IOCTL_XFER_CMD`, it instead takes the payload size from `ioc_xfer.size` and rejects values above `NV_ABSOLUTE_MAX_IOCTL_SIZE` (16384); no minimum-size check is performed at that generic stage.
- The dispatcher derives `arg_cmd` from `_IOC_NR(cmd)`. No `_IOC_TYPE` or `_IOC_DIR` validation was found in the inspected `nvidia_ioctl()` implementation.
- `NV_KMALLOC(arg_copy, arg_size)` expands to `kmalloc(size, NV_GFP_KERNEL)` and checks only whether the returned pointer is NULL. `NV_COPY_FROM_USER` is a direct `copy_from_user()` wrapper.
- The R390 `NV_ESC_QUERY_DEVICE_INTR` case does not validate `arg_size` before writing both 32-bit members through `query_intr`.
- `NV_ACTUAL_DEVICE_ONLY(nv)` rejects control and GVI devices; it does not itself reject a normal GPU device.

### **R470 comparison**

In the inspected R470.256.02 `nvidia/nv.c`, the same handler explicitly rejects a short argument:

```c
if ((arg_size < sizeof(*query_intr)) ||
    (!nv->regs->map))
{
    status = -EINVAL;
    goto done;
}
```

The R390 handler checks only `nv->regs->map`. This confirms a source-level validation difference. The reviewed 470.182.03 → 470.199.02 CVE-2023-25515/25516 transition diff did not contain this `nvidia/nv.c` size-check change; its presence in R470.256.02 does not identify which release introduced it or establish a CVE mapping.

### **Impact assessment and limitations**

For a zero-length argument, Linux `kmalloc(0)` returns `ZERO_SIZE_PTR`, which is non-NULL. The generic NULL check therefore does not reject it, and a zero-length `copy_from_user()` does not populate the destination. If `nv->regs->map` is non-NULL when the handler runs, the first assignment through `query_intr` attempts to dereference the zero-size sentinel and is expected to fault in kernel context. This is a conditional kernel-fault / possible local denial-of-service candidate, not a demonstrated exploit or a confirmed reachable crash.

The normal-device initialization path assigns `nv->regs = &nv->bars[NV_GPU_BAR_INDEX_REGS]` and fills the BAR metadata. However, no assignment to `nv->regs->map` was found in the inspected visible C/header source. `rm_init_private_state()` is called during device initialization, but its implementation is outside the visible source reviewed here. Therefore, the non-NULL `regs->map` condition has not been independently established from the available C source.

Do not describe all 1–7-byte requests as proven physical heap overflows: the requested size and allocator object size are not identical for every slab size class, and no runtime allocation-boundary test was performed. The confirmed source defect is the missing minimum-size validation; the strongest identified consequence is the conditional zero-size sentinel dereference.

The source search found the ioctl identifier and handler but no other C/C++ caller in the inspected R390 package tree. This does not establish that no userspace client can issue the ioctl.

### **Decision**

Record this as an independent R390 input-size validation / robustness candidate. Do not create or integrate a driver-source patch as part of the CVE-2023-25515 backport on this evidence alone. Further assessment would require evidence for the `regs->map` initialization/reachability condition or a controlled runtime reproduction on a suitable R390 test system. Keep the active CVE-2023-25515 investigation separate.

## **23. Bounded source review and decision: CVE-2023-25515**

**Review date:** 2026-12-14  
**Decision:** DEFERRED as a source-level R470 → R390 backport. **R390 vulnerability status remains unresolved.**

### Scope and findings

- The June 27, 2023 NVIDIA advisory identifies CVE-2023-25515 as CWE-822. Its Linux branch table lists R535, R525, R470, and R450, but not R390; it cautions that earlier releases may also be affected. Debian lists legacy-390xx 390.157-17 as vulnerable/unfixed. Neither source identifies the vulnerable R390 function or the vendor's exact fix.
- The reviewed R470.182.03 → R470.199.02 textual diff contains no C/header change confidently attributable to CVE-2023-25515. The changed `nvidia-modeset/nv-modeset-kernel.o_binary` is opaque and was not reverse-engineered. The visible NVKMS PRIME callback change has no direct R390 NVKMS callback counterpart.
- R390's visible NVKMS ioctl wrapper validates the outer command and exact `NvKmsIoctlParams` size, copies the outer structure with `copy_from_user()`, and forwards its inner address and size to the opaque `nvKmsIoctl()`. The visible `nvkms_copyin()` / `nvkms_copyout()` helpers use `copy_from_user()` / `copy_to_user()`. No unchecked user-pointer dereference was identified in this wrapper; the internal parser is not available in the inspected C/header source.
- The KAPI route accepts kernel pointers and is distinct from the user ioctl route. The `nvidia-drm` module obtains a separate KAPI function table and calls it with kernel-owned structures. No source evidence connected this route to the untrusted-pointer parsing flaw.
- The active simple NVIDIA DRM ioctl handlers (`GET_DEV_INFO` and `GET_CLIENT_CAPABILITY`) use fixed-size scalar structures. The userspace GEM import path was previously reviewed and uses GUP to pin user pages. Atomic-modeset-only and fence ioctl handlers were not enabled in the inspected R390 configuration.
- UVM process-memory read/write paths and the processor UUID-table copy were previously inspected without finding an unchecked user-pointer dereference. The remaining UVM route handlers were not exhaustively audited; this bounded review does not claim that every UVM path is defect-free.

### Backport decision

No credible CVE-2023-25515 source-level fix candidate was identified in the inspected R390 C/header paths. The relevant NVKMS/RM processing boundary is opaque. A driver patch would therefore be speculative. Defer this CVE **only for the current source-level backport project**; do not mark it fixed, unaffected, or closed. No driver patch, `mpatch -n` test, package integration, or build was performed for this CVE.

Move to CVE-2023-25516 and investigate it independently. Do not continue broad UVM/DRM/NVKMS searches for CVE-2023-25515 unless new concrete source evidence becomes available.
