---
name: juce-plugin-glue-checks
description: Use when writing or changing JUCE plugin code (processor, editor, parameter layout, CMake, juce::Decibels or other juce helpers, note or parameter tables) or diagnosing a JUCE UI display bug.
---

# JUCE plugin glue checks

1. Configure and build the glue before delivering it (`cmake -B build && cmake --build build`, or `g++ -fsyntax-only` against the pinned tag headers). If neither can run, write `NOT COMPILED` in README and reply and pin the JUCE tag.
2. Read the parameter names of each JUCE helper you pass a literal to: `juce::Decibels::decibelsToGain(x, minusInfinityDb)` takes dB as its second argument, not a linear floor. Keep a test asserting each signal-changing stage actually changes the signal, not just "no NaN".
3. Define every user-visible table (note labels, ranges, defaults) once and generate editor, parameter layout and docs from it; otherwise add a test comparing copies.
4. Before editing or diagnosing UI, read the current editor files and trace the displayed value from the drawing call to the write site; cite `file:line`.
5. Before writing a test that touches an existing class, open its header and one existing test that uses it, and copy the call pattern; do not write against a remembered API.

Detection: `grep -rn "decibelsToGain *(.*," Source/` second arguments are dB; README has `compiled with <compiler> against JUCE <tag>` or `NOT COMPILED`; a script comparing editor labels with processor mapping reports 0 mismatches.

Sources: L-20261008T173536Z-juce-glue-delivered-uncompiled, L-20261028T220000Z-decibelstogain-minusinfinity-misuse, L-20261008T173531Z-editor-note-labels-diverged-from-midi-map, L-20261009T092001Z-ui-code-edited-and-bug-diagnosed-without-reading-displayed-component, L-20261009T092002Z-note-routing-changed-twice-never-tabulated-key-to-hz, L-20261119T130100Z-test-written-against-guessed-processor-api.
