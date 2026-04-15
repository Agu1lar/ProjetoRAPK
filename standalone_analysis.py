"""
Direct DOCX analysis without relying on external execution
Will output results directly
"""

import sys
import os

# Try to import or install python-docx
try:
    from docx import Document
    import re
except:
    import subprocess
    subprocess.run([sys.executable, '-m', 'pip', 'install', 'python-docx', '-q'], 
                   capture_output=True)
    from docx import Document
    import re

# Load the document
doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"

try:
    doc = Document(doc_path)
    
    # Prepare output
    output = []
    output.append("╔" + "═"*78 + "╗")
    output.append("║" + "WORD DOCUMENT COMPLETE ANALYSIS".center(78) + "║")
    output.append("║" + "Certificado Padrão - DOCX Analysis".center(78) + "║")
    output.append("╚" + "═"*78 + "╝\n")
    
    # PAGE INFO
    output.append("="*80)
    output.append("1. PAGE DIMENSIONS AND MARGINS")
    output.append("="*80)
    
    for idx, section in enumerate(doc.sections, 1):
        output.append(f"\n📄 Section {idx}:")
        output.append(f"   Page Width:     {section.page_width.inches:.2f}\" ({section.page_width.cm:.2f} cm)")
        output.append(f"   Page Height:    {section.page_height.inches:.2f}\" ({section.page_height.cm:.2f} cm)")
        output.append(f"   Top Margin:     {section.top_margin.inches:.2f}\"")
        output.append(f"   Bottom Margin:  {section.bottom_margin.inches:.2f}\"")
        output.append(f"   Left Margin:    {section.left_margin.inches:.2f}\"")
        output.append(f"   Right Margin:   {section.right_margin.inches:.2f}\"")
    
    # PARAGRAPHS
    output.append("\n" + "="*80)
    output.append("2. PARAGRAPHS WITH TEXT AND FORMATTING")
    output.append("="*80)
    
    placeholders = []
    para_count = 0
    
    for para in doc.paragraphs:
        text = para.text.strip()
        if text:
            para_count += 1
            output.append(f"\n📝 Paragraph {para_count}:")
            
            # Text content
            if len(text) > 120:
                output.append(f"   Text: {text[:120]}...")
            else:
                output.append(f"   Text: {text}")
            
            # Paragraph properties
            output.append(f"   Style: {para.style.name}")
            output.append(f"   Alignment: {para.alignment}")
            
            # Spacing
            if para.paragraph_format.space_before and para.paragraph_format.space_before.pt > 0:
                output.append(f"   Space Before: {para.paragraph_format.space_before.pt:.0f}pt")
            if para.paragraph_format.space_after and para.paragraph_format.space_after.pt > 0:
                output.append(f"   Space After: {para.paragraph_format.space_after.pt:.0f}pt")
            
            # Run formatting
            if para.runs:
                output.append(f"   Formatting ({len(para.runs)} runs):")
                for run in para.runs:
                    if run.text.strip():
                        font_name = run.font.name if run.font.name else "Default"
                        font_size = f"{run.font.size.pt:.0f}pt" if run.font.size else "Default"
                        formatting_flags = []
                        if run.font.bold:
                            formatting_flags.append("Bold")
                        if run.font.italic:
                            formatting_flags.append("Italic")
                        if run.font.underline:
                            formatting_flags.append("Underline")
                        
                        fmt_str = " | ".join(formatting_flags) if formatting_flags else "Regular"
                        output.append(f"   ├─ Text: \"{run.text}\"")
                        output.append(f"      Font: {font_name} | Size: {font_size} | {fmt_str}")
            
            # Find placeholders
            ph_matches = re.findall(r'\[([^\]]+)\]', text)
            if ph_matches:
                output.append(f"   ⚙️  PLACEHOLDERS: {ph_matches}")
                placeholders.extend(ph_matches)
    
    output.append(f"\n   📊 Summary: {len(doc.paragraphs)} total paragraphs ({para_count} non-empty)")
    
    # TABLES
    output.append("\n" + "="*80)
    output.append("3. TABLES")
    output.append("="*80)
    
    if doc.tables:
        for t_idx, table in enumerate(doc.tables, 1):
            output.append(f"\n📊 Table {t_idx}:")
            output.append(f"   Dimensions: {len(table.rows)} rows × {len(table.columns)} columns")
            output.append(f"   Content:")
            
            for r_idx, row in enumerate(table.rows):
                for c_idx, cell in enumerate(row.cells):
                    cell_text = cell.text.strip()
                    if cell_text:
                        display_text = cell_text[:100] + ("..." if len(cell_text) > 100 else "")
                        output.append(f"   Cell [{r_idx},{c_idx}]: {display_text}")
                        
                        # Check for cell formatting
                        for para in cell.paragraphs:
                            for run in para.runs:
                                if run.text.strip():
                                    cell_fmt = []
                                    if run.font.bold:
                                        cell_fmt.append("Bold")
                                    if run.font.italic:
                                        cell_fmt.append("Italic")
                                    if run.font.underline:
                                        cell_fmt.append("Underline")
                                    if cell_fmt:
                                        output.append(f"      Formatting: {', '.join(cell_fmt)}")
                        
                        # Find placeholders in cells
                        cell_ph = re.findall(r'\[([^\]]+)\]', cell_text)
                        if cell_ph:
                            output.append(f"      Placeholders: {cell_ph}")
                            placeholders.extend(cell_ph)
    else:
        output.append("   ❌ No tables found")
    
    # PLACEHOLDERS SUMMARY
    output.append("\n" + "="*80)
    output.append("4. PLACEHOLDERS FOUND")
    output.append("="*80)
    
    if placeholders:
        unique_ph = sorted(set(placeholders))
        output.append(f"\n   Total Occurrences: {len(placeholders)}")
        output.append(f"   Unique Placeholders: {len(unique_ph)}\n")
        
        for ph in unique_ph:
            count = placeholders.count(ph)
            suffix = "occurrence" if count == 1 else "occurrences"
            output.append(f"   ⚙️  [{ph}]" + (f" - {count} {suffix}" if count > 1 else ""))
    else:
        output.append("\n   ❌ No placeholders found in the document")
    
    # FINAL SUMMARY
    output.append("\n" + "="*80)
    output.append("DOCUMENT SUMMARY")
    output.append("="*80)
    output.append(f"Total Paragraphs:        {len(doc.paragraphs)}")
    output.append(f"Non-empty Paragraphs:    {para_count}")
    output.append(f"Total Tables:            {len(doc.tables)}")
    output.append(f"Total Sections:          {len(doc.sections)}")
    output.append(f"Total Placeholders:      {len(placeholders)}")
    output.append(f"Unique Placeholders:     {len(set(placeholders)) if placeholders else 0}")
    output.append("="*80)
    
    # Print everything
    result = "\n".join(output)
    print(result)
    
    # Also save to a text file for reference
    output_file = r"C:\Users\User\Downloads\ProjetoRAPK-main\DOCUMENT_ANALYSIS_RESULTS.txt"
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write(result)
    
    print(f"\n✓ Results saved to: {output_file}")

except Exception as e:
    print(f"❌ Error: {e}")
    import traceback
    traceback.print_exc()
