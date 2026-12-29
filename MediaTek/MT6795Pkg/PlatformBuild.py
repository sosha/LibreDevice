#!/usr/bin/env python3
# MT6795Pkg PlatformBuild.py — modeled on edk2-mtk T1Pkg (Platform/Mashtab/T1Pkg).
#
# Build flow (edk2-mtk style, NOT mkbootimg --dtb_offset):
#   1. UefiBuilder builds MT6795_UEFI.fd from MT6795Pkg/MT6795Pkg.dsc
#   2. BootShim is built and prepended to the FD      -> *.fd.shimmed
#   3. FD is gzipped                                   -> *.fd.shimmed.gz
#   4. Stock phone DTB (Blob/mt6795-blu-pure-xl.dtb) is appended -> *.fd.shimmed.gz.dtb
#   5. mkbootimg wraps it as the `boot` partition image (no --dtb_offset)
import logging
import os
import subprocess
import gzip
import shutil

from edk2toolext import edk2_logging
from edk2toolext.environment import shell_environment
from edk2toolext.environment.uefi_build import UefiBuilder
from edk2toolext.invocables.edk2_platform_build import BuildSettingsManager
from edk2toolext.invocables.edk2_setup import (RequiredSubmodule, SetupSettingsManager)
from edk2toolext.invocables.edk2_parse import ParseSettingsManager

# ####################################################################################### #
#                                Common Configuration                                     #
# ####################################################################################### #
# This file lives at <LibreDevice>/MediaTek/MT6795Pkg/PlatformBuild.py, outside the
# edk2-mtk2 tree, so the workspace root (edk2-mtk2) and the LibreDevice package roots
# are derived from this file's location instead of assuming the T1Pkg in-tree layout.
_LIBRE_ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


class CommonPlatform ():
    PackagesSupported = ("MT6795Pkg",)
    ArchSupported = ("AARCH64",)
    TargetsSupported = ("DEBUG", "RELEASE")
    Scopes = ('mt6795', 'gcc_aarch64_linux', 'edk2-build')
    WorkspaceRoot = os.path.join(_LIBRE_ROOT, "edk2-mtk2")
    PackagesPath = (
        os.path.join(_LIBRE_ROOT, "MediaTek"),          # MT6795Pkg platform package
        os.path.join(_LIBRE_ROOT, "Silicon", "MediaTek"),  # MT6795Pkg SoC package
        "Platform/Mashtab",
        "Common/edk2",
        "Common/edk2-platforms",
        "Silicon/MediaTek",
    )

# ####################################################################################### #
#                         Configuration for Update & Setup                                #
# ####################################################################################### #
class SettingsManager (SetupSettingsManager, ParseSettingsManager):

    def GetPackagesSupported (self):
        return CommonPlatform.PackagesSupported

    def GetArchitecturesSupported (self):
        return CommonPlatform.ArchSupported

    def GetTargetsSupported (self):
        return CommonPlatform.TargetsSupported

    def GetRequiredSubmodules (self):
        return [
            RequiredSubmodule ("Common/edk2", True),
        ]

    def SetArchitectures (self, list_of_requested_architectures):
        unsupported = set(list_of_requested_architectures) - set(self.GetArchitecturesSupported())
        if (len(unsupported) > 0):
            errorString = ("Unsupported Architecture Requested: " + " ".join(unsupported))
            logging.critical (errorString)
            raise Exception (errorString)
        self.ActualArchitectures = list_of_requested_architectures

    def GetWorkspaceRoot (self):
        return CommonPlatform.WorkspaceRoot

    def GetActiveScopes (self):
        return CommonPlatform.Scopes

    def GetPlatformDscAndConfig (self):
        return ("MT6795Pkg/MT6795Pkg.dsc", {})

    def GetName (self):
        return "mt6795"

    def GetPackagesPath (self):
        return CommonPlatform.PackagesPath

# ####################################################################################### #
#                         Actual Configuration for Platform Build                         #
# ####################################################################################### #
class PlatformBuilder (UefiBuilder, BuildSettingsManager):
    def __init__ (self):
        UefiBuilder.__init__ (self)

    def AddCommandLineOptions (self, parserObj):
        parserObj.add_argument('-a', "--arch", dest="build_arch", type=str, default="AARCH64", help="Optional - CSV of architecture to build. AARCH64 is used for PEI and DXE and is the only valid option for this platform.")

    def RetrieveCommandLineOptions (self, args):
        if args.build_arch.upper() != "AARCH64":
            raise Exception("Invalid Arch Specified.  Please see comments in PlatformBuild.py::PlatformBuilder::AddCommandLineOptions")

    def GetWorkspaceRoot (self):
        return CommonPlatform.WorkspaceRoot

    def GetPackagesPath (self):
        result = [ shell_environment.GetBuildVars().GetValue("FEATURE_CONFIG_PATH", "") ]

        for a in CommonPlatform.PackagesPath:
            result.append(a)

        return result

    def GetActiveScopes (self):
        return CommonPlatform.Scopes

    def GetName (self):
        return "MT6795Pkg"

    def GetLoggingLevel (self, loggerType):
        return logging.INFO

    def GetLatestCommit (self):
        try:
            result = subprocess.run (
                ['git', 'describe', '--tags', '--always'],
                cwd=self.GetWorkspaceRoot(),
                check=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True
            )
            return result.stdout.strip()
        except Exception:
            return "Unknown"

    def SetPlatformEnv (self):
        logging.debug ("PlatformBuilder SetPlatformEnv")

        git_commit = self.GetLatestCommit ()

        self.env.SetValue ("PRODUCT_NAME", "mt6795", "Platform Hardcoded")
        self.env.SetValue ("ACTIVE_PLATFORM", "MT6795Pkg/MT6795Pkg.dsc", "Platform Hardcoded")
        self.env.SetValue ("TARGET_ARCH", "AARCH64", "Platform Hardcoded")
        # T1Pkg defaults to CLANG38; this host has aarch64 GCC, and
        # MediaTekCommonDsc.inc carries a GCC5 section, so default to GCC5.
        # Override with stuart's toolchain option if clang is installed.
        self.env.SetValue ("TOOL_CHAIN_TAG", "GCC5", "set default to GCC5 (host has no clang)")
        self.env.SetValue ("GCC5_AARCH64_PREFIX", "aarch64-linux-gnu-", "host has aarch64-linux-gnu cross toolchain")
        self.env.SetValue ("EMPTY_DRIVE", "FALSE", "Default to false")
        self.env.SetValue ("RUN_TESTS", "FALSE", "Default to false")
        self.env.SetValue ("SHUTDOWN_AFTER_RUN", "FALSE", "Default to false")
        self.env.SetValue ("BLD_*_BUILDID_STRING", "Unknown", "Default")
        self.env.SetValue ("BUILDREPORTING", "TRUE", "Enabling build report")
        self.env.SetValue ("BUILDREPORT_TYPES", "PCD DEPEX FLASH BUILD_FLAGS LIBRARY FIXED_ADDRESS HASH", "Setting build report types")
        self.env.SetValue ("BLD_*_FD_BASE", "0x50000000", "Default")
        self.env.SetValue ("BLD_*_FD_SIZE", "0x00700000", "Default")
        self.env.SetValue ("BLD_*_FIRMWARE_VER", git_commit, "Latest commit")

        return 0

    def PlatformPreBuild (self):
        return 0

    def PlatformGetOutDir (self):
        target = self.env.GetValue("TARGET")
        toolchain = self.env.GetValue("TOOL_CHAIN_TAG")
        output_dir = self.env.GetValue("OUTPUT_DIRECTORY")
        return os.path.join(output_dir, f"{target}_{toolchain}")

    def PlatformBuildBootShim (self):
        edk2_logging.log_progress("Building BootShim")

        fd_base = self.env.GetValue("BLD_*_FD_BASE")
        fd_size = self.env.GetValue("BLD_*_FD_SIZE")
        bootshim_dir = os.path.join(self.GetWorkspaceRoot(), "BootShim")

        try:
            subprocess.run(
                ["make", "-C", bootshim_dir, f"UEFI_BASE={fd_base}", f"UEFI_SIZE={fd_size}"],
                check=True
            )
        except subprocess.CalledProcessError:
            logging.critical(f"BootShim build failed!")
            return 1

        return 0

    def PlatformPostBuildBootShim (self):
        edk2_logging.log_progress("BootShim PostBuild")

        output_dir = self.PlatformGetOutDir()
        platform = self.env.GetValue("PRODUCT_NAME")
        fd_path = os.path.join(output_dir, "FV", f"{platform.upper()}_UEFI.fd")
        shimmed_output = fd_path + ".shimmed"
        bootshim_bin = os.path.join(self.GetWorkspaceRoot(), "BootShim", "BootShim.bin")

        try:
            with open(bootshim_bin, 'rb') as shim, \
                open(fd_path, 'rb') as fd, \
                open(shimmed_output, 'wb') as out_file:
                out_file.write(shim.read())
                out_file.write(fd.read())
        except Exception as e:
            logging.critical(f"Failed to create shimmed FD: {e}")
            return 1

        return 0

    def PlatformAppendDtb (self):
        platform = self.env.GetValue("PRODUCT_NAME")
        platform_dir = os.path.dirname(os.path.abspath(__file__))
        fd_path = os.path.join(self.PlatformGetOutDir(), "FV", f"{platform.upper()}_UEFI.fd.shimmed.gz")
        blob_dir = os.path.join(platform_dir, "Blob")
        dtb = os.path.join(blob_dir, "mt6795-blu-pure-xl.dtb")
        appended_output = fd_path + ".dtb"

        try:
            with open(dtb, 'rb') as dt, \
                open(fd_path, 'rb') as fd, \
                open(appended_output, 'wb') as out_file:
                out_file.write(fd.read())
                out_file.write(dt.read())
        except Exception as e:
            logging.critical(f"Failed to append dtb: {e}")
            return 1

        return 0

    def PlatformCompressFd (self):
        edk2_logging.log_progress("Compressing FD")

        platform = self.env.GetValue("PRODUCT_NAME")
        output_dir = self.PlatformGetOutDir()
        fd_path = os.path.join(output_dir, "FV", f"{platform.upper()}_UEFI.fd.shimmed")
        fd_gz_path = fd_path + ".gz"

        try:
            with open(fd_path, 'rb') as f_in:
                with gzip.open(fd_gz_path, 'wb') as f_out:
                    shutil.copyfileobj(f_in, f_out)
        except Exception as e:
            logging.critical(f"Gzip compression failed: {e}")
            return 1

        return 0

    def PlatformBuildBootImage (self):
        edk2_logging.log_progress("Building boot.img")

        platform = self.env.GetValue("PRODUCT_NAME")
        bootimg_out = os.path.join(self.GetWorkspaceRoot(), "Build", f"boot-{platform}.img")

        fd_path = os.path.join(self.PlatformGetOutDir(), "FV", f"{platform.upper()}_UEFI.fd.shimmed.gz.dtb")

        try:
            # Addresses pin the header values from the stock BLU Pure XL
            # boot.img header (read from AINAOS/reference/firmware/boot.img):
            #   kernel_addr=0x40080000 ramdisk_addr=0x44000000
            #   second_addr=0x40f00000 tags_addr=0x4e000000
            #   page_size=2048 cmdline="bootopt=64S3,32N2,64N2"
            # mkbootimg computes each address as base + *_offset.
            subprocess.run(
                ["mkbootimg",
                "--cmdline", "bootopt=64S3,32N2,64N2",
                "--header_version", "0",
                "--pagesize", "2048",
                "--base", "0x40078000",
                "--kernel_offset", "0x00008000",
                "--ramdisk_offset", "0x03f88000",
                "--second_offset", "0x00e88000",
                "--tags_offset", "0x0df88000",
                "--kernel", fd_path,
                "--output", bootimg_out],
                check=True
            )
        except subprocess.CalledProcessError:
            logging.critical(f"boot.img build failed!")
            return 1

        logging.info("=========== SUCCESS! ===========")
        logging.info("Output boot.img written to: " + bootimg_out)
        logging.info("================================")

        return 0

    def PlatformPostBuild (self):
        steps = [
            self.PlatformBuildBootShim,
            self.PlatformPostBuildBootShim,
            self.PlatformCompressFd,
            self.PlatformAppendDtb,
            self.PlatformBuildBootImage
        ]

        for step in steps:
            status = step()
            if status:
                return status

        return 0

    def FlashRomImage (self):
        return 0

if __name__ == "__main__":
    import argparse
    import sys

    from edk2toolext.invocables.edk2_platform_build import Edk2PlatformBuild
    from edk2toolext.invocables.edk2_setup import Edk2PlatformSetup
    from edk2toolext.invocables.edk2_update import Edk2Update

    SCRIPT_PATH = os.path.relpath (__file__)

    parser = argparse.ArgumentParser (add_help=False)

    parse_group = parser.add_mutually_exclusive_group()

    parse_group.add_argument ("--update", "--UPDATE", action='store_true', help="Invokes stuart_update")
    parse_group.add_argument ("--setup",  "--SETUP",  action='store_true', help="Invokes stuart_setup")

    args, remaining = parser.parse_known_args()

    new_args = ["stuart", "-c", SCRIPT_PATH]
    new_args = new_args + remaining

    sys.argv = new_args

    if args.setup:
        Edk2PlatformSetup().Invoke()
    elif args.update:
        Edk2Update().Invoke()
    else:
        Edk2PlatformBuild().Invoke()
