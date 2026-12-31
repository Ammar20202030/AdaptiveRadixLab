# Prior-Art and Novelty Review — 2026-12-31

## Executive finding

AdaptiveRadixLab v3 should be presented as an engineering benchmark/validation artifact, not as a novel ternary encoding or a new LLM inference engine. Public prior art now covers the major ideas represented in this repository: five-trit packing, ternary CPU kernels, ternary LLM inference, bitmap-plus-compacted-sign storage, and AVX-512/VNNI acceleration.

This review is a scoped literature and repository review, not a patentability opinion or an exhaustive systematic review.

## Closest prior art

### 1. BITCOS: bitmap plus compacted signs

Georganas, Heinecke and Dubey, *Breaking the 1.58-bit Barrier for Ternary LLMs*, arXiv:2609.16338 (14 September 2026):
https://arxiv.org/abs/2609.16338

The paper introduces BITCOS: a dense presence bitmap plus a compacted sign vector. It reports zero densities up to 51.5% across 29 ternary LLM checkpoints, storage of 2-z bits/weight, AVX-512 and AVX2 CPU unpacking, and GPU unpacking. It reports up to 1.28x GEMV improvement over a production 2-bit reference on its tested server CPU, while also showing that BITCOS can lose to simpler 2-bit decoding on an instruction-bound client CPU.

**Relevance:** This is a direct conceptual overlap with AdaptiveRadixLab's BitmapSign representation. The exact data layout, grouping, cursor handling, SIMD implementation and benchmark harness may differ, so this review does not assert code copying or exact implementation identity. However, bitmap-plus-compacted-sign storage itself is not a defensible novelty claim for this project.

The paper also provides a useful warning: reducing bytes per weight does not guarantee faster inference. Decode/instruction cost and the platform roofline determine whether the representation wins.

### 2. llama.cpp TQ1_0 and TQ2_0

Upstream format definitions:
https://github.com/ggml-org/llama.cpp/blob/master/ggml/src/ggml-common.h

The upstream code defines TQ1_0 at 1.6875 bits/weight, using five trits per byte plus tail packing and an fp16 scale; TQ2_0 is a separate two-bit format. The ternary formats were introduced in llama.cpp through PR #8151:
https://github.com/ggml-org/llama.cpp/pull/8151

**Relevance:** Five-trit base-3 packing is established prior art. AdaptiveRadixLab's 320-element scale-free row packing is a different storage contract, but not a new mathematical principle. Claims must describe the exact block layout and overhead rather than imply that base-3 packing itself is new.

### 3. AVX-512/VNNI ternary dot-product path in llama.cpp

PR #36217, opened 29 December 2026:
https://github.com/ggml-org/llama.cpp/pull/36217

At the review date, this PR is open and awaiting code-owner review; it is not merged. It proposes AVX-512/VNNI vec_dot paths for TQ1_0 and TQ2_0, including a TQ1_0 lookup-table/unpack path and VNNI dot-product instructions. The author reports parity and performance measurements on Ryzen 9 7950X3D and Qwen2.5-1.5B.

**Relevance:** This is a very close and current implementation-level comparator for the project's AVX-512/VNNI ternary matrix-vector work. Its status must be checked again before any publication or paper submission. The existence of an open PR is not evidence that the code has been accepted upstream, but it makes a broad novelty claim for ternary AVX-512/VNNI dot products untenable.

### 4. BitNet b1.58 and bitnet.cpp

Wang et al., *Bitnet.cpp: Efficient Edge Inference for Ternary LLMs*, ACL 2025:
https://aclanthology.org/2025.acl-long.457/
Code:
https://github.com/microsoft/BitNet

The work presents a practical ternary LLM inference stack with mixed-precision GEMM, ternary lookup-table and Int2-with-scale approaches, and reports end-to-end inference results.

**Relevance:** AdaptiveRadixLab is not an LLM inference engine and has no end-to-end model-quality or token-throughput evidence. It should not be compared to bitnet.cpp using isolated synthetic GEMV throughput alone.

### 5. Broader SIMD and low-bit inference work

llama.cpp contains multiple quantized dot-product implementations and architecture-specific dispatch paths. AVX-512/VNNI optimization of quantized matrix operations is an established engineering direction, not a new contribution by itself. For example:
https://github.com/ggml-org/llama.cpp/pull/32027

## Assessment of AdaptiveRadixLab v3

### What is supported by the available artifact

- Six encodings are represented in a common benchmark harness: Int8, TwoBit, BitPlane, Base3, BitmapSign and Hybrid.
- The code includes strict input/metadata validation and native row validation.
- The test suite checks canonical encoding and differential dot-product behavior.
- The supplied test run in the current environment passed: 13 Python tests, Python byte-compilation, and the C++ native test suite under ASan/UBSan.
- The supplied historical runs have cross-format checksum agreement and internally consistent summaries, as described in the validation report.
- The additional AMD run is L3-exceeding by working-set size, not a DRAM-only measurement.

### What is not established

- A new encoding principle or a new processor architecture.
- A genuinely adaptive runtime planner: the current representation choice is a fixed workload-label mapping, not a measured cost optimizer.
- End-to-end inference speed or quality on a real ternary LLM checkpoint.
- Superiority to BITCOS, bitnet.cpp, upstream llama.cpp or LIBXSMM under identical conditions.
- Energy efficiency, ASIC/FPGA feasibility, or silicon area.
- A DRAM-only bandwidth result from the L3-exceeding test.

### Internal results that need careful interpretation

The project’s own layout accounting reports a mixed-workload Hybrid row-buffer rate of 1.52047 bits/weight versus 1.64 for Base3 (about 7.3% lower). For a uniform one-third-zero workload, Hybrid is reported at 1.66499 bits/weight versus 1.64 for Base3, so Hybrid is not universally smaller. These are project-local accounting results, not evidence of an end-to-end inference win.

The AMD benchmark reports the same checksum across six formats, which supports functional consistency for that test. Its throughput numbers are not directly comparable to the BITCOS paper or llama.cpp PR #36217 because hardware, memory hierarchy, kernels, matrix sizes, activation formats, compiler settings and baselines differ.

## Defensible contribution statement

A defensible description is:

> AdaptiveRadixLab is a reproducible comparative harness for validating and measuring several ternary-weight storage layouts and AVX-512-oriented matrix-vector kernels, with explicit correctness checks, metadata validation, and bilingual technical reports.

Do not describe v3 as a novel ternary encoding, a new AI processor, a production LLM runtime, or an energy-efficient architecture.

## Recommended next research phase

1. Add direct interoperability with real ternary checkpoints and validate exact decoded weights/scales.
2. Implement BITCOS and upstream TQ1_0/TQ2_0 as first-class baselines, with faithful layouts and kernels.
3. Compare all formats on identical matrices, scales, activations, thread counts, compiler flags and CPU platforms.
4. Sweep measured zero density and sign distribution; include realistic checkpoint-derived distributions.
5. Separate L1-, L2-, LLC-resident and larger-than-LLC workloads; use performance counters to distinguish cache and DRAM traffic.
6. Add roofline analysis and instruction/byte accounting, not just aggregate Gweights/s.
7. Measure end-to-end decode on at least one real ternary model before making inference claims.
8. Add power measurement (RAPL or external meter) before making energy claims.
9. Replace the fixed representation table with a planner that predicts total cost from density, scale overhead, decode instructions, cache behavior and target hardware; validate predictions against held-out measurements.

## Review date and caveat

Reviewed 31 December 2026. The state of open pull requests, upstream code and papers can change. Recheck the cited repositories and paper versions before submitting a paper, filing IP, or making public novelty claims.
