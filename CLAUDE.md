# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

HeadMusic is a Ruby gem for Western music theory. It provides a comprehensive toolkit for working with pitches, scales, intervals, chords, and musical analysis. The gem supports internationalization with translations in 6 languages, plus British English.

## Development Commands

### Essential Commands

`rake -T` lists the custom tasks.

```bash
bundle exec rake validate  # parallel tests without coverage, linting, security audit, code quality
bundle exec rake           # parallel tests WITH coverage (the default task, same as `rake spec`)
bundle exec rake spec:without_coverage  # parallel tests alone, as `rake validate` runs them
bundle exec rspec          # serial tests WITHOUT coverage, so a single file can run on its own
bundle exec rake coverage  # opens the last coverage report
bundle exec rake oracles   # only the specs checked against outside tools and files, each missing one saying how to set it up
```

### Git Etiquette

Commit when your judgment says the work is ready: a coherent, tested change, with one cause per commit where the work calls for it. You do not need to wait to be asked. Pushing, merging, and rewriting published history still wait for my go-ahead.

When composing git commit messages, follow best-practices. Describe the change itself — do not narrate the assistant's process in the message body. Attribution trailers (`Co-Authored-By`, `Claude-Session`) are added when the session's attribution setting asks for them.

This project uses a rebase flow and `main` as the mainline branch.

### Delegation

When running on Fable, hand mechanical multi-step work with a checkable outcome (story bookkeeping, board regeneration, bulk renames, fixture regeneration, locale sweeps) to a Sonnet or Opus subagent, and verify its result in the repo. Do small tasks inline, and keep design, review judgement, and music-theory decisions on the main model.

### Code Style, Linting, and Formatting

The project uses Standard Ruby for style enforcement. Always run linting after editing and before committing.

```bash
bundle exec rubocop -a
```

Always strip trailing whitespace from all lines being added or edited. Always include a blank line at the end of each file.

Do not use an assignment inside a condition.

### Testing

Tests are written in RSpec and located in the `/spec` directory, mirroring the `/lib` structure. The project requires 90% code coverage minimum. Coverage is opt-in: `rake spec` sets `COVERAGE=true`, and `spec_helper.rb` starts SimpleCov only then. `rake spec` and `rake validate` run the specs with `parallel_rspec`, one process per core, and SimpleCov merges the processes before checking the minimum. Both take `SPEC=path` to narrow the run. Each process writes its own status file, and the task folds them back into `spec/examples.txt`, so `rspec --only-failures` works after a parallel run. `rake validate` skips coverage to save time; run `rake spec` occasionally to check it. CI checks it on pushes to `main` and on pull requests.

## Architecture

### Module Structure

The codebase follows a domain-driven design with clear module boundaries:

1. **HeadMusic::Rudiment** - Core music theory elements
  - Abstract concepts: pitch, interval, scale, chord, key
  - Duration concepts (without visual representation)
  - Factory methods: `.get()` for most rudiments
  - Future: catalogs of articulations, ornaments, and dynamics

2. **HeadMusic::Notation** - Visual music notation and representation
  - Staff positions, lines, spaces, ledger lines
  - Musical symbols (ASCII, Unicode, HTML entities)
  - Clef placement and rendering
  - Notehead shapes, stems, flags, beams
  - Accidental placement rules
  - Future: ties, slurs

3. **HeadMusic::Instruments** - Instrument definitions
  - Instrument families and classification
  - Pitch ranges and transposition
  - Playing techniques
  - Score ordering

4. **HeadMusic::Content** - Musical composition representation
  - Compositions, voices, bars, positions
  - Voice events in context: note events and rest events (sounds + rhythmic value + position)
  - Uses HeadMusic::Time for temporal positioning

5. **HeadMusic::Time** - Temporal infrastructure
  - Clock positions (elapsed nanoseconds as source of truth)
  - Musical positions (bars:beats:ticks:subticks notation)
  - SMPTE timecode (hours:minutes:seconds:frames for video/audio sync)
  - Conductor: converts between clock time and musical position
  - Tempo and meter maps for tracking changes over time

6. **HeadMusic::Analysis** - Musical analysis tools
  - Diatonic intervals (quality + size)
  - Harmonic and melodic interval analysis
  - Consonance classification
  - Motion analysis (parallel, similar, contrary, oblique)
  - Pitch class sets and collections
  - Sonority and dyad analysis
  - Circle (of fifths) and interval cycles

7. **HeadMusic::Style** - Composition rules and guidelines
  - Counterpoint rules (species counterpoint guides)
  - Voice leading guidelines
  - Style analysis and guidelines
  - Historical traditions (medieval, renaissance, modern)

8. **HeadMusic::Utilities** - Shared helpers
  - Case conversion
  - Hash key utilities

### Key Design Patterns

- **Factory Pattern**: Most musical objects use `.get()` factory methods
- **Value Objects**: Immutable objects for musical concepts
- **Named Mixin**: Provides internationalization support
- **Delegation**: Extensive use of delegation for clean APIs

### Entry Points

Module loading order matters and is defined in `lib/head_music.rb`.

## Important Implementation Details

### Internationalization

The gem supports multiple languages through the HeadMusic::Named mixin:
- Translations in `lib/head_music/locales/`
- Languages: en, de, es, fr, it, ru, and en_GB for British spellings
- Use `I18n.locale = :de` to change language

### Testing Patterns

- Use `described_class` instead of hardcoding class names
- Test files must end with `_spec.rb`
- Shared examples in `spec/support/`
- `composition_context.rb` provides test utilities

**Never assert on console output.** Do not use `output(...).to_stdout` or `.to_stderr`. A library should not print to the console, so a spec that asserts it printed something is pinning behavior the gem should not have — and it makes the printing hard to remove later, because deleting the `puts` breaks a test that looks unrelated to the change.

Test the behavior the message was describing instead. When a fallback or recovery path is worth pinning, assert what it produces and that it does not raise:

```ruby
# Not this
it "prints a warning" do
  expect { staff }.to output(/Warning: Clef 'foo' not found/).to_stdout
end

# This
it "recovers from the unrecognized key instead of raising" do
  expect { staff }.not_to raise_error
end

it "prefers the instrument's clef over the generic fallback" do
  expect(staff.clef).not_to eq described_class.new("foo").clef
end
```

### Documentation Philosophy

This project deliberately deprioritizes formal documentation in favor of clear, comprehensive tests.

- **Tests serve as documentation**: RSpec specs demonstrate how to use the code
- **Comments explain "why", not "what"**: Only add comments when the implementation is surprising or non-obvious
- **No YARD documentation required**: The code should be self-explanatory through clear naming and test examples
- Documentation tools like `rake doc` and `rake doc_stats` exist but low coverage is intentional

### Code Style

- Ruby 3.3.0+ features are allowed
- Follow Standard Ruby style guide
- Prefer delegation over inheritance
- Always run `bundle exec rubocop -a` after editing ruby code

## Reference Documents

Domain reference materials live in `references/`.
Consult these when implementing or modifying style guidelines:

Consult the files in `references/` when implementing or modifying style guidelines. These contain pedagogical surveys with cross-source comparisons mapped to head_music's style guideline architecture.

Read `LEARNINGS.md` before planning or reviewing a story. It holds the lessons distilled from finished stories.

## Music theory and concepts

Please refer to MUSIC_THEORY.md for music theory domain knowledge.
