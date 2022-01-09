#!/bin/bash

##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
 #
 #  Use of this source code is governed by a BSD-style license that can
 #  be found in the License.html file in the root of the source tree.
 ##

set -e # fail on any error

#-----------------------------------------------------------------------
# Setup
release_directory="$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")")"
version="$(<"${release_directory}/../Project/version.txt")"

temp_directory="$(mktemp -d)"
trap 'rm -rf -- "${temp_directory}"' EXIT

#-----------------------------------------------------------------------
# Source archives
pushd "${temp_directory}"
    cp -r "${release_directory}/.." sony9pin

    # Remove what is not wanted
    rm -rf sony9pin/.git*
    rm -rf sony9pin/.cvs*
    rm -rf sony9pin/tools/sony9pin/Sony9PinRemote/.git*

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "sony9pin_${version}.tar.gz" sony9pin
    BZIP=-9 tar -cj --owner=root --group=root -f "sony9pin_${version}.tar.bz2" sony9pin
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "sony9pin_${version}.tar.xz" sony9pin
    7za a -t7z -mx=9 -bd "sony9pin_${version}.7z" sony9pin
popd

#-----------------------------------------------------------------------
# Copy the source packages to the source directory
mkdir -p "${release_directory}/source"
cp "${temp_directory}/sony9pin_${version}.tar.gz" "${release_directory}/source"
cp "${temp_directory}/sony9pin_${version}.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/sony9pin_${version}.tar.xz" "${release_directory}/source"
cp "${temp_directory}/sony9pin_${version}.7z" "${release_directory}/source"
