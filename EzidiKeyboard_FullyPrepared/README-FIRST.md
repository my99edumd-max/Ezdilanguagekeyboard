# Ezidi Keyboard — prepared test package

This package is preloaded with the 32 visible Ezidi key labels recovered from the previous prototype,
the additional alphabet forms found in the user's alphabet reference, and the three supplied marks.

## What is preloaded
- Main layout: 11 / 11 / 10, with all 32 prior visible key labels in their previous order.
- Marks: 𐺫, 𐺬, 𐺭.
- Additional alphabet forms: 𐺃 𐺈 𐺎 𐺙 𐺛 𐺞 𐺰 𐺩 𐺅 𐺌 𐺓 𐺔 𐺖.
- Punctuation and symbol page defaults.
- GitHub Actions macOS build workflow template.

## Important mapping note
The recovered material contains the 32-key visible sequence and the extra letter forms, but not a verified
one-to-one mapping from each of the 32 keys to its double-tap alternate. The extra forms are preloaded
in `alternatePool`; the project does not invent pairings. Therefore double-tap alternate mappings remain
unassigned until a verified mapping is available. You do NOT need to retype the alphabet.

## Files
- `EzidiKeyboard/Shared/default-layout.json` — complete preloaded alphabet data.
- `EzidiKeyboard/KeyboardExtension/KeyboardViewController.swift` — native keyboard extension starter.
- `EzidiKeyboard/CompanionApp/` — configuration UI source.
- `.github/workflows/ios-build.yml` — macOS/Xcode build workflow template.
- `browser-preview.html` — local browser preview/tester for Windows, iPhone and iPad.

## Reality check
This is a prepared source-and-preview package with an XcodeGen project definition and a GitHub Actions simulator-build workflow, not a signed IPA. iOS keyboard extensions must be built,
signed and installed through Apple's app installation process. GitHub Actions can compile on macOS, but
signing for a physical device still needs Apple provisioning. This package has not been run through Xcode
in this environment, so compilation and device installation are not claimed as verified.

## Use on Lenovo
1. Extract the ZIP.
2. Open `browser-preview.html` in Edge/Chrome to inspect the preloaded keyboard and type in its chat box.
3. For the native keyboard, upload the folder to a GitHub repository and enable Actions.
4. Follow the build workflow output. Device installation requires signing/provisioning; simulator output is
   for simulator testing only.
