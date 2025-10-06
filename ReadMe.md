# DTB Comparison Toolkit

## Purpose

* I have an unknown RK3399 development board, and its original system is Android.
* I have installed an existing Armbian system on it, which runs but some hardware does not work.
* To make these hardware components work properly, I need to disassemble the original Android DTB file and modify it into a DTB file that can be used for Linux. That is, to customize (or "magic-modify") the DTB file.
* I need some tools to compare DTBs so I can identify what needs to be changed:
  1. Compare the original Android DTB with the modified DTB to clearly see what changes I've already made.
  2. Compare the modified DTB with a DTB from a working Linux system to find out where I might still need to make changes.
  3. Compare the Android DTB from the official source code standard board with a Linux DTB to identify what modifications are needed when converting from Android to Linux.
* The problem with directly comparing DTS files:
  * The structure of DTS files in the source code is very flexible and includes many includes. It's difficult to compare them.
  * Disassembled DTS files have a simple structure, but it's hard to distinguish which data in the parameters are phandles. Moreover, the values of phandles are unstable, leading to many extra differences.

## Approach

* The main principle of this toolset: Convert DTB files into sorted DTS files, and replace all phandles in the DTS files with node paths. This makes the DTS files stable and suitable for comparison.
  * For easier Python analysis of DTS, the DTS will be converted into YAML.
  * To determine which properties in a node contain phandles, the toolset automatically collects phandle type data (e.g., *.type.yaml) from the kernel source code's DTS files.
  * All phandles in the disassembled DTS files will be collected into *.pmap files. Then, using the phandle type data, all phandle values in the parameters will be replaced with node paths. The resulting file is saved as *.p.yaml.

## Usage

* Please read the Makefile file.
* `dump/rk3399-tps781-android.dtb` is the DTB file extracted from the original Android system.
* `dump/rk3399-tvi3315a.dtb.dtb` is the DTB file extracted from the Armbian system that is running but has some hardware issues.
* `mod/rk3399-tps781-linux-wild-salad.dts` is my customized DTS file.