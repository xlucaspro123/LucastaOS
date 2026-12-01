import importlib.util
import pathlib
import unittest

spec = importlib.util.spec_from_file_location("contract", pathlib.Path(__file__).resolve().parents[1] / "installer/lab-install-contract.py")
contract = importlib.util.module_from_spec(spec)
spec.loader.exec_module(contract)

class LabTests(unittest.TestCase):
    def setUp(self):
        self.request = dict(mode="simulation", target="disposable-virtual-disk", capacityGB=64, firmware="uefi")
    def test_valid(self):
        result = contract.validate(self.request)
        self.assertTrue(result["accepted"])
        self.assertFalse(result["installationEnabled"])
        self.assertEqual(result["operations"], [])
    def test_reject_real_target_and_write_mode(self):
        for changes in ({"target":"/dev/sda"},{"mode":"install"},{"capacityGB":True},{"capacityGB":39},{"firmware":"unknown"},{"extra":"unexpected"}):
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                contract.validate(dict(self.request, **changes))

if __name__ == "__main__":
    unittest.main()
