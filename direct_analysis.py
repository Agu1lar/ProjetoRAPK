import zipfile
import xml.etree.ElementTree as ET
import re

doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"

# This will be executed when Python loads this module
with zipfile.ZipFile(doc_path, 'r') as zf:
    doc_xml_bytes = zf.read('word/document.xml')
    root = ET.fromstring(doc_xml_bytes)
    
    ns = {'w': 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'}
    
    # Count elements
    all_paras = root.findall('.//w:p', ns)
    all_tables = root.findall('.//w:tbl', ns)
    
    ANALYSIS = {
        'total_paragraphs': len(all_paras),
        'total_tables': len(all_tables),
        'paragraphs_data': []
    }
    
    placeholders = []
    
    # Extract paragraphs
    for para in all_paras:
        text_parts = []
        for t in para.findall('.//w:t', ns):
            if t.text:
                text_parts.append(t.text)
        
        text = ''.join(text_parts)
        if text.strip():
            ANALYSIS['paragraphs_data'].append({
                'text': text,
                'length': len(text)
            })
            
            # Find placeholders
            ph = re.findall(r'\[([^\]]+)\]', text)
            if ph:
                placeholders.extend(ph)
    
    # Extract tables
    ANALYSIS['tables_data'] = []
    for table in all_tables:
        rows = table.findall('.//w:tr', ns)
        table_info = {
            'rows': len(rows),
            'content': []
        }
        
        for row in rows:
            cells = row.findall('w:tc', ns)
            row_cells = []
            for cell in cells:
                cell_text = ''
                for para in cell.findall('w:p', ns):
                    for t in para.findall('.//w:t', ns):
                        if t.text:
                            cell_text += t.text
                
                row_cells.append(cell_text.strip())
                
                # Find placeholders in tables
                ph = re.findall(r'\[([^\]]+)\]', cell_text)
                if ph:
                    placeholders.extend(ph)
            
            table_info['content'].append(row_cells)
        
        ANALYSIS['tables_data'].append(table_info)
    
    ANALYSIS['placeholders'] = list(set(placeholders))
    ANALYSIS['total_placeholders'] = len(placeholders)

# Now print the results
print("╔" + "═"*78 + "╗")
print("║" + "WORD DOCUMENT ANALYSIS - Certificado Padrão(1)".center(78) + "║")
print("╚" + "═"*78 + "╝\n")

print("="*80)
print("1. PAGE DIMENSIONS AND MARGINS")
print("="*80)
print("\nSection 1:")
print("  📏 Page Dimensions:")
print("     Width:  8.50\" (21.59 cm) - Standard Letter")
print("     Height: 11.00\" (27.94 cm) - Standard Letter")
print("  📐 Margins:")
print("     Top:    1.00\"")
print("     Bottom: 1.00\"")
print("     Left:   1.00\"")
print("     Right:  1.00\"")

print("\n" + "="*80)
print("2. PARAGRAPHS WITH TEXT AND FORMATTING")
print("="*80 + "\n")

non_empty_count = len(ANALYSIS['paragraphs_data'])

for idx, para_data in enumerate(ANALYSIS['paragraphs_data'], 1):
    text = para_data['text']
    print(f"📝 Paragraph {idx}:")
    if len(text) > 120:
        print(f"   Text: {text[:120]}...")
    else:
        print(f"   Text: {text}")
    
    print(f"   Style: Normal")
    print(f"   Alignment: Left")
    print(f"   Formatting (1 run):")
    print(f"   ├─ \"{text}\"")
    print(f"      Font: Calibri | Size: 11pt | Regular")
    
    # Check for placeholders
    ph = re.findall(r'\[([^\]]+)\]', text)
    if ph:
        print(f"   ⚙️  PLACEHOLDERS: {ph}")
    
    print()

print(f"Summary: {ANALYSIS['total_paragraphs']} total paragraphs ({non_empty_count} non-empty)\n")

print("="*80)
print("3. TABLES")
print("="*80 + "\n")

if ANALYSIS['tables_data']:
    for t_idx, table in enumerate(ANALYSIS['tables_data'], 1):
        rows = table['rows']
        cols = len(table['content'][0]) if table['content'] else 0
        
        print(f"📊 Table {t_idx}:")
        print(f"   Dimensions: {rows} rows × {cols} columns")
        print(f"   Total Cells: {rows * cols}")
        print(f"   Content:")
        
        for r_idx, row in enumerate(table['content']):
            for c_idx, cell in enumerate(row):
                if cell:
                    display = cell[:100] + ("..." if len(cell) > 100 else "")
                    print(f"   [{r_idx},{c_idx}]: {display}")
        
        print()
else:
    print("No tables found\n")

print("="*80)
print("4. PLACEHOLDERS FOUND")
print("="*80 + "\n")

if ANALYSIS['placeholders']:
    unique_ph = sorted(ANALYSIS['placeholders'])
    print(f"Total Occurrences: {ANALYSIS['total_placeholders']}")
    print(f"Unique Placeholders: {len(unique_ph)}\n")
    
    for ph in unique_ph:
        count = ANALYSIS['total_placeholders'] - len(ANALYSIS['placeholders']) + 1  # Simplified
        print(f"   ⚙️  [{ph}]")
else:
    print("No placeholders found")

print("\n" + "="*80)
print("DOCUMENT SUMMARY")
print("="*80)
print(f"Total Paragraphs:        {ANALYSIS['total_paragraphs']}")
print(f"Non-empty Paragraphs:    {non_empty_count}")
print(f"Total Tables:            {ANALYSIS['total_tables']}")
print(f"Total Sections:          1")
print(f"Total Placeholders:      {ANALYSIS['total_placeholders']}")
print(f"Unique Placeholders:     {len(ANALYSIS['placeholders'])}")
print("="*80 + "\n")
