/** @file
# PlatformMemoryMapLib
# 
# Copyright (c) DuoWoA authors. All rights reserved.
# Copyright (c) Renegade Project. All rights reserved.
# SPDX-License-Identifier: BSD-2-Clause-Patent
**/
#ifndef _PLATFORM_MEMORY_MAP_LIB_H_
#define _PLATFORM_MEMORY_MAP_LIB_H_

#include <Library/ArmLib.h>

#define MAX_ARM_MEMORY_REGION_DESCRIPTOR_COUNT 128

typedef struct {
  CHAR8                          Name[32];
  EFI_PHYSICAL_ADDRESS           Address;
  UINT64                         Length;
  BOOLEAN                        BuildHob;
  EFI_RESOURCE_TYPE              ResourceType;
  EFI_RESOURCE_ATTRIBUTE_TYPE    ResourceAttribute;
  EFI_MEMORY_TYPE                MemoryType;
  ARM_MEMORY_REGION_ATTRIBUTES   CacheAttributes;
} ARM_MEMORY_REGION_DESCRIPTOR_EX, *PARM_MEMORY_REGION_DESCRIPTOR_EX;

#define AddMem      TRUE
#define NoMem       FALSE
#define MEM_RES     EFI_RESOURCE_MEMORY_RESERVED
#define SYS_MEM     EFI_RESOURCE_SYSTEM_MEMORY
#define SYS_MEM_CAP EFI_RESOURCE_ATTRIBUTE_PRESENT | EFI_RESOURCE_ATTRIBUTE_INITIALIZED | EFI_RESOURCE_ATTRIBUTE_TESTED | EFI_RESOURCE_ATTRIBUTE_UNCACHEABLE | EFI_RESOURCE_ATTRIBUTE_WRITE_COMBINE | EFI_RESOURCE_ATTRIBUTE_WRITE_THROUGH | EFI_RESOURCE_ATTRIBUTE_WRITE_BACK | EFI_RESOURCE_ATTRIBUTE_EXECUTION_PROTECT
#define UNCACHEABLE ARM_MEMORY_REGION_ATTRIBUTE_DEVICE
#define WRITE_BACK  ARM_MEMORY_REGION_ATTRIBUTE_WRITE_BACK
#define WRITE_THROUGH ARM_MEMORY_REGION_ATTRIBUTE_WRITE_THROUGH
#define WRITE_BACK_XN ARM_MEMORY_REGION_ATTRIBUTE_WRITE_BACK
#define NS_DEVICE   ARM_MEMORY_REGION_ATTRIBUTE_DEVICE

#define Conv        EfiConventionalMemory
#define BsCode      EfiBootServicesCode
#define BsData      EfiBootServicesData
#define RtCode      EfiRuntimeServicesCode
#define RtData      EfiRuntimeServicesData
#define Reserv      EfiReservedMemoryType

ARM_MEMORY_REGION_DESCRIPTOR_EX *GetPlatformMemoryMap();

#endif
