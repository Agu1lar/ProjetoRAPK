#!/usr/bin/env python3
"""
Script to analyze Word document structure using python-docx
Extracts: page info, paragraphs with formatting, tables, and placeholders
"""

import sys
import os
from pathlib import Path
import re

try:
    from docx import Document
    from docx.shared import Pt, Inches, Cm
except ImportError:
    print("Installing python-docx...")
    os.system('pip install python-docx')
    from docx import Document
    from docx.shared import Pt, Inches, Cm

def extract_document_analysis(doc_path):
    """Extract complete analysis of the Word document"""
    
    doc = Document(doc_path)
    
    print("="*80)
    print("WORD DOCUMENT ANALYSIS")
    print("="*80)
    print(f"\nFile: {doc_path}")
    print(f"File Size: {os.path.getsize(doc_path)} bytes")
    
    # 1. PAGE DIMENSIONS AND MARGINS
    print("\n" + "="*80)
    print("1. PAGE DIMENSIONS AND MARGINS")
    print("="*80)
    
    sections = doc.sections
    for idx, section in enumerate(sections, 1):
        print(f"\nSection {idx}:")
        print(f"  Page Width: {section.page_width.inches:.2f} inches ({section.page_width.cm:.2f} cm)")
        print(f"  Page Height: {section.page_height.inches:.2f} inches ({section.page_height.cm:.2f} cm)")
        print(f"  Top Margin: {section.top_margin.inches:.2f} inches ({section.top_margin.cm:.2f} cm)")
        print(f"  Bottom Margin: {section.bottom_margin.inches:.2f} inches ({section.bottom_margin.cm:.2f} cm)")
        print(f"  Left Margin: {section.left_margin.inches:.2f} inches ({section.left_margin.cm:.2f} cm)")
        print(f"  Right Margin: {section.right_margin.inches:.2f} inches ({section.right_margin.cm:.2f} cm)")
    
    # 2. PARAGRAPHS WITH FORMATTING
    print("\n" + "="*80)
    print("2. PARAGRAPHS WITH TEXT AND FORMATTING")
    print("="*80)
    
    placeholders = []
    
    for para_idx, para in enumerate(doc.paragraphs, 1):
        if para.text.strip():  # Only show non-empty paragraphs
            print(f"\nParagraph {para_idx}:")
            print(f"  Text: {para.text}")
            print(f"  Alignment: {para.alignment}")
            print(f"  Style: {para.style.name}")
            print(f"  Spacing (before): {para.paragraph_format.space_before.pt if para.paragraph_format.space_before else 'None'} pt")
            print(f"  Spacing (after): {para.paragraph_format.space_after.pt if para.paragraph_format.space_after else 'None'} pt")
            
            # Extract run-level formatting
            if para.runs:
                print(f"  Runs ({len(para.runs)}):")
                for run_idx, run in enumerate(para.runs, 1):
                    if run.text.strip():
                        print(f"    Run {run_idx}: '{run.text}'")
                        print(f"      Font Name: {run.font.name or 'Default'}")
                        print(f"      Font Size: {run.font.size.pt if run.font.size else 'Default'} pt")
                        print(f"      Bold: {run.font.bold}")
                        print(f"      Italic: {run.font.italic}")
                        print(f"      Underline: {run.font.underline}")
                        print(f"      Color: {run.font.color.rgb if run.font.color.rgb else 'Default'}")
            
            # Find placeholders
            placeholder_pattern = r'\[([^\]]+)\]'
            matches = re.findall(placeholder_pattern, para.text)
            if matches:
                placeholders.extend(matches)
    
    # 3. TABLES
    print("\n" + "="*80)
    print("3. TABLES")
    print("="*80)
    
    if doc.tables:
        for table_idx, table in enumerate(doc.tables, 1):
            print(f"\nTable {table_idx}:")
            print(f"  Rows: {len(table.rows)}")
            print(f"  Columns: {len(table.columns)}")
            print(f"  Cells: {len(table.rows) * len(table.columns)}")
            
            # Print table content
            print(f"\n  Content:")
            for row_idx, row in enumerate(table.rows):
                print(f"    Row {row_idx}:")
                for col_idx, cell in enumerate(row.cells):
                    cell_text = cell.text.strip()
                    if cell_text:
                        print(f"      Column {col_idx}: {cell_text}")
                        
                        # Check for formatting in table cells
                        if cell.paragraphs:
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
                                            print(f"        Formatting: {', '.join(formatting)}")
                        
                        # Find placeholders in tables
                        placeholder_pattern = r'\[([^\]]+)\]'
                        matches = re.findall(placeholder_pattern, cell_text)
                        if matches:
                            placeholders.extend(matches)
    else:
        print("  No tables found")
    
    # 4. PLACEHOLDERS
    print("\n" + "="*80)
    print("4. PLACEHOLDERS FOUND")
    print("="*80)
    
    if placeholders:
        unique_placeholders = sorted(set(placeholders))
        print(f"\nTotal Placeholders Found: {len(placeholders)}")
        print(f"Unique Placeholders: {len(unique_placeholders)}\n")
        for placeholder in unique_placeholders:
            count = placeholders.count(placeholder)
            print(f"  [{placeholder}] - Found {count} time(s)")
    else:
        print("\n  No placeholders found")
    
    # Summary
    print("\n" + "="*80)
    print("SUMMARY")
    print("="*80)
    print(f"Total Paragraphs: {len(doc.paragraphs)}")
    print(f"Non-empty Paragraphs: {sum(1 for p in doc.paragraphs if p.text.strip())}")
    print(f"Total Tables: {len(doc.tables)}")
    print(f"Total Sections: {len(sections)}")
    print(f"Total Placeholders: {len(placeholders)}")
    print(f"Unique Placeholders: {len(set(placeholders)) if placeholders else 0}")
    
    print("\n" + "="*80)

if __name__ == "__main__":
    doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"
    
    if not os.path.exists(doc_path):
        print(f"Error: File not found at {doc_path}")
        sys.exit(1)
    
    try:
        extract_document_analysis(doc_path)
    except Exception as e:
        print(f"Error analyzing document: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
