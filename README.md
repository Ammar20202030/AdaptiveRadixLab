# AdaptiveRadixLab

A reproducible study of ternary-weight encodings and AVX-512 matrix-vector kernels, including validation and benchmark reports.

## Publication status

The public repository has been created. The complete audited v3 source archive is **not yet attached to this repository**; its upload is pending because the current browser upload session cannot access the workspace-mounted archive. Do not treat this repository as a complete source publication until `AdaptiveRadixLab_v3_audited.zip` and/or the extracted source tree appear here.

## Scope and limitations

This is a benchmark and validation study. It does **not** claim a novel processor architecture, a completed adaptive radix planner, production LLM inference, RTL/FPGA/ASIC implementation, or energy-efficiency results. Benchmark results must be interpreted with the platform and workload limitations documented in the reports.

## Local validation of the audited package

The archive currently available in the working environment was verified with:

- ZIP integrity check — passed.
- `python -m pytest -q` — 13 tests passed.
- `python -m compileall -q .` — passed.
- `make -C native test` — passed with AddressSanitizer and UndefinedBehaviorSanitizer on the tested AVX-512-capable host.

## Prior art

See [PRIOR_ART_REVIEW.md](./PRIOR_ART_REVIEW.md) for a dated review of related ternary encodings and SIMD kernels. The review identifies substantial overlap with recent published and upstream work; no novelty claim is made.

## License

The project package includes its `LICENSE` file. The complete package upload is pending.