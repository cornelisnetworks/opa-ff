#!/bin/bash
# BEGIN_ICS_COPYRIGHT8 ****************************************
# 
# Copyright (c) 2015, Intel Corporation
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

# This script selects a VF based on the parameters given
# It will return exactly 1 VF, represented in a CSV format
# 			name:index:pkey:sl:mtu:rate
# if there is no matching VF, a non-zero exit code is returned
# this script is intended for use in mpirun and wrapper scripts to
# select a VF and aid in exported env variables

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then

Usage_full()
{
	echo "Usage: opagetvf_env" >&2
	echo "" >&2
        echo "Provides  opagetvf_func  and opagetvf2_func shell functions that query the parameters of a vFabric." >&2
        echo "Also exports values that indicate the PKEY, SL, MTU, and RATE associated with the vFabric." >&2
        echo "The typical usage of this tool is to include it in a shell script as:. /usr/sbin/opagetvf_env" >&2
	echo "" >&2
        echo "A usage example is provided in:" >&2
        echo "/usr/src/opa/mpi_apps/openmpi.params" >&2
	echo "" >&2
        echo "NOTE: opagetvf_func and opagetvf2_func have a similar usage. The difference is whether " >&2
	echo "the MTU and RATE are returned as absolute values or enum values, respectively." >&2
	echo "" >&2
	echo "Usage:" >&2
	echo 'opagetvf_func "arguments to opagetvf" pkey_env_var_name sl_env_var_name [mtu_env_var_name [rate_env_var_name]]' >&2
        echo "or" >&2
        echo 'opagetvf2_func "arguments to opagetvf" pkey_env_var_name sl_env_var_name [mtu_env_var_name [rate_env_var_name]]' >&2 
	echo "" >&2
	echo "Options:" >&2
	echo '"arguments to opagetvf" - Specifies a set of arguments to pass to opagetvf to select a' >&2
        echo "virtual fabric. See opagetvf for more information." >&2
	echo "" >&2
        echo "pkey_env_var_name - Specifies the environment variable to fill in with pkey for the selected" >&2 
	echo "virtual fabric. The variable given will be exported with the hex numeric value for the pkey." >&2
        echo 'If a variable name of "" is provided, pkey is not saved.' >&2
	echo "" >&2
        echo "sl_env_var_name - Specifies the environment variable to fill in with service level (sl) for the" >&2
	echo "selected virtual fabric. The variable given will be exported with the numeric value for the sl." >&2
        echo 'If a variable name of "" is provided, sl is not saved.' >&2
	echo "" >&2
        echo "mtu_env_var_name - Specifies the environment variable to fill in with MTU for the selected" >&2
        echo "virtual fabric. The variable given will be exported with the numeric value for the MTU. " >&2
        echo 'If a variable name of "" is provided, MTU is not saved.' >&2
        echo "For opagetvf_func, MTU is returned as an absolute value of 2048, 4096, 8192, or 10240." >&2
        echo "For opagetvf2_func, MTU is returned as an enumerated value of 4, 5, 6, or 7 corresponding" >&2
        echo "to the absolute values above, respectively." >&2
        echo "If the selected virtual fabric does not have a limitation specified for MTU, the variable will " >&2
	echo "be unaltered." >&2
	echo "" >&2
        echo "rate_env_var_name - Specifies the environment variable to fill in with maximum static rate" >&2
        echo "for the selected virtual fabric. The variable given will be exported with the value for the rate." >&2
        echo 'If a variable name of "" is provided, rate is not saved.' >&2
        echo "For opagetvf_func, rate is returned as an absolute value of 25g, 50g, 75g or 100g." >&2
        echo "For opagetvf2_func, rate is returned as an enumerated value of 15, 12, 9, or 16" >&2
        echo "corresponding to the absolute values above, respectively." >&2
        echo "If the selected virtual fabric does not have a limitation specified for rate, the variable will be" >&2
        echo "unaltered." >&2
	echo "" >&2
	echo "Example:" >&2
        echo ". /usr/sbin/opagetvf_env" >&2
        echo "# ensure values are empty in case they are not specified for the virtual fabric" >&2
        echo "MTU=" >&2
        echo "RATE=" >&2
        echo "opagetvf_func \"-d 'Compute'\" PKEY SERVICE_LEVEL MTU RATE" >&2
        echo 'echo "The Compute Virtual Fabric has pkey: $PKEY SL:$SERVICE_LEVEL MTU: $MTU rate:$RATE"' >&2
}
Usage()
{
	echo "opagetvf_env" >&2
	echo "" >&2
        echo "Provides  opagetvf_func  and opagetvf2_func shell functions that query the parameters of a vFabric." >&2
        echo "Also exports values that indicate the PKEY, SL, MTU, and RATE associated with the vFabric." >&2
        echo "The typical usage of this tool is to include it in a shell script as:. /usr/sbin/opagetvf_env" >&2
	echo "" >&2
        echo "A usage example is provided in:" >&2
        echo "/usr/src/opa/mpi_apps/openmpi.params" >&2
	echo "" >&2
        echo "NOTE: opagetvf_func and opagetvf2_func have a similar usage. The difference is whether " >&2
	echo "the MTU and RATE are returned as absolute values or enum values, respectively." >&2
}

    if [ x"$1" = "x--help" ]; then
        Usage_full
        exit 0
    fi
    if [ $# -gt 0 ]; then
        Usage
        exit 2
    fi
fi

# convert opagetvf output to environment variables
# MTU and RATE represented as absolute values
opagetvf_env_func()
{
	# $1 = vf cvs string from opagetvf
	# $2 = PKEY env variable to set
	# $3 = SL env variable to set
	# $4 = MTU env variable to set
	# $5 = RATE env variable to set
	local pkey sl mtu rate
	[ -z "$1" ] && return 1

	pkey=$(echo "$1"|cut -d : -f 3)
	sl=$(echo "$1"|cut -d : -f 4)
	mtu=$(echo "$1"|cut -d : -f 5)
	rate=$(echo "$1"|cut -d : -f 6)

	[ ! -z "$2" ] && eval export $2=$pkey
	[ ! -z "$3" ] && eval export $3=$sl
	[ ! -z "$4" -a "$mtu" != "unlimited" ] && eval export $4=$mtu
	[ ! -z "$5" -a "$rate" != "unlimited" ] && eval export $5=$rate
        return 0
}

# query vfinfo and put into env variables
# MTU and RATE represented as absolute values
opagetvf_func()
{
	# $1 = arguments to opagetvf to select VF
	# $2 = PKEY env variable to set
	# $3 = SL env variable to set
	# $4 = MTU env variable to set
	# $5 = RATE env variable to set
	local vf

	vf=$(eval opagetvf $1)
        if [ $? -ne 0 ]
        then
            return 1
        else
            opagetvf_env_func "$vf" $2 $3 $4 $5
        fi
        return 0
}

# convert opagetvf output to environment variables
# MTU and RATE represented as enum values
opagetvf2_env_func()
{
	# $1 = vf cvs string from opagetvf
	# $2 = PKEY env variable to set
	# $3 = SL env variable to set
	# $4 = MTU env variable to set
	# $5 = RATE env variable to set
	local pkey sl mtu rate
	[ -z "$1" ] && return 1

	pkey=$(echo "$1"|cut -d : -f 3)
	sl=$(echo "$1"|cut -d : -f 4)
	mtu=$(echo "$1"|cut -d : -f 5)
	rate=$(echo "$1"|cut -d : -f 6)

	[ ! -z "$2" ] && eval export $2=$pkey
	[ ! -z "$3" ] && eval export $3=$sl
	[ ! -z "$4" -a "$mtu" != "0" ] && eval export $4=$mtu
	[ ! -z "$5" -a "$rate" != "0" ] && eval export $5=$rate
        return 0
}

# query vfinfo and put into env variables
# MTU and RATE represented as enum values
opagetvf2_func()
{
	# $1 = arguments to opagetvf to select VF
	# $2 = PKEY env variable to set
	# $3 = SL env variable to set
	# $4 = MTU env variable to set
	# $5 = RATE env variable to set
	local vf

	vf=$(eval opagetvf -e $1)
        if [ $? -ne 0 ]
        then
            return 1
        else
            opagetvf2_env_func "$vf" $2 $3 $4 $5
        fi
        return 0
}

iba_getpsm_func()
{
	# $1 = arguments to to select PSM multi-rails 

        rc=0
        # extract <unit:port> parameter values
        echo "$1"|tr \, \\n > .mrail_map_file.$$

        # validate parameter values       
        while read line
        do
            unit=${line%:*}
            port=${line#*:}

            # verify unit number
            if ! [[ $unit =~ ^[0-9]+$ ]]
            then
                rc=1
        	echo "iba_getpsm_func: Invalid unit number"
            fi
            # verify port number
            if ! [[ $port =~ ^[0-9]+$ ]];
            then
                rc=1
        	echo "iba_getpsm_func: Invalid port number"
            fi
        done <.mrail_map_file.$$

        # remove temp file        
        rm .mrail_map_file.$$

        return $rc
}

