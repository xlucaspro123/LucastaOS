import importlib.util
import pathlib
import unittest

spec = importlib.util.spec_from_file_location("planner", pathlib.Path(__file__).resolve().parents[1] / "installer/storage-plan.py")
planner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(planner)

class PlanTests(unittest.TestCase):
    def test_exact_totals(self):
        for firmware in ("uefi", "bios"):
            for capacity, allocation in ((60,40),(240,100),(1000,980)):
                with self.subTest(firmware=firmware, capacity=capacity):
                    p = planner.plan(capacity, allocation, firmware)
                    self.assertEqual(sum(v["bytes"] for v in p["volumes"]), allocation*1000000000)
                    self.assertEqual(p["remainingGB"] + p["allocationGB"], capacity)
                    self.assertFalse(p["installationEnabled"])
                    self.assertEqual(p["operations"], [])
    def test_reject_invalid(self):
        for args in ((59,40,"uefi"),(240,39,"uefi"),(240,221,"uefi"),(240,100,"unknown"),(240,True,"uefi"),(240,40.5,"bios")):
            with self.subTest(args=args), self.assertRaises(ValueError):
                planner.plan(*args)

if __name__ == "__main__":
    unittest.main()
