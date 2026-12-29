/** @file
  Minimal freestanding <errno.h> for the MT6795 GCC5 cross build.

  The 2024 7-Zip LzmaDec sources included in MediaTekPkg/Drivers/RamDiskDxe
  include <errno.h> on non-Windows builds.  The WSL cross toolchain used here
  has no libc headers installed (libc6-dev-arm64-cross is absent), so GCC falls
  back to host glibc headers and fails on <asm/errno.h>.  These constants match
  generic Linux arm64 errno values and are only referenced by 7zip's Windows
  compatibility macros; the UEFI code path does not use errno itself.

  SPDX-License-Identifier: BSD-2-Clause-Patent
**/

#ifndef MT6795_COMPAT_ERRNO_H_
#define MT6795_COMPAT_ERRNO_H_

#define EPERM   1
#define ENOENT  2
#define ESRCH   3
#define EINTR   4
#define EIO     5
#define ENXIO   6
#define E2BIG   7
#define ENOEXEC 8
#define EBADF   9
#define ECHILD  10
#define EAGAIN  11
#define ENOMEM  12
#define EACCES  13
#define EFAULT  14
#define ENOTBLK 15
#define EBUSY   16
#define EEXIST  17
#define EXDEV   18
#define ENODEV  19
#define ENOTDIR 20
#define EISDIR  21
#define EINVAL  22
#define ENFILE  23
#define EMFILE  24
#define ENOTTY  25
#define ETXTBSY 26
#define EFBIG   27
#define ENOSPC  28
#define ESPIPE  29
#define EROFS   30
#define EMLINK  31
#define EPIPE   32
#define EDOM    33
#define ERANGE  34

extern int errno;

#endif /* MT6795_COMPAT_ERRNO_H_ */
