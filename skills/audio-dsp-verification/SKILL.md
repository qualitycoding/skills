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

Detection: `grep -n norm render_*.cpp` shows normalisation only after the peak assertion; `scripts/check_engine_finiteness.py`-style sweep exits 0; each measurement helper names its synthetic validation case.

Sources: L-20261008T173530Z-gain-staging-masked-by-normalising-renderers, L-20261009T120001Z-wav-writer-clipped-baseline-before-analysis, L-20261122T120000Z-passive-coupled-strings-run-away, L-20261122T030000Z-waveguide-loop-gain-per-pass, L-20261004T162214Z-dsp-test-measured-wrong-quantity, L-20261122T031000Z-block-end-capture-staircase, L-20261008T010500Z-circular-fft-filter-fakes-onsets, L-20261004T162219Z-pitch-tracker-octave-errors, L-20261009T120012Z-residual-noise-level-41-db-low-found-only-by-spectrogram, L-20261105T215000Z-fixed-loudness-target-impossible-for-percussion.
