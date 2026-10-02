set -e
#set -x

set_host_platform() {
    # Determine the micromamba platform for the current system
    case "$(uname -s)" in
        Linux)
            OS=linux
            case "$(uname -m)" in
                x86_64)          ARCH=64 ;;
                aarch64|arm64)   ARCH=aarch64 ;;
                *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
            esac
            ;;
        Darwin)
            OS=osx
            case "$(uname -m)" in
                arm64)           ARCH=arm64 ;;
                x86_64)          ARCH=64 ;;
                *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
            esac
            ;;
        *)
            echo "Unsupported platform: $(uname -s)" >&2
            exit 1
            ;;
    esac
    HOST_PLATFORM="${OS}-${ARCH}"
}

set_host_platform
TARGET_PLATFORM="${1:-$HOST_PLATFORM}"
echo "Target platform is $TARGET_PLATFORM"
BUILD_TYPE="${2:-Release}"

if [ -z "${MAMBA_EXE}" ]; then
    echo "Downloading Micromamba"
    curl -Ls https://micro.mamba.pm/api/micromamba/$HOST_PLATFORM/latest | tar -xvj bin/micromamba
    chmod +x bin/micromamba
    MAMBA_EXE=bin/micromamba
else
    echo "Micromamba already installed"
fi

if [ -z "${MAMBA_ROOT_PREFIX}" ]; then
    mkdir -p root
    export MAMBA_ROOT_PREFIX=$(pwd)/root 
fi

BUILD_ENV="build-qmamba-$TARGET_PLATFORM"
echo "Creating build environment: ${BUILD_ENV}"
$MAMBA_EXE create -n $BUILD_ENV -f conda_env/environment-micromamba-static.yml -c conda-forge -c nodefaults -y --platform $TARGET_PLATFORM

echo "Activating build environment"
eval "$($MAMBA_EXE  shell hook --shell $(basename ${SHELL}))"
micromamba activate $BUILD_ENV

CORES=$(getconf _NPROCESSORS_ONLN)

echo "Building spdlog"
if [ ! -d spdlog ]; then
    git clone https://github.com/gabime/spdlog.git
fi
cd spdlog
git checkout v1.17.0
mkdir -p build && cd build
SPDLOG_INSTALL=$(pwd)/install 
cmake .. -DCMAKE_BUILD_TYPE=$BUILD_TYPE -DCMAKE_INSTALL_PREFIX=$SPDLOG_INSTALL -DCMAKE_INSTALL_LIBDIR=lib -DSPDLOG_BUILD_SHARED=OFF \
      -DSPDLOG_BUILD_PIC=ON -DSPDLOG_FMT_EXTERNAL_HO=ON -DSPDLOG_BUILD_EXAMPLE=OFF -DCMAKE_IGNORE_PREFIX_PATH="/opt/homebrew;/usr/local" \
      -DCMAKE_IGNORE_PATH="/opt/homebrew;/usr/local" -DCMAKE_FIND_FRAMEWORK=LAST -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0
cmake --build . --parallel $CORES
cmake --build . --target install
cd ../..

echo "Building libmamba"
if [ ! -d mamba ]; then
    git clone https://github.com/mamba-org/mamba.git
fi
cd mamba
git checkout 2.1.0
if git apply --reverse --check ../patches/22-09-2026.diff; then
    echo "Patch already applied"
else
    git apply ../patches/22-09-2026.diff
fi
mkdir -p build && cd build
cmake .. -DBUILD_LIBMAMBA=ON -DBUILD_MAMBA=OFF -DBUILD_MICROMAMBA=OFF -DBUILD_SHARED=OFF -DBUILD_STATIC=ON -DCMAKE_INSTALL_PREFIX=$(pwd)/install \
         -Dspdlog_DIR=$SPDLOG_INSTALL/lib/cmake/spdlog -DCMAKE_BUILD_TYPE=$BUILD_TYPE -DCMAKE_IGNORE_PREFIX_PATH="/opt/homebrew;/usr/local" \
         -DCMAKE_IGNORE_PATH="/opt/homebrew;/usr/local" -DCMAKE_FIND_FRAMEWORK=LAST -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0
cmake --build . --parallel $CORES
cmake --build . --target install
export LIBMAMBA_INSTALL=$(pwd)/install
cd ../..

echo "Buiding qmamba"
mkdir -p build && cd build
cmake .. -DLIBMAMBA_INSTALL=$LIBMAMBA_INSTALL -DCMAKE_INSTALL_PREFIX=../dist -Dspdlog_DIR=$SPDLOG_INSTALL/lib/cmake/spdlog -DCMAKE_BUILD_TYPE=$BUILD_TYPE \
         -DCMAKE_IGNORE_PREFIX_PATH="/opt/homebrew;/usr/local" -DCMAKE_IGNORE_PATH="/opt/homebrew;/usr/local" -DCMAKE_FIND_FRAMEWORK=LAST -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0
cmake --build . --parallel $CORES
cmake --build . --target install
echo "qmamba installation package created"
echo
echo "To install qmamba run the installation script from: $(pwd)/../dist/qmamba"
cd ..

# Deactivate the micromamba environment
micromamba deactivate
