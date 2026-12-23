---
name: plugin-host-contract
description: Use when planning or testing an audio plug-in (VST3, JUCE, iPlug2) for export or release, before tests are designed, to fix what the host may rely on: sample rates, IDs, parameter meanings, channel layout, state sharing and threading.
---

# Plug-in host contract

A plug-in that passes its engine tests can still break in a host: missing host-facing accessors recurred (Critical, occurrences 2).

## Rules
1. Before designing tests, write the host contract as decisions, one line each: supported sample rates and behaviour outside them; parameter and plug-in IDs and their stability across re-exports; parameter value meanings and name length limits; channel layout and gain; per-instance versus shared state; which thread runs any non-audio work; what the audio callback may lock, allocate or wait on.
2. Give each contract item a named test in the traceability table.
3. Prefer designs with no cross-thread engine work at all.

## Detection
`DECISIONS.md` has a line for each contract item and `TRACEABILITY.md` names a test for each.

Sources: L-20261211T082500Z-plugin-host-contract-not-specified.
