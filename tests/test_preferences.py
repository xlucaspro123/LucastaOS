import json
import os
import pathlib
import subprocess
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]

class PreferencesTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = pathlib.Path(self.temp.name)
        self.env = dict(os.environ, XDG_CONFIG_HOME=str(self.root / "config"), XDG_DATA_HOME=str(self.root / "data"))
        self.config = self.root / "config"

    def run_script(self, script, *args, ok=True):
        p = subprocess.run([sys.executable, str(ROOT / "setup" / script), *args], env=self.env, capture_output=True, text=True)
        self.assertEqual(p.returncode == 0, ok, p.stderr)
        return p.stdout

    def test_settings_roundtrip(self):
        original = self.config / "macbar/settings.json"
        original.parent.mkdir(parents=True)
        original.write_text('{"unrelated":42}')
        self.run_script("settings-state.py", "Arial", "#123456", "light")
        self.assertEqual(json.loads(original.read_text()), {"unrelated":42})
        self.assertEqual(json.loads(self.run_script("settings-state.py"))["fontFamily"], "Arial")
        self.run_script("apply-setup.py", "--pending")
        result = json.loads(original.read_text())
        self.assertEqual(result["fontFamily"], "Arial")
        self.assertEqual(result["unrelated"], 42)
        self.assertFalse(result["darkMode"])
        self.run_script("apply-setup.py", "System", "#123456", "auto")
        self.assertNotIn("fontFamily", json.loads(original.read_text()))

    def test_bad_settings(self):
        self.run_script("settings-state.py", "Arial", "invalid", "light", ok=False)
        self.assertFalse((self.config / "lucasta/pending-appearance.json").exists())

    def test_invalid_font(self):
        p = self.root / "fake.ttf"
        p.write_bytes(b"not a font")
        self.run_script("import-font.py", str(p), ok=False)
        self.assertFalse((self.root / "data/fonts/lucasta-imported").exists())

    def test_real_font_import(self):
        font = subprocess.check_output(["fc-match", "-f", "%{file}", "sans-serif"], text=True).strip()
        self.assertTrue(font.lower().endswith((".ttf", ".otf")))
        name = self.run_script("import-font.py", font).strip()
        self.assertTrue(name)
        self.assertEqual(self.run_script("import-font.py", font).strip(), name)
        self.assertEqual(len(list((self.root / "data/fonts/lucasta-imported").iterdir())), 1)

if __name__ == "__main__":
    unittest.main()
