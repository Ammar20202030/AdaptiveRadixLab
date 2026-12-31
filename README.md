# AdaptiveRadixLab

A reproducible study of ternary-weight encodings and AVX-512 matrix-vector kernels, including validation and benchmark reports.

## Publication status

The public repository has been created. The complete v3 source archive is **not yet attached to this repository**. The corrected package contains 38 files and is available in the ChatGPT workspace as `AdaptiveRadixLab_v3_completed.zip` (SHA-256: `5bd1c9b59b03ef78ed805e08fb10160e7403e3c7615bd95fffbc835e0c85da6a`). The connected GitHub interface can create text blobs, trees and commits, but it has no binary-attachment transfer path from the workspace file; the browser session cannot access that mounted file either. Do not treat this repository as a complete source publication until the archive or extracted source tree appears here.

## Scope and limitations

This is a benchmark and validation study. It does **not** claim a novel processor architecture, a completed adaptive radix planner, production LLM inference, RTL/FPGA/ASIC implementation, or energy-efficiency results. Benchmark results must be interpreted with the platform and workload limitations documented in the reports.

## Prior-art review

- [English prior-art and novelty review](./PRIOR_ART_REVIEW.md)
- [مراجعة السوابق البحثية والجِدّة](./PRIOR_ART_REVIEW_AR.md)

The review identifies substantial overlap with published and upstream work. No novelty claim is made.

## Local validation of the audited package

The archive currently available in the working environment was verified with:

- ZIP integrity check — passed.
- `python -m pytest -q` — 15 tests passed.
- `python -m compileall -q .` — passed.
- `make -C native test` — passed with AddressSanitizer and UndefinedBehaviorSanitizer under GCC 14.2 and Clang 17 on the tested AVX-512-capable host.
- Strict int32 byte-codec validation — float, boolean, string and out-of-range inputs rejected by tests.

## License

The project package includes its `LICENSE` file. The complete package upload is pending.