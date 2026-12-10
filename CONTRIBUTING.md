# Contributing

Thanks for helping. Small, focused changes are the easiest to review.

## Quick path

1. Open an issue first for anything bigger than a small fix.
2. Follow the [README setup](README.md#setup) and make sure `swift test` passes.
3. Open a pull request using the template.

## Conventions

| Topic | Rule |
|-------|------|
| Architecture | Keep the hexagonal layers. Domain imports nothing; Application depends only on Domain; adapters live in Infrastructure; wiring happens in `App/Container`. |
| Tests | Write the test first and see it fail. New use cases and view model behaviour need tests. |
| Commits | [Conventional Commits](https://www.conventionalcommits.org), short subject, e.g. `fix(location): stop resending after clear`. |
| Docs | One brief line per type. Inline comments only explain a non-obvious *why*. |
| Strings | User-facing text goes in `App/Resources/Localizable.xcstrings`, in English and Spanish. |
| Project | Change `project.yml`, never the generated `Locus.xcodeproj`. |

## Checklist before opening a PR

- [ ] `swift test` passes.
- [ ] The app builds for an iPhone (`xcodebuild -scheme Locus -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build`).
- [ ] Changes touching the device were tried on a real iPhone, and the PR says which iOS version.
- [ ] No personal signing values in the diff: they belong in the ignored `Config/Signing.xcconfig`.

By contributing you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
