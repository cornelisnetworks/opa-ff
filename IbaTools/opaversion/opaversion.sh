#!/bin/bash
# BEGIN_ICS_COPYRIGHT8 ****************************************
#
# Copyright (c) 2026, Cornelis Networks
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

Usage()
{
	cat <<EOF >&2
Usage: opaversion [-v]
Displays the host software version and the firmware version of each HFI
in the system.

Options:
  -v    Increase verbosity. When specified, the Host Software Version output
        includes a breakdown showing the package version and version_wrapper
        version separately.
EOF
	exit 2
}

VERBOSE=0

while getopts :v param
do
	case $param in
	v)	VERBOSE=$((VERBOSE + 1));;
	?)	Usage;;
	esac
done
shift $((OPTIND -1))

if [ $# -ge 1 ]
then
	Usage
fi

strip_dist_tag()
{
	# Pass 1: dpkg revisions (e.g. "4ubuntu1"), leading delimiter already
	# consumed by split_dpkg_version. Pass 2: RPM-style releases
	# (e.g. "1.el9_6", "1.el9_6.1"). Only ever runs on the release, not
	# the version. The trailing group is anchored to end-of-string so a
	# release like "1.el9rc1" (rc1 glued directly to the dist tag, no
	# separator) is left intact instead of having "rc1" silently eaten
	# as if it were part of the dist tag.
	sed -E -e 's/^([0-9]+)ubuntu[0-9]+.*$/\1/' \
			-e 's/\.(el|fc)[0-9]+([._][0-9]+)*$//'
}

# Joins version and release, running strip_dist_tag only on the release so
# an upstream version like "2.0.0rc1" isn't mistaken for a dist tag.
join_version_release()
{
	local ver rel
	ver=$(echo "$1" | tr '_-' '.')
	rel="$2"
	[ -n "$rel" ] && rel=$(echo "$rel" | tr '_-' '.' | strip_dist_tag)
	if [ -n "$rel" ]
	then
		echo "${ver}.${rel}"
	else
		echo "$ver"
	fi
}

split_dpkg_version()
{
	local ver="${1#*:}"
	if [[ "$ver" == *-* ]]
	then
		join_version_release "${ver%-*}" "${ver##*-}"
	else
		join_version_release "$ver" ""
	fi
}

query_pkg_version()
{
	local pkg="$1"
	local ver_rel ver
	# rpm -q prints "is not installed" to stdout on a miss, so the exit
	# status (not just [ -n "$ver_rel" ]) must gate this.
	if ver_rel=$(rpm -q --queryformat '%{VERSION} %{RELEASE}' "$pkg" 2>/dev/null) \
			&& [ -n "$ver_rel" ]
	then
		join_version_release "${ver_rel%% *}" "${ver_rel#* }"
		return
	fi
	# dpkg-query -W also matches "rc" (removed, config-remains) entries,
	# so status is filtered to "installed" explicitly.
	if ver=$(dpkg-query -W -f='${Version} ${db:Status-Status}' "$pkg" 2>/dev/null) \
			&& [ "${ver##* }" = "installed" ]
	then
		split_dpkg_version "${ver% *}"
	fi
}

PKG_VERSION=""
PKG_LABEL=""

# Metapackage name carries an optional flavor suffix (non_gpu/cuda/amd/etc.)
# chosen at install time, so pattern-match rather than query an exact name.
# RPM uses underscores (<gen>_pkgs_<flavor>_meta); Debian equivalent is built
# by cn5000-Metapackages/cn5000deb.sh as "${PRODUCT}-pkgs-${TYPE}-meta".
# The cn5000, cn6000, and opa100 patterns are tried and the first match wins;
# if a host somehow has more than one installed they are expected to be kept at
# the same version (confirmed in testing), so no ambiguity is flagged.
PKG_NAME_VER=$(rpm -qa --queryformat '%{NAME} %{VERSION} %{RELEASE}\n' 2>/dev/null | \
		awk '/^(cn5000|cn6000|opa100)_pkgs_(.*_)?meta /{print; exit}')
if [ -n "$PKG_NAME_VER" ]
then
	read -r PKG_LABEL pkg_ver pkg_rel <<< "$PKG_NAME_VER"
	PKG_VERSION=$(join_version_release "$pkg_ver" "$pkg_rel")
fi

if [ -z "$PKG_VERSION" ]
then
	# Debian equivalent uses hyphens (cn<gen>-pkgs-<flavor>-meta); status
	# is filtered to "installed" to skip "rc" (removed) residual entries.
	PKG_NAME_VER=$(dpkg-query -W -f='${Package} ${Version} ${db:Status-Status}\n' \
			'cn5000-pkgs-*-meta' 'cn6000-pkgs-*-meta' 'opa100-pkgs-*-meta' \
			'cn5000-pkgs-meta' 'cn6000-pkgs-meta' 'opa100-pkgs-meta' \
			2>/dev/null | awk '$3=="installed"{print $1, $2; exit}')
	if [ -n "$PKG_NAME_VER" ]
	then
		read -r PKG_LABEL pkg_ver <<< "$PKG_NAME_VER"
		PKG_VERSION=$(split_dpkg_version "$pkg_ver")
	fi
fi

# Read the host software version from the installed version_wrapper file.
# /etc/opa/version_wrapper is written by ff_install.sh from the build's
# version file and is packaged in the opa-commands-cn5k6k RPM.
WRAPPER_VERSION=""
if [ -f /etc/opa/version_wrapper ]
then
	WRAPPER_VERSION=$(< /etc/opa/version_wrapper)
fi

if [ -n "$PKG_VERSION" ]
then
	HOST_SW_VERSION="$PKG_VERSION"
elif [ -n "$WRAPPER_VERSION" ]
then
	HOST_SW_VERSION="$WRAPPER_VERSION"
else
	HOST_SW_VERSION="(unknown)"
fi

echo "Host Software Version: $HOST_SW_VERSION"

if [ "$VERBOSE" -gt 0 ]
then
	OPA_FM_VER=$(query_pkg_version "opa-fm")
	OPA_CMD_CN5K_VER=$(query_pkg_version "opa-commands-cn5k6k")
	OPA_CMD_OPA100_VER=$(query_pkg_version "opa-commands-opa100")
	[ -n "$OPA_FM_VER" ] && echo "    opa-fm Version: ${OPA_FM_VER}"
	[ -n "$OPA_CMD_CN5K_VER" ] && echo "    opa-commands-cn5k6k Version: ${OPA_CMD_CN5K_VER}"
	[ -n "$OPA_CMD_OPA100_VER" ] && echo "    opa-commands-opa100 Version: ${OPA_CMD_OPA100_VER}"
	[ -n "$PKG_LABEL" ] && [ -n "$PKG_VERSION" ] && echo "    ${PKG_LABEL} Version: ${PKG_VERSION}"
	[ -n "$WRAPPER_VERSION" ] && echo "    version_wrapper: ${WRAPPER_VERSION}"
fi

# nullglob: loops below produce zero iterations instead of one literal,
# unmatched pattern when no matching files exist (process-wide, both loops).
shopt -s nullglob

running_kver=$(uname -r)
# File listing is independent of which module is being inspected, so query
# it once (RPM, falling back to dpkg) rather than per module in the loop.
# rpm -ql/dpkg-query -L print "is not installed" to stdout on a miss, so the
# exit status (not just [ -n ... ]) must clear ku_pkg_files on failure.
# RPM package name varies by OS/generation (see CommonInstall/comp_delta.pl):
# kmod-opxs-kernel-updates (RHEL9.4+/RHEL10+, SLES16),
# opxs-kernel-updates-kmp-default (SLES15sp7+),
# kmod-ifs-kernel-updates (older RHEL), ifs-kernel-updates-kmp-default
# (older SLES). Try each until one is installed.
ku_pkg_files=""
for ku_pkg_name in kmod-opxs-kernel-updates opxs-kernel-updates-kmp-default \
		kmod-ifs-kernel-updates ifs-kernel-updates-kmp-default
do
	ku_pkg_files=$(rpm -ql "$ku_pkg_name" 2>/dev/null) && \
			[ -n "$ku_pkg_files" ] && break
	ku_pkg_files=""
done
[ -n "$ku_pkg_files" ] || \
	ku_pkg_files=$(dpkg-query -L "ifs-kernel-updates" 2>/dev/null) || \
	ku_pkg_files=""

for mod_path in /sys/module/hfi[0-9]*/; do
	mod=$(basename "$mod_path")
	# Use tr for uppercase conversion; ${var^^} requires bash 4.0+.
	mod_upper=$(echo "$mod" | tr '[:lower:]' '[:upper:]')
	srcver_path="${mod_path}srcversion"
	[ -f "$srcver_path" ] || continue
	active_srcver=$(< "$srcver_path")
	# An empty file is a degraded/partially-loaded module; without this,
	# it would compare as "different" from any non-empty ku_srcver and
	# print a blank-valued "(mismatch)" instead of being skipped.
	[ -n "$active_srcver" ] || continue

	ku_srcver=""
	ku_other_kver=""
	# Only compare srcversion against a module built for the running
	# kernel; a match under another kernel's tree is not applicable to
	# an actual srcversion comparison. But if the package DOES have a
	# build for some other kernel and none for the running one, that is
	# itself worth surfacing: it usually means the host was booted into
	# a kernel other than the one kernel-updates was installed against.
	ku_ko=$(echo "$ku_pkg_files" | grep -F "/lib/modules/${running_kver}/" | \
			grep "/${mod}\.ko$" | head -1)
	if [ -n "$ku_ko" ]
	then
		ku_srcver=$(modinfo "$ku_ko" 2>/dev/null | grep "^srcversion:" | awk '{print $2}')
	else
		ku_ko_other=$(echo "$ku_pkg_files" | grep "/${mod}\.ko$" | head -1)
		[ -n "$ku_ko_other" ] && \
			ku_other_kver=$(echo "$ku_ko_other" | sed -n 's#^/lib/modules/\([^/]*\)/.*#\1#p')
	fi

	mismatch_tag=""
	if [ -n "$ku_srcver" ] && [ "$active_srcver" != "$ku_srcver" ]
	then
		mismatch_tag=" (mismatch)"
	elif [ -n "$ku_other_kver" ]
	then
		mismatch_tag=" (kernel version mismatch)"
	fi

	echo "${mod_upper} Module Srcversion: ${active_srcver}${mismatch_tag}"

	if [ "$VERBOSE" -gt 0 ]
	then
		echo "    Active Srcversion: ${active_srcver}"
		if [ -n "$ku_srcver" ]
		then
			echo "    Kernel Updates Srcversion: ${ku_srcver}"
		elif [ -n "$ku_other_kver" ]
		then
			echo "    Kernel Updates Srcversion: (unavailable - running kernel ${running_kver}, kernel-updates built for ${ku_other_kver})"
		else
			echo "    Kernel Updates Srcversion: (unavailable)"
		fi
	fi
done

for dev_path in /sys/class/infiniband/hfi[0-9]*_[0-9]*/; do
	fw_path="${dev_path}fw_ver"
	[ -f "$fw_path" ] || continue
	dev=$(basename "$dev_path")
	# Use tr for uppercase conversion; ${var^^} requires bash 4.0+.
	dev_upper=$(echo "$dev" | tr '[:lower:]' '[:upper:]')
	fw_ver=$(< "$fw_path")
	[ -n "$fw_ver" ] || fw_ver="(unknown)"
	echo "${dev_upper} FW Version: ${fw_ver}"
done
