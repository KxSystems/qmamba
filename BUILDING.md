# Building from source

Clone the repo:

```bash
git clone git@github.com:KxSystems/qmamba.git
cd qmamba
```

From the root of repo run:

```bash
./build.sh
```

This will build `libmamba-static` from source and build qmamba using that.  

The package is then created in the install directory under `./dist/qmamba` from where the install script can be run.

