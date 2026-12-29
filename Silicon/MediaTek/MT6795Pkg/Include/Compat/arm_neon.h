/** @file
 *  Compatibility wrapper for <arm_neon.h> with GCC 11 LTO.
 *
 *  The aarch64-linux-gnu GCC 11 LTO linker leaves
 *  __builtin_aarch64_ld1v4si / __builtin_aarch64_st1v4si in the LTO
 *  intermediate representation and lto1 aborts with
 *  "target specific builtin not available" (observed linking SimpleFbDxe
 *  and 7zip Sha256Opt.c). On AArch64 those intrinsics are plain unaligned
 *  vector accesses, so express them directly to keep the target builtins
 *  out of the LTO stream.
 */
#ifndef MT6795_COMPAT_ARM_NEON_H_
#define MT6795_COMPAT_ARM_NEON_H_

#include_next <arm_neon.h>

typedef uint32x4_t MT6795_U32X4_MAY_ALIAS __attribute__((__may_alias__));

#define vld1q_u32(__p) (*(const MT6795_U32X4_MAY_ALIAS *)(__p))
#define vst1q_u32(__p, __v) (*(MT6795_U32X4_MAY_ALIAS *)(__p) = (__v))

#endif
