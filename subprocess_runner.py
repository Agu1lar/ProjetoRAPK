import subprocess
import sys

result = subprocess.run(
    [sys.executable, r"C:\Users\User\Downloads\ProjetoRAPK-main\xml_analysis.py"],
    capture_output=True,
    text=True,
    timeout=60
)

print(result.stdout)
if result.stderr:
    print("STDERR:", result.stderr)
print("Return code:", result.returncode)
