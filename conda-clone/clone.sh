#!/bin/bash

###############################################################################
# For a full explanation of how the this script works and the approach taken, #
# please see the accompanying document `README.md`                            #
###############################################################################

if [ "$(uname -s )" != "Linux" ]; then
  echo "This script currently only supports Linux"
  exit 1
fi

if [ $# -eq 0 ]; then
  echo "Usage:"
  echo "  clone.sh <list of modules> | --all"
  echo
  echo "  Notes:"
  echo "    * It is recommended that a list of modules is specified and to maximise "
  echo "      compatibility between modules, this list should be limited to only "
  echo "      those required"
  echo "    * If using a version specifier then the module and specifier should be "
  echo "      quoted, e.g. 'clone.sh \"q-kx-printf == 1.0.0\"'"
  exit 1
fi

# Download micromamba
echo "Downloading micromamba..."
curl -Ls https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj bin/micromamba
eval "$(bin/micromamba shell hook --shell bash)"

# Create an environment to clone the packages
mkdir root
export MAMBA_ROOT_PREFIX=$(pwd)/root
micromamba create --quiet -n clone -y

# If required, expand out --all to actual package names
if [ "$1" == "--all" ]; then
  echo "Finding all q-kx* packages on kx channel..."
  PACKAGES=($(micromamba search --quiet -c kx -c nodefaults q-kx* | tail -n +3 | gawk '{ print $1 }' | sort -u | tr '\n' ' '))
else
  # Need to use ("$@")" since the command line args may be quoted (e.g. if a version specifier was included)
  PACKAGES=("$@")
fi

# First, need to install:
# * libgcc, libstdcxx, openssl, libcurl, curl, libxml2 < 2.14 - the basic packages that qmamba installs into the root prefix
# * conda-forge-repodata-patches - to apply the conda-forge repodata patches when indexing the cloned channel
echo "Installing basic packages for root prefix..."
micromamba install --log-level error -n clone -c kx -c conda-forge -c nodefaults -y conda-forge-repodata-patches libgcc libstdcxx openssl libcurl curl "libxml2 < 2.14" > /dev/null

# Then install the required modules and their dependencies
echo "Installing: ${PACKAGES[@]}..."
micromamba install --log-level error -n clone -c kx -c conda-forge -c nodefaults -y --no-allow-uninstall --allow-downgrade "${PACKAGES[@]}" > /dev/null
if [ $? -ne 0 ]; then
  echo && echo "Unable to install all packages concurrently (typo in package name or versioning conflict?)"
  echo "Reverting to installing each package separately to a different environment" && echo
  for pkg in "${PACKAGES[@]}"; do
	  echo "Installing: ${pkg}..."
	  micromamba create --quiet -n $pkg -y
	  micromamba install --log-level error -n $pkg -c kx -c conda-forge -c nodefaults -y $pkg > /dev/null
  done
  echo && echo "WARNING - there will be incompatibilites between some modules in the cloned channel" &&  echo
fi

# Get the URLs for all installed packages using the mamba package cache
# In earlier mamba versions there was a single package cache in the root environment (so one urls.txt).
# But in later versions there are multiple packages caches (one for each channel then each channel subdir) so we need to find and amalgamate all the urls.txt (removing any dups)
find root/pkgs -name 'urls.txt' | xargs cat | sort -u > pkg_urls.txt

# Download the conda file for each package into "./channel/"
rm -rf channel
for url in $(cat pkg_urls.txt); do
  echo "Downloading ${url}..."
  filename=$(echo $url | cut -d / -f 5-)
  curl --silent --show-error --location --create-dirs --output channel/$filename $url
done

# Create an environment for rattler-index
echo "Installing rattler-index..."
micromamba create --quiet -n index -y
micromamba activate index
micromamba install --log-level error rattler-index -c conda-forge -c nodefaults -y > /dev/null

# Get the exact name of the conda-forge patches conda file
CONDA_FORGE_PATCHES=$(find channel/noarch -name conda-forge-repodata-patches* -printf %f)

# Index all the packages in "./channel"
rattler-index --force fs ./channel --repodata-patch $CONDA_FORGE_PATCHES
micromamba deactivate

# Clean up
rm -rf bin root pkg_urls.txt

echo && echo "Packages have been cloned into: $(pwd)/channel"
