# Understanding `clone.sh` and the approach taken
A conda channel is really just a filesystem.  

Creating a mirror of a single channel is therefore relatively trivial, you simply scan the directory structure and download all the files it contains.  This will create a local mirror of that channel which is exactly the same as the original.

The problem is any dependencies. These are not hosted on the `kx` channel but are sourced from `conda-forge`.  So although the mirrored channel would remove the need to access `anaconda.org/channels/kx`, to actually install these modules you would still need to access `anaconda.org/channels/conda-forge`.

> [!IMPORTANT]
> The `clone.sh` script currently only works on Linux.

## Possible solutions

### Create a mirror of `conda-forge` as well

A brute force solution would be to also mirror `conda-forge`.  

While having an exact copy of both the `kx` and `conda-forge` channels would provide the most complete and therefore flexible solution (in terms of supporting all versions of all modules) this approach is simply not practical because `conda-forge` is _vast_ - over 27TB!  

It would take a significant amount to time and disk space to mirror `conda-forge` and the vast majority of that effort would be wasted. The kx modules only require a tiny proportion of the total packages available on `conda-forge` (either as dependencies or sub-dependencies) so most of the mirrored packages would be completely redundant.

### Inspect each conda package to identify its dependencies 

It is possible to extract a `.conda` file to manually to inspect its dependencies. These are specified in the `index.json` file which is in the info tarball:

```bash
~/q-kx-arrow-2.0.1-arrow25_0_h77f0a9f_0$ unzip q-kx-arrow-2.0.1-arrow25_0_h77f0a9f_0.conda
Archive:  q-kx-arrow-2.0.1-arrow25_0_h77f0a9f_0.conda
 extracting: metadata.json
 extracting: pkg-q-kx-arrow-2.0.1-arrow25_0_h77f0a9f_0.tar.zst
 extracting: info-q-kx-arrow-2.0.1-arrow25_0_h77f0a9f_0.tar.zst
~/q-kx-arrow-2.0.1-arrow25_0_h77f0a9f_0$ tar -xf info-q-kx-arrow-2.0.1-arrow25_0_h77f0a9f_0.tar.zst
~/q-kx-arrow-2.0.1-arrow25_0_h77f0a9f_0$ cat info/index.json
{
  "arch": "x86_64",
  "build": "arrow25_0_h77f0a9f_0",
  "build_number": 0,
  "depends": [
    "libstdcxx >=16",
    "libgcc >=16",
    "libparquet >=25.0.0,<25.1.0a0",
    "libarrow >=25.0.0,<25.1.0a0"
  ],
  "name": "q-kx-arrow",
  "platform": "linux",
  "subdir": "linux-64",
  "timestamp": 1789389674118,
  "version": "2.0.1"
}
```

The dependencies could then be downloaded from `conda-forge`.  But this presents a number of problems:

1. How to handle the version specifiers, in particular identifying which version of the dependency to download?  Some ranges are limited (e.g. `libparquet >=25.0.0,<25.1.0a0` where the major and minor versions are fixed, only the patch version is allowing to float) but some can be much wider (e.g. `libstdcxx >=16` which is only placing a lower bound).  Downloading all possible matches is potentially a lot of files. Alternatively, if you arbitrarily choose one version which works with this module there is no guarantee that version would be compatible with a different module which requires the same dependency but has a different version specifier.
2. How do you map a package name plus version to the name of the corresponding `.conda` file which needs to be downloaded (the `.conda` naming convention includes other context such as build numbers)?  You'd have to download and parse the `repodata.json` from `conda-forge` (which itself is over 400MB).
3. The dependencies listed are only the direct dependencies of `q-kx-arrow-2.0.1`, each one of those will have its own set of dependencies so this process has to be repeated recursively.  If you install `q-kx-arrow-2.0.1` it actually requires 61 different packages which demonstrates the potential depth of the required recursion.
4. There may be multiple versions of each module on the `kx` channel - do you repeat for every version?
5. And of course there are multiple modules on the `kx` channel so this whole process has to be repeated for each required module.

This demonstrates just how complex a process this becomes since you have to:

* Download and interpret the channel's index and metadata
* Download and extract packages
* Expand out all the dependencies into a (potentially large) tree of possibilities
* Resolve the dependency tree to find the common version of each package which matches across all the required modules

which is basically what a package manager does!



## Approach taken

Rather than attempting to solve these problems, we just use mamba to do all the hard work.

The workflow is:

1. Download and install micromamba
2. Create an environment called `clone`
3. Typically a user will provide the list of required modules to clone as command line arguments.  However, they can instead specify  `--all` to clone all the modules available on the `kx` channel (although this is [not recommended](#dependency-resolution-failure)).  In this case, the `kx` channel is searched and the results used to compose the complete list of required modules.
4. Install the basic packages (required when qmamba is initialising the root prefix) into the `clone` environment
5. Install all the required modules from the `kx` channel into the `clone` environment (with their dependencies coming from `conda-forge`)
6. The mamba package cache (located in the in the root prefix) contains a number of `urls.txt` files which list the full URL to each `.conda` file that was installed.  Iterate through these and download all the required packages to a local directory.
7. Create an environment called `index` and install `rattler-index`
8. Using `rattler-index`, index the local directory of `.conda` files to make it into a proper conda channel.  This indexing also applies the `conda-forge-repodata-patches` so that any `.conda` files sourced from `conda-forge` behave in the exactly the same way when used from the cloned channel as they would if used from `conda-forge` directly.



## Limitations

This approach was intentionally designed to maximise compatibility between packages in the the cloned channel.

In particular, if the dependency resolution at step (5) succeeds, it guarantees that any or all of the modules can be installed concurrently from the cloned channel to a single user environment without issues.  

However, it also has some drawbacks and limitations.

### Only a single version of each module is cloned

When installing the required modules to the `clone` environment only a single version of each is installed (even when the `kx` channel has multiple versions of a given module).  This allows mamba greater flexibility in selecting a particular version of each module when resolving the dependencies.  

However, if a particular version of a given module is required then this can be done by including a [version specifier](../docs/learning-more.md#specifying-package-versions) (remembering to quote the module/specifier command line argument).

### Dependency resolution failure

Particularly when the `--all` option is used (or a large number of modules were specified) the dependency resolution at step (5) may fail, i.e. the complete set of module cannot be installed together into the `clone` environment without conflicts.  If possible this should be avoided by limiting the list of modules to only those required and removing any unnecessary version specifiers.

However, if that isn't possible then `clone.sh` will automatically fall back to an alternative strategy.  Rather than installing all the required modules into the same `clone` environment, each module is installed separately into a different environment thus avoiding any dependency resolution occurring between modules.  The cloned channel is then created by downloading and indexing the `.conda` files used across all these environments.

Whilst this allows all the required modules to be cloned, inevitably there will be incompatibles between some modules in the cloned channel.  Particular permutations of modules will not install concurrently from the cloned channel to a single user environment without conflicts.  However, if appropriate the user can still install the conflicting modules into different environments.

