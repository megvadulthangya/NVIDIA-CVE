# R470 → R390 CVE Backport Tracker

**Last updated:** 2026-12-13  
**Target source:** NVIDIA Linux proprietary driver R390.157  
**Current phase:** R470 → R390  
**Current active CVE:** CVE-2022-34670  
**Previously deferred, now unresolved:** CVE-2023-25515, CVE-2023-25516  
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
- **CVE-2022-34670:** currently under active investigation.
- **CVE-2023-25515 and CVE-2023-25516:** previous deferral decisions withdrawn; both remain unresolved.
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
````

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
| 470.141.03 → 470.161.03 | `cve-2022-34670-42264-r470.diff` | CVE-2022-34670, CVE-2022-42264              | CVE-2022-34670 active; CVE-2022-42264 separate and not listed for R390 Linux    |
| 470.161.03 → 470.182.03 | `cve-2023-0180-0199-r470.diff`   | March 2023 CVE group                        | CVE-2023-0185 backport closed; other CVEs not individually reviewed             |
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

Only CVE-2023-0185 has a completed backport documented in this tracker. The other CVEs must be reviewed individually.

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

## **6. Active work item: CVE-2022-34670**

**Status: ACTIVE — R470 source change identified; R390 implementation under investigation; no patch drafted.**

**R470 transition:** 470.141.03 → 470.161.03\
**R470 diff:** `470CVE/CVE-Diffs/cve-2022-34670-42264-r470.diff`\
**Full hunk review:** `470CVE/hunks/cve-2022-34670-42264-r470.full.txt`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5415](https://nvidia.custhelp.com/app/answers/detail/a_id/5415?utm_source=chatgpt.com)\
**R470 fixed version:** 470.161.03\
**R390 fixed version:** 390.157

### **Confirmed advisory scope**

The November 2022 NVIDIA bulletin identifies CVE-2022-34670 as a Linux GPU Display Driver kernel-mode layer handler vulnerability involving truncation errors.

The stated problem occurs when a primitive is cast to a smaller primitive type and information is lost during conversion.

The bulletin associates the issue with CWE-197.

The NVIDIA Linux branch list includes both R470 and R390 for this CVE:

- R470 fixed version: 470.161.03
- R390 fixed version: 390.157

**Important target-version implication:**

This project targets R390.157, which NVIDIA already lists as the fixed R390 release for CVE-2022-34670.

Consequently, the current task is first to verify where and how the existing R390.157 source contains the vendor fix. The presence of a suspicious-looking type in one R390 code path does not by itself prove that the CVE remains unfixed or that this path corresponds to the R470 change.

### **R470 source change**

The R470.141.03 → R470.161.03 comparison identifies a concrete type change in:

`kernel/nvidia/nv-mmap.c`

The relevant function is `nvidia_mmap_numa()`.

R470.141.03:

```
NvU64 start, addr;
unsigned int pages;
NvU64 i;

pages = NV_VMA_SIZE(vma) >> PAGE_SHIFT;
```

R470.161.03:

```
NvU64 start, addr;
NvU64 pages;
NvU64 i;

pages = NV_VMA_SIZE(vma) >> PAGE_SHIFT;
```

The surrounding code includes:

```
if (mmap_context->num_pages < pages)
{
    return -EINVAL;
}

for (i = 0, addr = mmap_context->page_array[0]; i < pages;
     addr = mmap_context->page_array[++i], start += PAGE_SIZE)
```

The visible R470 change is therefore:

```
- unsigned int pages;
+ NvU64 pages;
```

This is consistent with the advisory's truncation-error description, but NVIDIA does not publish a direct CVE-to-function mapping.

The `nvidia_mmap_numa()` change is a credible candidate, not a vendor-confirmed mapping.

### **R390 source investigation**

R390.157 does not contain the same standalone `nvidia_mmap_numa()` implementation or the same `page_array` / `num_pages` mapping-context fields.

The R390 `nv_alloc_mapping_context_t` structure in `kernel/common/inc/nv.h` contains:

```
typedef struct nv_alloc_mapping_context_s {
    void  *alloc;
    NvU64  page_index;
    NvU64  mmap_start;
    NvU64  mmap_size;
    NvU64  access_start;
    NvU64  access_size;
    NvU64  remap_prot_extra;
    NvU32  prot;
    NvBool bValid;
} nv_alloc_mapping_context_t;
```

There is no `page_array` and no `num_pages` member in this structure.

R390 instead contains a PPC64LE-specific `vm_insert_page()` path inside `nvidia_mmap_helper()`:

```
#if defined(NVCPU_PPC64LE) && defined(NV_VM_INSERT_PAGE_PRESENT)
    ...
    NvU64 j;
    NvU64 start, addr;
    unsigned int pages;

    pages = NV_VMA_SIZE(vma) >> PAGE_SHIFT;
    start = vma->vm_start;
    addr  = mmap_start;

    vma->vm_flags |= VM_MIXEDMAP;

    for (j = 0; j < pages; j++)
    {
        if (vm_insert_page(vma, start, NV_GET_PAGE_STRUCT(addr)) != 0)
        {
            return -EAGAIN;
        }
        start += PAGE_SIZE;
        addr  += PAGE_SIZE;
    }
```

This is a potentially relevant 32-bit page counter, but it is not structurally identical to the R470 function:

- R470 uses `page_array` and `num_pages`.
- R390 calculates successive page addresses from the continuous `mmap_start` value.
- R390's `nv_alloc_mapping_context_t` does not contain the R470 page-array fields.
- The R390 PPC64LE loop is a different implementation and must not automatically be treated as the vulnerable R470 path.

### **Other R390 mapping paths already checked**

#### **BAR/device mapping size validation**

In `nvidia_mmap_helper()`, the BAR/device mapping path uses:

```
NvU64 mmap_start = mmap_context->mmap_start;
NvU64 mmap_length = mmap_context->mmap_size;
```

and checks:

```
if (NV_VMA_SIZE(vma) != mmap_length)
{
    return -ENXIO;
}
```

The mapping length is already represented by a 64-bit value.

#### **Control-device mapping path**

The control-device mapping path already uses a 64-bit page count:

```
NvU64 page_index;
NvU64 pages;
NvU64 mmap_size;

mmap_size = NV_VMA_SIZE(vma);
pages = mmap_size >> PAGE_SHIFT;

if ((page_index + pages) > at->num_pages)
{
    return -ERANGE;
}
```

This is a separate code path from the PPC64LE `vm_insert_page()` loop.

#### **User-map access parameter types**

R390's `nv_usermap_access_params_t` fields are 64-bit:

```
typedef struct nv_usermap_access_params_s
{
    NvU64 addr;
    NvU64 size;
    NvU64 mmap_start;
    NvU64 mmap_size;
    NvU64 access_start;
    NvU64 access_size;
    NvU64 remap_prot_extra;
} nv_usermap_access_params_t;
```

The `nv_get_usermap_access_params()` implementation uses 64-bit mapping-size values.

Its 4K isolation path defines:

```
#define NV_4K_PAGE_ISOLATION_MMAP_LEN(size) PAGE_SIZE
```

The resulting mapping size is stored in a 64-bit field.

#### **Mapping context population**

`nv_add_mapping_context_to_file()` copies the following values from the user-map access parameters into the mapping context:

- `mmap_start`
- `mmap_size`
- `access_start`
- `access_size`
- `remap_prot_extra`

The mapping request therefore carries 64-bit size/address fields through this part of the R390 kernel code.

#### `nv_alloc_user_mapping()`

The R390 `nv_alloc_user_mapping()` function accepts `pageIndex`, `pageOffset`, and `size`.

The `size` parameter is not used as a direct upper bound for the page-count loop in the inspected implementation. The function calculates the physical address from the supplied page information.

This still needs to be considered together with the caller and the mapping request validation. It is not, by itself, proof of a security issue.

#### **Proprietary caller limitation**

The public R390 source exposes the definition and header declaration of `nv_get_usermap_access_params()`, but the complete proprietary RM-side caller path is not available in the source tree.

The complete origin and constraints of every mapping request therefore cannot yet be established from the public kernel source alone.

### **Current technical assessment**

The R470 source change from `unsigned int pages` to `NvU64 pages` is a credible candidate for CVE-2022-34670 because it prevents truncation of the virtual mapping page count.

However, the R390 PPC64LE `vm_insert_page()` loop is structurally different and has not been proven to be the corresponding vulnerable execution path.

Other R390 mapping paths already use 64-bit size and page-count values.

Most importantly, NVIDIA lists R390.157 as the fixed release for this CVE. The investigation must therefore establish whether the fix is implemented elsewhere in the R390.157 source or whether the remaining PPC64LE counter is constrained by a different input contract.

**No R390 patch is justified yet.**

### **Current milestone status**

| Item                              | Status                                                  |
| --------------------------------- | ------------------------------------------------------- |
| NVIDIA advisory checked           | Checked                                                 |
| R470 source diff reviewed         | Reviewed; `nvidia_mmap_numa()` type widening identified |
| R390 applicability                | Affected according to NVIDIA's R390 branch list         |
| R390 fixed release                | 390.157 according to NVIDIA                             |
| R390 mapping                      | Unclear; structurally different PPC64LE path identified |
| Existing R390 fix verification    | In progress                                             |
| Patch file                        | Not started                                             |
| `mpatch -n` dry-run               | Not run                                                 |
| PKGBUILD integration              | Not started                                             |
| `series.resolved` integration     | Not started                                             |
| Local package build               | Not run                                                 |
| `src` → `patched` synchronization | Not done                                                |
| Commit to `develop`               | Not done                                                |

### **Next action**

Continue investigating the R390 PPC64LE `vm_insert_page()` path.

The immediate questions are:

1. Where does the mapping size used by this loop originate?
2. Which validation or upper bound constrains the mapping request before it reaches this code?
3. Can the page count actually exceed the range of `unsigned int` on this path?
4. Where is the CVE-2022-34670 fix represented in R390.157, given that NVIDIA lists this release as fixed?

Do not change `unsigned int pages` to `NvU64` merely because R470 made that change. First establish the actual R390 input constraints and whether this loop is part of the affected execution path.

Do not draft a patch until the R390 source-level evidence supports it.

## **7. Unresolved work item: CVE-2023-25515**

**Status: UNRESOLVED — preliminary R470 source screening performed; no completed R390 code-path investigation.**

**R470 transition:** 470.182.03 → 470.199.02\
**R470 diff:** `470CVE/CVE-Diffs/cve-2023-25515-25516-r470.diff`\
**Official bulletin:** [https://nvidia.custhelp.com/app/answers/detail/a_id/5468](https://nvidia.custhelp.com/app/answers/detail/a_id/5468?utm_source=chatgpt.com)\
**Fixed R470 version:** 470.199.02

CVE-2023-25515 affects the NVIDIA GPU Display Driver for Windows and Linux.

NVIDIA describes the issue as unexpected untrusted data being parsed (CWE-822). The June 2023 bulletin lists R470 Linux among the affected branches and 470.199.02 as the fixed R470 version.

### **Preliminary source review**

The textual 470.182.03 → 470.199.02 diff was screened.

The visible changes identified included:

- `vm_flags` wrappers and their use in VM-area code: Linux kernel API compatibility for the const `vm_flags` change.
- `dumb_destroy` conftest and conditional callback handling: DRM API compatibility.
- The `nvidia-drm` GEM `NULL` → `ERR_PTR(-ENOMEM)` change in `__nv_drm_gem_nvkms_memory_prime_get_sg_table()`: a callback error-return behavior change, but no evidence currently links it to CVE-2023-25515.
- Changes to opaque `.o_binary` objects, whose internals are deliberately outside the scope of this project.

The visible source changes reviewed so far do not establish a CVE-to-hunk mapping.

The `NULL` → `ERR_PTR(-ENOMEM)` hunk must not be treated as the security fix without supporting evidence.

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

## **8. Unresolved work item: CVE-2023-25516**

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

## **9. Unresolved work item: CVE-2023-31022**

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

## **10. Separate issue: CVE-2022-42264**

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

## **11. Preliminary work queue: 2024 release transition**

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

## **12. Later work queue: 2024 release transition**

### **470.239.06 → 470.256.02**

**Diff:** `cve-2024-0090-0092-r470.diff`

The following CVEs are indicated by the diff filename:

- CVE-2024-0090
- CVE-2024-0092

No individual source-level investigation is recorded here yet.

Do not infer CVE-to-hunk mappings from the filename. Confirm each issue against the official NVIDIA advisory and review each CVE separately when it reaches the active position in the queue.

## **13. New-conversation handoff instructions**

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

**CVE-2022-34670 is the active work item.** The R470.141.03 → R470.161.03 comparison identified a change from `unsigned int pages` to `NvU64 pages` in `nvidia_mmap_numa()`.

The R390.157 source has a structurally different PPC64LE `vm_insert_page()` path that still uses `unsigned int pages`. Other inspected R390 mapping paths already use 64-bit size and page-count values.

NVIDIA lists R390.157 as the fixed release for CVE-2022-34670. The current task is therefore to identify and verify the corresponding existing R390.157 fix, and to establish whether the PPC64LE loop is actually related to the R470 change. **No patch has been drafted.**

CVE-2022-42264 is a separate issue and is not included in NVIDIA's R390 Linux branch CVE list in the November 2022 bulletin.

CVE-2023-0185 is closed: 10/10 successful local builds, source synchronization completed, commit `1aa61c7b313c7e1a7bd7eecbec39c2c3ed8beb4e`.

CVE-2023-25515 and CVE-2023-25516 remain unresolved. Their previous deferral decisions were withdrawn because the individual R390 code paths had not been adequately investigated.

CVE-2023-31022 and the 2024 CVE group remain preliminary or unreviewed and are later in the queue.
