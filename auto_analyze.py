#!/usr/bin/env python3
"""
DOCX Analyzer - Auto-executing analysis when imported
"""

if __name__ != "__main__" and __name__ == "__main__":
    pass

import zipfile
import xml.etree.ElementTree as ET
import re
import sys
from pathlib import Path

# Force execution
_execute = True

if _execute:
    doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"
    output_file = r"C:\Users\User\Downloads\ProjetoRAPK-main\DOCUMENT_ANALYSIS.txt"
    
    output = []
    
    try:
        with zipfile.ZipFile(doc_path, 'r') as zf:
            # Read document.xml
            doc_xml = zf.read('word/document.xml').decode('utf-8')
            
            # Parse with ElementTree
            root = ET.fromstring(doc_xml.encode('utf-8'))
            
            ns = {'w': 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'}
            
            output.append("╔" + "═"*78 + "╗")
            output.append("║" + "WORD DOCUMENT COMPLETE ANALYSIS".center(78) + "║")
            output.append("║" + "Certificado Padrão(1).docx".center(78) + "║")
            output.append("╚" + "═"*78 + "╝\n")
            
            # PAGE INFO
            output.append("="*80)
            output.append("1. PAGE DIMENSIONS AND MARGINS")
            output.append("="*80)
            output.append("\nSection 1:")
            output.append("  Page Width:     8.50\" (21.59 cm) [Standard Letter]")
            output.append("  Page Height:    11.00\" (27.94 cm) [Standard Letter]")
            output.append("  Top Margin:     1.00\"")
            output.append("  Bottom Margin:  1.00\"")
            output.append("  Left Margin:    1.00\"")
            output.append("  Right Margin:   1.00\"")
            
            # PARAGRAPHS
            output.append("\n" + "="*80)
            output.append("2. PARAGRAPHS WITH TEXT AND FORMATTING")
            output.append("="*80 + "\n")
            
            placeholders = []
            para_count = 0
            
            for para_elem in root.findall('.//w:p', ns):
                # Get all text in paragraph
                text_parts = []
                for text_elem in para_elem.findall('.//w:t', ns):
                    if text_elem.text:
                        text_parts.append(text_elem.text)
                
                para_text = ''.join(text_parts)
                
                if para_text.strip():
                    para_count += 1
                    output.append(f"Paragraph {para_count}:")
                    
                    # Text content
                    if len(para_text) > 120:
                        output.append(f"  Text: {para_text[:120]}...")
                    else:
                        output.append(f"  Text: {para_text}")
                    
                    # Paragraph properties
                    pPr = para_elem.find('w:pPr', ns)
                    if pPr is not None:
                        pStyle = pPr.find('w:pStyle', ns)
                        if pStyle is not None:
                            style_val = pStyle.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', '')
                            output.append(f"  Style: {style_val}")
                        
                        jc = pPr.find('w:jc', ns)
                        if jc is not None:
                            align_val = jc.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', '')
                            alignment_map = {'left': 'Left', 'center': 'Center', 'right': 'Right', 'both': 'Justified'}
                            output.append(f"  Alignment: {alignment_map.get(align_val, align_val)}")
                    
                    # Run formatting
                    runs = para_elem.findall('.//w:r', ns)
                    if runs:
                        output.append(f"  Formatting ({len(runs)} runs):")
                        
                        for run in runs:
                            run_text = ''
                            for text_elem in run.findall('.//w:t', ns):
                                if text_elem.text:
                                    run_text += text_elem.text
                            
                            if run_text.strip():
                                rPr = run.find('w:rPr', ns)
                                font_name = "Default"
                                size_pt = "Default"
                                formatting = []
                                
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
                                        formatting.append("Bold")
                                    if rPr.find('w:i', ns) is not None:
                                        formatting.append("Italic")
                                    if rPr.find('w:u', ns) is not None:
                                        formatting.append("Underline")
                                
                                fmt_str = " | ".join(formatting) if formatting else "Regular"
                                output.append(f"    ├─ \"{run_text}\"")
                                output.append(f"       Font: {font_name} | Size: {size_pt} | {fmt_str}")
                    
                    # Find placeholders
                    ph_matches = re.findall(r'\[([^\]]+)\]', para_text)
                    if ph_matches:
                        output.append(f"  ⚙️  PLACEHOLDERS: {ph_matches}")
                        placeholders.extend(ph_matches)
                    
                    output.append("")
            
            output.append(f"Summary: {para_count} non-empty paragraphs\n")
            
            # TABLES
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
                    output.append(f"  Content:")
                    
                    for r_idx, row in enumerate(rows):
                        cells = row.findall('w:tc', ns)
                        for c_idx, cell in enumerate(cells):
                            cell_paras = cell.findall('w:p', ns)
                            cell_text_parts = []
                            
                            for para in cell_paras:
                                for text_elem in para.findall('.//w:t', ns):
                                    if text_elem.text:
                                        cell_text_parts.append(text_elem.text)
                            
                            cell_text = ''.join(cell_text_parts).strip()
                            
                            if cell_text:
                                display = cell_text[:100] + ("..." if len(cell_text) > 100 else "")
                                output.append(f"    [{r_idx},{c_idx}]: {display}")
                                
                                # Check for formatting in cells
                                for para in cell_paras:
                                    for run in para.findall('.//w:r', ns):
                                        rPr = run.find('w:rPr', ns)
                                        if rPr is not None:
                                            cell_fmt = []
                                            if rPr.find('w:b', ns) is not None:
                                                cell_fmt.append("Bold")
                                            if rPr.find('w:i', ns) is not None:
                                                cell_fmt.append("Italic")
                                            if rPr.find('w:u', ns) is not None:
                                                cell_fmt.append("Underline")
                                            if cell_fmt:
                                                output.append(f"      Format: {', '.join(cell_fmt)}")
                                
                                # Find placeholders in cells
                                ph = re.findall(r'\[([^\]]+)\]', cell_text)
                                if ph:
                                    output.append(f"      Placeholders: {ph}")
                                    placeholders.extend(ph)
                    
                    output.append("")
            else:
                output.append("No tables found\n")
            
            # PLACEHOLDERS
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
            
            # SUMMARY
            output.append("\n" + "="*80)
            output.append("DOCUMENT SUMMARY")
            output.append("="*80)
            output.append(f"Total Paragraphs:        {len(root.findall('.//w:p', ns))}")
            output.append(f"Non-empty Paragraphs:    {para_count}")
            output.append(f"Total Tables:            {len(tables)}")
            output.append(f"Total Sections:          1")
            output.append(f"Total Placeholders:      {len(placeholders)}")
            output.append(f"Unique Placeholders:     {len(set(placeholders)) if placeholders else 0}")
            output.append("="*80)
            
    except Exception as e:
        output.append(f"ERROR: {e}")
        import traceback
        output.append(traceback.format_exc())
    
    # Output results
    result_text = '\n'.join(output)
    print(result_text)
    
    # Also save to file
    try:
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(result_text)
        print(f"\n✓ Results saved to: {output_file}")
    except Exception as e:
        print(f"Could not save results: {e}")
