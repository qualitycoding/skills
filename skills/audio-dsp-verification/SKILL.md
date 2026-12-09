---
name: audio-dsp-verification
description: Use when implementing or testing audio DSP, synthesis, physical-model or waveguide engines, filters, pitch trackers, or render and analysis scripts (domain:audio), especially feedback loops, gain staging, FFT filtering and loudness or realism thresholds.
---

# Audio DSP verification

Details and numbers: see the source lessons; this body keeps only the rules.

1. **Gain staging**: a peak above 1.0 printed by a render is an engine defect. Put master gain and soft clip or limiter in the shipped path and assert worst-case simultaneous-hit peak <= 1.0 through that path before any normalising helper. Write analysis inputs as float32 and print each render's unclipped peak.
2. **Feedback loops**: write decay as loss per pass divided by pass length in samples; state the time unit beside each gain constant. For coupled loops audit the worst eigenmode, add a bounded-state limit, and prove finiteness with a hostile sweep (many voices, high pitch, long hold).
3. **Measurement helpers**: validate each on a synthetic signal with a known answer (impulse for latency, known onset for attack). Record diagnostics at the resolution they are consumed; a bit-identical run of samples is a staircase, not a signal.
4. **FFT filtering**: zero-pad to signal plus impulse-response length, or filter in the time domain; otherwise loud ends wrap onto onsets.
5. **Pitch trackers**: validate on a hand-labelled segment of the real material; treat isolated octave or fifth jumps as tracker errors.
6. **Stochastic stages**: test band power against an independently computed target (within 1 dB).
7. **Thresholds**: check a frozen realism or loudness target is attainable against the reference data and the instrument type (percussive hits cannot hold a fixed RMS).
8. **Spikes before tests**: before freezing a DSP assumption, run boundary inputs and a pitch-matched architecture spike (filter corners, bandwidth limits) and keep their outputs.
9. **Oracles**: compute the measured quantity on the source's own worked case and on a synthetic signal with the dynamic range of the real material (a strong low partial at least 60 dB above the measured band); both must reproduce the known answer. Bounds are physical plausibility limits, never expected operating ranges.
10. **Rendered tests**: write every routing field (channel, string) explicitly and confirm the engine's choice with its inspection function on the exact events before freezing an expected value.
11. **Direction of effect**: for each threshold on a physical mechanism, write its sign or monotonicity from first principles in the test comment and check the asserted inequality has that sign before calibrating the magnitude.
12. **Filters from analog parameters**: compute pole radius over the full accepted sample-rate range and parameter corners, and clamp any prewarp or warp frequency below Nyquist (for example at 0.49 x the sample rate).
13. **Listening bundles**: every file derived from a source recording is checked in a frozen test against an independently decoded and resampled source (correlation >= 0.99) before a round is issued; clips are cut at an onset detected in the audio, with the onset asserted; calibration and held-out sets are compared for spectral balance at matched pitch; a cue a listener names is measured at a resolution finer than its duration (1 ms for a 10 ms event) on reference and candidate before the engine changes; a relative level is calibrated in at least two structurally different configurations against measured output.

Detection: `grep -n norm render_*.cpp` shows normalisation only after the peak assertion; `scripts/check_engine_finiteness.py`-style sweep exits 0; pole radius is printed for the corner parameters at 44.1 kHz and 192 kHz; each measurement helper names its synthetic validation case.

Sources: L-20261008T173530Z-gain-staging-masked-by-normalising-renderers, L-20261009T120001Z-wav-writer-clipped-baseline-before-analysis, L-20261122T120000Z-passive-coupled-strings-run-away, L-20261122T030000Z-waveguide-loop-gain-per-pass, L-20261004T162214Z-dsp-test-measured-wrong-quantity, L-20261122T031000Z-block-end-capture-staircase, L-20261008T010500Z-circular-fft-filter-fakes-onsets, L-20261004T162219Z-pitch-tracker-octave-errors, L-20261009T120012Z-residual-noise-level-41-db-low-found-only-by-spectrogram, L-20261105T215000Z-fixed-loudness-target-impossible-for-percussion, L-20261104T014600Z-spike-caught-filter-and-bandwidth-defects, L-20261113T210500Z-comb-check-measured-standing-wave-ratio, L-20261120T090000Z-oracle-premise-not-run-on-the-tests-actual-input, L-20261120T120000Z-v1-test-encoded-an-impossible-direction, L-20261120T150000Z-bilinear-prewarp-unguarded-near-nyquist, L-20261203T101000Z-blind-pair-reference-sample-rate-mislabelled, L-20261203T101100Z-blind-pair-clip-cut-at-midi-time-not-onset, L-20261203T101200Z-reference-sets-differ-in-recording-configuration, L-20261203T101300Z-coarse-onset-metrics-hid-the-heard-cue, L-20261203T101400Z-level-estimate-ignored-a-downstream-stage.
