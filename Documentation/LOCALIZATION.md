# ShowCue — Localization Architecture

**Status:** Binding architecture direction plus Technical Proposals and Open Decisions. Localization is not implemented.

Status labels follow [PROJECT_HANDBOOK.md](../PROJECT_HANDBOOK.md).

## Binding Decisions

### Languages and Catalogs

- English (`en`) is the initial UI language, reference language, and mandatory fallback.
- The HTML/CSS/TypeScript Controller UI uses one language-specific JSON catalog per supported language.
- Additional languages must be added through translation catalogs without changing UI components or application logic.
- All user-facing Controller UI text uses stable, language-independent translation keys.
- UI components must not contain hardcoded user-facing text.

### Lookup and Diagnostics

- Missing active-language entries fall back to the corresponding English entry.
- Missing English entries must produce a clear diagnostic during development and testing.
- The exact last-resort display behavior and diagnostic format are Open Decisions.

### Text Construction

- Variable interpolation must be supported from the beginning.
- Pluralization must be supported from the beginning.
- Date, number, and general locale-specific formatting are handled separately from translation lookup.
- Layouts must accommodate translations of differing lengths; fixed-width assumptions are not acceptable for localizable text.

### Layer Boundaries

- Core and Controller API return stable language-independent identifiers and structured parameters, not translated display strings.
- Presentation layers map identifiers and parameters to localized text.
- Native macOS UI may use Apple's platform-native localization resources separately from Controller UI JSON catalogs.

### Documentation

All project documentation is written in English. Existing documentation was translated without changing approved product or architectural decisions.

## Current Implementation

**Current Implementation:** no Controller UI, JSON catalogs, localization loader, locale formatter, native localized resources, or language-selection setting exists.

## Technical Proposals

The following are illustrative proposals, not approved schema or implementation requirements:

- A future Controller UI project could hold catalogs under a structure such as `Controller/src/i18n/locales/en.json`, with one file per locale. Directory names and placement remain open.
- Keys could use a namespace style such as `controller.playback.play.label` or `markers.error.tooClose`. Exact naming remains open.
- JSON might be flat or nested; no structure is selected.
- Named placeholders might be used for interpolation. Exact syntax remains open.
- Plural forms might use category-based entries compatible with `Intl.PluralRules`, but the representation remains open.
- Browser JSON loading and `Intl` facilities may be sufficient without a third-party library. This is a proposal; no dependency is approved.

## Open Decisions

- Exact JSON catalog schema and key organization.
- File granularity and namespace structure.
- Interpolation syntax and escaping rules.
- Pluralization representation and support for languages with additional categories.
- Whether more advanced message formatting is ever needed.
- Missing-English-entry diagnostic behavior in production.
- Locale selection, default behavior, and persistence.
- Final Controller UI project and catalog directory naming.
- Native macOS resource format and organization.
- Initial additional languages beyond English.

## Scope Boundaries

- Localization is not implemented.
- Error identifiers and state values must not be designed as translated strings.
- Marker time display (`hh:mm:ss,mmm`) is a data-format representation and is distinct from locale-specific date/time formatting.
- Localization does not alter playback, marker, Controller API, or storage rules.
