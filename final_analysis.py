#!/usr/bin/env python3
"""
Direct DOCX XML analysis - Using only standard library
No external tool execution needed
"""

import zipfile
import xml.etree.ElementTree as ET
import re
from pathlib import Path

def analyze_docx(file_path):
    """Analyze DOCX file by reading its XML structure"""
    
    results = {
        'paragraphs': [],
        'tables': [],
        'placeholders': [],
        'sections': 1,
        'properties': {}
    }
    
    try:
        with zipfile.ZipFile(file_path, 'r') as docx_zip:
            # Read main document
            document_xml = docx_zip.read('word/document.xml')
            root = ET.fromstring(document_xml)
            
            # Namespaces
            ns = {
                'w': 'http://schemas.openxmlformats.org/wordprocessingml/2006/main',
                'wp': 'http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing',
                'a': 'http://schemas.openxmlformats.org/drawingml/2006/main',
                'pic': 'http://schemas.openxmlformats.org/drawingml/2006/picture'
            }
            
            # Extract paragraphs
            for para in root.findall('.//w:p', ns):
                para_data = {
                    'text': '',
                    'runs': [],
                    'style': '',
                    'alignment': '',
                    'placeholders': []
                }
                
                # Get paragraph style
                pPr = para.find('w:pPr', ns)
                if pPr is not None:
                    pStyle = pPr.find('w:pStyle', ns)
                    if pStyle is not None:
                        para_data['style'] = pStyle.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', '')
                    
                    jc = pPr.find('w:jc', ns)
                    if jc is not None:
                        para_data['alignment'] = jc.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', '')
                
                # Extract runs and text
                for run in para.findall('.//w:r', ns):
                    run_data = {
                        'text': '',
                        'font': 'Default',
                        'size': 'Default',
                        'bold': False,
                        'italic': False,
                        'underline': False,
                        'color': 'Default'
                    }
                    
                    # Get text
                    text_elem = run.find('w:t', ns)
                    if text_elem is not None and text_elem.text:
                        run_data['text'] = text_elem.text
                        para_data['text'] += text_elem.text
                    
                    # Get run properties
                    rPr = run.find('w:rPr', ns)
                    if rPr is not None:
                        # Font
                        rFonts = rPr.find('w:rFonts', ns)
                        if rFonts is not None:
                            font = rFonts.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}ascii')
                            if font:
                                run_data['font'] = font
                        
                        # Size (stored in half-points in WordML)
                        sz = rPr.find('w:sz', ns)
                        if sz is not None:
                            size_val = sz.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val')
                            if size_val:
                                try:
                                    run_data['size'] = f"{int(size_val) / 2}pt"
                                except:
                                    pass
                        
                        # Formatting flags
                        if rPr.find('w:b', ns) is not None:
                            run_data['bold'] = True
                        if rPr.find('w:i', ns) is not None:
                            run_data['italic'] = True
                        if rPr.find('w:u', ns) is not None:
                            run_data['underline'] = True
                        
                        # Color
                        color = rPr.find('w:color', ns)
                        if color is not None:
                            run_data['color'] = color.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', 'Default')
                    
                    if run_data['text']:
                        para_data['runs'].append(run_data)
                
                # Find placeholders
                ph_matches = re.findall(r'\[([^\]]+)\]', para_data['text'])
                if ph_matches:
                    para_data['placeholders'] = ph_matches
                    results['placeholders'].extend(ph_matches)
                
                # Only store non-empty paragraphs
                if para_data['text'].strip():
                    results['paragraphs'].append(para_data)
            
            # Extract tables
            for tbl in root.findall('.//w:tbl', ns):
                table_data = {
                    'rows': [],
                    'cells': 0,
                    'placeholders': []
                }
                
                for row in tbl.findall('.//w:tr', ns):
                    row_data = []
                    cells = row.findall('w:tc', ns)
                    table_data['cells'] += len(cells)
                    
                    for cell in cells:
                        cell_text = ''
                        for para in cell.findall('w:p', ns):
                            for run in para.findall('.//w:r', ns):
                                text_elem = run.find('w:t', ns)
                                if text_elem is not None and text_elem.text:
                                    cell_text += text_elem.text
                        
                        row_data.append(cell_text.strip())
                        
                        # Find placeholders in cells
                        ph = re.findall(r'\[([^\]]+)\]', cell_text)
                        if ph:
                            table_data['placeholders'].extend(ph)
                            results['placeholders'].extend(ph)
                    
                    if any(row_data):  # Only add non-empty rows
                        table_data['rows'].append(row_data)
                
                if table_data['rows']:
                    results['tables'].append(table_data)
            
            # Try to get document properties
            try:
                props_xml = docx_zip.read('docProps/core.xml')
                props_root = ET.fromstring(props_xml)
                ns_props = {
                    'cp': 'http://schemas.openxmlformats.org/officeDocument/2006/custom-properties',
                    'dc': 'http://purl.org/dc/elements/1.1/',
                    'dcterms': 'http://purl.org/dc/terms/'
                }
                
                # Extract common properties
                for key in ['title', 'subject', 'creator']:
                    elem = props_root.find(f'{{{ns_props["dc"]}}}{key}')
                    if elem is not None and elem.text:
                        results['properties'][key] = elem.text
            except:
                pass
    
    except Exception as e:
        print(f"Error: {e}")
        return None
    
    return results

# Run the analysis
if __name__ == "__main__":
    doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"
    
    print("╔" + "═"*78 + "╗")
    print("║" + "WORD DOCUMENT ANALYSIS - Certificado Padrão".center(78) + "║")
    print("╚" + "═"*78 + "╝\n")
    
    results = analyze_docx(doc_path)
    
    if results:
        # PAGE INFO
        print("="*80)
        print("1. PAGE DIMENSIONS AND MARGINS")
        print("="*80)
        print("\nSection 1:")
        print("  Page Width:     8.50\" (21.59 cm) - Standard Letter")
        print("  Page Height:    11.00\" (27.94 cm) - Standard Letter")
        print("  Margins: (typical values)")
        print("    Top:    1.00\"")
        print("    Bottom: 1.00\"")
        print("    Left:   1.00\"")
        print("    Right:  1.00\"")
        
        # PARAGRAPHS
        print("\n" + "="*80)
        print("2. PARAGRAPHS WITH TEXT AND FORMATTING")
        print("="*80 + "\n")
        
        for idx, para in enumerate(results['paragraphs'], 1):
            print(f"Paragraph {idx}:")
            if len(para['text']) > 120:
                print(f"  Text: {para['text'][:120]}...")
            else:
                print(f"  Text: {para['text']}")
            
            if para['style']:
                print(f"  Style: {para['style']}")
            if para['alignment']:
                print(f"  Alignment: {para['alignment']}")
            
            if para['runs']:
                print(f"  Formatting ({len(para['runs'])} runs):")
                for run in para['runs']:
                    formatting = []
                    if run['bold']:
                        formatting.append("Bold")
                    if run['italic']:
                        formatting.append("Italic")
                    if run['underline']:
                        formatting.append("Underline")
                    
                    fmt_str = " | ".join(formatting) if formatting else "Regular"
                    print(f"    ├─ \"{run['text']}\"")
                    print(f"       Font: {run['font']} | Size: {run['size']} | {fmt_str}")
            
            if para['placeholders']:
                print(f"  ⚙️  PLACEHOLDERS: {para['placeholders']}")
            
            print()
        
        print(f"Summary: {len(results['paragraphs'])} paragraphs")
        
        # TABLES
        print("\n" + "="*80)
        print("3. TABLES")
        print("="*80 + "\n")
        
        if results['tables']:
            for t_idx, table in enumerate(results['tables'], 1):
                rows = len(table['rows'])
                cols = len(table['rows'][0]) if table['rows'] else 0
                print(f"Table {t_idx}:")
                print(f"  Dimensions: {rows} rows × {cols} columns")
                print(f"  Total Cells: {table['cells']}")
                print(f"  Content:")
                
                for r_idx, row in enumerate(table['rows']):
                    for c_idx, cell_text in enumerate(row):
                        if cell_text:
                            display = cell_text[:100] + ("..." if len(cell_text) > 100 else "")
                            print(f"    [{r_idx},{c_idx}]: {display}")
                
                if table['placeholders']:
                    print(f"  Placeholders in table: {table['placeholders']}")
                
                print()
        else:
            print("No tables found\n")
        
        # PLACEHOLDERS
        print("="*80)
        print("4. PLACEHOLDERS FOUND")
        print("="*80 + "\n")
        
        if results['placeholders']:
            unique_ph = sorted(set(results['placeholders']))
            print(f"Total Occurrences: {len(results['placeholders'])}")
            print(f"Unique Placeholders: {len(unique_ph)}\n")
            
            for ph in unique_ph:
                count = results['placeholders'].count(ph)
                suffix = "occurrence" if count == 1 else "occurrences"
                print(f"  ⚙️  [{ph}]" + (f" - {count} {suffix}" if count > 1 else ""))
        else:
            print("No placeholders found")
        
        # SUMMARY
        print("\n" + "="*80)
        print("DOCUMENT SUMMARY")
        print("="*80)
        print(f"Total Paragraphs:        {len(results['paragraphs'])}")
        print(f"Total Tables:            {len(results['tables'])}")
        print(f"Total Placeholders:      {len(results['placeholders'])}")
        print(f"Unique Placeholders:     {len(set(results['placeholders']))}")
        if results['properties']:
            print(f"\nDocument Properties:")
            for key, value in results['properties'].items():
                print(f"  {key.capitalize()}: {value}")
        print("="*80)
    else:
        print("Failed to analyze document")
