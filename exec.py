import subprocess
import sys

# Install python-docx
print("Installing python-docx...")
subprocess.run([sys.executable, "-m", "pip", "install", "python-docx", "-q"], capture_output=True)

# Now run the analysis
print("\nStarting document analysis...\n")
subprocess.run([sys.executable, r"C:\Users\User\Downloads\ProjetoRAPK-main\full_docx_analysis.py"])
