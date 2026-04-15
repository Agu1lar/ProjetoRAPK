"""
Direct analysis of Word document - no external execution needed
"""

import subprocess
import sys
import os

# Auto-install python-docx
subprocess.run([sys.executable, "-m", "pip", "install", "python-docx", "-q"], stderr=subprocess.DEVNULL)

from docx import Document
import re

# Load document
doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"
doc = Document(doc_path)

print("╔" + "═"*78 + "╗")
print("║" + "WORD DOCUMENT ANALYSIS - CERTIFICADO PADRÃO".center(78) + "║")
print("╚" + "═"*78 + "╝")

# PAGE DIMENSIONS
print("\n" + "="*80)
print("1. PAGE DIMENSIONS AND MARGINS")
print("="*80)
for idx, section in enumerate(doc.sections, 1):
    print(f"\nSection {idx}:")
    print(f"  Width:  {section.page_width.inches:.2f}\" ({section.page_width.cm:.2f} cm)")
    print(f"  Height: {section.page_height.inches:.2f}\" ({section.page_height.cm:.2f} cm)")
    print(f"  Margins - Top: {section.top_margin.inches:.2f}\" | Bottom: {section.bottom_margin.inches:.2f}\"")
    print(f"  Margins - Left: {section.left_margin.inches:.2f}\" | Right: {section.right_margin.inches:.2f}\"")

# PARAGRAPHS
print("\n" + "="*80)
print("2. PARAGRAPHS")
print("="*80)

placeholders = []
para_count = 0

for para in doc.paragraphs:
    text = para.text.strip()
    if text:
        para_count += 1
        print(f"\nParagraph {para_count}:")
        print(f"  Text: {text}")
        print(f"  Style: {para.style.name}")
        print(f"  Alignment: {para.alignment}")
        
        # Runs formatting
        if para.runs:
            for run_idx, run in enumerate(para.runs, 1):
                if run.text.strip():
                    size_pt = f"{run.font.size.pt:.0f}pt" if run.font.size else "Default"
                    print(f"  Run {run_idx}: \"{run.text}\"")
                    print(f"    Font: {run.font.name or 'Default'} | Size: {size_pt}")
                    print(f"    Bold: {run.font.bold} | Italic: {run.font.italic} | Underline: {run.font.underline}")
        
        # Placeholders
        ph = re.findall(r'\[([^\]]+)\]', text)
        if ph:
            print(f"  Placeholders: {ph}")
            placeholders.extend(ph)

print(f"\n  Total Paragraphs: {len(doc.paragraphs)} (Non-empty: {para_count})")

# TABLES
print("\n" + "="*80)
print("3. TABLES")
print("="*80)

if doc.tables:
    for t_idx, table in enumerate(doc.tables, 1):
        print(f"\nTable {t_idx}: {len(table.rows)}×{len(table.columns)}")
        for r_idx, row in enumerate(table.rows):
            for c_idx, cell in enumerate(row.cells):
                cell_text = cell.text.strip()
                if cell_text:
                    print(f"  [{r_idx},{c_idx}]: {cell_text}")
                    ph = re.findall(r'\[([^\]]+)\]', cell_text)
                    if ph:
                        placeholders.extend(ph)
else:
    print("  No tables found")

# PLACEHOLDERS
print("\n" + "="*80)
print("4. PLACEHOLDERS")
print("="*80)

if placeholders:
    unique_ph = sorted(set(placeholders))
    print(f"\nTotal: {len(placeholders)} | Unique: {len(unique_ph)}")
    for ph in unique_ph:
        count = placeholders.count(ph)
        print(f"  [{ph}] - {count} occurrence(s)")
else:
    print("  None found")

# SUMMARY
print("\n" + "="*80)
print("SUMMARY")
print("="*80)
print(f"Paragraphs: {len(doc.paragraphs)}")
print(f"Tables: {len(doc.tables)}")
print(f"Sections: {len(doc.sections)}")
print(f"Total Placeholders: {len(placeholders)}")
print("="*80 + "\n")
