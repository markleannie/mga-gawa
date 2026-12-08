# Educational content review

All ten story packages, their vocabulary, and their quizzes require human
review by a Filipino-language educator before publication. A passing structural
test does not certify language accuracy, comprehension level, or educational
quality. The manifest and every story JSON carry
`review_status: pending_human_language_review`.

The [complete educator worksheet](CONTENT_AUDIT.md) reproduces every current
page, vocabulary entry, answer key, and cover for review. Generate it from the
repository root with `python3 tools/review_content.py --write-audit`.

## Recording an approval

After a Filipino-language educator has verified and corrected a package:

1. Keep the package ID and slug stable to retain the existing story's history.
2. Run `python3 tools/review_content.py --template story_001` for the edited
   package. This produces a blank review record plus source and asset digests.
3. Add the record under `review` in that package's JSON. Record the real reviewer,
   date in `YYYY-MM-DD` format, and verified reference links; mark each checklist
   item true only after its review is complete.
4. Set that package's `review_status` to `approved`. Changed source or asset
   bytes invalidate the approval and require a new review.
5. Advance the manifest content version for approved edits. Set the manifest's
   review status to `approved` only when every listed package has valid approval.
6. Run `python3 tools/review_content.py --require-approved` before release.

The tool validates recorded sign-off and content identity; it cannot perform
or certify a human language review. The signed-bundle workflow requires this
check. The development app continues to load pending packages for review.

| Package | Review status |
| --- | --- |
| story_001 | Pending human language review |
| story_002 | Pending human language review |
| story_003 | Pending human language review |
| story_004 | Pending human language review |
| story_005 | Pending human language review |
| story_006 | Pending human language review |
| story_007 | Pending human language review |
| story_008 | Pending human language review |
| story_009 | Pending human language review |
| story_010 | Pending human language review |

## Corrections made during stabilization

- `story_001`: corrected **pagong** from “waterfall” to “turtle,” replaced the
  waterfall definition with a shell-based animal definition, and replaced the
  mismatched example sentence.
- `story_001`: replaced the malformed **tapang** definition with “Lakas ng loob
  sa harap ng panganib o pagsubok.”
- Bumped the bundled content version so existing installations receive these
  corrections while retaining reading progress, bookmarks, and quiz attempts.

## Review checklist

- Check every story's title, narrative, sentence grammar, spelling, and ending.
  `story_001` contains questionable wording such as “bundan,” “sulayanin,” and
  “namagisingat.” Confirm the intended narrative rather than guessing replacements.
- Confirm each translation, definition, and example sentence with an educator
  and a suitable dictionary. Missing translations must remain missing until verified.
- Verify that vocabulary appears on the indicated page. Words without a page
  link belong only to the story-level glossary.
- Check every quiz question, answer key, and explanation against the reviewed
  narrative. Do not infer educational correctness from a valid answer index.
- Assess reading difficulty and age ranges after the language is corrected.
- Review artwork against the approved text; decorative cover scenes are not
  evidence of an event in the narrative.
- Record reviewer name, review date, verified sources, and approved content
  version before changing any review status to approved.
