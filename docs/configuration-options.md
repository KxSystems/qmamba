# Configuration options



## Environment variables

A number of environment variables can be set when starting q which control how qmamba integrates with conda.

### `LD_LIBRARY_PATH` / `DYLD_LIBRARY_PATH`

On first use qmamba will create the root prefix (called [base](concepts.md#base-environment)), and install some basic packages into it.  When starting q subsequently the libraries provided by these basic packages need to be picked up in preference to any system versions. Doing this maximises compatibility with other conda packages, including the kdb-x modules.

This is done be setting `$LD_LIBRARY_PATH` on Linux to this root prefix when starting q:

```bash
LD_LIBRARY_PATH=/home/neal/qx/root/lib /home/neal/qx/bin/q
```

Similarly on macOS, this done by setting `DYLD_LIBRARY_PATH` to the root prefix when starting q:

```bash
DYLD_LIBRARY_PATH=/home/neal/qx/root/lib /home/neal/qx/bin/q
```

It is recommended that you setup an alias for this q startup command (or use a script to start q which sets the environment variables before starting q), but should you forget and load qmamba without `$LD_LIBRARY_PATH`/`DYLD_LIBRARY_PATH` being correctly set, it will detect this and warn you.

:warning: Changing the `$LD_LIBRARY_PATH`/`DYLD_LIBRARY_PATH` globally instead (using `export`, setting it in your `.bashrc`, etc.) is not advised since everything (not just q) would then pick up the conda libraries over the system libraries, which may cause issues with some system binaries.

### `QMAMBA_ROOT_PREFIX`

By default qmamba locates your root prefix (under which your environments are stored) inside the kdb-x installation, using `<path to q binary>/../root`.

Whilst this is fine when you have your own kdb-x installation, it can cause problems if there is a single kdb-x installation which is shared by multiple users since:

1. The single kdb-x installation may be read only but the root prefix need be writeable in order to create or modify environments.
2. If the kdb-x installation is writable there would be no isolation of environments created by other users under this shared root prefix.  Every user would be able to see and modify every other users' environment.

Setting `$QMAMBA_ROOT_PREFIX` when starting q allows a user to specify a custom location for their root prefix, such as under their home directory:

```bash
QMAMBA_ROOT_PREFIX=/home/neal/qmamba_root /opt/kx/q/bin/q
```

On first use qmamba will create the root prefix at the specified location, then any environments will be created under the that location.

:warning: You must set `$QMAMBA_ROOT_PREFIX` similarly each time you subsequently start q in order to continue using that root prefix.  So in addition to setting `$LD_LIBRARY_PATH` to pick up the basic package libraries, your q startup command also need to set `$QMAMBA_ROOT_PREFIX`:

```bash
LD_LIBRARY_PATH=/home/neal/qmamba_root/lib QMAMBA_ROOT_PREFIX=/home/neal/qmamba_root /home/neal/qx/bin/q
```

Again, this should be aliased and the qmamba help will display the exact startup command to use (specifying how to to set both `LD_LIBRARY_PATH` and `QMAMBA_ROOT_PREFIX`).

### `QMAMBA_INIT_CHANNEL`

As part of the initialisation process which sets up the root prefix, qmamba installs some basic packages into it and by default these packages are sourced from the `conda-forge` channel.

However, if you are operating in an air-gapped environment and cannot access `conda-forge`, qmamba will be unable to install these packages resulting in an incomplete initialisation.

In this scenario, if an [internal channel](using-qmamba-in-an-airgapped-environment.md) is available then that can be used to install the basic packages from instead of `conda-forge`.  This is specified by setting `$QMAMBA_INIT_CHANNEL` to the internal channel name (or URL):

```bash
QMAMBA_INIT_CHANNEL=file:///opt/conda-channel /home/neal/qx/bin/q
```

It is only necessary to set `$QMAMBA_INIT_CHANNEL` when first using qmamba.

