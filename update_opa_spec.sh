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

#[ICS VERSION STRING: unknown]

id=$(./get_id_and_versionid.sh | cut -f1 -d' ')
versionid=$(./get_id_and_versionid.sh | cut -f2 -d' ')

from=$1
to=$2

if [ "$from" = "" -o "$to" = "" ]
then
	echo "Usage: update_opa-ff_spec.sh spec-in-file spec-file"
	exit 1
fi

if [ "$from" != "$to" ]
then
	cp $from $to
fi

sed -i "s/__RPM_FS/OPA_FEATURE_SET=opa12/g" $to


source ./OpenIb_Host/ff_filegroups.sh

sed -i "/__RPM_OPASNAPCONFIG1/d" $to
sed -i "/__RPM_OPASNAPCONFIG2/d" $to

if [ "$id" = "rhel" -o "$id" = "centos" -o "$id" = "rocky" ]
then
	GE_7_4=$(echo "$versionid >= 7.4" | bc)
	GE_7_5=$(echo "$versionid >= 7.5" | bc)

	# __RPM_REQ_BASIC -
	sed -i "s/__RPM_REQ_BASIC1/expect%{?_isa}, tcl%{?_isa}, openssl%{?_isa}, expat%{?_isa}, libibumad%{?_isa}, libibverbs%{?_isa}/g" $to
	sed -i "/__RPM_REQ_BASIC2/d" $to

	# __RPM_REQ_OPAMGT_DEV - different for RHEL7.4 and greater
	if [ $GE_7_4 = 1 ]
	then
		sed -i "s/__RPM_REQ_OPAMGT_DEV/rdma-core-devel, openssl-devel, opa-libopamgt,/g" $to
	else
		sed -i "s/__RPM_REQ_OPAMGT_DEV/libibumad-devel, libibverbs-devel, openssl-devel, opa-libopamgt/g" $to
	fi

	# __RPM_BLDREQ - different for RHEL 7.5, RHEL7.4, or earlier
	if [ $GE_7_4 = 1 ]
	then
		sed -i "s/__RPM_BLDREQ1/expat-devel, gcc-c++, openssl-devel, ncurses-devel, tcl-devel, zlib-devel, rdma-core-devel, ibacm-devel/g" $to
	else
		sed -i "s/__RPM_BLDREQ1/expat-devel, gcc-c++, openssl-devel, ncurses-devel, tcl-devel, zlib-devel, libibumad-devel, libibverbs-devel, ibacm-devel/g" $to
	fi
	sed -i "/__RPM_BLDREQ2/d" $to

	# __RPM_REQ_ADDR_RES,__RPM_REQ_OPAMGT and __RPM_DEBUG same for all RHEL versions
	sed -i "s/__RPM_REQ_OPAMGT/libibumad%{?_isa}, libibverbs%{?_isa}, openssl%{?_isa}/g" $to
	sed -i "s/__RPM_REQ_ADDR_RES/opa-commands-cn5k6k ibacm/g" $to
	sed -i "/__RPM_DEBUG_PKG/,+1d" $to

	#Setup Epoch tags for RHEL rpms
	sed -i "s/__RPM_EPOCH_BASIC/Epoch: 1/g" $to
	sed -i "s/__RPM_EPOCH_FF/Epoch: 1/g" $to
	sed -i "s/__RPM_EPOCH_ADDR_RES/Epoch: 1/g" $to
	sed -i "s/__RPM_EPOCH_LIBOPAMGT/Epoch: 1/g" $to


elif [ "$id" = "sles" ]
then
	GE_11_1=$(echo "$versionid >= 11.1" | bc)
	GE_12_2=$(echo "$versionid >= 12.2" | bc)
	GE_12_3=$(echo "$versionid >= 12.3" | bc)
	GE_16_0=$(echo "$versionid >= 16.0" | bc)

	# __RPM_DEBUG_PKG - needed for SLES 11.1 and greater
	# For SLES 16.0+, RPM 4.20.1 automatically generates debuginfo packages
	if [ $GE_16_0 = 1 ]
	then
		sed -i "/__RPM_DEBUG_PKG/,+1d" $to
	elif [ $GE_11_1 = 1 ]
	then
		sed -i "s/__RPM_DEBUG_PKG/%debug_package/g" $to
	else
		sed -i "/__RPM_DEBUG_PKG/,+1d" $to
	fi

	# __RPM_REQ_BASIC, __RPM_BLDREQ, and __RPM_REQ_OPAMGT_DEV different for SLES 12.3 and greater
	if [ $GE_12_3 = 1 ]
	then
		sed -i "s/__RPM_REQ_BASIC1/libexpat1, libibmad5, libibumad3, libibverbs1, openssl, expect, tcl/g" $to
		sed -i "s/__RPM_BLDREQ1/libexpat-devel, gcc-c++, libopenssl-devel, ncurses-devel, tcl-devel, zlib-devel, rdma-core-devel, ibacm-devel/g" $to
		sed -i "s/__RPM_REQ_OPAMGT_DEV/rdma-core-devel, libopenssl-devel, opa-libopamgt/g" $to
	else
		sed -i "s/__RPM_REQ_BASIC1/libexpat1, libibmad5, libibumad3, libibverbs1, openssl, expect, tcl/g" $to
		sed -i "s/__RPM_BLDREQ1/libexpat-devel, gcc-c++, libopenssl-devel, ncurses-devel, tcl-devel, zlib-devel, libibumad-devel, libibverbs-devel, ibacm-devel/g" $to
		sed -i "s/__RPM_REQ_OPAMGT_DEV/libibumad-devel, libibverbs-devel, libopenssl-devel, opa-libopamgt/g" $to
	fi

	# __RPM_REQ_ADDR_RES same for all SLES versions
	sed -i "s/__RPM_REQ_ADDR_RES/opa-commands-cn5k6k, ibacm/g" $to
	# __RPM_REQ_OPAMGT same for all SLES versions
	sed -i "s/__RPM_REQ_OPAMGT/libibumad3, libibverbs1, openssl/g" $to
	sed -i "/__RPM_REQ_BASIC2/d" $to
	sed -i "/__RPM_BLDREQ2/d" $to

	#Cleanup EPOCH macros from sles spec.
	#Note that SUSE discourages and does not use epochs
	sed -i "/__RPM_EPOCH_*/d" $to
elif [ "$id" = "fedora" ]
then
	# __RPM_REQ_BASIC -
	sed -i "s/__RPM_REQ_BASIC1/expect%{?_isa}, tcl%{?_isa}, openssl%{?_isa}, expat%{?_isa}, libibumad%{?_isa}, libibverbs%{?_isa}/g" $to
	sed -i "/__RPM_REQ_BASIC2/d" $to

	# __RPM_REQ_OPAMGT_DEV - different for RHEL7.4 and greater
	sed -i "s/__RPM_REQ_OPAMGT_DEV/rdma-core-devel, openssl-devel, opa-libopamgt,/g" $to

	# __RPM_BLDREQ - different for RHEL 7.5, RHEL7.4, or earlier
	sed -i "s/__RPM_BLDREQ1/expat-devel, gcc-c++, openssl-devel, ncurses-devel, tcl-devel, zlib-devel, rdma-core-devel, ibacm-devel/g" $to
	sed -i "/__RPM_BLDREQ2/d" $to

	# __RPM_REQ_ADDR_RES,__RPM_REQ_OPAMGT and __RPM_DEBUG same for all RHEL versions
	sed -i "s/__RPM_REQ_OPAMGT/libibumad%{?_isa}, libibverbs%{?_isa}, openssl%{?_isa}/g" $to
	sed -i "s/__RPM_REQ_ADDR_RES/opa-commands-cn5k6k ibacm/g" $to
	sed -i "/__RPM_DEBUG_PKG/,+1d" $to

	#Setup Epoch tags for RHEL rpms
	sed -i "s/__RPM_EPOCH_BASIC/Epoch: 1/g" $to
	sed -i "s/__RPM_EPOCH_FF/Epoch: 1/g" $to
	sed -i "s/__RPM_EPOCH_ADDR_RES/Epoch: 1/g" $to
	sed -i "s/__RPM_EPOCH_LIBOPAMGT/Epoch: 1/g" $to

else
	echo ERROR: Unsupported distribution: $id $versionid
	exit 1
fi

> .tmpspec
while read line
do
	if [ "$line" = "__RPM_CN5K6K_FILES" ]
	then
		for i in $cn5k6k_sbin
		do
			echo "%{_sbindir}/$i" >> .tmpspec
		done
		for i in $cn5k6k_tools
		do
			echo "/usr/lib/opa/tools/$i" >> .tmpspec
		done
		for i in $cn5k6k_fm_tools
		do
			echo "/usr/lib/opa/fm_tools/$i" >> .tmpspec
		done
		for i in $cn5k6k_mans_1
		do
			echo "%{_mandir}/man1/${i}.gz" >> .tmpspec
		done
		for i in $cn5k6k_mans_8
		do
			echo "%{_mandir}/man8/${i}.gz" >> .tmpspec
		done
		for i in $cn5k6k_help
		do
			echo "/usr/share/opa/help/$i" >> .tmpspec
		done
		for i in $cn5k6k_samples
		do
			echo "/usr/share/opa/samples/$i" >> .tmpspec
		done
	elif [ "$line" = "__RPM_OPA100_FILES" ]
	then
		for i in $opa100_tools_opt
		do
			echo "/usr/lib/opa/tools/$i" >> .tmpspec
		done
		for i in $opa100_sbin
		do
			echo "%{_sbindir}/$i" >> .tmpspec
		done
		for i in $ff_tools_opt $ff_tools_misc $ff_tools_exp $ff_libs_misc
		do
			# ff_funcs and opafastfabric.conf.def belong exclusively to
			# opa-commands-cn5k6k (via cn5k6k_tools); skip them here to
			# avoid duplicate RPM file ownership conflicts.
			[ "$i" = "ff_funcs" ] && continue
			[ "$i" = "opafastfabric.conf.def" ] && continue
			echo "/usr/lib/opa/tools/$i" >> .tmpspec
		done
		for i in $opa100_fm_tools
		do
			echo "/usr/lib/opa/fm_tools/$i" >> .tmpspec
		done
		for i in $opa100_mans_1
		do
			echo "%{_mandir}/man1/${i}.gz" >> .tmpspec
		done
		for i in $opa100_mans_8
		do
			echo "%{_mandir}/man8/${i}.gz" >> .tmpspec
		done
		for i in $opa100_samples
		do
			echo "/usr/share/opa/samples/$i" >> .tmpspec
		done
	else
		echo "$line" >> .tmpspec
	fi
done < $to
mv .tmpspec $to

> .tmpspec
while read line
do
        if [ "$line" = "__RPM_SNAP_FILES" ]
        then
                for i in $opasnapconfig_bin
                do
                        echo "/usr/lib/opa/tools/$i" >> .tmpspec
                done
        else
                echo "$line" >> .tmpspec
        fi
done < $to
mv .tmpspec $to

exit 0
