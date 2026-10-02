# Use in an airgapped environment



## Background

Conda relies on channels to install packages from and typically these are are hosted on external sites such as [anaconda.org](https://anaconda.org/).  Installing kdb-x modules requires access to such channels (in particular `kx` and `conda-forge`) so without internet access the installation will fail.  In order to use conda in an air-gapped environment requires an alternative channel to be available inside the firewall. 



## Internal conda channels

Some organisations may already have their own internal conda channel of approved packages which allows other conda users such as python developers to install packages. This channel could be:

* Provided by a partner vendor such as jfrog and therefore white-listed
* Maintained inhouse on a host server, shared filesystem or on a dedicated webserver

In these cases, the existing processes can be employed to request that the required kdb-x modules (and their dependencies) be added to the internal channel.



## Setting up a local channel

Where an internal channel is not available one can be set to host the kdb-x modules (and their dependencies) by cloning the required conda packages.  An example [clone.sh](../conda-clone/clone.sh) script has been provided which demonstrates how this can be done. 

> [!IMPORTANT]
> The `clone.sh` script currently only works on Linux.

The `clone.sh` script should be run on a machine which is not airgapped and downloads the requested modules from the `kx` channel along with the required dependencies from `conda-forge` to a local directory.  It also downloads the basic packages from `conda-forge` which are required when qmamba is first run to create the root prefix.  This local directory is then indexed to create a self-contained conda channel (i.e. it provides both the modules and their dependencies so the modules can be installed entirely from this channel without requiring any other channels).

Subject to to any necessary IT policies such as security scanning, etc., this directory can then be moved inside the firewall to a host server, shared filesystem or on a dedicated webserver.  Users running in the airgapped environment are then able to use that as the conda channel.



## Example usage of `clone.sh`

`clone.sh` takes the modules to be cloned as arguments:

```bash
$ ./clone.sh
Usage:
  clone.sh <list of modules> | --all

  Notes:
    * It is recommended that a list of modules is specified and to maximise
      compatibility between modules, this list should be limited to only
      those required.
    * If using a version specifier then the module and specifier should be
      quoted, e.g. 'clone.sh "q-kx-printf == 1.0.0"'
```

For example:

```bash
~/conda-clone$ ./clone.sh q-kx-kafka q-kx-protobuf q-kx-avro
Downloading micromamba...
Installing basic packages for root prefix...
Installing: q-kx-kafka q-kx-protobuf q-kx-avro...
Downloading https://conda.anaconda.org/conda-forge/linux-64/_openmp_mutex-4.5-20_gnu.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/avrocpp-1.12.1-ha5303b2_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/bzip2-1.0.8-hda65f42_10.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/c-ares-1.34.8-hebe6cf0_2.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/curl-8.21.0-hcf29cc6_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/cyrus-sasl-2.1.28-hac629b4_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/fmt-12.1.0-h76c4fd7_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/icu-75.1-he02047a_0.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/keyutils-1.6.3-h7cc23a3_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/krb5-1.22.2-hbc21106_2.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libboost-1.88.0-hed09d94_6.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libcurl-8.21.0-hcf29cc6_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libedit-3.1.20250104-pl5321h373387f_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libev-4.33-h280c20c_3.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libgcc-16.2.0-ha9f2e26_5.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libgcc-ng-16.2.0-h69a702a_5.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libgomp-16.2.0-he0feb66_5.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libiconv-1.18-h0cb94f2_3.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/liblzma-5.8.3-hb03c661_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libnghttp2-1.68.1-h74cf4be_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libntlm-1.8-hb9d3cd8_0.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libprotobuf-3.21.12-hfc55251_2.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/librdkafka-2.15.0-h560e972_0.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libssh2-1.11.1-h6154650_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libstdcxx-16.2.0-h934c35e_5.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libstdcxx-ng-16.2.0-hdf11a46_5.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libxcrypt-4.4.38-h280c20c_0.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libxml2-2.13.9-h04c0eec_0.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/libzlib-1.3.2-h25fd6f3_3.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/lz4-c-1.10.0-hee9eb32_2.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/ncurses-6.6-hdb14827_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/openssl-3.6.4-h781a0a9_0.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/snappy-1.2.2-h03e3b7b_1.conda...
Downloading https://conda.anaconda.org/conda-forge/linux-64/zstd-1.5.7-hb78ec9c_7.conda...
Downloading https://conda.anaconda.org/conda-forge/noarch/ca-certificates-2026.7.22-hbd8a1cb_0.conda...
Downloading https://conda.anaconda.org/conda-forge/noarch/conda-forge-repodata-patches-20260918.16.46.05-hd8ed1ab_1.conda...
Downloading https://conda.anaconda.org/kx/linux-64/q-kx-avro-2.0.0-hb0f4dca_0.conda...
Downloading https://conda.anaconda.org/kx/linux-64/q-kx-kafka-2.0.0-hb0f4dca_0.conda...
Downloading https://conda.anaconda.org/kx/linux-64/q-kx-protobuf-2.0.0-hb0f4dca_0.conda...
Installing rattler-index...
[00:00:00] ########################################       2/2       Finished noarch
[00:00:00] ########################################      37/37      Finished linux-64
Finished indexing channel.

Packages have been cloned into: /home/neal/conda-clone/channel
```

Note that the cloned channel contains:

* The cloned modules
* The dependencies required by those cloned modules
* The basic packages required when qmamba is first run to create the root prefix



## Using the cloned channel

### Creating the root prefix

On first use qmamba will create the root prefix (called [base](docs/concepts.md#baseenvironment)) and install some basic packages into it.  QMamba [can be configured](configuration-options.md#qmamba_init_channel) to install these basic packages from the cloned channel by setting `$QMAMBA_INIT_CHANNEL`:

```bash
$ QMAMBA_INIT_CHANNEL=file:///home/neal/conda-clone/channel ~/qx/bin/q
KDB-X 5.0 2026.04.01 Copyright (C) 1993-2026 Kx Systems
l64/ 12()core 5924MB neal a-lptp-2vccmh4k 127.0.1.1 EXPIRE 2026.09.22 failover@kx.com TMP #39900

q)qmamba:use `kx.qmamba

This is the first time you have used qmamba, initialising.

Creating root prefix "/home/neal/qx/root"

Installing libgcc, libstdcxx, openssl, libcurl, curl, libxml2 < 2.14 from file:///home/neal/conda-clone/channel into root prefix "/home/neal/qx/root"...
Done

Please exit q then start it with (set an alias):

LD_LIBRARY_PATH=/home/neal/qx/root/lib /home/neal/qx/bin/q

q)
```

### Searching the cloned channel

Simply specify the cloned channel:

```bash
q)qmamba.search (`SPECS`CHANNEL)!(enlist "q-kx*"; enlist "file:///home/neal/conda-clone/channel")
Getting repodata from channels...

file:///home/neal/conda-clone/..  ??.?MB @  ??.?MB/s  0.0s
file:///home/neal/conda-clone/..  ??.?MB @  ??.?MB/s  0.0s
 Name          Version Build        Channel Subdir
─────────────────────────────────────────────────────
 q-kx-avro     2.0.0   hb0f4dca_0           linux-64
 q-kx-kafka    2.0.0   hb0f4dca_0           linux-64
 q-kx-protobuf 2.0.0   hb0f4dca_0           linux-64
```

### Installing modules from the cloned channel

Again, simply specify the cloned channel.  Since the cloned channel is self-contained (it contains both the modules and their dependencies) no other channels are required (such as `conda-forge`):

```bash
q)qmamba.create "test"
Empty environment created at prefix: /home/neal/qx/root/envs/test
q)qmamba.activate "test"
Activated environment at prefix: /home/neal/qx/root/envs/test
q)qmamba.install (`SPECS`CHANNEL)!(enlist "q-kx-protobuf"; enlist "file:///home/neal/conda-clone/channel")
file:///home/neal/conda-clone/..  ??.?MB @  ??.?MB/s  0.0s
file:///home/neal/conda-clone/..  ??.?MB @  ??.?MB/s  0.0s


Transaction

  Prefix: /home/neal/qx/root/envs/test

  Updating specs:

   - q-kx-protobuf


  Package          Version  Build       Channel                              Size
───────────────────────────────────────────────────────────────────────────────────
  Install:
───────────────────────────────────────────────────────────────────────────────────

  + _openmp_mutex      4.5  20_gnu      /home/neal/conda-clone/channel     Cached
  + libgcc          16.2.0  ha9f2e26_5  /home/neal/conda-clone/channel     Cached
  + libgcc-ng       16.2.0  h69a702a_5  /home/neal/conda-clone/channel     Cached
  + libgomp         16.2.0  he0feb66_5  /home/neal/conda-clone/channel     Cached
  + libprotobuf    3.21.12  hfc55251_2  /home/neal/conda-clone/channel        2MB
  + libstdcxx       16.2.0  h934c35e_5  /home/neal/conda-clone/channel     Cached
  + libstdcxx-ng    16.2.0  hdf11a46_5  /home/neal/conda-clone/channel     Cached
  + libzlib          1.3.2  h25fd6f3_3  /home/neal/conda-clone/channel     Cached
  + q-kx-protobuf    2.0.0  hb0f4dca_0  /home/neal/conda-clone/channel        3MB

  Summary:

  Install: 9 packages

  Total download: 5MB

────────────────────────────────────────────────────────────────────────────────────


Confirm changes: [Y/n]
Y

Transaction starting
q-kx-protobuf                                       ??.?MB @  ??.?MB/s  0.0s
libprotobuf                                         ??.?MB @  ??.?MB/s  0.0s
Linking libzlib-1.3.2-h25fd6f3_3
Linking libgomp-16.2.0-he0feb66_5
Linking _openmp_mutex-4.5-20_gnu
Linking libgcc-16.2.0-ha9f2e26_5
Linking libgcc-ng-16.2.0-h69a702a_5
Linking libstdcxx-16.2.0-h934c35e_5
Linking libstdcxx-ng-16.2.0-hdf11a46_5
Linking libprotobuf-3.21.12-hfc55251_2
Linking q-kx-protobuf-2.0.0-hb0f4dca_0

Transaction finished

q)qmamba.list[]
List of packages in environment: "/home/neal/qx/root/envs/test"

  Name           Version  Build       Channel
─────────────────────────────────────────────────────────────────────────────
  _openmp_mutex  4.5      20_gnu      file:///home/neal/conda-clone/channel
  libgcc         16.2.0   ha9f2e26_5  file:///home/neal/conda-clone/channel
  libgcc-ng      16.2.0   h69a702a_5  file:///home/neal/conda-clone/channel
  libgomp        16.2.0   he0feb66_5  file:///home/neal/conda-clone/channel
  libprotobuf    3.21.12  hfc55251_2  file:///home/neal/conda-clone/channel
  libstdcxx      16.2.0   h934c35e_5  file:///home/neal/conda-clone/channel
  libstdcxx-ng   16.2.0   hdf11a46_5  file:///home/neal/conda-clone/channel
  libzlib        1.3.2    h25fd6f3_3  file:///home/neal/conda-clone/channel
  q-kx-protobuf  2.0.0    hb0f4dca_0  file:///home/neal/conda-clone/channel
```

Note that all the required packages were installed from the cloned channel.



## Understanding the `clone.sh` script in more detail

If you want to understand how [clone.sh](../conda-clone/clone.sh) works (for example if you want to customise it) please see the accompanying [README.md](../conda-clone/README.md) document which explains:

1. The objective and problems it needs to solve
2. The approach taken to address these problems
3. Trade-offs and limitations
