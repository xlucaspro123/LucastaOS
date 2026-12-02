import importlib.util
import pathlib
import unittest

path = pathlib.Path(__file__).resolve().parents[1] / "scripts/parse-performance-report.py"
spec = importlib.util.spec_from_file_location("report", path)
report = importlib.util.module_from_spec(spec)
spec.loader.exec_module(report)

class ReportTests(unittest.TestCase):
    def test_memory(self):
        r = report.summarize("MemTotal: 8388608 kB\nMemAvailable: 6291456 kB\nSwapTotal: 4194304 kB\nSwapFree: 3145728 kB")
        self.assertEqual(r["usedEstimateMiB"], 2048)
        self.assertEqual(r["swapUsedMiB"], 1024)

    def test_impossible(self):
        with self.assertRaises(ValueError):
            report.summarize("MemTotal: 1024 kB\nMemAvailable: 2048 kB")

    def test_no_swap(self):
        self.assertEqual(report.summarize("MemTotal: 1024 kB\nMemAvailable: 512 kB")["swapUsedMiB"], 0)
