#!/usr/bin/env python3
"""Unified document analysis script"""
import subprocess, sys, os

# Ensure python-docx is installed
try:
    from docx import Document
    import re
except ImportError:
    subprocess.check_call([sys.executable, '-m', 'pip', 'install', 'python-docx', '-q'])
    from docx import Document
    import re

# Execute analysis
exec("""
doc_path = r"C:\\Users\\User\\Downloads\\2.CERTIFICADO PADRÃO(1).docx"
doc = Document(doc_path)

print("╔" + "═"*78 + "╗")
print("║" + "WORD DOCUMENT ANALYSIS - CERTIFICADO PADRÃO".center(78) + "║")
print("╚" + "═"*78 + "╝")

print("\\n" + "="*80)
print("1. PAGE DIMENSIONS AND MARGINS")
print("="*80)

for idx, section in enumerate(doc.sections, 1):
    print(f"\\nSection {idx}:")
    print(f"  📏 Page Dimensions:")
    print(f"     Width:  {section.page_width.inches:.2f}\" ({section.page_width.cm:.2f} cm)")
    print(f"     Height: {section.page_height.inches:.2f}\" ({section.page_height.cm:.2f} cm)")
    print(f"  📐 Margins:")
    print(f"     Top:    {section.top_margin.inches:.2f}\"")
    print(f"     Bottom: {section.bottom_margin.inches:.2f}\"")
    print(f"     Left:   {section.left_margin.inches:.2f}\"")
    print(f"     Right:  {section.right_margin.inches:.2f}\"")

print("\\n" + "="*80)
print("2. PARAGRAPHS WITH TEXT AND FORMATTING")
print("="*80)

placeholders = []
para_count = 0

for para in doc.paragraphs:
    text = para.text.strip()
    if text:
        para_count += 1
        print(f"\\n📝 Paragraph {para_count}:")
        if len(text) > 150:
            print(f"   Text: {text[:150]}...")
        else:
            print(f"   Text: {text}")
        print(f"   Style: {para.style.name}")
        print(f"   Alignment: {para.alignment}")
        
        if para.paragraph_format.space_before:
            print(f"   Space Before: {para.paragraph_format.space_before.pt:.0f}pt")
        if para.paragraph_format.space_after:
            print(f"   Space After: {para.paragraph_format.space_after.pt:.0f}pt")
        
        # Run formatting
        if para.runs:
            print(f"   Formatting (Runs: {len(para.runs)}):")
            for run_idx, run in enumerate(para.runs, 1):
                if run.text.strip():
                    font_name = run.font.name or 'Default'
                    font_size = f"{run.font.size.pt:.0f}pt" if run.font.size else 'Default'
                    bold = "✓" if run.font.bold else ""
                    italic = "✓" if run.font.italic else ""
                    underline = "✓" if run.font.underline else ""
                    print(f"   ├─ Run {run_idx}: \\"{run.text}\\"")
                    print(f"      Font: {font_name} | Size: {font_size} | B:{bold} I:{italic} U:{underline}")
        
        # Find placeholders
        ph = re.findall(r'\\[([^\\]]+)\\]', text)
        if ph:
            print(f"   ⚙️  Placeholders: {ph}")
            placeholders.extend(ph)

print(f"\\n📊 Total: {len(doc.paragraphs)} paragraphs ({para_count} non-empty)")

print("\\n" + "="*80)
print("3. TABLES")
print("="*80)

if doc.tables:
    for t_idx, table in enumerate(doc.tables, 1):
        print(f"\\n📊 Table {t_idx}:")
        print(f"   Rows: {len(table.rows)}, Columns: {len(table.columns)}")
        print(f"   Content:")
        
        for r_idx, row in enumerate(table.rows):
            for c_idx, cell in enumerate(row.cells):
                cell_text = cell.text.strip()
                if cell_text:
                    print(f"   [{r_idx},{c_idx}]: {cell_text[:100]}" + ("..." if len(cell_text) > 100 else ""))
                    
                    # Check for formatting
                    for para in cell.paragraphs:
                        for run in para.runs:
                            if run.text.strip():
                                fmt = []
                                if run.font.bold: fmt.append("Bold")
                                if run.font.italic: fmt.append("Italic")
                                if run.font.underline: fmt.append("Underline")
                                if fmt:
                                    print(f"      Format: {', '.join(fmt)}")
                    
                    # Find placeholders
                    ph = re.findall(r'\\[([^\\]]+)\\]', cell_text)
                    if ph:
                        print(f"      Placeholders: {ph}")
                        placeholders.extend(ph)
else:
    print("   ❌ No tables found")

print("\\n" + "="*80)
print("4. PLACEHOLDERS FOUND")
print("="*80)

if placeholders:
    unique_ph = sorted(set(placeholders))
    print(f"\\n✓ Found {len(placeholders)} total placeholders ({len(unique_ph)} unique)")
    print()
    for ph in unique_ph:
        count = placeholders.count(ph)
        occ = "occurrence" if count == 1 else "occurrences"
        print(f"   ⚙️  [{ph}] - {count} {occ}")
else:
    print("\\n   ❌ No placeholders found")

print("\\n" + "="*80)
print("📊 DOCUMENT SUMMARY")
print("="*80)
print(f"Total Paragraphs:    {len(doc.paragraphs)}")
print(f"Non-empty:          {para_count}")
print(f"Total Tables:       {len(doc.tables)}")
print(f"Total Sections:     {len(doc.sections)}")
print(f"Total Placeholders: {len(placeholders)}")
print(f"Unique Placeholders: {len(set(placeholders)) if placeholders else 0}")
print("="*80 + "\\n")
""")
