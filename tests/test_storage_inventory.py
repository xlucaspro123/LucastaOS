import importlib.util
import json
import pathlib
import subprocess
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("storage", pathlib.Path(__file__).resolve().parents[1] / "installer/storage-inventory.py")
storage = importlib.util.module_from_spec(spec)
spec.loader.exec_module(storage)

class StorageTests(unittest.TestCase):
    @patch.object(storage.subprocess, "run")
    def test_inventory(self, run):
        run.return_value.stdout = json.dumps({"blockdevices":[
            {"name":"vda","path":"/dev/vda","type":"disk","size":100000000000,
             "ro":False,"rm":False,"children":[
                 {"name":"vda1","type":"part","size":50000000000,"fstype":"ntfs","mountpoints":[None]}]},
            {"name":"loop0","type":"loop","size":100}]})
        result = storage.inventory()
        self.assertFalse(result["installationEnabled"])
        self.assertEqual(len(result["disks"]),1)
        self.assertEqual(result["disks"][0]["children"][0]["filesystem"],"ntfs")
        self.assertEqual(result["disks"][0]["children"][0]["mountedAt"],[])
        self.assertEqual(run.call_args.args[0][0],"lsblk")
        self.assertNotIn("shell",run.call_args.kwargs)
    @patch.object(storage.subprocess, "run")
    def test_empty(self, run):
        run.return_value.stdout = '{"blockdevices":[]}'
        self.assertEqual(storage.inventory()["disks"],[])
    @patch.object(storage.subprocess, "run")
    def test_failure_propagates(self, run):
        run.side_effect = subprocess.TimeoutExpired("lsblk",15)
        with self.assertRaises(subprocess.TimeoutExpired):
            storage.inventory()

if __name__ == "__main__":
    unittest.main()
