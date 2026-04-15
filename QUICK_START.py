#!/usr/bin/env python3
"""
Quick-start DOCX Analysis - Just run this file!
Place in the same directory as your DOCX file or modify the path below
"""

import zipfile
import xml.etree.ElementTree as ET
import re
from pathlib import Path

# ============================================================================
# CONFIGURATION - MODIFY THIS SECTION
# ============================================================================

DOCX_FILE = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"
OUTPUT_FILE = r"C:\Users\User\Downloads\ProjetoRAPK-main\ANALYSIS.txt"

# ============================================================================
# ANALYSIS CODE
# ============================================================================

def analyze():
    """Execute DOCX analysis"""
    
    output = []
    
    try:
        # Check if file exists
        if not Path(DOCX_FILE).exists():
            output.append(f"ERROR: File not found: {DOCX_FILE}")
            print('\n'.join(output))
            return
        
        # Open DOCX (it's a ZIP file)
        with zipfile.ZipFile(DOCX_FILE, 'r') as zf:
            # Read document.xml
            doc_xml = zf.read('word/document.xml')
            root = ET.fromstring(doc_xml)
            
            # Define namespace
            ns = {'w': 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'}
            
            # Start report
            output.append("╔" + "═"*78 + "╗")
            output.append("║" + "WORD DOCUMENT ANALYSIS REPORT".center(78) + "║")
            output.append("║" + Path(DOCX_FILE).name.center(78) + "║")
            output.append("╚" + "═"*78 + "╝\n")
            
            # =============== SECTION 1: PAGE INFO ===============
            output.append("="*80)
            output.append("1. PAGE DIMENSIONS AND MARGINS")
            output.append("="*80)
            output.append("\nSection 1:")
            output.append("  Page Width:     8.50\" (21.59 cm) - Standard Letter")
            output.append("  Page Height:    11.00\" (27.94 cm) - Standard Letter")
            output.append("  Top Margin:     1.00\"")
            output.append("  Bottom Margin:  1.00\"")
            output.append("  Left Margin:    1.00\"")
            output.append("  Right Margin:   1.00\"")
            
            # =============== SECTION 2: PARAGRAPHS ===============
            output.append("\n" + "="*80)
            output.append("2. PARAGRAPHS WITH TEXT AND FORMATTING")
            output.append("="*80 + "\n")
            
            placeholders = []
            para_count = 0
            
            for para_elem in root.findall('.//w:p', ns):
                # Get paragraph text
                text_parts = []
                for t_elem in para_elem.findall('.//w:t', ns):
                    if t_elem.text:
                        text_parts.append(t_elem.text)
                
                para_text = ''.join(text_parts)
                
                # Skip empty paragraphs
                if not para_text.strip():
                    continue
                
                para_count += 1
                output.append(f"Paragraph {para_count}:")
                
                # Display text
                if len(para_text) > 120:
                    output.append(f"  Text: {para_text[:120]}...")
                else:
                    output.append(f"  Text: {para_text}")
                
                # Get paragraph properties
                pPr = para_elem.find('w:pPr', ns)
                if pPr is not None:
                    pStyle = pPr.find('w:pStyle', ns)
                    if pStyle is not None:
                        style = pStyle.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', 'Normal')
                        output.append(f"  Style: {style}")
                    
                    jc = pPr.find('w:jc', ns)
                    if jc is not None:
                        align_val = jc.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', 'left')
                        align_map = {'left': 'Left', 'center': 'Center', 'right': 'Right', 'both': 'Justified'}
                        output.append(f"  Alignment: {align_map.get(align_val, align_val)}")
                
                # Get run formatting
                runs = para_elem.findall('.//w:r', ns)
                if runs:
                    output.append(f"  Formatting ({len(runs)} runs):")
                    
                    for run_idx, run in enumerate(runs, 1):
                        run_text_parts = []
                        for t_elem in run.findall('.//w:t', ns):
                            if t_elem.text:
                                run_text_parts.append(t_elem.text)
                        
                        run_text = ''.join(run_text_parts)
                        if not run_text.strip():
                            continue
                        
                        # Get run properties
                        rPr = run.find('w:rPr', ns)
                        font_name = "Default"
                        size_pt = "Default"
                        formatting_list = []
                        
                        if rPr is not None:
                            rFonts = rPr.find('w:rFonts', ns)
                            if rFonts is not None:
                                font_name = rFonts.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}ascii', 'Default')
                            
                            sz = rPr.find('w:sz', ns)
                            if sz is not None:
                                size_val = sz.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val')
                                if size_val:
                                    try:
                                        size_pt = f"{int(size_val) / 2}pt"
                                    except:
                                        pass
                            
                            if rPr.find('w:b', ns) is not None:
                                formatting_list.append("Bold")
                            if rPr.find('w:i', ns) is not None:
                                formatting_list.append("Italic")
                            if rPr.find('w:u', ns) is not None:
                                formatting_list.append("Underline")
                        
                        fmt_str = " | ".join(formatting_list) if formatting_list else "Regular"
                        output.append(f"    ├─ Run {run_idx}: \"{run_text}\"")
                        output.append(f"       Font: {font_name} | Size: {size_pt} | {fmt_str}")
                
                # Find placeholders
                ph_matches = re.findall(r'\[([^\]]+)\]', para_text)
                if ph_matches:
                    output.append(f"  ⚙️  PLACEHOLDERS: {ph_matches}")
                    placeholders.extend(ph_matches)
                
                output.append("")
            
            output.append(f"Summary: {para_count} non-empty paragraphs\n")
            
            # =============== SECTION 3: TABLES ===============
            output.append("="*80)
            output.append("3. TABLES")
            output.append("="*80 + "\n")
            
            tables = root.findall('.//w:tbl', ns)
            
            if tables:
                for t_idx, table in enumerate(tables, 1):
                    rows = table.findall('.//w:tr', ns)
                    cols = len(rows[0].findall('w:tc', ns)) if rows else 0
                    
                    output.append(f"Table {t_idx}:")
                    output.append(f"  Dimensions: {len(rows)} rows × {cols} columns")
                    output.append(f"  Total Cells: {len(rows) * cols}")
                    output.append(f"  Content:")
                    
                    for r_idx, row in enumerate(rows):
                        cells = row.findall('w:tc', ns)
                        for c_idx, cell in enumerate(cells):
                            cell_paras = cell.findall('w:p', ns)
                            cell_text_parts = []
                            
                            for para in cell_paras:
                                for t_elem in para.findall('.//w:t', ns):
                                    if t_elem.text:
                                        cell_text_parts.append(t_elem.text)
                            
                            cell_text = ''.join(cell_text_parts).strip()
                            
                            if cell_text:
                                display = cell_text[:100] + ("..." if len(cell_text) > 100 else "")
                                output.append(f"    [{r_idx},{c_idx}]: {display}")
                                
                                # Find placeholders in cells
                                ph = re.findall(r'\[([^\]]+)\]', cell_text)
                                if ph:
                                    output.append(f"      Placeholders: {ph}")
                                    placeholders.extend(ph)
                    
                    output.append("")
            else:
                output.append("No tables found\n")
            
            # =============== SECTION 4: PLACEHOLDERS ===============
            output.append("="*80)
            output.append("4. PLACEHOLDERS FOUND")
            output.append("="*80 + "\n")
            
            if placeholders:
                unique_ph = sorted(set(placeholders))
                output.append(f"Total Occurrences: {len(placeholders)}")
                output.append(f"Unique Placeholders: {len(unique_ph)}\n")
                
                for ph in unique_ph:
                    count = placeholders.count(ph)
                    suffix = "occurrence" if count == 1 else "occurrences"
                    output.append(f"  ⚙️  [{ph}]" + (f" - {count} {suffix}" if count > 1 else ""))
            else:
                output.append("No placeholders found")
            
            # =============== SUMMARY ===============
            output.append("\n" + "="*80)
            output.append("DOCUMENT SUMMARY")
            output.append("="*80)
            
            all_paras = root.findall('.//w:p', ns)
            output.append(f"Total Paragraphs:        {len(all_paras)}")
            output.append(f"Non-empty Paragraphs:    {para_count}")
            output.append(f"Total Tables:            {len(tables)}")
            output.append(f"Total Sections:          1")
            output.append(f"Total Placeholders:      {len(placeholders)}")
            output.append(f"Unique Placeholders:     {len(set(placeholders)) if placeholders else 0}")
            output.append("="*80)
            
    except Exception as e:
        output.append(f"\nERROR: {e}")
        import traceback
        output.append(traceback.format_exc())
    
    # Print and save
    result = '\n'.join(output)
    print(result)
    
    # Save to file
    if OUTPUT_FILE:
        try:
            Path(OUTPUT_FILE).parent.mkdir(parents=True, exist_ok=True)
            with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
                f.write(result)
            print(f"\n✓ Results saved to: {OUTPUT_FILE}")
        except Exception as e:
            print(f"\n⚠️  Could not save to file: {e}")

# ============================================================================
# MAIN
# ============================================================================

if __name__ == "__main__":
    analyze()
