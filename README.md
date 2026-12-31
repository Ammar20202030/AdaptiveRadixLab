# AdaptiveRadixLab

A reproducible study of ternary-weight encodings and AVX-512 matrix-vector kernels, including validation and benchmark reports.

## Project package

The complete audited source package is provided in [`AdaptiveRadixLab_v3_audited.zip`](./AdaptiveRadixLab_v3_audited.zip). Extract the archive to access the Python codecs and benchmarks, native C++ kernels and tests, CI workflow, raw benchmark runs, and English/Arabic technical and validation reports.

## Scope and limitations

This repository is a benchmark and validation study. It does **not** claim a novel processor architecture, a completed adaptive radix planner, production LLM inference, RTL/FPGA/ASIC implementation, or energy-efficiency results. The benchmark results must be interpreted with the platform and workload limitations documented in the reports.

## Validation

The audited package was checked with:

- `python -m pytest -q` — 13 tests passed.
- `python -m compileall -q .` — passed.
- `make -C native test` — passed with AddressSanitizer and UndefinedBehaviorSanitizer on the tested AVX-512-capable host.

See `VALIDATION_REPORT.md`, `VALIDATION_REPORT_AR.md`, `TECHNICAL_REPORT.md`, and `TECHNICAL_REPORT_AR.md` inside the package for details.

## License

See the `LICENSE` file included in the project package.