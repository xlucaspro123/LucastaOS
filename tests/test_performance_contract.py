import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]

class PerformanceContract(unittest.TestCase):
    def test_shell_syntax(self):
        subprocess.run(["bash", "-n", str(ROOT / "scripts/measure-live-performance.sh")], check=True)

    def test_snapshot_is_read_only(self):
        script = (ROOT / "scripts/measure-live-performance.sh").read_text()
        for forbidden in ("swapoff ", "swapon ", "mkfs.", "sysctl -w", "systemctl restart", "drop_caches"):
            self.assertNotIn(forbidden, script)
        for expected in ("/proc/meminfo", "/proc/swaps", "/proc/pressure/", "zramctl", "systemd-analyze"):
            self.assertIn(expected, script)

if __name__ == "__main__":
    unittest.main()
