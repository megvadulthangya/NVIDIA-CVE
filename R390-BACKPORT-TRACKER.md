# R470 → R390 CVE Backport Tracker

**Last updated:** 2026-12-12  
**Target source:** NVIDIA Linux proprietary driver R390.157  
**Current phase:** R470 → R390  
**Status:** Work in progress

This document is the persistent project handoff and progress record. Update it as each CVE is investigated, backported, and tested. Keep conclusions evidence-based: an inspected release diff, a prepared patch, an applied patch, and a successful build are different milestones.

---

## 1. Project objective and scope

The current objective is to identify and backport applicable security fixes from the NVIDIA R470 Linux GPU Display Driver into the R390.157 source tree.

**Current scope is R470 → R390 only.**

The later R390 → R340 transfer is a separate phase. Do not mix its findings, patches, or status into this tracker until the R470 → R390 phase is finished. Do not jump directly from R470 to R340.

The goal is not to transplant complete R470 release diffs. The release-to-release diffs are evidence and search aids. Each security issue must be investigated independently and only its relevant fix should be adapted to R390.

### Scope rules

- Work on one CVE, or one tightly coupled fix group, at a time.
- Finish the current issue's investigation, patch, review, and validation before moving to the next issue.
- Confirm that the CVE applies to the **Linux GPU Display Driver R470 branch**. Do not accidentally include Windows-only, vGPU guest-only, or vGPU Manager-only issues.
- Do not infer a CVE-to-function mapping from a release version or diff filename alone. Use the NVIDIA bulletin for applicability and the source diff for implementation evidence.
- Do not copy unrelated kernel API compatibility changes merely because they occur in the same release diff.
- Check whether the relevant function, structure, and execution path exist in R390 before planning a backport.
- Record binary-object changes separately. A textual diff cannot explain changes inside proprietary binary blobs.
- Do not mark a CVE fixed because a patch was drafted or applied. A successful build and the relevant review/test results must be recorded separately.
- Avoid unrelated cleanup and refactoring. Keep each patch narrow and independently reviewable.

---

## 2. Status model

Track these dimensions separately:

| Field | Allowed values |
|---|---|
| Advisory | Not checked, Checked |
| R470 source review | Not started, In progress, Reviewed, Binary-only/unknown |
| R390 mapping | Not checked, Match found, No matching path, Unclear |
| Patch | Not started, Drafted, Applied, Not applicable, Blocked |
| Validation | Not run, Patch check passed, Build passed, Build failed, Other test passed |

A CVE is **closed** only when the tracker records the reason and the validation appropriate to that patch. For a backported code fix, normally require at least patch application, source diff review, and a successful R390 module build.

Use **Not applicable** only when the R390 implementation genuinely lacks the relevant feature or code path. Use **Binary-only/unknown** when the available source diff does not expose the implementation.

---

## 3. R470 release-diff inventory

The following release pairs and diff files are present in 470CVE/CVE-Diffs/. CVE identifiers below reflect the identifiers encoded in the filenames; confirm exact product, operating-system, and R470-branch applicability against the NVIDIA advisory before working on each group.

| R470 source range | Diff file | CVE group indicated by filename | Current analysis state |
|---|---|---|---|
| 470.42.01 → 470.57.02 | cve-2021-1093-1095-r470.diff | CVE-2021-1093, CVE-2021-1094, CVE-2021-1095 | Not started |
| 470.94 → 470.103.01 | cve-2022-21813-21814-r470.diff | CVE-2022-21813, CVE-2022-21814 | Not started |
| 470.103.01 → 470.129.06 | cve-2022-28181-28192-r470.diff | CVE-2022-28181, CVE-2022-28192 | Not started |
| 470.129.06 → 470.141.03 | cve-2022-31607-31615-r470.diff | CVE-2022-31607, CVE-2022-31615 | Not started |
| 470.141.03 → 470.161.03 | cve-2022-34670-42264-r470.diff | CVE-2022-34670, CVE-2022-42264 | Not started |
| 470.161.03 → 470.182.03 | cve-2023-0180-0199-r470.diff | See the confirmed R470 Linux list below | Partially reviewed; active work item |
| 470.182.03 → 470.199.02 | cve-2023-25515-25516-r470.diff | CVE-2023-25515, CVE-2023-25516 | Initial source triage only |
| 470.199.02 → 470.223.02 | cve-2023-31022-r470.diff | CVE-2023-31022 | Initial source triage only |
| 470.223.02 → 470.239.06 | cve-2024-0074-42265-r470.diff | CVE-2024-0074, CVE-2024-42265 | Not started |
| 470.239.06 → 470.256.02 | cve-2024-0090-0092-r470.diff | CVE-2024-0090, CVE-2024-0092 | Not started |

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

The diff filename cve-2023-0180-0199-r470.diff is a range-style label, not a statement that every CVE number in that interval affects R470 Linux.

Official bulletin: [NVIDIA GPU Display Driver — March 2023](https://nvidia.custhelp.com/app/answers/detail/a_id/5452)

---

## 4. Active work item: March 2023 / CVE-2023-0185 candidate

**R470 transition:** 470.161.03 → 470.182.03  
**R470 diff:** 470CVE/CVE-Diffs/cve-2023-0180-0199-r470.diff  
**Official bulletin:** [NVIDIA GPU Display Driver — March 2023](https://nvidia.custhelp.com/app/answers/detail/a_id/5452)

The bulletin identifies CVE-2023-0185 as a Linux GPU Display Driver kernel-mode sign-conversion issue and includes it in the R470 Linux branch's fixed-CVE list. The corresponding 470.182.03 source diff contains a change to nvos_create_alloc() that strongly matches this problem class. NVIDIA does not publish a direct CVE-to-source-function mapping, so record the function association as a **strong candidate**, not as a vendor-confirmed mapping.

### Current R390 source findings

**Local source path:**

~/NVIDIA-390XX-UTILS/source/NVIDIA-Linux-x86_64-390.157-no-compat32-patched/kernel

**Target function:** kernel/nvidia/nv.c — nvos_create_alloc()

R390 currently has:

- Prototype: static nv_alloc_t *nvos_create_alloc(struct pci_dev *, int);
- Definition arguments: struct pci_dev *dev, int num_pages
- Page-table size: unsigned int pt_size
- Size calculation: pt_size = num_pages * sizeof(nvidia_pte_t *);
- Structure field: nv_alloc_t::num_pages is unsigned int

Relevant R390 callers:

| Caller | Input type |
|---|---|
| nv_alias_pages() | NvU32 page_cnt |
| nv_register_peer_io_mem() | NvU64 page_count |
| nv_register_user_pages() | NvU64 page_count |
| nv_alloc_pages() | NvU32 page_count |

The two NvU64 callers currently pass their values to an int parameter. This can lose or misrepresent the page count before nvos_create_alloc() validates it.

### R470 fix pattern identified

The R470.182.03 source diff changes the nvos_create_alloc() page-count parameter to NvU64, changes pt_size to NvU64, checks multiplication overflow, then assigns num_pages to at->num_pages and verifies that the value survived the conversion to the R390-style unsigned-int field.

### R390 adaptation constraints

- Change the R390 declaration and definition of nvos_create_alloc() to accept NvU64 num_pages.
- Keep the R390 device parameter as struct pci_dev *. Do not import the separate R470 struct device * change.
- Use NvU64 pt_size.
- Preserve the R390 nv_alloc_t::num_pages field as unsigned int; validate before using the page count for loops or indexing.
- Carry over the multiplication-overflow check and the post-assignment narrowing check from the R470 fix, adapted to the R390 source style.
- Do not widen unrelated structures or change the callers without a demonstrated need.

### Allocator investigation already completed

R390 os_alloc_mem() already accepts an NvU64 size:

- It converts to unsigned long alloc_size.
- It rejects the request if alloc_size != size.
- Large allocations use nv_vmalloc() in a sleepable context.

The actual vfree() operation is pointer-based. A separate NvU32 size in the memory-debug tracking/free path was observed; no NV_MEM_LOGGER definition was found in the searched source files, so the tracking macros are no-ops unless the build enables that define externally. This is a separate pre-existing concern and is not part of the current backport unless later evidence shows it affects this fix.

### R390 DRM hunk ruled out

The R470 diff also changes a syncpoint user-copy operation from put_user() to copy_to_user() in nvidia-drm/nvidia-drm-modeset.c.

R390 searches found no put_user, copy_to_user, postSyncptFd, fd_user_ptr, or corresponding syncpoint/fence path in its nvidia-drm / nvidia-modeset source. Do not add this R470 DRM code to R390 merely to reproduce the diff; this hunk is not applicable to the current R390 source.

### Active-item status

| Item | Status |
|---|---|
| NVIDIA advisory checked | Checked |
| R470 source diff reviewed | Partially reviewed |
| R390 function and callers located | Match found |
| R390 type/structure constraints checked | Checked |
| Patch drafted | **Not yet** |
| Patch applied | Not yet |
| R390 build validation | Not run |

**Next action:** prepare the single, narrowly scoped R390 patch for nvos_create_alloc(). Review the generated patch against the R390 source, apply it, and build the R390 kernel module. Do not start the next CVE until this item is closed or explicitly blocked.

### Other changes in the 470.161.03 → 470.182.03 diff

The same release diff contains unrelated compatibility or functional changes, including ACPI remove-callback compatibility, simpledrm/screen-info fallback handling, DRM EDID API compatibility, and build-system changes. Do not automatically include these in the CVE patch.

The diff also reports changes to nvidia/nv-kernel.o_binary and nvidia-modeset/nv-modeset-kernel.o_binary. Their internal changes cannot be classified from the textual diff. Keep this limitation visible; do not conclude that the visible nvos_create_alloc() hunk explains every CVE fixed by the release.

---

## 5. Initial triage notes for later groups

These are deliberately preliminary. They are not patch conclusions and must not interrupt the active CVE-2023-0185 work item.

### 470.182.03 → 470.199.02

Diff: cve-2023-25515-25516-r470.diff

The NVIDIA June 2023 bulletin confirms that R470 Linux addresses CVE-2023-25515 and CVE-2023-25516 at 470.199.02. CVE-2023-25516 is described as a kernel-mode integer-overflow issue. The source diff includes VM-flag API compatibility changes, DRM callback compatibility, get-user-pages compatibility, and a DRM error-return change (NULL to ERR_PTR(-ENOMEM)). No individual hunk has yet been confirmed as the security fix for either CVE.

Official bulletin: [NVIDIA GPU Display Driver — June 2023](https://nvidia.custhelp.com/app/answers/detail/a_id/5468)

### 470.199.02 → 470.223.02

Diff: cve-2023-31022-r470.diff

The NVIDIA October 2023 bulletin confirms CVE-2023-31022 for R470 Linux, fixed in 470.223.02. It describes a kernel-mode NULL-pointer dereference. The visible source diff contains get-user-pages API adaptation, DMA API changes, DRM symbol checks, and other changes. No specific R390-equivalent security fix has yet been identified.

Official bulletin: [NVIDIA GPU Display Driver — October 2023](https://nvidia.custhelp.com/app/answers/detail/a_id/5491)

---

## 6. Per-CVE workflow

Use this sequence for every issue. Do not batch all investigations first.

1. **Confirm applicability.** Read the official NVIDIA bulletin. Record the CVE description, affected product/OS, affected R470 branch, and fixed R470 version. Exclude out-of-scope Windows-only or vGPU-only entries.
2. **Inspect one R470 transition.** Read only the relevant per-release diff and identify candidate source hunks. Classify each relevant-looking change as security, compatibility, functional, or unresolved/binary.
3. **Map to R390.** Find the corresponding R390 function or code path. Inspect the minimum necessary surrounding code, declarations, structures, callers, and relevant API contracts. Do not assume R470 and R390 source layouts match.
4. **Prepare one patch.** Adapt only the security-relevant change. Preserve R390-specific types, APIs, and structure layout unless changing them is essential to the fix.
5. **Review and apply.** Check the patch for scope, correctness, whitespace, and unintended changes. Apply it to the intended R390 source tree.
6. **Validate.** Run the appropriate patch check and build. Record the actual commands and outcomes. Do not claim runtime validation unless it was performed.
7. **Close and update this tracker.** Record the patch file/path, affected source files, validation results, and any remaining caveats.
8. **Move to the next CVE.** Only after the current issue is closed or explicitly blocked.

### Evidence to preserve for each CVE

Keep a concise record, not a copy of huge terminal dumps:

- Official NVIDIA bulletin URL and fixed R470 version.
- Exact R470 release-diff filename and relevant hunk/file/function.
- Exact R390 target file/function and any important type/caller/structure facts.
- Why the change is security-relevant and why it applies to R390.
- What R470-only or unrelated changes were deliberately excluded, and why.
- Patch filename/path and a short description of the adaptation.
- Patch application result, build command/result, and any additional test result.
- Unresolved questions or limitations, especially binary-only differences.

---

## 7. New-conversation handoff instructions

At the start of a new conversation:

1. Read this tracker first.
2. Respect the **Current phase** and **Active-item status** above.
3. Continue the active CVE only; do not restart completed investigation or jump to a later diff.
4. Do not inspect unrelated source groups until the active item is closed.
5. Ask for local command output only when it is needed to resolve a specific source question. The assistant cannot inspect the user's local source tree directly.
6. Update this document after a meaningful status transition so the next conversation can resume from recorded facts rather than assumptions.

**Current handoff:** R470 → R390; active candidate CVE-2023-0185; patch for R390 nvos_create_alloc() has not yet been drafted, applied, or build-tested.


mindíg mpatch-et használunk a tradicionális gnu patch command helyett.

 mpatch -help
Apply diff hunks from a file or stdin to a target directory based on context, ignoring line numbers.

Usage: mpatch [OPTIONS] [INPUT_FILE] [TARGET_DIR]

Arguments:
  [INPUT_FILE]  Path to the input file containing the patch (Markdown, Unified Diff, Aider blocks, or Conflict Markers). Use '-' to read from standard input (stdin). Can be omitted when piping into stdin or using --clipboard
  [TARGET_DIR]  Path to the target directory to apply patches (defaults to current directory '.' if omitted)

Options:
  -c, --clipboard                  Input from clipboard instead of a file.
  -n, --dry-run                    Show what would be done, but don't modify files.
  -a, --atomic                     Only apply changes to disk if all patches and hunks succeed.
  -f, --fuzz-factor <FUZZ_FACTOR>  Similarity threshold for fuzzy matching (0.0 to 1.0). Higher is stricter. 0 disables fuzzy matching. [default: 0.7]
  -R, --reverse                    Reverse the patch before applying.
  -v, --verbose...                 Increase logging verbosity. Can be used multiple times. -v for info, -vv for debug, -vvv for trace. -vvvv also generates a comprehensive debug report file
  -h, --help                       Print help (see more with '--help')
  -V, --version                    Print version

