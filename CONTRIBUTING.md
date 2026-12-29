# Contributing to ShowCue

Thank you for your interest in contributing to ShowCue.

## Before You Start

- Read [CONCEPT_PAPER.md](CONCEPT_PAPER.md) for product goals and [PROJECT_HANDBOOK.md](PROJECT_HANDBOOK.md) for binding decisions, architecture, open questions, and current implementation status.
- Check existing issues and pull requests to avoid duplicate work.
- For larger changes, open an issue first to discuss the proposal.
- Do not present planned or proposed behavior as implemented.

## Language Conventions

- **All project documentation must be written in English**, including documents in `Documentation/`.
- **Code must be in English**: variable, function, class, and module names; file and directory names; paths; branch names; commit messages; code comments; and log and error messages.
- Do not use umlauts or special characters in identifiers, file names, or paths.
- Issues and pull requests may be written in German or English.

## Development Setup

The Swift package is located in `Core/`.

Before documenting or relying on build/test instructions, verify them against the actual repository. Current verified commands, executed from `Core/`:

```bash
cd Core
swift build
swift test
```

Verification snapshot: on 29 December 2026, run from `Core/`, `swift build` succeeded and `swift test` executed 17 tests with 0 failures. Re-verify before relying on these results after code changes.

`swift test` is not a verified command from the repository root. There is no configured lint, format, or typecheck script; do not assume or invent one.

## Workflow

1. Fork the repository and clone your fork.
2. Create a branch from `main`: `git checkout -b feature/short-description`.
3. Make changes in small, focused steps.
4. Run the relevant build and tests from `Core/`.
5. Update the latest `main` as appropriate for your branch.
6. Push your branch and open a pull request against `main`.

## Commit Messages

- Write in English using the imperative mood, for example `Add marker validation`.
- Keep the first line under 72 characters.

## Pull Requests

- Describe what changed and why.
- Link related issues, for example `Closes #12`.
- Update [PROJECT_HANDBOOK.md](PROJECT_HANDBOOK.md) and relevant `Documentation/` files when decisions, behavior, or implementation status change.
- Clearly distinguish Binding Decisions, Current Implementation, Technical Proposals, and Open Decisions.
- Indicate which verification commands were actually executed and their results.
- Do not claim checks passed if they were not run.

## AI Coding Tools

AI coding tools may be used. Agent instructions are in [AGENTS.md](AGENTS.md). Contributors remain responsible for reviewing generated changes before submission.

## License

By contributing, you agree that your contributions are licensed under the project license, GNU GPL-3.0-or-later. See [LICENSE](LICENSE).
