# AdaptiveRadixLab

A reproducible study of ternary-weight encodings, native CPU kernels, adaptive representation selection, and an exploratory Base-3 hardware datapath.

## Publication status

The public repository now contains the prior-art reviews plus the first hardware implementation slice: the streaming Base-3 RTL, its self-checking SystemVerilog testbench, Sky130HD design configuration, GitHub Actions EDA workflow, and verified ECP5/ASIC metric summaries.

**The complete AdaptiveRadixLab v4 source package is not yet mirrored into this repository.** The complete v4 archive is delivered separately in the ChatGPT conversation. Do not treat this GitHub repository as a complete source publication until the remaining Python, C++, benchmark, test, and report files have been added.

## Hardware CI results

[Latest successful GitHub Actions RTL/FPGA/ASIC run](https://github.com/Ammar20202030/AdaptiveRadixLab/actions/runs/52911803280)

- Icarus Verilog self-checking simulation — passed.
- Yosys ECP5 synthesis — passed.
- nextpnr-ecp5 out-of-context placement/routing — passed; estimated 217.06 MHz under a 100 MHz constraint.
- OpenROAD Flow Scripts Sky130HD RTL-to-GDS — passed; GDS generated.
- Sky130HD final report: 20,034.2 µm² standard-cell area, 38.05% utilization, 259.26 MHz estimated Fmax under a 10 ns clock constraint, 6.14 ns setup slack, and zero final detailed-route DRC errors.

Machine-readable reports:
- [ECP5 out-of-context result](./hardware/results/ecp5_ooc_summary.json)
- [Sky130HD ASIC result](./hardware/results/asic/asic_summary.json)

The GitHub Actions run also retains downloadable artifacts, including the placed ECP5 block and Sky130HD GDS/DEF/SPEF reports.

These are exploratory block-level implementation results. The ECP5 run is out-of-context and has no board I/O constraints or bitstream. The ASIC result is core-only with no pad ring, no fabrication, and no foundry signoff. The vectorless power estimate is not validated.

## Scope and limitations

This is a benchmark, validation, and hardware-prototype project. It does not claim a novel processor architecture, a production LLM runtime, a board-level FPGA product, fabricated silicon, or validated energy efficiency. See the full v4 reports for measurement methodology and limitations.

## Prior-art review

- [English prior-art and novelty review](./PRIOR_ART_REVIEW.md)
- [مراجعة السوابق البحثية والجِدّة](./PRIOR_ART_REVIEW_AR.md)

The review identifies substantial overlap with published and upstream work. No novelty claim is made.

## License

The complete v4 package includes its LICENSE file. The full source-tree mirror into this public repository remains pending.
