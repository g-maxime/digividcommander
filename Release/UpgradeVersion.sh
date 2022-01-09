#!/bin/bash

##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
 #
 #  Use of this source code is governed by a BSD-style license that can
 #  be found in the License.html file in the root of the source tree.
 ##

set -e # fail on any error

if [ "${#}" -ne 1 ] ; then
    echo "Usage: ${0} version"
    exit 1
fi

if ! [[ "${1}" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?(\.[0-9]+)?$ ]] ; then
    echo "Error: version must be in the format Major.Minor[.Build[.Patch]]"
    exit 1
fi

#-----------------------------------------------------------------------
# Setup
release_directory="$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")")"
version_new="${1}"
version_old="$(<"${release_directory}/../Project/version.txt")"

#-----------------------------------------------------------------------
# Processing versions with dots
files_dot=(
    "${release_directory}/../Project/version.txt"
)

for file in "${files_dot[@]}" ; do
   sed -i "s/${version_old//./\\.}/${version_new}/g" "${file}"
done

#-----------------------------------------------------------------------
# Source version string
sony9pin_source="${release_directory}/../tools/sony9pin/sony9pin.cpp"
sed -i "s/const char\\* version = \\\"${version_old//./\\.}\\\";/const char* version = \\\"${version_new}\\\";/" "${sony9pin_source}"

#-----------------------------------------------------------------------
# OBS packaging files (.spec, .dsc, PKGBUILD)
sony9pin_spec="${release_directory}/../Project/OBS/sony9pin.spec"
sed -i "s/%global sony9pin_version\(\s\+\)[0-9.-]\+/%global sony9pin_version\1${version_new}/" "${sony9pin_spec}"

sony9pin_dsc="${release_directory}/../Project/OBS/sony9pin.dsc"
sed -i "s/^Version: [0-9.-]\+/Version: ${version_new}-1/" "${sony9pin_dsc}"
sed -i "s/^DEBTRANSFORM-TAR: sony9pin_[0-9.-]\+\.tar\.xz/DEBTRANSFORM-TAR: sony9pin_${version_new}.tar.xz/" "${sony9pin_dsc}"

sony9pin_pkgbuild="${release_directory}/../Project/OBS/PKGBUILD"
sed -i "s/^pkgver=[0-9.-]\+/pkgver=${version_new}/" "${sony9pin_pkgbuild}"

#-----------------------------------------------------------------------
# Update changelogs
date_rfc2822="$(LC_ALL=C date -u -R)"
debian_changelog="${release_directory}/../debian/changelog"
cat - <<EOF > "${debian_changelog}.new"
sony9pin (${version_new}-1) stable; urgency=medium

  * Update to version ${version_new}

 -- MediaArea CI <info@mediaarea.net>  ${date_rfc2822}

EOF

sed -i "1e cat ${debian_changelog}.new" "${debian_changelog}"
rm -f "${debian_changelog}.new"

date_rpm="$(LC_ALL=C date -u '+%a %b %e %Y' | sed 's/  / /g')"
rpm_changelog="${release_directory}/../Project/OBS/sony9pin.changes"
cat - <<EOF > "${rpm_changelog}.new"
* ${date_rpm} MediaArea CI <info@mediaarea.net> - ${version_new}
- Version ${version_new}

EOF

sed -i "1e cat ${rpm_changelog}.new" "${rpm_changelog}"
rm -f "${rpm_changelog}.new"
