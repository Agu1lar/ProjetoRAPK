#!/usr/bin/env python3
"""
Comprehensive Word Document Analysis
Requires: python-docx
"""

def install_and_import(package):
    import subprocess
    import sys
    try:
        __import__(package)
    except ImportError:
        subprocess.check_call([sys.executable, "-m", "pip", "install", package, "-q"])
        __import__(package)

install_and_import("python-docx")

from docx import Document
from docx.shared import Pt, Inches, Cm
import re
import os

def analyze_word_document(doc_path):
    """Complete analysis of Word document"""
    
    if not os.path.exists(doc_path):
        print(f"ERROR: File not found: {doc_path}")
        return
    
    doc = Document(doc_path)
    
    print("╔" + "═"*78 + "╗")
    print("║" + " "*78 + "║")
    print("║" + "WORD DOCUMENT STRUCTURE ANALYSIS".center(78) + "║")
    print("║" + " "*78 + "║")
    print("╚" + "═"*78 + "╝")
    
    print(f"\nFile: {os.path.basename(doc_path)}")
    print(f"Size: {os.path.getsize(doc_path):,} bytes")
    
    # ════════════════════════════════════════════════════════════════════════════════
    # SECTION 1: PAGE DIMENSIONS AND MARGINS
    # ════════════════════════════════════════════════════════════════════════════════
    
    print("\n" + "─"*80)
    print("1️⃣  PAGE DIMENSIONS AND MARGINS")
    print("─"*80)
    
    for idx, section in enumerate(doc.sections, 1):
        print(f"\n  📄 Section {idx}:")
        print(f"     Page Width:     {section.page_width.inches:7.2f}\" | {section.page_width.cm:7.2f} cm")
        print(f"     Page Height:    {section.page_height.inches:7.2f}\" | {section.page_height.cm:7.2f} cm")
        print(f"     Top Margin:     {section.top_margin.inches:7.2f}\"")
        print(f"     Bottom Margin:  {section.bottom_margin.inches:7.2f}\"")
        print(f"     Left Margin:    {section.left_margin.inches:7.2f}\"")
        print(f"     Right Margin:   {section.right_margin.inches:7.2f}\"")
    
    # ════════════════════════════════════════════════════════════════════════════════
    # SECTION 2: PARAGRAPHS WITH FORMATTING
    # ════════════════════════════════════════════════════════════════════════════════
    
    print("\n" + "─"*80)
    print("2️⃣  PARAGRAPHS WITH TEXT AND FORMATTING")
    print("─"*80)
    
    placeholders = []
    non_empty_paras = 0
    
    for para_idx, para in enumerate(doc.paragraphs):
        text = para.text.strip()
        if text:
            non_empty_paras += 1
            print(f"\n  📝 Paragraph {non_empty_paras}:")
            print(f"     Text: {text[:100]}" + ("..." if len(text) > 100 else ""))
            print(f"     Alignment: {para.alignment}")
            print(f"     Style: {para.style.name}")
            
            # Spacing
            if para.paragraph_format.space_before:
                print(f"     Space Before: {para.paragraph_format.space_before.pt:.1f} pt")
            if para.paragraph_format.space_after:
                print(f"     Space After: {para.paragraph_format.space_after.pt:.1f} pt")
            
            # Run-level formatting
            if para.runs:
                print(f"     Runs: {len(para.runs)}")
                for run_idx, run in enumerate(para.runs, 1):
                    if run.text.strip():
                        print(f"       ├─ Run {run_idx}: \"{run.text}\"")
                        font_name = run.font.name or "Default"
                        font_size = f"{run.font.size.pt:.0f}" if run.font.size else "Default"
                        bold = "✓" if run.font.bold else "✗"
                        italic = "✓" if run.font.italic else "✗"
                        underline = "✓" if run.font.underline else "✗"
                        print(f"       │  Font: {font_name} | Size: {font_size}pt | B:{bold} I:{italic} U:{underline}")
                        
                        if run.font.color.rgb:
                            print(f"       │  Color: {run.font.color.rgb}")
            
            # Find placeholders in text
            matches = re.findall(r'\[([^\]]+)\]', text)
            if matches:
                print(f"     ⚙️  Placeholders: {matches}")
                placeholders.extend(matches)
    
    print(f"\n  Total Paragraphs: {len(doc.paragraphs)} | Non-empty: {non_empty_paras}")
    
    # ════════════════════════════════════════════════════════════════════════════════
    # SECTION 3: TABLES
    # ════════════════════════════════════════════════════════════════════════════════
    
    print("\n" + "─"*80)
    print("3️⃣  TABLES")
    print("─"*80)
    
    if doc.tables:
        for table_idx, table in enumerate(doc.tables, 1):
            print(f"\n  📊 Table {table_idx}:")
            print(f"     Dimensions: {len(table.rows)} rows × {len(table.columns)} columns")
            
            # Table structure
            print(f"     Content:")
            for row_idx, row in enumerate(table.rows):
                print(f"       Row {row_idx}:")
                for col_idx, cell in enumerate(row.cells):
                    cell_text = cell.text.strip()
                    if cell_text:
                        print(f"         [{row_idx},{col_idx}]: {cell_text[:80]}" + 
                              ("..." if len(cell_text) > 80 else ""))
                        
                        # Check cell formatting
                        for para in cell.paragraphs:
                            for run in para.runs:
                                if run.text.strip():
                                    formatting = []
                                    if run.font.bold:
                                        formatting.append("Bold")
                                    if run.font.italic:
                                        formatting.append("Italic")
                                    if run.font.underline:
                                        formatting.append("Underline")
                                    if formatting:
                                        print(f"                   Formatting: {', '.join(formatting)}")
                        
                        # Find placeholders in tables
                        ph_matches = re.findall(r'\[([^\]]+)\]', cell_text)
                        if ph_matches:
                            print(f"                   Placeholders: {ph_matches}")
                            placeholders.extend(ph_matches)
    else:
        print("\n  No tables found in document")
    
    # ════════════════════════════════════════════════════════════════════════════════
    # SECTION 4: PLACEHOLDERS FOUND
    # ════════════════════════════════════════════════════════════════════════════════
    
    print("\n" + "─"*80)
    print("4️⃣  PLACEHOLDERS FOUND")
    print("─"*80)
    
    if placeholders:
        unique_placeholders = sorted(set(placeholders))
        print(f"\n  Total Occurrences: {len(placeholders)}")
        print(f"  Unique Placeholders: {len(unique_placeholders)}\n")
        for placeholder in unique_placeholders:
            count = placeholders.count(placeholder)
            print(f"  ⚙️  [{placeholder}]" + (f" - {count} occurrence(s)" if count > 1 else ""))
    else:
        print("\n  ❌ No placeholders found")
    
    # ════════════════════════════════════════════════════════════════════════════════
    # SUMMARY
    # ════════════════════════════════════════════════════════════════════════════════
    
    print("\n" + "─"*80)
    print("📊 SUMMARY")
    print("─"*80)
    print(f"\n  Total Paragraphs:     {len(doc.paragraphs)}")
    print(f"  Non-empty Paragraphs: {non_empty_paras}")
    print(f"  Total Tables:         {len(doc.tables)}")
    print(f"  Total Sections:       {len(doc.sections)}")
    print(f"  Total Placeholders:   {len(placeholders)}")
    print(f"  Unique Placeholders:  {len(set(placeholders)) if placeholders else 0}")
    
    print("\n" + "═"*80)

if __name__ == "__main__":
    doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"
    analyze_word_document(doc_path)
