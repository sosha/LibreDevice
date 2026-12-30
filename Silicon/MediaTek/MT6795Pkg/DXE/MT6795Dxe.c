/**
 * @file
 *
 * MT6795 Platform DXE Driver
 *
 * Installs the DTB into the UEFI Configuration Table as FDT_TABLE_GUID
 * so that LiberNT's bootloader can locate it. The consumer is
 * bootloader/uefi/fdtacpi.c:FdtAcpiFindFirmwareDeviceTree(), called from
 * FwDescribeDeviceTreePlatform() via OslArchInitialize().
 *
 * The DTB is appended to the gzipped UEFI FD by PlatformAppendDtb() in
 * PlatformBuild.py (edk2-mtk pattern), then loaded into memory by the
 * bootloader. This driver locates the DTB and installs it.
 *
 * Copyright (c) 2024, LibreDevice Project. All rights reserved.
 * SPDX-License-Identifier: BSD-2-Clause-Patent
 */

#include <Uefi.h>
#include <Library/DebugLib.h>
#include <Library/UefiBootServicesTableLib.h>
#include <Library/UefiRuntimeServicesTableLib.h>
#include <Library/BaseMemoryLib.h>
#include <Library/MemoryAllocationLib.h>
#include <Library/PcdLib.h>
#include <Guid/Fdt.h>

#define FDT_MAGIC     0xd00dfeed  // FDT blob magic number

// Fallback addresses: kernel load address + potential offsets.
// LK loads kernel at 0x40078000 + 0x8000 = 0x40080000.
// We scan starting from there.
#define DTB_SCAN_ADDR_0 0x40080000
#define DTB_SCAN_ADDR_1 0x40100000
#define DTB_SCAN_ADDR_2 0x40800000
#define DTB_SCAN_ADDR_3 0x14000000  // T1100Pkg --dtb_offset
#define DTB_SCAN_ADDR_4 0x07808000  // rooPkg --dtb_offset

/**
  Scans memory for an FDT blob by checking the magic number at the given address.

  @param  Address   The physical address to probe

  @return A pointer to the DTB if found, NULL otherwise.
 */
STATIC
VOID *
ScanForDtb (
  IN EFI_PHYSICAL_ADDRESS  Address
  )
{
  if (*(UINT32 *)(UINTN)Address == FDT_MAGIC) {
    return (VOID *)(UINTN)Address;
  }
  return NULL;
}

/**
  Entry point for the MT6795 Platform DXE Driver.

  Locates the DTB (via PcdDeviceTreeStore or memory scan) and installs it
  as the FDT configuration table (FDT_TABLE_GUID) before ExitBootServices.

  @param  ImageHandle   The image's load handle
  @param  SystemTable   A pointer to the EFI system table

  @retval EFI_STATUS  EFI_SUCCESS if the DTB is installed
  **/
EFI_STATUS
EFIAPI
MT6795DxeEntryPoint (
  IN EFI_HANDLE        ImageHandle,
  IN EFI_SYSTEM_TABLE  *SystemTable
  )
{
  EFI_STATUS           Status;
  VOID                 *Dtb = NULL;
  EFI_PHYSICAL_ADDRESS DtbAddr;

  DEBUG ((DEBUG_INFO, "MT6795Dxe: Starting MT6795 Platform DXE Driver\n"));

  //
  // Method 1: Read DTB address from PcdDeviceTreeStore
  // (Set in MT6795Pkg.dsc; 0 means use scan fallback)
  //
  DtbAddr = PcdGet64 (PcdDeviceTreeStore);
  if (DtbAddr != 0) {
    Dtb = ScanForDtb (DtbAddr);
    if (Dtb != NULL) {
      DEBUG ((DEBUG_INFO, "MT6795Dxe: DTB found at PcdDeviceTreeStore 0x%lx\n", DtbAddr));
    }
  }

  //
  // Method 2: Scan at known fallback addresses.
  //
  if (Dtb == NULL) {
    Dtb = ScanForDtb (DTB_SCAN_ADDR_0);
    if (Dtb != NULL) {
      DEBUG ((DEBUG_INFO, "MT6795Dxe: DTB found at 0x%lx (LK load address)\n", DTB_SCAN_ADDR_0));
    }
  }

  if (Dtb == NULL) {
    Dtb = ScanForDtb (DTB_SCAN_ADDR_1);
    if (Dtb != NULL) {
      DEBUG ((DEBUG_INFO, "MT6795Dxe: DTB found at 0x%lx\n", DTB_SCAN_ADDR_1));
    }
  }

  if (Dtb == NULL) {
    Dtb = ScanForDtb (DTB_SCAN_ADDR_2);
    if (Dtb != NULL) {
      DEBUG ((DEBUG_INFO, "MT6795Dxe: DTB found at 0x%lx\n", DTB_SCAN_ADDR_2));
    }
  }

  if (Dtb == NULL) {
    Dtb = ScanForDtb (DTB_SCAN_ADDR_3);
    if (Dtb != NULL) {
      DEBUG ((DEBUG_INFO, "MT6795Dxe: DTB found at 0x%lx (T1100Pkg pattern)\n", DTB_SCAN_ADDR_3));
    }
  }

  if (Dtb == NULL) {
    Dtb = ScanForDtb (DTB_SCAN_ADDR_4);
    if (Dtb != NULL) {
      DEBUG ((DEBUG_INFO, "MT6795Dxe: DTB found at 0x%lx (rooPkg pattern)\n", DTB_SCAN_ADDR_4));
    }
  }

  if (Dtb == NULL) {
    DEBUG ((DEBUG_ERROR,
            "MT6795Dxe: No DTB found — PcdDeviceTreeStore=0x%lx, no FDT magic at scan addresses\n",
            DtbAddr));
    return EFI_NOT_FOUND;
  }

  //
  // Install the DTB into the UEFI Configuration Table as FDT_TABLE_GUID.
  // LiberNT consumes this in fdtacpi.c:FdtAcpiFindFirmwareDeviceTree()
  // (fdtacpi.c:1175), reached via FwDescribeDeviceTreePlatform().
  // GUID verified identical: {0xb1b621d5,0xf19c,0x41a5,
  // {0x83,0x0b,0xd9,0x15,0x2c,0x69,0xaa,0xe0}}.
  //
  Status = gBS->InstallConfigurationTable (&gFdtTableGuid, Dtb);
  if (EFI_ERROR (Status)) {
    DEBUG ((DEBUG_ERROR, "MT6795Dxe: InstallConfigurationTable(FDT_TABLE_GUID) failed: %r\n", Status));
    return Status;
  }

  DEBUG ((DEBUG_INFO,
          "MT6795Dxe: Installed DTB at 0x%lx as FDT_TABLE_GUID before ExitBootServices\n",
          (UINTN)Dtb));

  return EFI_SUCCESS;
}