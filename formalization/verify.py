"""Check the exact real zero-set theorems and their kernel axioms."""
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parent
run = subprocess.run(["lake", "env", "lean", "lean/QuarticWitness.lean"], cwd=root,
                     text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
print(run.stdout, end="")
run.check_returncode()
expected = {f"'QuarticWitness.{name}' depends on axioms: [propext, Classical.choice, Quot.sound]"
            for name in ("count_zeros", "isolated_zeros", "exceeds_product_bound", "polynomial_witness")}
assert set(run.stdout.splitlines()) == expected, "Unexpected declarations, warnings or axioms"
