##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
##
##  Use of this source code is governed by a BSD-style license that can
##  be found in the License.html file in the root of the source tree.
##

Param([parameter(Mandatory=$true)][String]$arch)

$ErrorActionPreference = "Stop"

#-----------------------------------------------------------------------
# Setup
$release_directory = Split-Path -Parent $MyInvocation.MyCommand.Path
$version = (Get-Content "${release_directory}\..\Project\version.txt" -Raw).Trim()
$arch_alt="${arch}"

#-----------------------------------------------------------------------
# Cleanup
$artifact = "${release_directory}\sony9pin_CLI_${version}_Windows_${arch_alt}"
if (Test-Path "$artifact") {
    Remove-Item -Force -Recurse "$artifact"
}

$artifact = "${release_directory}\sony9pin_CLI_${version}_Windows_${arch_alt}.zip"
if (Test-Path "$artifact") {
    Remove-Item -Force "$artifact"
}

#-----------------------------------------------------------------------
# Package CLI
Push-Location "${release_directory}"
    New-Item -Force -ItemType Directory -Path "sony9pin_CLI_${version}_Windows_${arch_alt}" | Out-Null
    Push-Location "sony9pin_CLI_${version}_Windows_${arch_alt}"
        Copy-Item -Force "..\..\tools\sony9pin\build\release\sony9pin.exe" .
        7za.exe a -r -tzip -mx9 "..\sony9pin_CLI_${version}_Windows_${arch_alt}.zip" *
    Pop-Location
Pop-Location
