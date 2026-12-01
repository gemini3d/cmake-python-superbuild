# CMake Python superbuild

Build recent version of
[Python from source](https://www.python.org/downloads/source/)
and Python prerequisite libraries using CMake ExternalProject and Autotools.
Tested with Python 3.11 ... 3.16.

This project is a thin use of CMake ExternalProject to build Python via Python project's Autotools scripts.
We must use ExternalProject instead of FetchContent because non-CMake packages may post-process the binary files and so FetchContent isn't suitable as we need the install step for the prerequisitess before Python.

The prerequisites that are auto-built if needed include:

* BZip2
* Expat
* FFI
* LZMA
* OpenSSL
* Zlib

## Build

One-step build and test:

```sh
cmake --workflow default
```

To have more fine-grained control over the build and installation, use the following commands:

```sh
cmake -B build --install-prefix=$HOME/python-local

cmake --build build
```

Optional: check that Python built-in libraries are working:

```sh
ctest --test-dir build -V
```

Install to the desired location

```sh
cmake --install build
```

That makes binaries including: ~/python-local/bin/[python3,pip3].
If the system has graphical capabilities, this built Python will work with Matplotlib, etc.

Typical config log for Linux with Python 3.15 just before install step is like the following.
In particular, lzma, ssl, zstd, and ctypes should not be missing.

```
The necessary bits to build these optional modules were not found:
_dbm                  _gdbm                 _tkinter
To find the necessary bits, look in configure.ac and config.log.

Checked 116 modules (37 built-in, 75 shared, 1 n/a on linux-aarch64, 0 disabled, 3 missing, 0 failed on import)
```

macOS for Python 3.15:

```
The necessary bits to build these optional modules were not found:
_gdbm
To find the necessary bits, look in configure.ac and config.log.

Checked 116 modules (37 built-in, 78 shared, 0 n/a on macosx-27.0-arm64, 0 disabled, 1 missing, 0 failed on import)
```

### Options

`-Dpython_jit=yes`
: (default no) builds Python with [JIT support](https://blog.python.org/2026/03/jit-on-track/). Available in Python 3.13 and newer.

`-Dfind=on`
: (default on) searches for these libraries and builds them if not present: `bzip2 expat ffi lzma ssl zlib`

[zlib-ng](https://docs.python.org/3.14/whatsnew/3.14.html#zlib)
is used to build Zlib if needed.

To use system OpenSSL while building other prerequisites:

```sh
cmake -Bbuild -Dfind=no -Dfind_ssl=yes
```

`-DCMAKE_BUILD_TYPE=Release`
: build Python itself with
[optimization](https://docs.python.org/3/using/configure.html#cmdoption-enable-optimizations)
(default on). Building Python with optimization takes longer--about 2 minutes on a Mac Mini M1.
Other libraries are always set to optimize.

Optionally, select Python release, version, *or* URL like:

`-Dpython_release="3.15"`
: select Python release to build, e.g. 3.15.

`-Dpython_version="3.16.0a2"`
: select Python Git tag to build.

`-Dpython_url="https://www.python.org/ftp/python/3.16.0/Python-3.16.0a2.tar.xz"`
: URL is automatically determined from the version, but can be overridden.

## Why?

1. Getting Python can be tricky for license-restricted users e.g. government and corporations.
2. Building Python can be an arcane process without the automation of a high-level build system CMake.

Python uses Autotools except for Windows where Visual Studio is used.
The libraries need to be built with specific options and the forums are full of suggestions for tweaking Python build scripts etc.
This CMake project elides those issues.

## standalone embedded Windows script

A separate CMake script for Windows-only that downloads and extracts a standalone embedded Python is at
[scripts/install-python.cmake](./scripts/install-python.cmake).

## Compilers

Tested on Linux and MacOS with compilers including:

* Apple Clang
* Linux: GCC
* Windows: Visual Studio 2022 and newer - Python 3.15 or newer is required for Visual Studio 2026

## Prereqs

Some low level prereqs aren't built by this superbuild:

* libtool: `dnf install libtool` or `brew install libtool-bin` or `apt install libtool-bin`
* libssl: requires Perl, `dnf install perl` or `brew install perl` for FindBin.pm

[OpenSSL](./Readme_OpenSSL.md): Python is compatible with a certain range of OpenSSL versions.

## Alternatives

* [Shell scripts](https://github.com/astral-sh/python-build-standalone) for reproducible Python builds; not CMake-based.
* [replace Python's Autotools scripts completely with CMakeLists.txt](https://github.com/python-cmake-buildsystem/python-cmake-buildsystem)
