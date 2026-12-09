---
name: generated-output-surface-tests
description: Use when planning or testing a browser page, SVG or three.js generator, or other tool whose output a person prints, cuts, builds from or downloads (templates, drawings, derived files), including input validation ranges, bundled third-party libraries and error paths in page code.
---

# Generated output surface tests

A page that passes its unit tests can still print text off the sheet, show a stale drawing, omit a cutting instruction or build an enormous artifact. Each of these failed silently and was found only by a person.

## Rules
1. List every output surface of a page (drawing, table, text, download, URL). Give each a test that changes the inputs and checks the surface follows or is emptied.
2. For every output a person will cut or build from, list each physical instruction the research gives (tool direction, orientation, keep or waste side, datum) and require each on the output with a frozen test.
3. Test printed or drawn text by measuring its rendered box against the sheet in a real browser, not by its text content. Use a grid that includes the smallest and largest valid value of every input that scales the layout, and test each user-facing definition against the decision that defines it.
4. Before freezing validation rules, compute the output size at the edges of each input's valid range (a tiny angle can yield an unbounded size). Compute a derived artifact's size from the inputs before building it, and test the largest valid input for time, memory and the length of any value copied into a URL or file name.
5. For every resource a UI action opens (worker, GL context, object URL), write in the same step a test that forces a throw after acquisition and asserts the release and the visible fallback state.
6. For every bundled dependency whose licence requires a notice, add a step that copies the notice into the deployed output and a check that fails when it is absent from `dist/`.

## Detection
- A test per surface that edits an input and reads the surface; a browser test that asserts `getBoundingClientRect` inside the sheet at the grid corners.
- A test at the largest valid input finishes within a stated time and byte budget.
- `ls dist/` shows the licence notice files; a forced-throw test leaves no open resource.

Sources: L-20261204T210500Z-an-output-surface-kept-a-stale-design, L-20261204T210400Z-cutting-instructions-from-the-research-were-not-on-the-template, L-20261204T210300Z-svg-text-checked-by-textcontent-overflowed-the-sheet, L-20261204T233800Z-printed-text-legibility-recurred-for-small-branches, L-20261204T210800Z-unbounded-output-size-from-a-tiny-angle, L-20261204T233900Z-work-and-size-unbounded-before-the-cap-recurred, L-20261204T233700Z-failure-paths-in-page-glue-released-nothing, L-20261204T234000Z-bundled-library-licence-notice-missing-from-the-built-site.
