---
name: boundary-input-validation
description: Use when writing or reviewing code that accepts values or structures from outside the process (a plug-in host, a file, typed text, a server request) or a server operation that parses text or runs a child process.
---

# Boundary input validation

Unchecked outside values reached an engine (High: NaN passed a `<`/`>` clamp), and new server operations skipped the checks the command line already had.

## Rules
1. For every value or structure that enters from outside, list at the boundary: NaN, both infinities, below and above the legal range, underflow to zero, and size or depth. Give each a refusal or a clamp, with a test.
2. Write a clamp as the negation of the accepted range (`!(v >= 0)`), because a clamp built from `<` and `>` lets NaN through.
3. Every server operation that takes text or a path goes through the same guard as the command line, before any XML or other parser reads it.
4. Every operation that runs a child process maps each failure type to an API error whose message is written for the person.

## Detection
- `grep -n "? 0 : (v > 1"` over the source finds no `<`/`>` clamp pattern.
- `grep -n "XDocument.Parse\|XElement.Parse"` shows no hit without a guard call above it.
- A test feeds NaN, infinity and a huge value to each boundary.

Sources: L-20261216T231500Z-numbers-from-outside-need-nan-range-and-size-checks-at-the-boundary, L-20261216T224000Z-new-server-ops-need-the-input-checks-of-the-cli-and-an-error-message.
