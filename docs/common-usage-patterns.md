# Common Usage Patterns



## Cloning an environment

Once you have setup an environment and installed the required packages, it may be necessary to recreate that same environment elsewhere (on another machine, etc.), for example:

1. If you are moving an application from dev to prod
2. To distribute the environment to other users
3. To help with debugging issues with an environment such as dependency conflicts

QMamba provides APIs which facilitate this.



### Original environment

Check what is installed in the environment which is to be cloned:

```bash
q)qmamba.list[]
List of packages in environment: "/home/neal/qx/root/envs/test"

  Name           Version  Build       Channel
───────────────────────────────────────────────────
  _openmp_mutex  4.5      20_gnu      conda-forge
  libgcc         16.2.0   ha9f2e26_5  conda-forge
  libgcc-ng      16.2.0   h69a702a_5  conda-forge
  libgomp        16.2.0   he0feb66_5  conda-forge
  libprotobuf    3.21.12  hfc55251_2  conda-forge
  libstdcxx      16.2.0   h934c35e_5  conda-forge
  libstdcxx-ng   16.2.0   hdf11a46_5  conda-forge
  libzlib        1.3.2    h25fd6f3_3  conda-forge
  q-kx-protobuf  2.0.0    hb0f4dca_0  kx
```



### Exporting the environment

[qmamba.env.export](reference.md#envexport) is used to output the environment specification in a yaml format:

```yaml
q)-1 qmamba.env.export[];
name: test
channels:
  - conda-forge
  - kx
dependencies:
  - _openmp_mutex=4.5=20_gnu
  - libgcc=16.2.0=ha9f2e26_5
  - libgcc-ng=16.2.0=h69a702a_5
  - libgomp=16.2.0=he0feb66_5
  - libprotobuf=3.21.12=hfc55251_2
  - libstdcxx=16.2.0=h934c35e_5
  - libstdcxx-ng=16.2.0=hdf11a46_5
  - libzlib=1.3.2=h25fd6f3_3
  - q-kx-protobuf=2.0.0=hb0f4dca_0

prefix: "/home/neal/qx/root/envs/test"
```

Note that the versioning information on every package is locked to a specific version and build.  Therefore when another environment is created using this specification the exact same versions of every package will be used.

The yaml can either be written to file using `0:` or [qmamba.env.export](reference.md#envexport) provides a ``` `TO_FILE ``` option which does this directly:

```bash
q)qmamba.env.export (enlist `TO_FILE)!(enlist "env.yaml")
q)\ls -l env.yaml
"-rw-r--r-- 1 neal neal 384 Sep 17 21:04 env.yaml"
```



### Creating the new environment

With this specification another environment can be created which will be an exact clone of the original:

```
q)qmamba.create "test_clone"
Empty environment created at prefix: /home/neal/qx/root/envs/test_clone
q)qmamba.activate "test_clone"
Activated environment at prefix: /home/neal/qx/root/envs/test_clone
q)qmamba.install (enlist `FILE)!(enlist enlist "env.yaml")
conda-forge/linux-64                                        Using cache
conda-forge/noarch                                          Using cache


Transaction

  Prefix: /home/neal/qx/root/envs/test_clone

  Updating specs:

   - _openmp_mutex=4.5=20_gnu
   - libgcc=16.2.0=ha9f2e26_5
   - libgcc-ng=16.2.0=h69a702a_5
   - libgomp=16.2.0=he0feb66_5
   - libprotobuf=3.21.12=hfc55251_2
   - libstdcxx=16.2.0=h934c35e_5
   - libstdcxx-ng=16.2.0=hdf11a46_5
   - libzlib=1.3.2=h25fd6f3_3
   - q-kx-protobuf=2.0.0=hb0f4dca_0


  Package          Version  Build       Channel           Size
────────────────────────────────────────────────────────────────
  Install:
────────────────────────────────────────────────────────────────

  + _openmp_mutex      4.5  20_gnu      conda-forge     Cached
  + libgcc          16.2.0  ha9f2e26_5  conda-forge     Cached
  + libgcc-ng       16.2.0  h69a702a_5  conda-forge     Cached
  + libgomp         16.2.0  he0feb66_5  conda-forge     Cached
  + libprotobuf    3.21.12  hfc55251_2  conda-forge     Cached
  + libstdcxx       16.2.0  h934c35e_5  conda-forge     Cached
  + libstdcxx-ng    16.2.0  hdf11a46_5  conda-forge     Cached
  + libzlib          1.3.2  h25fd6f3_3  conda-forge     Cached
  + q-kx-protobuf    2.0.0  hb0f4dca_0  kx              Cached

  Summary:

  Install: 9 packages

  Total download: 0 B

────────────────────────────────────────────────────────────────


Confirm changes: [Y/n]
Y

Transaction starting
Linking libgomp-16.2.0-he0feb66_5
Linking libzlib-1.3.2-h25fd6f3_3
Linking _openmp_mutex-4.5-20_gnu
Linking libgcc-16.2.0-ha9f2e26_5
Linking libstdcxx-16.2.0-h934c35e_5
Linking libgcc-ng-16.2.0-h69a702a_5
Linking libstdcxx-ng-16.2.0-hdf11a46_5
Linking libprotobuf-3.21.12-hfc55251_2
Linking q-kx-protobuf-2.0.0-hb0f4dca_0

Transaction finished
```



### New environment

Check what is installed in the new environment:

```
q)qmamba.list[]
List of packages in environment: "/home/neal/qx/root/envs/test_clone"

  Name           Version  Build       Channel
───────────────────────────────────────────────────
  _openmp_mutex  4.5      20_gnu      conda-forge
  libgcc         16.2.0   ha9f2e26_5  conda-forge
  libgcc-ng      16.2.0   h69a702a_5  conda-forge
  libgomp        16.2.0   he0feb66_5  conda-forge
  libprotobuf    3.21.12  hfc55251_2  conda-forge
  libstdcxx      16.2.0   h934c35e_5  conda-forge
  libstdcxx-ng   16.2.0   hdf11a46_5  conda-forge
  libzlib        1.3.2    h25fd6f3_3  conda-forge
  q-kx-protobuf  2.0.0    hb0f4dca_0  kx
```

Comparing the version and build numbers of every package confirms that it is an exact clone of the original environment.