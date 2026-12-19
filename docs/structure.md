# ATSG folder structure

Where each kind of file lives. New folders are added here before they are
used.

## Layout

```
ATSG/
  CLAUDE.md
  docs/                       agreed conventions, formats and this structure
  data/                       input data shared by programs
    airspace.txt              airspace description (pseudo-AIP)
  toolchain/                  crate atsg_toolchain: versions and build switches
    alire.toml                exact versions of toolchain and libraries
    build_switches.gpr        compiler and binder switches shared by all Ada programs
  modules/                    Ada programs with no more specific group
    aip_to_json/              converts the pseudo-AIP airspace description to JSON
      alire.toml
      aip_to_json.gpr         builds the program
      aip_to_json_tests.gpr   builds the tests
      src/                    sources and their tests
  hmi/                        air situation display (HTML, JavaScript)
    index.html
    *.js, *.test.js
    airspace.json             generated, not committed
```

## Ada programs

- Each program has its own folder and is its own Alire crate.
- Code shared by several programs becomes a library crate of its own, used
  through a path pin in `alire.toml`.

## Toolchain and versions

- All Ada programs build with identical versions of the compiler, the build
  tool and the libraries.
- The exact versions are written only in `toolchain/alire.toml`. A version
  changes there and nowhere else.
- Every Ada program depends on the crate `atsg_toolchain` through a path pin
  to `toolchain/`.
- A program lists each library it uses directly with any version (`"*"`);
  the exact version comes from `atsg_toolchain`.
- Compiler and binder switches (all warnings, warnings as errors, style
  checks) are defined once in `toolchain/build_switches.gpr`. Programs use it
  by name, without a path.
- Each crate's resolved dependencies, `alire/alire.lock`, are committed.

## Tests

- Tests sit beside the code they test, not in a separate folder.
- Ada: the tests of package `P` are its child package `P.Tests`, in files
  `p-tests.ads` and `p-tests.adb`. They use AUnit.
- Ada: each program has two project files over the same sources. The program
  project names its main, so only the program's own sources are built into
  it. The tests project builds the test runner and is the only one that uses
  AUnit.
- JavaScript: the tests of `name.js` are in `name.test.js`, run with Node's
  built-in test runner (`node --test`).
- Departure from the Alire default, which keeps tests in a separate `tests/`
  crate: `alr test` is not used; tests are built and run from the tests
  project.

## Generated files

Build output (`obj/`, `bin/`, `alire/` except `alire/alire.lock`, `config/`)
and generated data (`hmi/airspace.json`) are not committed.
