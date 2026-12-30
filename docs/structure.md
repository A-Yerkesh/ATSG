# ATSG folder structure

Where each kind of file lives. New folders are added here before they are
used.

## Layout

```
ATSG/
  CLAUDE.md
  run_tests.sh                builds and runs the tests of all modules
  docs/                       agreed conventions, formats and this structure
  data/                       input data shared by modules
    airspace.txt              airspace description (pseudo-AIP)
    airspace.json             generated from airspace.txt, not committed
    routes.json               planned routes between aerodromes
  toolchain/                  crate atsg_toolchain: versions and build switches
    alire.toml                exact versions of toolchain and libraries
    build_switches.gpr        compiler and binder switches shared by all Ada modules
  modules/                    Ada modules with no more specific group
    aip_to_json/              converts the pseudo-AIP airspace description to JSON
      alire.toml
      aip_to_json.gpr         builds the module
      aip_to_json_tests.gpr   builds the tests
      src/                    sources of the module
      tests/                  tests of the module
  hmi/                        air situation display (HTML, JavaScript)
    index.html
    *.js, *.test.js
```

## Ada modules

- A module is one building block of ATSG: one Alire crate in its own
  folder, which builds one executable.
- All packages of a module are children of one root package named after
  the module, for example `Aip_To_Json.Coordinates`. The main procedure is
  the child `<Module>.Main`; the executable keeps the module's name.
- Code shared by several modules becomes a library crate of its own, used
  through a path pin in `alire.toml`.

## Air situation display

A browser does not let a page opened directly from disk read
`data/airspace.json`, so the display is opened through a local web server,
started in the root folder:

```
python3 -m http.server 8000 --bind 127.0.0.1
```

The display is then at `http://127.0.0.1:8000/hmi/`.

## Toolchain and versions

- All Ada modules build with identical versions of the compiler, the build
  tool and the libraries.
- The exact versions are written only in `toolchain/alire.toml`. A version
  changes there and nowhere else.
- Every Ada module depends on the crate `atsg_toolchain` through a path pin
  to `toolchain/`.
- A module lists each library it uses directly with any version (`"*"`);
  the exact version comes from `atsg_toolchain`.
- Compiler and binder switches (all warnings, warnings as errors, style
  checks) are defined once in `toolchain/build_switches.gpr`. Modules use it
  by name, without a path.
- Each crate's resolved dependencies, `alire/alire.lock`, are committed.

## Tests

- Tests stay close to the code they test: each module keeps its own tests
  in its own `tests/` folder, next to `src/`. There is no project-wide tests
  folder.
- Ada: the tests of package `P` are its child package `P.Tests`, in files
  `p-tests.ads` and `p-tests.adb` in `tests/`. They use AUnit.
- Ada: each module has two project files. `<module>.gpr` builds the
  module's executable and reads only `src/`, so test code cannot reach it.
  `<module>_tests.gpr` reads `src/` and `tests/`, builds the test runner and
  is the only one that uses AUnit.
- Ada: every module follows the same tests contract, so that tests are
  found without configuration:
  - the tests project is `<module>_tests.gpr` in the module's folder;
  - it builds the executable `bin/<module>_tests`;
  - the package `<Module>.Tests` collects the tests of all packages of the
    module, and `<Module>.Tests.Main` runs them;
  - the executable exits with code 0 if all tests pass, and with a non-zero
    code otherwise;
  - the executable runs in the module's folder. Tests that need an input
    file write its text from the test code into `obj/tests/`, which is
    build output, and read it from there.
- JavaScript: the tests of `name.js` are in `name.test.js`, run with Node's
  built-in test runner (`node --test`).
- `run_tests.sh` at the root builds and runs the tests of every module in
  `modules/` and the JavaScript tests in `hmi/`, and exits with a non-zero
  code if any of them fails.
- Departure from the Alire default, which makes `tests/` a separate crate
  with its own `alire.toml`: here `tests/` is a plain source folder of the
  tests project. `alr test` is not used; tests are built and run from the
  tests project.

## Generated files

Build output (`obj/`, `bin/`, `alire/` except `alire/alire.lock`, `config/`)
and generated data (`data/airspace.json`) are not committed.
