# Designing {{PROJECT}}'s screens

Read this before you add or change anything a user sees. It holds the rules that apply to every
screen, today. The decisions behind them, and the full token and component specs, are in the design
that set the look; the approved mockups sit next to it in `docs/design/NNNN-name/`.

This file is living: unlike a design, it is edited as the product grows. **When the maintainer
corrects the same thing twice, the correction becomes a rule here**, in the PR that fixes it.

<!-- PORT: If the project has no settled look yet, keep this file to the generic rules below and
propose a design-language spike: mockup rounds with the maintainer (WORKFLOW.md §3) that end in a
design and the tokens. Do not invent a look. -->

## The look in one paragraph

<!-- PORT: Colours, shapes, density and tone in a few sentences, as the maintainer describes them. -->

## Rules

### Values

1. **Tokens only.** A screen or component never writes a colour, font size, font family, spacing,
   radius or duration as a literal. It reads the theme. Layout-only values (`flex: 1`,
   percentages, a component's own fixed size) are fine.
2. **Roles, not palette.** Only the tokens file reads the palette. If no role fits, add one there,
   with its contrast checked by a test.
<!-- PORT: Name the tokens file and how screens read the theme. -->

### Components

3. **Compose, don't style.** A screen is built from the shared components. If one is missing, add it
   there, with its states and tests, instead of styling a view in place.
4. **Every interactive element has a role and an accessible name**, and exposes its state
   (disabled, selected, busy).

### Colour and emphasis

5. **One primary action per screen.** Everything else is visually secondary.
6. **The accent is rare.** It marks the primary action, links and focus, and the few places the
   design names; selected rows, headers, icons and borders are neutral.

### Text and layout

7. **Nothing that holds text has a fixed height.** Use a minimum height and padding. Truncate only
   where an ellipsis means something (a title, a preview).

### States

8. **Design every state, not just the happy one.** Before a screen is done, it handles, and its PR
   shows: empty, loading, error, offline, a very long title or message, the largest text size, and
   dark.

## Checking your screen

Agents write UI blind unless they look. Before you mark a PR that changes a screen ready:

1. **Run it.**
   <!-- PORT: The commands that run the project on each platform it ships on, and how to run it
   without a real backend (a demo or fixture mode) if there is one. -->
2. **Screenshot it** in light and dark, on every platform the screen ships on, and at the largest
   text size where the platform has one.
3. **Put it next to the mockup** it implements, if there is one, and list every difference you see:
   spacing, alignment, weight, colour, radius, a missing state. Fix them, or say in the PR why one
   stays. Where a mockup's exact value differs from a token, the token wins; the mockup decides
   layout, hierarchy and look.
4. **Check the rules above** one by one.
5. **Put the screenshots in the PR description**, next to the mockup.

## Designing something new

For a new screen or a new pattern (not a screen assembled from existing components):

1. **Mock it first, in static HTML,** on the real token values, with flexbox and system fonts, so
   the build can match it. Show two or three genuinely different options to the maintainer, not
   one layout with small variations.
2. **Show them in a private design canvas** when your session has one, and in local files only when
   it does not. In a design canvas the maintainer sees the options side by side, opens them on any
   device, and comments on a spot instead of describing it.
3. **Check every render before the maintainer sees it.** Render each option in a headless browser,
   at every size it shows and in light and dark, and look at the images. Layout bugs show up in the
   render, not in the HTML.
4. **The maintainer picks or mixes.** Iterate on the static mockup, which is cheaper than iterating
   on code.
5. **Commit the chosen mockup** next to the design that uses it, and have the tasks cite it:
   - its HTML as a plain static page, with none of the design canvas's controls or scripts;
   - a PNG rendered from that HTML, in light and in dark;
   - then render the files you are about to commit once more and compare them with what the
     maintainer chose. Fix any difference before you commit.

A screen built entirely from existing components needs one mockup, or none if the design's text is
enough.
