#!/bin/bash
# BEGIN_ICS_COPYRIGHT8 ****************************************
#
# Copyright (c) 2015-2020, Intel Corporation
# Copyright (c) 2021-2026, Cornelis Networks
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are met:
#
#     * Redistributions of source code must retain the above copyright notice,
#       this list of conditions and the following disclaimer.
#     * Redistributions in binary form must reproduce the above copyright
#       notice, this list of conditions and the following disclaimer in the
#       documentation and/or other materials provided with the distribution.
#     * Neither the name of Cornelis Networks nor the names of its contributors
#       may be used to endorse or promote products derived from this software
#       without specific prior written permission.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
# AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
# IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
# DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE
# FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
# DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
# SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
# CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
# OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
# OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
#
# END_ICS_COPYRIGHT8   ****************************************

# [ICS VERSION STRING: unknown]

# Usage: opacapture output_file_name
# captures system information for CornelisOPX problem reporting

Usage_full()
{
	echo "Usage: opacapture [-d detail] output_tgz_file" >&2
	echo "              or" >&2
	echo "       opacapture --help" >&2
	echo "   --help - produce full help text" >&2
	echo "   -d detail - level of detail of capture" >&2
	echo "               1-Local 2-Fabric 3-Fabric+FDB 4-Analysis (default=1)" >&2
	echo "This will capture critical system information into a zipped tar file" >&2
	echo "The program will automatically append .tgz to the <output_tgz_file>" >&2
	echo "if it does not already have a .tgz suffix" >&2
	echo "The resulting tar file should be sent to Customer Support along with any" 2>&1
	echo "CornelisOPX problem report regarding this system" >&2
}

Usage()
{
	Usage_full
	exit 2
}

if [ `basename $0` = ics_capture ]
then
	echo "warning: ics_capture is deprecated, use opacapture" >&2
fi

if [ x"$1" = "x--help" ]
then
	Usage_full
	exit 0
fi


if [ -f /usr/lib/opa/tools/ff_funcs ]
then
	. /usr/lib/opa/tools/ff_funcs
	ff_available=y
else
	ff_available=n
fi

if [ $ff_available = "y" ]
then	
	if [ -f $CONFIG_DIR/opa/opafastfabric.conf  ]
	then
		. $CONFIG_DIR/opa/opafastfabric.conf
	fi
	
	. /usr/lib/opa/tools/opafastfabric.conf.def
fi

detail=1

while getopts d: param
do
	case $param in
        d)
                detail="$OPTARG";;
	?)
		Usage;;
	esac
done
shift $((OPTIND -1))

if [ $# != 1 ]
then
	Usage
fi

if [ `id -u` -ne 0 ]
then
	echo "This must be run as user root" >&2
	Usage
fi

if [ x`expr "$1" : '\(/\).*'` != x'/' ]
then
	# relative path
	tar_file=`pwd`/$1
else
	# absolute path
	tar_file=$1
fi

# append .tgz suffix if not already present
if [ x$(expr "$tar_file" : '.*\(\.tgz\)') != x'.tgz' ]
then
	tar_file="$tar_file.tgz"
fi

dir=tmp/capture$$
rm -rf /$dir
mkdir /$dir

# Track all commands that could not be resolved so they appear in the
# tarball's missing_commands file. find_cmd is called in subshells
# (cmd=$(find_cmd ...)), so shell variables cannot propagate back.
# We use temp files instead: missing_cmds_file for all missing commands,
# missing_required_cmds_file for required-only (used for exit code 2).
missing_cmds_file=$(mktemp)
missing_required_cmds_file=$(mktemp)

echo "Capture Info: Detail: $detail; Date: $(date)" >> /$dir/capture_info

echo "Getting software and firmware version information ..."
echo "[ICS VERSION STRING: unknown]" > /$dir/sw_version
uname -a > /$dir/os_version
# Collect installed package information in a cross-distro way.
# On RPM-based systems, keep existing behavior.
# On Debian/Ubuntu (dpkg-based), use dpkg-query with a roughly similar format.
# we use query format so we can get ARCH information
rpm --queryformat '[%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n]' -qa > /$dir/rpms.detailed 2>/dev/null
# get simple version just to be safe
rpm -qa > /$dir/rpms 2>/dev/null
if [ $? -ne 0 ]; then
	echo "RPM Package manager not found; RPM package list unavailable." > /$dir/rpms
	: > /$dir/rpms.detailed
fi

dpkg-query -W -f='${Package}_${Version}_${Architecture}\n' > /$dir/debs.detailed 2>/dev/null
dpkg-query -W -f='${Package}\n' > /$dir/debs 2>/dev/null
if [ $? -ne 0 ]; then
	echo "DPKG Package manager not found; DEB package list unavailable." > /$dir/debs
	: > /$dir/debs.detailed
fi

sha256sum /usr/lib/opa-fm/runtime/sm > /$dir/sha256sums
sha256sum /usr/lib/opa-fm/runtime/fe >> /$dir/sha256sums

echo "Capturing FM binaries and debuginfo if available"
rpm -q opa-fm-debuginfo > /dev/null 2>&1
if [ $? -eq 0 ]; then
    debuginfofiles=$(rpm -ql opa-fm-debuginfo | xargs -I% bash -c "if [ -f % ]; then echo %; fi")
    tar -zcf /$dir/opa-fm-debuginfo.tgz $debuginfofiles > /dev/null 2>&1
    unset debuginfofiles
fi
if dpkg-query -W -f='${Status}\n' "opa-fm-dbgsym" 2>/dev/null | grep -q "install ok installed"; then
    debuginfofiles=$(dpkg-query -L "opa-fm-dbgsym" 2>/dev/null | xargs -I% bash -c 'if [ -f % ]; then echo %; fi')
    tar -zcf /$dir/opa-fm-debuginfo.tgz $debuginfofiles > /dev/null 2>&1
    unset debuginfofiles
fi
tar -zcf /$dir/opa-fm-bins.tgz /usr/lib/opa-fm/runtime/ > /dev/null 2>&1

# find_cmd CMD FALLBACK [OPTIONAL]
# Resolve a command to its full path. First tries PATH via 'command -v',
# then falls back to FALLBACK if that path is executable. Prints the
# resolved path on success and returns 0. On failure, records the command
# in missing_cmds_file (all missing commands) and, for required commands,
# also in missing_required_cmds_file (used for exit code 2) and emits a
# warning to stderr. Optional commands (any non-empty 3rd argument) are
# recorded silently.
find_cmd()
{
	local cmd="$1"
	local fallback="$2"
	local optional="${3:-}"
	local result
	result=$(command -v "$cmd" 2>/dev/null)
	if [ -z "$result" ] && [ -x "$fallback" ]
	then
		result="$fallback"
	fi
	if [ -z "$result" ]
	then
		# Record every missing command for the tarball report.
		echo "$cmd" >> "$missing_cmds_file"
		if [ -z "$optional" ]
		then
			echo "Warning: $cmd command not found; skipping ${cmd} capture." >&2
			# Also track required commands for degraded exit code.
			echo "$cmd" >> "$missing_required_cmds_file"
		fi
		return 1
	fi
	echo "$result"
}

# Resolve find once: resolving it per sdes file would repeatedly record it as missing.
find_path_cmd=$(find_cmd find /usr/bin/find)

# hfi1_sdes_unsafe_reasons SDES_FILE
# Reading the hfi1 debugfs "sdes" file can be unsafe in some driver
# configurations. Print one line per violated safety condition and return 0
# if any condition is violated (copy is potentially unsafe). Print nothing and
# return 1 if the file is safe to copy. Conditions checked:
#   1. /sys/module/hfi1/parameters/num_sdma must be 0
#   2. /sys/class/infiniband/hfi1_N/sdma[0-9]* must contain exactly 16 entries,
#      where hfi1_N is the name of the directory containing the sdes file
# If a condition cannot be verified it is treated as failed, and the output
# line says it could not be verified (and why) rather than that it was broken.
hfi1_sdes_unsafe_reasons()
{
	local sdes_file="$1"
	local unit_name
	local unit
	local num_sdma_file
	local num_sdma
	local sdma_count
	local safe=1

	num_sdma_file=/sys/module/hfi1/parameters/num_sdma
	if [ -r "$num_sdma_file" ]
	then
		num_sdma=$(cat "$num_sdma_file" 2>/dev/null)
		if [ -z "$num_sdma" ]
		then
			echo "Safety restriction 1 could not be verified (treated as failed): ${num_sdma_file} returned no value, expected 0"
			safe=0
		elif [ "$num_sdma" != "0" ]
		then
			echo "Safety restriction 1 broken: ${num_sdma_file} is '${num_sdma}', expected 0"
			safe=0
		fi
	else
		echo "Safety restriction 1 could not be verified (treated as failed): unable to read ${num_sdma_file}, expected value 0"
		safe=0
	fi

	unit_name=$(basename "$(dirname "$sdes_file")")
	unit=$(expr "$unit_name" : 'hfi1_\([0-9][0-9]*\)$')
	if [ -z "$unit" ]
	then
		echo "Safety restriction 2 could not be verified (treated as failed): unable to determine HFI unit number from directory '${unit_name}', cannot check /sys/class/infiniband/hfi1_N/sdma[0-9]* for 16 entries"
		safe=0
	elif [ -z "$find_path_cmd" ]
	then
		echo "Safety restriction 2 could not be verified (treated as failed): find command not available, cannot check /sys/class/infiniband/hfi1_${unit}/sdma[0-9]* for 16 entries"
		safe=0
	else
		sdma_count=$("$find_path_cmd" -H /sys/class/infiniband/hfi1_${unit}/ -maxdepth 1 -name 'sdma[0-9]*' 2>/dev/null | wc -l)
		# Fail closed if sdma_count is empty or non-numeric (e.g. wc failed).
		if ! [ "$sdma_count" -eq 16 ] 2>/dev/null
		then
			echo "Safety restriction 2 broken: /sys/class/infiniband/hfi1_${unit}/sdma[0-9]* reports ${sdma_count} entries, expected 16"
			safe=0
		fi
	fi
	return $safe
}

# copy_hfi1_debugdir SRC_DIR DEST_DIR
# Copy sdes only when hfi1_sdes_unsafe_reasons reports no safety violations;
# otherwise the destination sdes file holds a note explaining why it was skipped.
# If the tree walk fails, a copy_incomplete note is written to DEST_DIR.
copy_hfi1_debugdir()
{
	local src_dir="$1"
	local dest_dir="$2"
	local path
	local rel
	local reasons
	local find_rc

	# Do not fall back to cp -r: it could read sdes without the safety checks.
	if [ -z "$find_path_cmd" ]
	then
		echo "debugfs copy skipped: find command not available, cannot safely copy ${src_dir}" > "${dest_dir}/copy_skipped"
		return 1
	fi

	"$find_path_cmd" "$src_dir" -mindepth 1 2>/dev/null | while IFS= read -r path
	do
		rel="${path#${src_dir}/}"
		if [ -d "$path" ] && [ ! -L "$path" ]
		then
			mkdir -p "${dest_dir}/${rel}"
		elif [ "$(basename "$path")" = "sdes" ]
		then
			mkdir -p "$(dirname "${dest_dir}/${rel}")"
			if reasons=$(hfi1_sdes_unsafe_reasons "$path")
			then
				{
					echo "sdes copy skipped: potentially unsafe to copy ${path}"
					echo "$reasons"
				} > "${dest_dir}/${rel}"
			else
				cp -p "$path" "${dest_dir}/${rel}" 2>/dev/null
			fi
		else
			mkdir -p "$(dirname "${dest_dir}/${rel}")"
			cp -p "$path" "${dest_dir}/${rel}" 2>/dev/null
		fi
	done
	# Script is bash, so PIPESTATUS[0] is find's own exit status.
	find_rc=${PIPESTATUS[0]}
	if [ "$find_rc" -ne 0 ]
	then
		echo "debugfs copy may be incomplete: find exited with status ${find_rc} while walking ${src_dir}" > "${dest_dir}/copy_incomplete"
		return 1
	fi
}

# Finding the PCI devices
# Locate lspci early for use here and later in the PCI device list section.
lspci_cmd=$(find_cmd lspci /usr/sbin/lspci)
if [ -n "$lspci_cmd" ]
then
	for fw in $("$lspci_cmd" -n | grep "8086:24f0")
	do
		# Just get the PCI info for now...
		echo "$fw" >> /$dir/fw_info
	done
fi

opahfirev_cmd=$(find_cmd opahfirev /usr/sbin/opahfirev)
if [ -n "$opahfirev_cmd" ]
then
	"$opahfirev_cmd" > /$dir/opahfirev 2>&1
fi

echo "Capturing Firmware info if available"
hfi1_eprom_cmd=$(find_cmd hfi1_eprom /usr/bin/hfi1_eprom 1)
if [ -n "$hfi1_eprom_cmd" ]
then
	"$hfi1_eprom_cmd" -d all -V > /$dir/uefi_version 2>&1
fi

opatmmtool_cmd=$(find_cmd opatmmtool /usr/sbin/opatmmtool 1)
if [ -n "$opatmmtool_cmd" ]
then
	"$opatmmtool_cmd" 2>/dev/null 1>/dev/null
	tmm=$?
	if [ $tmm -ne 3 ]
	then
		echo "Getting TMM information..."
		"$opatmmtool_cmd" -v status > /$dir/f4status 2>&1
		"$opatmmtool_cmd" -f /$dir/f4otpdump dumpotp 2>&1
	fi
fi

echo "Obtaining OS configuration ..."
# get library config
ldconfig_cmd=$(find_cmd ldconfig /usr/sbin/ldconfig)
if [ -n "$ldconfig_cmd" ]
then
	"$ldconfig_cmd" -p > /$dir/ldconfig
fi
# get current runlevel
who_cmd=$(find_cmd who /usr/bin/who 1)
if [ -n "$who_cmd" ]
then
	"$who_cmd" -r > /$dir/who_r 2>/dev/null	# not available on all OSs
fi
runlevel_cmd=$(find_cmd runlevel /usr/sbin/runlevel 1)
if [ -n "$runlevel_cmd" ]
then
	"$runlevel_cmd" > /$dir/runlevel 2>/dev/null	# not available on all OSs
fi
# get service startup configuration
systemctl_cmd=$(find_cmd systemctl /usr/bin/systemctl 1)
if [ -n "$systemctl_cmd" ]
then
	"$systemctl_cmd" list-unit-files > /$dir/chkconfig.systemd
fi
# chkconfig is SysV-only and absent on pure systemd systems.
chkconfig_cmd=$(find_cmd chkconfig /usr/sbin/chkconfig 1)
if [ -n "$chkconfig_cmd" ]
then
	"$chkconfig_cmd" --list > /$dir/chkconfig 2>/dev/null
fi
ulimit -a > /$dir/ulimit
uptime > /$dir/uptime

echo "Obtaining dmesg logs ..."
dmesg_cmd=$(find_cmd dmesg /usr/bin/dmesg)
if [ -n "$dmesg_cmd" ]
then
	"$dmesg_cmd" -T > /$dir/dmesg
fi

echo "Obtaining present process and module list ..."
lsmod_cmd=$(find_cmd lsmod /usr/sbin/lsmod)
if [ -n "$lsmod_cmd" ]
then
	"$lsmod_cmd" > /$dir/lsmod 2>&1
fi
depmod_cmd=$(find_cmd depmod /usr/sbin/depmod)
if [ -n "$depmod_cmd" ]
then
	"$depmod_cmd" -a 2>&1
fi
cp -p /lib/modules/`uname -r`/modules.dep /$dir/modules.dep
ps -welf > /$dir/ps 2>&1

echo "Obtaining module info for hfi1 ..."
modinfo_cmd=$(find_cmd modinfo /usr/sbin/modinfo)
if [ -n "$modinfo_cmd" ]
then
	"$modinfo_cmd" hfi1 > /$dir/modinfo_hfi1 2>&1
fi

echo "Obtaining PCI device list ..."
if [ -n "$lspci_cmd" ]
then
	"$lspci_cmd" -vvv -xxxx > /$dir/lspci 2>&1
fi
# If anything does not exist, send error to /dev/null. Items that do
# exist will be captured.
ls -l /dev/ipath* /dev/hfi* /dev/infiniband > /$dir/lsdev 2>/dev/null

echo "Obtaining processor information ..."
cpucount=$(grep -c processor /proc/cpuinfo)
cpupower_cmd=$(find_cmd cpupower /usr/bin/cpupower)
if [ -n "$cpupower_cmd" ]
then
	"$cpupower_cmd" -c 0-$((cpucount - 1)) frequency-info > /$dir/cpu-frequency-info 2>&1
fi
grep . /sys/devices/system/cpu/cpu*/cpufreq/scaling* > /$dir/cpu-scaling-info 2>&1
grep . /sys/devices/system/cpu/intel_pstate/* > /$dir/cpu-intel_pstate 2>&1
unset cpucount

lscpu_cmd=$(find_cmd lscpu /usr/bin/lscpu)
if [ -n "$lscpu_cmd" ]
then
	"$lscpu_cmd" > /$dir/lscpu 2>&1
	"$lscpu_cmd" --extended=CPU,CORE,SOCKET,NODE,BOOK,DRAWER,CACHE,POLARIZATION,ADDRESS,CONFIGURED > /$dir/lscpu-extended 2>&1
fi

echo "Obtaining tuned profile information ..."
# tuned-adm is optional: not installed on all distros/minimal images.
tuned_adm_cmd=$(find_cmd tuned-adm /usr/sbin/tuned-adm 1)
if [ -n "$tuned_adm_cmd" ]
then
	"$tuned_adm_cmd" list > /$dir/tuned-adm-list 2>&1
fi

echo "Obtaining environment variables ..."
env > /$dir/env 2>&1

echo "Obtaining network interfaces ..."
ip_cmd=$(find_cmd ip /usr/sbin/ip)
ifconfig_cmd=$(find_cmd ifconfig /usr/sbin/ifconfig 1)
if [ -n "$ifconfig_cmd" ]
then
	"$ifconfig_cmd" > /$dir/ifconfig 2>&1
fi
if [ -n "$ip_cmd" ]
then
	"$ip_cmd" addr show > /$dir/ip_addr 2>&1
fi

echo "Obtaining DMI information ..."
dmidecode_cmd=$(find_cmd dmidecode /usr/sbin/dmidecode)
if [ -n "$dmidecode_cmd" ]
then
	"$dmidecode_cmd" > /$dir/dmidecode 2>&1
fi

echo "Obtaining Shared Memory information ..."
sysctl_cmd=$(find_cmd sysctl /usr/sbin/sysctl)
if [ -n "$sysctl_cmd" ]
then
	"$sysctl_cmd" -a > /$dir/sysctl 2>&1
	"$sysctl_cmd" -a 2>/dev/null | grep kernel.shm > /$dir/shm 2>&1
fi
ls -d /dev/shm >> /$dir/shm 2>&1
ls -lR /dev/shm >> /$dir/shm 2>&1

echo "Obtaining OmniPath information ..."

# concise port statistics
opainfo_cmd=$(find_cmd opainfo /usr/sbin/opainfo)
if [ -n "$opainfo_cmd" ]
then
	"$opainfo_cmd" > /$dir/opainfo 2>&1
	"$opainfo_cmd" -o stats > /$dir/opainfo-stats 2>&1
	"$opainfo_cmd" -o info > /$dir/opainfo-info 2>&1
fi

opaversion_cmd=$(find_cmd opaversion /usr/sbin/opaversion 1)
if [ -n "$opaversion_cmd" ]
then
	"$opaversion_cmd" > /$dir/opaversion 2>&1
fi

echo "Obtaining MPI configuration ..."
mpi_selector_cmd=$(find_cmd mpi-selector /usr/bin/mpi-selector 1)
if [ -n "$mpi_selector_cmd" ]
then
	"$mpi_selector_cmd" --list > /$dir/mpi-selector-list
	"$mpi_selector_cmd" --system --query > /$dir/mpi-selector-system
	"$mpi_selector_cmd" --user --query > /$dir/mpi-selector-user
fi

mkdir /$dir/proc
echo "Copying configuration and statistics for OPA drivers from /proc ..."
for proc_file in cmdline cpuinfo ksyms meminfo mtrr modules net/arp net/dev net/dev_mcast net/route net/rt_cache net/vlan pci interrupts devices filesystems iomem ioports slabinfo version uptime scsi iba driver/ics_dsc driver/ipoib driver/sdp driver/rds irq acpi/processor
do
	if [ -e /proc/$proc_file ]
	then
		cp -p -r /proc/$proc_file /$dir/proc
	fi
done
for proc_file in `ps -eo pid`
do
	if [ -e /proc/$proc_file/stack ]
	then
		mkdir -p /$dir/proc/$proc_file
		cp -p -r /proc/$proc_file/stack /$dir/proc/$proc_file
	fi
done

echo "Obtaining additional CPU info..."
if [ -n "$cpupower_cmd" ]
then
	"$cpupower_cmd" frequency-info > /$dir/cpupower-freq-info
fi

# Check if HFI driver debug data dir) is present; log only if present
HFI_DEBUGDIR="/sys/kernel/debug/hfi1"
if [ -d ${HFI_DEBUGDIR} ]
then
	#hfi1stats requires the existence of ${HFI_DEBUGDIR}
	echo "Obtaining HFI statistics ..."
	hfi1stats_cmd=$(find_cmd hfi1stats /usr/bin/hfi1stats)
	if [ -n "$hfi1stats_cmd" ]
	then
		"$hfi1stats_cmd" > /$dir/hfi1stats 2>&1
	fi

	mkdir -p /${dir}${HFI_DEBUGDIR}
	echo "Copying kernel debug information from ${HFI_DEBUGDIR}..."
	copy_hfi1_debugdir "${HFI_DEBUGDIR}" "/${dir}${HFI_DEBUGDIR}"
fi

# Check if IPOIB debug data dir is present; log if present
IPOIB_DEBUGDIR="/sys/kernel/debug/ipoib"
if [ -d ${IPOIB_DEBUGDIR} ]
then
	echo "Obtaining IPOIB debug information from ${IPOIB_DEBUGDIR}..."
	mkdir -p /${dir}${IPOIB_DEBUGDIR}
	echo "Copying IPOIB debug information from ${IPOIB_DEBUGDIR}..."
	cp -r ${IPOIB_DEBUGDIR}/* /${dir}/${IPOIB_DEBUGDIR} 2>/dev/null
fi

# Check if side channel security issue mitigation information files are
# present; log if present
SIDE_CHANNEL_MITIGATION_INFO="/sys/devices/system/cpu/vulnerabilities"
if [ -d ${SIDE_CHANNEL_MITIGATION_INFO} ]
then
	echo "Obtaining side channel security issue mitigation information from ${SIDE_CHANNEL_MITIGATION_INFO}"
	mkdir -p /${dir}${SIDE_CHANNEL_MITIGATION_INFO}
	echo "Copying side channel security issue mitigation information from ${SIDE_CHANNEL_MITIGATION_INFO}..."
	cp -r ${SIDE_CHANNEL_MITIGATION_INFO}/* /${dir}${SIDE_CHANNEL_MITIGATION_INFO} 2>/dev/null
fi

# Check if side channel security issue mitigation kernel configuration files are
# present; log if present
KERNEL_CONFIG_LOC=/sys/kernel/debug/x86
SIDE_CHANNEL_MITIGATION_KERNEL_CONFIG_FILES="ibpb_enabled ibrs_enabled pti_enabled retp_enabled"
for fname in ${SIDE_CHANNEL_MITIGATION_KERNEL_CONFIG_FILES}
do
	if [ -e ${KERNEL_CONFIG_LOC}/${fname} ]
	then
		echo "Obtaining kernel configuration file ${KERNEL_CONFIG_LOC}/${fname}"
		if [ ! -d /${dir}${KERNEL_CONFIG_LOC} ]
		then
			mkdir -p /${dir}${KERNEL_CONFIG_LOC}
		fi
		echo "Copying kernel configuration file ${KERNEL_CONFIG_LOC}/${fname}..."
		cp ${KERNEL_CONFIG_LOC}/${fname} /${dir}${KERNEL_CONFIG_LOC} 2>/dev/null
	fi
done

mkdir -p /$dir/sys/class
if [ -e /sys/class/infiniband ]
then
	echo "Copying configuration and statistics for ib_ drivers from /sys ..."
	cp -p -r /sys/class/*infiniband* /$dir/sys/class 2>/dev/null
	mkdir -p /$dir/sys/class/infiniband
	hfidiags_cmd=$(find_cmd hfidiags /usr/sbin/hfidiags 1)
	for f in /sys/class/infiniband/*
	do
		if [ -h $f ]
		then
			rm -f /$dir/$f
			cp -p -r $f/ /$dir/sys/class/infiniband/ 2>/dev/null
			if [ -h $f/device ]
			then
				dev=`basename $f`
				unit=`expr $dev : 'hfi1_\(.*\)'`
				if [ ! -z "$unit" ]
				then
					if [ -n "$hfidiags_cmd" ]
					then
						echo "   Getting statedump for $dev ..."
						echo -e "unit $unit\nstate save hw /$dir/opa${dev}.dump"|"$hfidiags_cmd" -s - > /$dir/opa${dev}.dump.res 2>&1
					fi
				fi
			#	rm -f /$dir/$f/device
			#	mkdir -p /$dir/sys/class/infiniband/$dev/ 2>/dev/null
			#	cp -p -r $f/device/ /$dir/sys/class/infiniband/$dev/ 2>/dev/null
			fi
		fi
	done
fi

if [ -e /sys/class/scsi_host ]
then
	cp -p -r /sys/class/scsi_host /$dir/sys/class 2>/dev/null
fi
if [ -e /sys/class/scsi_device ]
then
	cp -p -r /sys/class/scsi_device /$dir/sys/class 2>/dev/null
fi

if [ -e /sys/class/net/ ]
then
	echo "Copying interface information for ipoib"
	mkdir -p /$dir/sys/class/net
	cp -r /sys/class/net/ /$dir/sys/class 2>/dev/null
	for f in /sys/class/net/*
	do
		if [ -h $f ]
		then
			rm -f /$dir/$f
			cp -r $f/ /$dir/sys/class/net/ 2>/dev/null
			if [ -h $f/device ]
			then
				iface=`basename $f`
				rm -f /$dir/$f/device
				mkdir -p /$dir/sys/class/net/$iface/ 2>/dev/null
				cp -r $f/device/ /$dir/sys/class/net/$iface/ 2>/dev/null
			fi
		fi
	done
fi

if [ -e /sys/module ]
then
	echo "Copying configuration and statistics for OPA from /sys/module ..."
	cp -p -r /sys/module /$dir/sys 2>/dev/null 
fi

# Resolved via PATH first, absolute path as fallback (see find_cmd above).
# This is intentional: PATH-first is preferred so locally installed/updated
# tooling takes precedence over the packaged default location.
fm_capture_cmd=$(find_cmd fm_capture /usr/lib/opa-fm/bin/fm_capture 1)
if [ -n "$fm_capture_cmd" ]
then
	echo "Gathering Host FM Information ..."
	(cd /$dir; "$fm_capture_cmd")
fi

# Resolved via PATH first, absolute path as fallback (see find_cmd above).
# This is intentional: PATH-first is preferred so locally installed/updated
# tooling takes precedence over the packaged default location.
opa_osd_dump_cmd=$(find_cmd opa_osd_dump /usr/bin/opa_osd_dump 1)
if [ -n "$opa_osd_dump_cmd" ]
then
	echo "Gathering Distributed SA data..."
	"$opa_osd_dump_cmd" > /$dir/opa_osd_dump 2>&1
fi

if [ $detail -ge 2 ]
then
    mkdir -p /$dir/fabric
    cd /$dir/fabric/
    if [ "$ff_available" = y ]
    then
        check_ports_args opacapture
    else
        PORTS='0:0'
        if [ $detail -ge 3 ]
        then
            echo "Warning: opacapture detail=$detail but FastFabric not available"
        fi
    fi

    if [ $detail -ge 3 -a "$ff_available" = y ]
    then
        echo "Gathering Fabric-Level Information with FDBs ..."
    else
        echo "Gathering Fabric-Level Information ..."
    fi

    # Resolve these commands once, not once per port, to avoid duplicate
    # missing_commands entries and duplicate warnings on multi-port hosts.
    # opasaquery and opafabricinfo are always invoked below regardless of
    # ff_available, so they stay required in all cases.
    opasaquery_cmd=$(find_cmd opasaquery /usr/sbin/opasaquery)
    opafabricinfo_cmd=$(find_cmd opafabricinfo /usr/sbin/opafabricinfo)
    # opasmaquery and opareport are only invoked below when ff_available=y,
    # but are still resolved as required here. Current RPM layouts always
    # provide ff_funcs/FastFabric, so ff_available=n is only a defensive
    # fallback (e.g. an unexpected/older install), not an expected skip
    # path; a missing binary should still be flagged either way.
    opasmaquery_cmd=$(find_cmd opasmaquery /usr/sbin/opasmaquery)
    opareport_cmd=$(find_cmd opareport /usr/sbin/opareport)
    # opashowmc is only invoked when detail>2 (see below); mark it optional
    # so a missing binary never forces a degraded-capture exit code.
    opashowmc_cmd=$(find_cmd opashowmc /usr/sbin/opashowmc 1)

    for hfi_port in $PORTS
    do
        hfi=$(expr $hfi_port : '\([0-9]*\):[0-9]*')
        port=$(expr $hfi_port : '[0-9]*:\([0-9]*\)')
        if [ "$hfi" = "" -o "$port" = "" ]
        then
            echo "opacapture: Error: Invalid port specification: $hfi_port" >&2
            continue
		fi
		## fixup name so winzip won't complain
		hfi_port_dir=${hfi}_${port}

        # make hfi_port directory
        mkdir $hfi_port_dir

        # opasaquery doesn't require FF available
        if [ -n "$opasaquery_cmd" ]
        then
            "$opasaquery_cmd" -h $hfi -p $port -o node > $hfi_port_dir/nodes 2>&1
        fi
        if [ -n "$opafabricinfo_cmd" ]
        then
            "$opafabricinfo_cmd" -p $hfi_port > $hfi_port_dir/opafabricinfo 2>&1
        fi

        if [ "$ff_available" = y ]
        then
            router_opt=""

            if [ $port -eq 0 ]
            then
                 port_opt="-h $hfi"
            else
                 port_opt="-h $hfi -p $port"
            fi

            # determine if port is management enabled
            if [ -n "$opasmaquery_cmd" ]
            then
                "$opasmaquery_cmd" $port_opt -o pkey 2>/dev/null|grep -q 0xffff
                mgmt_disabled=$?
            else
                mgmt_disabled=1
            fi

            # add router table information to snapshot report
            if [ $detail -gt 2 ]
            then
                router_opt="-r"
            fi

            if [ $mgmt_disabled -eq 0 ] && [ -n "$opareport_cmd" ]
            then
                "$opareport_cmd" $port_opt -o snapshot -s -V $router_opt > $hfi_port_dir/snapshot.xml 2> $hfi_port_dir/snapshot.xml.err
                "$opareport_cmd" $port_opt -o snapshot -m -M -s -V $router_opt > $hfi_port_dir/snapshot_direct.xml 2> $hfi_port_dir/snapshot_direct.xml.err
                "$opareport_cmd" -o links -X $hfi_port_dir/snapshot.xml > $hfi_port_dir/fabric_links 2>&1
                "$opareport_cmd" -o comps -X $hfi_port_dir/snapshot.xml > $hfi_port_dir/fabric_comps 2>&1
                "$opareport_cmd" -o errors -X $hfi_port_dir/snapshot.xml > $hfi_port_dir/fabric_errors 2>&1
                "$opareport_cmd" -o extlinks -X $hfi_port_dir/snapshot.xml > $hfi_port_dir/fabric_extlinks 2>&1
                "$opareport_cmd" -o slowlinks -X $hfi_port_dir/snapshot.xml > $hfi_port_dir/fabric_slowlinks 2>&1
                "$opareport_cmd" -o vfmember -V -d 4  > $hfi_port_dir/fabric_vfmember 2>&1
            fi

            if [ $detail -gt 2 ]
            then
                echo "Gathering Multicast Membership ..."
                if [ -n "$opashowmc_cmd" ]
                then
                    "$opashowmc_cmd" -p $hfi:$port > $hfi_port_dir/fabric_showmc 2>&1
                fi
                # create cable health report directory and generate report
                if [ $ff_available = "y" ] && [ -e "${FF_CABLE_HEALTH_REPORT_DIR}" ] && [ -n "$opareport_cmd" ]
                then
                    echo "Gathering Cable Health Report ..."
                    FF_CABLE_HEALTH_REPORT_DIR_WITH_HFI_PORT="${FF_CABLE_HEALTH_REPORT_DIR}/${hfi_port_dir}/"
                    mkdir -p ${FF_CABLE_HEALTH_REPORT_DIR_WITH_HFI_PORT}
                    "$opareport_cmd" -h $hfi -p $port -o cablehealth 2>/dev/null>${FF_CABLE_HEALTH_REPORT_DIR_WITH_HFI_PORT}/cablehealth$(date "+%Y%m%d%H%M%S").csv
                fi
            fi
        fi
    done
fi

if [ $ff_available = "y" ] && [ -e "${FF_CABLE_HEALTH_REPORT_DIR}" ]
then
        echo "Copying all Cable Health Reports"
        cp -p -r ${FF_CABLE_HEALTH_REPORT_DIR} /$dir/ 2>/dev/null
fi

cd /
#white spaces are not allowed in file names or links we are capturing
files="$dir"
for f in var/log/opa* var/log/ics_* var/log/messages* var/log/ksyms.* var/log/boot* etc/*release* etc/sysconfig/ipoib.cfg* etc/opa etc/modules.conf* etc/modprobe.conf* etc/sysconfig/network-scripts/ifcfg* etc/NetworkManager/system-connections/* etc/dapl/ibhosts etc/hosts etc/sysconfig/boot etc/sysconfig/firstboot etc/dat.conf etc/sysconfig/network/ifcfg* etc/infiniband etc/sysconfig/*config etc/security etc/opa-fm/opafm.xml etc/sysconfig/iview_fm.config var/log/fm* var/log/sm* var/log/bm* var/log/pm* var/log/fe* var/log/opensm* var/log/ipath* etc/rc.d/rc.local etc/modprobe.d boot/grub/menu.lst boot/grub/grub.conf boot/grub2/grub.cfg boot/grub2/grubenv boot/grub2/device.map etc/grub*.conf etc/udev* etc/opensm etc/sysconfig/opensm etc/rdma/* etc/modprobe.d/* etc/dracut.conf.d/* etc/nsswitch.conf etc/sysconfig/irqbalance
do
	#handle symlinks
	if [ -L "$f" ]
	then
		target="$f"
		#track files already added to avoid loops on a per symlink basis
		#use associative array for O(1) exact-key lookup, avoiding regex
		#misinterpretation of paths containing '.', '*', '[', etc.
		declare -A seen=()
		filesToAdd=()
		curind=0
		#follow symlinks if part of chain
		while [[ -L "$target" ]] && [[ -z "${seen[$target]}" ]]
		do
			seen["$target"]=1
			filesToAdd[$curind]="$target"
			curind=$((curind + 1))
			next=$(readlink -- "$target") || break
			#if link is absolute path, use it
			#else get the absolute path based on current target location
			if [[ "$next" = /* ]]
			then
				target="$next"
			else
				target=$(dirname -- "$target")/"$next"
				resolved_dir=$(cd -- "$(dirname -- "$target")" 2>/dev/null && pwd) || break
				target="$resolved_dir/$(basename -- "$target")"
				cd /
			fi
			#remove leading /
			target=${target##/}
		done
		if [ -e "$target" ]
		then
			filesToAdd[$curind]="$target"
		fi
		files="$files ${filesToAdd[*]}"
		unset filesToAdd seen
	elif [ -e "$f" ]
	then
		files="$files $f"
	fi
done
# Resolved via PATH first, absolute path as fallback (see find_cmd above).
# This is intentional: PATH-first is preferred so locally installed/updated
# tooling takes precedence over the packaged default location.
opaxmlextract_cmd=$(find_cmd opaxmlextract /usr/bin/opaxmlextract 1)
if [ -n "$opaxmlextract_cmd" ]
then
	for f in $("$opaxmlextract_cmd" -H -e LogFile < /etc/opa-fm/opafm.xml 2>/dev/null)
	do
		case "$f" in
		/var/log/fm*|/var/log/sm*|/var/log/bm*|/var/log/pm*|/var/log/fe*)
			>/dev/null;;
		*)
			if [ -e "$f" ]
			then
				files="$files $(echo $f|sed -e 's|^/||')"
			fi;;
		esac
	done
fi

for f in usr/local/src/mpi_apps/core* usr/src/opa/mpi_apps/core* usr/src/opa/shmem_apps/core*
do
	if [ -e "$f" ]
	then
		files="$files $f"
	fi
done
if [ "$ff_available" = y -a -d "$FF_MPI_APPS_DIR" ]
then
	apps_dir=$(echo $FF_MPI_APPS_DIR|sed -e 's|^/||')	# drop leading /
	for f in $apps_dir/core*
	do
		if [ -e "$f" ]
		then
			files="$files $f"
		fi
	done
fi

if [ $detail -ge 4 -a "$ff_available" = y ]
then
	# Resolve analysis tool availability up front so missing commands are
	# always recorded in missing_cmds_file, even when $FF_ANALYSIS_DIR/latest
	# already exists and we just copy prior results below instead of
	# re-running the analysis. opafabricanalysis_cmd/opahostsmanalysis_cmd/
	# opachassisanalysis_cmd are only resolved as a fallback, when
	# opaallanalysis_cmd is unavailable (see below).
	#
	# NOTE: opaallanalysis/opafabricanalysis/opahostsmanalysis/
	# opachassisanalysis are referenced together as a set in four places in
	# this block: this resolution, the all-missing check below, the rm -f
	# cleanup list, and the execution dispatch. Keep all four in sync if a
	# tool is added, renamed, or removed here.
	opaallanalysis_cmd=$(find_cmd opaallanalysis /usr/sbin/opaallanalysis 1)
	if [ -z "$opaallanalysis_cmd" ]
	then
		opafabricanalysis_cmd=$(find_cmd opafabricanalysis /usr/sbin/opafabricanalysis 1)
		opahostsmanalysis_cmd=$(find_cmd opahostsmanalysis /usr/sbin/opahostsmanalysis 1)
		opachassisanalysis_cmd=$(find_cmd opachassisanalysis /usr/sbin/opachassisanalysis 1)
	fi
	if [ ! -d $FF_ANALYSIS_DIR/latest ]
	then
		if [ -z "$opaallanalysis_cmd" ] && [ -z "$opafabricanalysis_cmd" ] && \
		   [ -z "$opahostsmanalysis_cmd" ] && [ -z "$opachassisanalysis_cmd" ]
		then
			# None of opaallanalysis or its split replacements are available,
			# and there is no prior $FF_ANALYSIS_DIR/latest to fall back to
			# copying. A new analysis is required but cannot be performed, so
			# treat this as a required-command failure (forces exit code 2)
			# rather than silently producing a capture with no fabric
			# analysis at all. If $FF_ANALYSIS_DIR/latest already exists
			# (see below), the cached results are copied instead and this
			# check is skipped -- missing tools are still recorded in
			# missing_cmds_file via find_cmd above, just not escalated to
			# missing_required_cmds_file.
			echo "Warning: no fabric analysis command (opaallanalysis, opafabricanalysis, opahostsmanalysis, opachassisanalysis) found; a new fabric analysis cannot be performed at detail=$detail." >&2
			echo "opaallanalysis" >> "$missing_required_cmds_file"
			echo "opafabricanalysis" >> "$missing_required_cmds_file"
			echo "opahostsmanalysis" >> "$missing_required_cmds_file"
			echo "opachassisanalysis" >> "$missing_required_cmds_file"
		fi
		mkdir -p $FF_ANALYSIS_DIR
		baseline_opt=""
		if [ ! -d $FF_ANALYSIS_DIR/baseline ]
		then
			echo "Performing Fabric Analysis Baseline ..."
			baseline_opt="-b"
		else
			echo "Performing Fabric Analysis ..."
		fi
		# Remove all possible prior analysis output files up front, regardless
		# of which tool(s) resolve below.  This prevents a stale result from an
		# earlier capture (e.g. opaallanalysis) from lingering in the tarball
		# when this capture falls back to the split tools instead (or vice
		# versa).
		rm -f $FF_ANALYSIS_DIR/opaallanalysis $FF_ANALYSIS_DIR/opafabricanalysis \
			$FF_ANALYSIS_DIR/opahostsmanalysis $FF_ANALYSIS_DIR/opachassisanalysis
		if [ -n "$opaallanalysis_cmd" ]
		then
			"$opaallanalysis_cmd" $baseline_opt > $FF_ANALYSIS_DIR/opaallanalysis 2>&1
		else
			if [ -n "$opafabricanalysis_cmd" ]
			then
				"$opafabricanalysis_cmd" $baseline_opt > $FF_ANALYSIS_DIR/opafabricanalysis 2>&1
			fi
			if [ -n "$opahostsmanalysis_cmd" ]
			then
				"$opahostsmanalysis_cmd" $baseline_opt > $FF_ANALYSIS_DIR/opahostsmanalysis 2>&1
			fi
			if [ -n "$opachassisanalysis_cmd" ]
			then
				"$opachassisanalysis_cmd" $baseline_opt > $FF_ANALYSIS_DIR/opachassisanalysis 2>&1
			fi
		fi
	else
		echo "Copying Fabric Analysis ..."
	fi
	files="$files $(echo $FF_ANALYSIS_DIR|sed -e 's|^/||')"
fi

# If any commands were missing (required or optional), write them to the
# tarball so support engineers can see what was skipped.  Required
# missing commands also trigger a degraded exit code (2).
missing_required=0
if [ -s "$missing_cmds_file" ]
then
	cp "$missing_cmds_file" /$dir/missing_commands
	files="$files $dir/missing_commands"
fi
if [ -s "$missing_required_cmds_file" ]
then
	missing_required=1
	echo "Warning: capture incomplete — the following commands were not found:" >&2
	cat "$missing_required_cmds_file" >&2
fi
rm -f "$missing_cmds_file" "$missing_required_cmds_file"

echo "Creating tar file $tar_file ..."
tar --format=gnu -czf $tar_file -- $files
retval=$?
rm -rf /$dir

if [ $retval -ne 0 ]
then
	echo "tar encountered an issue while generating the tarball. Please verify the tarball was created successfully, files that have changed are acceptable." >&2
fi

# Use exit code 2 to indicate a degraded capture (required commands missing),
# provided tar itself succeeded.
if [ $retval -eq 0 ] && [ $missing_required -eq 1 ]
then
	retval=2
fi

echo "Done."
echo
echo "Please include $tar_file with any problem reports to Customer Support"

exit $retval
