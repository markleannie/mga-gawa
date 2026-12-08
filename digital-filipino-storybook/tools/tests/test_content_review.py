import importlib.util
from pathlib import Path
import unittest
import tempfile

module_path = Path(__file__).resolve().parents[1] / "review_content.py"
spec = importlib.util.spec_from_file_location("review_content", module_path)
review = importlib.util.module_from_spec(spec)
spec.loader.exec_module(review)


class ReviewRecordsTest(unittest.TestCase):
    def approved_fixture(self):
        # Test-only approval data; no bundled educational package is approved.
        story = {"title": "Test fixture", "pages": [{"content": "Fixture text"}],
                 "review_status": "approved"}
        story["review"] = {"reviewer": "Test fixture reviewer", "reviewed_on": "2026-10-12",
                           "sources": ["https://example.com/test-fixture"],
                           "checks": {key: True for key in review.CHECKS},
                           "content_digest": review.content_digest(story),
                           "asset_digests": {}}
        return story

    def test_pending_content_remains_pending(self):
        self.assertEqual(review.approval_errors({"review_status": "pending_human_language_review"}),
                         ["pending human language review"])

    def test_complete_record_covers_exact_content(self):
        story = self.approved_fixture()
        self.assertEqual(review.approval_errors(story), [])
        story["pages"][0]["content"] = "Changed fixture"
        self.assertIn("content changed after review", review.approval_errors(story))

    def test_checks_and_sources_are_required(self):
        story = self.approved_fixture()
        story["review"]["checks"]["vocabulary"] = False
        story["review"]["sources"] = []
        self.assertIn("review checklist incomplete", review.approval_errors(story))
        self.assertIn("missing verified reference links", review.approval_errors(story))

    def test_templates_never_approve_content(self):
        template = review.review_template({"title": "Fixture"})
        self.assertEqual(template["reviewer"], "")
        self.assertTrue(all(value is False for value in template["checks"].values()))

    def test_review_dates_match_the_runtime_calendar_date_contract(self):
        for date in ['20261012', '2026-02-31', '2026-10-12T00:00:00']:
            story = self.approved_fixture()
            story['review']['reviewed_on'] = date
            self.assertIn('missing or invalid review date', review.approval_errors(story))

    def test_artwork_changes_invalidate_approval(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            artwork = root / 'cover.webp'
            artwork.write_bytes(b'Test-only artwork fixture')
            story = self.approved_fixture()
            story['cover'] = 'cover.webp'
            story['review']['content_digest'] = review.content_digest(story)
            story['review']['asset_digests'] = review.asset_digests(story, root)
            self.assertEqual(review.approval_errors(story, root), [])
            artwork.write_bytes(b'Changed test fixture')
            self.assertIn('artwork or narration changed after review', review.approval_errors(story, root))


if __name__ == "__main__":
    unittest.main()
