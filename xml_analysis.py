"""
Direct DOCX Analysis by reading XML - No external dependencies beyond standard library
"""

import zipfile
import xml.etree.ElementTree as ET
import re
from pathlib import Path

doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"

print("╔" + "═"*78 + "╗")
print("║" + "WORD DOCUMENT STRUCTURE ANALYSIS (Via XML)".center(78) + "║")
print("║" + "File: Certificado Padrão(1).docx".center(78) + "║")
print("╚" + "═"*78 + "╝\n")

try:
    # Open DOCX as ZIP
    with zipfile.ZipFile(doc_path, 'r') as docx_zip:
        # List all files in the archive
        print("="*80)
        print("DOCX ARCHIVE CONTENTS")
        print("="*80)
        files = docx_zip.namelist()
        print(f"\nTotal files in archive: {len(files)}\n")
        for f in sorted(files)[:30]:  # Show first 30
            print(f"  {f}")
        if len(files) > 30:
            print(f"  ... and {len(files) - 30} more files")
        
        # Read the main document XML
        try:
            document_xml = docx_zip.read('word/document.xml')
            print("\n" + "="*80)
            print("DOCUMENT.XML ANALYSIS")
            print("="*80)
            
            # Parse XML
            root = ET.fromstring(document_xml)
            
            # Get namespace
            namespaces = {
                'w': 'http://schemas.openxmlformats.org/wordprocessingml/2006/main',
                'r': 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'
            }
            
            print("\n📝 EXTRACTED PARAGRAPHS:\n")
            
            # Extract paragraphs
            paragraphs = root.findall('.//w:p', namespaces)
            placeholders = []
            
            for para_idx, para in enumerate(paragraphs, 1):
                # Get text from all runs in paragraph
                text_elements = para.findall('.//w:t', namespaces)
                para_text = ''.join([elem.text or '' for elem in text_elements])
                
                if para_text.strip():
                    print(f"Paragraph {para_idx}:")
                    print(f"  Text: {para_text}")
                    
                    # Check for run formatting
                    runs = para.findall('.//w:r', namespaces)
                    if runs:
                        print(f"  Runs: {len(runs)}")
                        for run_idx, run in enumerate(runs, 1):
                            run_text = ''.join([t.text or '' for t in run.findall('.//w:t', namespaces)])
                            if run_text:
                                run_props = run.find('w:rPr', namespaces)
                                formatting = []
                                if run_props is not None:
                                    if run_props.find('w:b', namespaces) is not None:
                                        formatting.append("Bold")
                                    if run_props.find('w:i', namespaces) is not None:
                                        formatting.append("Italic")
                                    if run_props.find('w:u', namespaces) is not None:
                                        formatting.append("Underline")
                                    
                                    font_elem = run_props.find('w:rFonts', namespaces)
                                    if font_elem is not None:
                                        font_name = font_elem.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}ascii', 'Default')
                                        print(f"    Run {run_idx}: \"{run_text}\" - Font: {font_name}" + 
                                              (f" [{', '.join(formatting)}]" if formatting else ""))
                                    
                                    size_elem = run_props.find('w:sz', namespaces)
                                    if size_elem is not None:
                                        size_val = size_elem.get('{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', 'Default')
                                        try:
                                            size_pt = int(size_val) / 2  # WordML uses half-points
                                            print(f"      Size: {size_pt}pt")
                                        except:
                                            pass
                    
                    # Find placeholders
                    ph = re.findall(r'\[([^\]]+)\]', para_text)
                    if ph:
                        print(f"  ⚙️  PLACEHOLDERS: {ph}")
                        placeholders.extend(ph)
                    
                    print()
            
            # Extract tables
            print("\n" + "="*80)
            print("📊 TABLES:\n")
            tables = root.findall('.//w:tbl', namespaces)
            
            if tables:
                for table_idx, table in enumerate(tables, 1):
                    rows = table.findall('.//w:tr', namespaces)
                    cols = rows[0].findall('.//w:tc', namespaces) if rows else []
                    
                    print(f"Table {table_idx}: {len(rows)} rows × {len(cols)} columns")
                    print("Content:")
                    
                    for r_idx, row in enumerate(rows):
                        cells = row.findall('.//w:tc', namespaces)
                        for c_idx, cell in enumerate(cells):
                            cell_paras = cell.findall('.//w:p', namespaces)
                            cell_text = ''.join([
                                ''.join([t.text or '' for t in para.findall('.//w:t', namespaces)])
                                for para in cell_paras
                            ]).strip()
                            
                            if cell_text:
                                print(f"  [{r_idx},{c_idx}]: {cell_text[:100]}" + 
                                      ("..." if len(cell_text) > 100 else ""))
                                
                                # Find placeholders in tables
                                ph = re.findall(r'\[([^\]]+)\]', cell_text)
                                if ph:
                                    placeholders.extend(ph)
                    print()
            else:
                print("  No tables found\n")
            
            # Placeholders summary
            print("="*80)
            print("PLACEHOLDERS SUMMARY\n")
            
            if placeholders:
                unique_ph = sorted(set(placeholders))
                print(f"Total Occurrences: {len(placeholders)}")
                print(f"Unique Placeholders: {len(unique_ph)}\n")
                
                for ph in unique_ph:
                    count = placeholders.count(ph)
                    print(f"  ⚙️  [{ph}]" + (f" - {count} occurrence(s)" if count > 1 else ""))
            else:
                print("  No placeholders found")
            
            # Read document.xml.rels for relationships (which might include images, etc.)
            print("\n" + "="*80)
            print("DOCUMENT RELATIONSHIPS\n")
            try:
                rels_xml = docx_zip.read('word/_rels/document.xml.rels')
                rels_root = ET.fromstring(rels_xml)
                
                rels_ns = {'r': 'http://schemas.openxmlformats.org/package/2006/relationships'}
                relationships = rels_root.findall('.//r:Relationship', rels_ns)
                
                print(f"Found {len(relationships)} relationships:\n")
                for rel in relationships[:10]:  # Show first 10
                    rel_type = rel.get('Type', 'Unknown')
                    target = rel.get('Target', 'Unknown')
                    rel_id = rel.get('Id', 'Unknown')
                    print(f"  ID: {rel_id}")
                    print(f"     Type: {rel_type.split('/')[-1]}")
                    print(f"     Target: {target}\n")
                
                if len(relationships) > 10:
                    print(f"  ... and {len(relationships) - 10} more")
            except:
                pass
            
        except KeyError:
            print("Could not find document.xml in archive")
        
        # Read core properties
        print("\n" + "="*80)
        print("DOCUMENT PROPERTIES\n")
        try:
            props_xml = docx_zip.read('docProps/core.xml')
            props_root = ET.fromstring(props_xml)
            
            ns = {
                'cp': 'http://schemas.openxmlformats.org/officeDocument/2006/custom-properties',
                'dc': 'http://purl.org/dc/elements/1.1/',
                'dcterms': 'http://purl.org/dc/terms/',
                'dcmitype': 'http://purl.org/dc/dcmitype/',
                'xsi': 'http://www.w3.org/2001/XMLSchema-instance'
            }
            
            # Try to find common properties
            for key in ['title', 'subject', 'creator', 'created', 'modified']:
                elem = props_root.find(f'.//{{{ns.get(key.split("_")[0], "")}}}{key}')
                if elem is None and key in ['created', 'modified']:
                    elem = props_root.find(f'.//{{{ns["dcterms"]}}}{key}')
                if elem is not None and elem.text:
                    print(f"  {key.capitalize()}: {elem.text}")
        except:
            pass
        
except Exception as e:
    print(f"\n❌ Error: {e}")
    import traceback
    traceback.print_exc()

print("\n" + "="*80)
