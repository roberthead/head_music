<!--
metadata:
  created_at:   2026-11-29T17:20:09-08:00
  activated_at: 2026-12-02T15:46:22-08:00
  planned_at:
  finished_at:
  updated_at:   2026-12-03T10:20:00-08:00
-->

# Story: Eighteenth-Century Background Craft

## Summary

AS a student writing two-voice counterpoint in eighteenth-century style
I WANT the guide to notice poor craft as well as wrong notes
SO THAT a line with an augmented second, leaps one way that outline no chord, or two large leaps one way is faulted for each

## Acceptance Criteria

### Secondary items

Each has a page in Kennan and is measured on the fifteen inventions before it is adopted:

- The exceptions Kennan states are built first, and the item is judged on the marks that remain.
- Every remaining mark is read in the score. It is either a gap in the rule's definition, closed with a source, or a departure of Bach's.
- An item whose departures can be named is on by default, each departure pinned in the spec with its bar and a sentence. A mark on Bach is a finding and no veto.
- An item whose departures are an idiom, the same shape in several inventions or built into a subject, is behind an option that is off by default.
- An item that marks Bach throughout, where no option would make sense, is left out.
- An item with more than twelve remaining marks goes to Rob before it is adopted.

- Direct fifths and octaves, with the cadence excepted (p. 20). The species item marks the leading tone over 5 to 1 in the bass, which this guide requires.
- Parallel fifths and octaves inside the bar (pp. 47, 64)
- A halt in both voices at once (pp. 17, 28, 76), with the final cadence excepted. The rule is on p. 76: "Ordinarily a cessation of motion in both voices at the same time gives a static and undesirable effect", with "an occasional brief slackening" allowed. At a cadence inside the piece "at least one of the voices keeps the rhythm going" (p. 28). Fourteen of the fifteen inventions never pause more than a beat.
- The doubled leading tone on a strong beat (p. 23), read from the piece's key, with the doubling that both voices step through in contrary motion excepted. Two strong-beat cases in the fifteen inventions, No. 6 bar 32 and No. 12 bar 9, both where the music has probably left the home key; each is read in the score and pinned. The key finder's regions were measured and set aside: at its defaults it opens five inventions in the wrong key. A doubling on a weak beat reached by leap is measured while building.
- Two large leaps in one direction (p. 14). None in the inventions.
- The melodic augmented second (p. 12)
- Consecutive leaps in one direction that outline no chord (p. 13). The fixtures in the repository hold 57 such pairs, and every one outlines a triad, a diminished triad, or part of a seventh chord.

### All of it

- A line with an augmented second, a pair of leaps one way that outlines no chord, and two large leaps one way is faulted for each of the three
- No pinned Bach reading changes without the change being named in the spec
- Strings follow the `TAUGHT_LEAF_GUIDES` rule: secondary items render in English until [translate-shared-guide-text](translate-shared-guide-text.md)
- CHANGELOG entry under Unreleased

## Notes

Proposed on 2026-11-28 by the planner and the reviewer of [eighteenth-century-two-voice-counterpoint-guide](../done/eighteenth-century-two-voice-counterpoint-guide.md).

### Why it matters

The melody leaf holds `AllowEighteenthCenturyRhythmicValues` and `EndOnTonic` and nothing else. Neither leaf inherits the species cores, because every `MELODIC_CORE` item marks Bach. The reviewer's advice was to land this before a release note presents the guide as complete.

### Left out on purpose

`AvoidCrossingVoices`: Bach crosses in five of the fifteen inventions, and Kennan's only words on it are an exercise direction (p. 37).

### Known gap

A line that zigzags in fifths and sevenths still grades 1.0, since each leap turns back and nothing is outlined. The one item that would catch it, the stepwise proportion, marks the arpeggiated subject of Invention 10. Accepted on 2026-12-03.

### Already done

The dissonance tightenings the reviewer proposed were settled on 2026-11-29. A dissonance stepping into a phrase-final tritone is unresolved, and essential intervals are refused on strong beats. Refusing an essential interval at the edge of a phrase was measured and dropped: it marks Bach seven times, once in the final cadence of Invention 10.

### Measuring

The earlier measurements read Humdrum encodings of the fifteen inventions from a session scratchpad; none is in the repository.

Decided on 2026-12-03: all fifteen inventions are committed whole as fixtures, so that the counts are pinned in the everyday suite. The eleven that Mutopia marks Public Domain are built from its text; Nos. 6, 9, and 12 are transcribed independently from the Bach-Gesellschaft score; every one is checked note for note against Mutopia and Humdrum. The six excerpts stay. What was found that day:

- The Humdrum encodings (`github.com/humdrum-tools/inventions`, `kern/invenNN.krn`) say "Copyright 1994, David Huron. Rights to all derivative electronic formats reserved", so they are a check and never a fixture. The gem's kern reader parses all fifteen as they are.
- Mutopia marks eleven Public Domain (Allen Garvin: Nos. 2, 3, 4, 5, 7, 8, 10, 11, 13, 14, 15) and four Creative Commons Attribution-ShareAlike 3.0 (jeff covey: Nos. 1, 6, 9, 12). No. 1 in the repository is the gem's own transcription.
- The gem's LilyPond reader refuses all fifteen Mutopia files (2.11 syntax, variable assignments). After `convert-ly`, LilyPond 2.26 compiles fourteen of them; No. 3 fails.

## Implementation Plan

[to be filled in by /stories plan]
