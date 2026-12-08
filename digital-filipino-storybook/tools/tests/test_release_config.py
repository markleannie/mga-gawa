"""Exercise signing-file serialization without any real keystore or secrets."""
import base64
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import textwrap
import unittest

ROOT = Path(__file__).resolve().parents[2]


class ReleaseConfigTest(unittest.TestCase):
    def signing_script(self):
        workflow = (ROOT / '.github/workflows/android-release.yml').read_text()
        return textwrap.dedent(workflow.split("python3 - <<'PY'\n", 1)[1].split('\n          PY', 1)[0])

    def test_properties_preserve_newlines_spaces_and_backslashes(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / 'mobile/flutter_app/android'
            root.mkdir(parents=True)
            env = dict(os.environ, KEYSTORE_BASE64=base64.b64encode(b'Test fixture key').decode(),
                       STORE_PASSWORD='Fixture value', KEY_ALIAS='upload', KEY_PASSWORD='Fixture\\password')
            result = subprocess.run([sys.executable, '-c', self.signing_script()], cwd=directory,
                                    env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            properties = (root / 'key.properties').read_text()
            self.assertEqual(len(properties.splitlines()), 4)
            self.assertIn('storePassword=Fixture\\ value', properties)
            self.assertIn('keyPassword=Fixture\\\\password', properties)
            self.assertEqual((root / 'upload-keystore.jks').read_bytes(), b'Test fixture key')

    def test_missing_secrets_fail_before_writing_signing_files(self):
        with tempfile.TemporaryDirectory() as directory:
            env = dict(os.environ, KEYSTORE_BASE64='', STORE_PASSWORD='', KEY_ALIAS='', KEY_PASSWORD='')
            result = subprocess.run([sys.executable, '-c', self.signing_script()], cwd=directory,
                                    env=env, capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn('Configure the four Android signing secrets', result.stderr)
            self.assertFalse((Path(directory) / 'mobile/flutter_app/android/key.properties').exists())


if __name__ == '__main__':
    unittest.main()
