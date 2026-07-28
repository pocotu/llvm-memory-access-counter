# LLVM Memory Access Counter

Software coding challenge for the **Implementation of Tightly-Coupled
Data-Flow Integrity in RISC-V** mentorship.

The project implements a small LLVM pass plugin in C++. The pass visits every
defined function in a module, counts LLVM `load` and `store` instructions, and
prints per-function and module totals.

## Requirements

- Linux
- LLVM and Clang development packages (a recent matching version)
- CMake 3.20 or newer
- A C++17 compiler
- Bash

On Ubuntu, the required package names depend on the LLVM version. For example,
for LLVM 18 the tools are commonly available as `clang-18`, `opt-18`,
`llvm-config-18`, and `llvm-18-dev`.

## Project structure

```text
.
|-- CMakeLists.txt
|-- examples/
|   `-- sample.c
|-- scripts/
|   `-- run.sh
`-- src/
    `-- MemoryAccessCounter.cpp
```

## Build and run

If the default `clang`, `opt`, and `llvm-config` commands belong to the same
LLVM installation:

```bash
chmod +x scripts/run.sh
./scripts/run.sh
```

For versioned LLVM tools, specify the commands explicitly:

```bash
CLANG=clang-18 \
OPT=opt-18 \
LLVM_CONFIG=llvm-config-18 \
./scripts/run.sh
```

The script performs the following steps:

1. Checks that the required tools are available.
2. Builds the LLVM pass plugin with CMake.
3. Compiles `examples/sample.c` to unoptimized LLVM IR.
4. Loads the plugin with `opt` and runs `memory-access-counter`.
5. Saves the printed counts to `build/output.txt`.

Example output from this challenge run:

```text
[MemoryAccessCounter] update_value: loads=6, stores=3
[MemoryAccessCounter] main: loads=0, stores=2
[MemoryAccessCounter] module total: loads=6, stores=5
```

The exact counts can vary across Clang versions because the unoptimized LLVM IR
is not guaranteed to be identical. The pass counts the instructions that are
actually present in the generated module.

Tested with:

- LLVM/Clang 21.1.8
- CMake 4.2.3
- GNU C++ 15.2.0

## Implementation notes

Function declarations are skipped because they do not contain instructions.
The pass does not modify the module, so it returns
`PreservedAnalyses::all()`.

## Documentation

A short PDF explanation is included in `docs/` as supporting documentation.
The source files and `scripts/run.sh` are the primary challenge deliverables.

