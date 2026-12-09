# Agent Guidelines for AscTile Deployment

## Purpose And Layout
- This repository builds and publishes development `pyasc-dev` wheels for the external `compiler-team-ru/pyasc` source; it does not contain the compiler or runtime implementation.
- `ci/` contains the Docker build recipe, exact target/toolchain pins, wheel-content checks, artifact provenance, publication logic, and stdlib `unittest` tests.
- `.github/workflows/` orchestrates the twelve-target wheel matrix, LLVM/toolchain archives, mirroring, and Pages. `README.md` is also the wheel package description.
- Read `README.md` before changing build inputs, supported targets, artifact contents, qualification, or publication behavior.

## Validation
- Run all tests from the repository root: `python3 -m unittest discover -s ci -p 'test_*.py'`.
- Run one test file: `python3 -m unittest discover -s ci -p 'test_publication.py'` (substitute the desired filename).
- Tests use the Python standard library; no project package installation, formatter, lint configuration, or separate typecheck command is configured.
- Full wheel qualification requires Docker and the workflow's native AArch64/x86_64 runners. CANN compile/model smoke tests are separate manual checks and are not performed by ordinary wheel builds.

## Architecture And Invariants
- `ci/toolchain.json` is the source of truth for CPython 3.9–3.14 on AArch64 and x86_64, digest-pinned `manylinux_2_28` images, native extension names, and the exact LLVM revision. Keep `ci/target.py` consumers and the `wheels.yml` matrix synchronized with it.
- `ci/build.sh` and `ci/check-wheel.py` assume container paths such as `/source`, `/recipe`, `/work`, and `/out`; they are not standalone host build commands.
- Wheel builds consume checksum-pinned LLVM archives rather than compiling LLVM. Preserve GCC/g++, `PYASC_SETUP_EXPERIMENTAL=1`, the NumPy 1.26.4 source-build fallback, and the glibc 2.28 ceiling unless deliberately changing the recipe and its evidence.
- Only the package description and required license notices may overlay upstream source. Do not patch compiler/runtime code or add build trees, caches, logs, SDKs, or unexpected files to wheels.
- Publication is fail-closed: all targets must share one exact source SHA, recipe digest, version, and run ID, and only the explicitly evidenced CPython 3.9 `dataclass(slots=True)` import incompatibility may be excluded. Other failures block publication.
- Never bypass checksum, wheel filename/tag, payload allowlist, clean-install/import, run-provenance, or post-PyPI byte-verification checks to make a release pass.

## Change Impact
- `ci/resolve.py:recipe_digest` hashes `.dockerignore`, `.github/workflows/wheels.yml`, `README.md`, and regular files directly under `ci/`; changes to these inputs intentionally invalidate retained-artifact reuse and publication markers.
- PyPI versions are immutable. Force builds require a new development version; retained artifacts from `publish_run_id` must be reused without rebuilding or mixing runs.
- Pin external actions and base images by immutable revision/digest, matching the existing supply-chain posture.
