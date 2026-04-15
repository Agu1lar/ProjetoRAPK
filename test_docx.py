import sys
print("Python is running")
print(f"Python Version: {sys.version}")

# Test importing docx
try:
    from docx import Document
    print("python-docx is installed")
except ImportError:
    print("python-docx is NOT installed - installing now...")
    import subprocess
    subprocess.check_call([sys.executable, "-m", "pip", "install", "python-docx", "-q"])
    from docx import Document
    print("python-docx installed successfully")

# Load and analyze the document
doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"

print(f"\nLoading document from: {doc_path}")

doc = Document(doc_path)
print(f"Document loaded successfully!")
print(f"Number of paragraphs: {len(doc.paragraphs)}")
print(f"Number of tables: {len(doc.tables)}")

# Print first few paragraphs
print("\n--- First 5 Paragraphs ---")
for i, para in enumerate(doc.paragraphs[:5]):
    print(f"{i+1}. {para.text[:100]}")
