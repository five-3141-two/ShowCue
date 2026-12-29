# ShowCue — Controller API Proposal

**Status:** Conceptual architecture and Technical Proposal. The Controller API is not implemented.

This document separates approved boundary requirements from proposed API details. Status labels follow [PROJECT_HANDBOOK.md](../PROJECT_HANDBOOK.md).

## Binding Direction

**Binding Decision:** the Controller UI communicates with native ShowCue through a clearly defined Controller API.

- The HTML/CSS/TypeScript Controller UI is hosted in Apple WKWebView and is a client of the Controller API.
- Controller UI must not depend on internal Swift types or mpv implementation details.
- The API boundary must preserve future transport flexibility.
- Native Core owns playback application logic and domain rules; the Controller UI does not implement marker or playback business logic.
- Controller UI must not gain arbitrary filesystem access. Native file selection remains native and user-driven.
- External remote control through a browser on another device is a possible future extension, not a committed v1 feature.

The following are not binding API decisions:

- API versioning strategy.
- Request and response schemas.
- Event model and event names.
- State revision or synchronization mechanism.
- Request correlation and command identifiers.
- Error response structure and error-code catalog.
- Transport protocol.
- Cancellation protocol and asynchronous command lifecycle.
- Network access restrictions, authentication mechanisms, pairing, or encryption.
- Exact v1 command, event, and state fields.

These may be developed as Technical Proposals or resolved as Open Decisions.

## Current Implementation

**Current Implementation:** no Controller API, WKWebView host, Controller UI, session/controller coordination layer, or API validation exists.

No network server or remote client currently exists. This describes implementation scope and does not establish a binding prohibition on future network support.

## Architectural Boundary

A proposed relationship, not a binding package layout:

```text
Controller UI (HTML/CSS/TypeScript in WKWebView)
                    |
             Controller API boundary
                    |
      native application / session / Core
                    |
          internal playback integration
```

The Controller UI sends intent and renders state exposed by the API. It must not bypass the boundary to call Swift objects, libmpv, unrestricted filesystem APIs, or native functionality directly.

Separating Controller UI/API from internal playback implementation is binding. How that separation is organized internally, including whether a separately named Playback Interface exists, remains open.

## Topics Requiring Design

The following are **Open Decisions** or future **Technical Proposals**. They are listed to define scope, not to select an approach.

### Protocol and Versioning

How clients and native code identify compatible API versions, negotiate capabilities, reject incompatible requests, and evolve the contract.

### Messages and Correlation

Whether communication uses commands, queries, notifications, or another model; how requests are correlated with responses; how identifiers are represented and scoped.

### State and Events

What state the Controller UI needs, how snapshots are requested or delivered, how changes are represented, and whether ordering or revision mechanisms are required. No revision or synchronization design is approved.

### Errors and Validation

How invalid input, unavailable playback states, marker-rule violations, and engine failures are represented with stable language-independent identifiers and structured parameters. Error display belongs to localization/presentation layers. Exact structure remains open.

### Asynchronous Operations and Cancellation

Playback may report changes after delays. The approved product rule requires a new user command to terminate active marker navigation and invalidate pending actions from the previous operation. How the API expresses operation lifetime, cancellation, confirmation correlation, and stale-action rejection remains open.

### Transport and WKWebView Bridge

The local transport mechanism between WKWebView and native code is not selected. Candidate designs, security checks, validation rules, and limits are Technical Proposals. No network transport is selected or excluded as a future extension.

### Remote Access

Remote control from another device is a possible future extension, not a committed v1 feature. If pursued, its network transport, server architecture, authorization model, authentication, pairing, encryption, and access policy require explicit design and approval. No binding network-server prohibition is established by this document.

### Initial Scope

Which commands and read-only state are required for a first Controller UI is open. Candidate scope may be proposed later. File opening remains a native user action, and arbitrary host paths should not be required in API state.

## Implementation Constraints

**Binding Decision:** native validation must protect domain and playback operations regardless of which client invokes the API. Settings floors, marker constraints, and allowed commands must not rely solely on Controller UI validation.

The concrete validation architecture, bridge restrictions, message-size limits, content-security policy, navigation policy, and rate limiting are Technical Proposals or Open Decisions.

## Relationship to Security and Playback

- Security and isolation boundaries are summarized in [ARCHITECTURE.md](ARCHITECTURE.md).
- Localization keeps display strings out of the API; see [LOCALIZATION.md](LOCALIZATION.md).
- Playback behavior and keyboard commands are specified in [PROJECT_HANDBOOK.md](../PROJECT_HANDBOOK.md).
- Reverse-playback feasibility is tracked in [MPV_BACKWARD_FEASIBILITY.md](MPV_BACKWARD_FEASIBILITY.md).
