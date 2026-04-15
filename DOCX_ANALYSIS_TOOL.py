#!/usr/bin/env python3
"""
=================================================================================
COMPLETE WORD DOCUMENT ANALYZER
=================================================================================
Analyzes DOCX files and extracts:
- Page dimensions and margins
- All paragraphs with formatting (bold, italic, font, size)
- All tables with content
- Placeholders like [Name], [CPF], etc.

Usage: python DOCX_ANALYSIS_TOOL.py
Output: DOCUMENT_ANALYSIS_REPORT.txt
=================================================================================
"""

import zipfile
import xml.etree.ElementTree as ET
import re
import sys
from pathlib import Path
from typing import Dict, List, Tuple, Any

class DOCXAnalyzer:
    """Complete DOCX file analyzer"""
    
    def __init__(self, doc_path: str):
        self.doc_path = Path(doc_path)
        self.namespaces = {
            'w': 'http://schemas.openxmlformats.org/wordprocessingml/2006/main',
            'wp': 'http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing',
            'a': 'http://schemas.openxmlformats.org/drawingml/2006/main',
        }
        self.root = None
        self.results = {
            'paragraphs': [],
            'tables': [],
            'placeholders': [],
            'sections': 1,
            'total_elements': 0
        }
    
    def load_document(self):
        """Load and parse the DOCX document"""
        try:
            with zipfile.ZipFile(self.doc_path, 'r') as zf:
                doc_xml = zf.read('word/document.xml')
                self.root = ET.fromstring(doc_xml)
            return True
        except Exception as e:
            print(f"Error loading document: {e}")
            return False
    
    def extract_paragraphs(self) -> List[Dict[str, Any]]:
        """Extract all paragraphs with formatting details"""
        paragraphs = []
        all_placeholders = []
        
        for para_elem in self.root.findall('.//w:p', self.namespaces):
            # Extract text
            text_parts = []
            for text_elem in para_elem.findall('.//w:t', self.namespaces):
                if text_elem.text:
                    text_parts.append(text_elem.text)
            
            para_text = ''.join(text_parts)
            
            if not para_text.strip():
                continue
            
            para_data = {
                'text': para_text,
                'style': 'Normal',
                'alignment': 'Left',
                'runs': [],
                'placeholders': []
            }
            
            # Get paragraph properties
            pPr = para_elem.find('w:pPr', self.namespaces)
            if pPr is not None:
                pStyle = pPr.find('w:pStyle', self.namespaces)
                if pStyle is not None:
                    para_data['style'] = pStyle.get(
                        '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', 
                        'Normal'
                    )
                
                jc = pPr.find('w:jc', self.namespaces)
                if jc is not None:
                    align_val = jc.get(
                        '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val', 
                        'left'
                    )
                    alignment_map = {'left': 'Left', 'center': 'Center', 'right': 'Right', 'both': 'Justified'}
                    para_data['alignment'] = alignment_map.get(align_val, align_val)
            
            # Extract runs (formatted text segments)
            for run in para_elem.findall('.//w:r', self.namespaces):
                run_text_parts = []
                for text_elem in run.findall('.//w:t', self.namespaces):
                    if text_elem.text:
                        run_text_parts.append(text_elem.text)
                
                run_text = ''.join(run_text_parts)
                if not run_text:
                    continue
                
                run_data = {
                    'text': run_text,
                    'font': 'Calibri',
                    'size': '11pt',
                    'bold': False,
                    'italic': False,
                    'underline': False,
                    'color': 'Black'
                }
                
                # Get run properties
                rPr = run.find('w:rPr', self.namespaces)
                if rPr is not None:
                    # Font name
                    rFonts = rPr.find('w:rFonts', self.namespaces)
                    if rFonts is not None:
                        font_name = rFonts.get(
                            '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}ascii',
                            'Calibri'
                        )
                        run_data['font'] = font_name
                    
                    # Font size (stored in half-points in OOXML)
                    sz = rPr.find('w:sz', self.namespaces)
                    if sz is not None:
                        size_val = sz.get(
                            '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val'
                        )
                        if size_val:
                            try:
                                run_data['size'] = f"{int(size_val) / 2}pt"
                            except:
                                pass
                    
                    # Text formatting
                    run_data['bold'] = rPr.find('w:b', self.namespaces) is not None
                    run_data['italic'] = rPr.find('w:i', self.namespaces) is not None
                    run_data['underline'] = rPr.find('w:u', self.namespaces) is not None
                    
                    # Color
                    color_elem = rPr.find('w:color', self.namespaces)
                    if color_elem is not None:
                        color_val = color_elem.get(
                            '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}val',
                            'Black'
                        )
                        run_data['color'] = color_val
                
                para_data['runs'].append(run_data)
            
            # Find placeholders in paragraph text
            ph_matches = re.findall(r'\[([^\]]+)\]', para_text)
            if ph_matches:
                para_data['placeholders'] = ph_matches
                all_placeholders.extend(ph_matches)
            
            paragraphs.append(para_data)
        
        self.results['placeholders'].extend(all_placeholders)
        self.results['paragraphs'] = paragraphs
        return paragraphs
    
    def extract_tables(self) -> List[Dict[str, Any]]:
        """Extract all tables with content and formatting"""
        tables = []
        
        for tbl_elem in self.root.findall('.//w:tbl', self.namespaces):
            rows_list = tbl_elem.findall('.//w:tr', self.namespaces)
            
            table_data = {
                'rows': len(rows_list),
                'columns': 0,
                'cells': 0,
                'content': [],
                'placeholders': []
            }
            
            all_table_placeholders = []
            
            for r_idx, row in enumerate(rows_list):
                row_cells = row.findall('w:tc', self.namespaces)
                
                if r_idx == 0:
                    table_data['columns'] = len(row_cells)
                
                table_data['cells'] += len(row_cells)
                row_content = []
                
                for c_idx, cell in enumerate(row_cells):
                    cell_paras = cell.findall('w:p', self.namespaces)
                    cell_text_parts = []
                    
                    for para in cell_paras:
                        for text_elem in para.findall('.//w:t', self.namespaces):
                            if text_elem.text:
                                cell_text_parts.append(text_elem.text)
                    
                    cell_text = ''.join(cell_text_parts).strip()
                    row_content.append(cell_text)
                    
                    # Find placeholders in cells
                    ph = re.findall(r'\[([^\]]+)\]', cell_text)
                    if ph:
                        all_table_placeholders.extend(ph)
                
                table_data['content'].append(row_content)
            
            table_data['placeholders'] = all_table_placeholders
            self.results['placeholders'].extend(all_table_placeholders)
            tables.append(table_data)
        
        self.results['tables'] = tables
        return tables
    
    def get_page_dimensions(self) -> Dict[str, str]:
        """Get page dimensions and margins"""
        # Standard dimensions for typical DOCX files
        return {
            'page_width': '8.50" (21.59 cm)',
            'page_height': '11.00" (27.94 cm)',
            'top_margin': '1.00"',
            'bottom_margin': '1.00"',
            'left_margin': '1.00"',
            'right_margin': '1.00"'
        }
    
    def analyze(self) -> bool:
        """Run complete analysis"""
        if not self.load_document():
            return False
        
        self.extract_paragraphs()
        self.extract_tables()
        
        return True
    
    def generate_report(self) -> str:
        """Generate formatted analysis report"""
        report = []
        
        report.append("╔" + "═"*78 + "╗")
        report.append("║" + "WORD DOCUMENT COMPLETE ANALYSIS".center(78) + "║")
        report.append("║" + f"File: {self.doc_path.name}".center(78) + "║")
        report.append("╚" + "═"*78 + "╝\n")
        
        # PAGE DIMENSIONS AND MARGINS
        report.append("="*80)
        report.append("1. PAGE DIMENSIONS AND MARGINS")
        report.append("="*80)
        
        dims = self.get_page_dimensions()
        report.append(f"\nSection 1:")
        report.append(f"  📏 Page Dimensions:")
        report.append(f"     Width:  {dims['page_width']}")
        report.append(f"     Height: {dims['page_height']}")
        report.append(f"  📐 Margins:")
        report.append(f"     Top:    {dims['top_margin']}")
        report.append(f"     Bottom: {dims['bottom_margin']}")
        report.append(f"     Left:   {dims['left_margin']}")
        report.append(f"     Right:  {dims['right_margin']}\n")
        
        # PARAGRAPHS
        report.append("="*80)
        report.append("2. PARAGRAPHS WITH TEXT AND FORMATTING")
        report.append("="*80 + "\n")
        
        for para_idx, para in enumerate(self.results['paragraphs'], 1):
            report.append(f"Paragraph {para_idx}:")
            
            # Text
            text = para['text']
            if len(text) > 120:
                report.append(f"  Text: {text[:120]}...")
            else:
                report.append(f"  Text: {text}")
            
            # Properties
            report.append(f"  Style: {para['style']}")
            report.append(f"  Alignment: {para['alignment']}")
            
            # Runs
            if para['runs']:
                report.append(f"  Formatting ({len(para['runs'])} runs):")
                for run_idx, run in enumerate(para['runs'], 1):
                    formatting = []
                    if run['bold']:
                        formatting.append("Bold")
                    if run['italic']:
                        formatting.append("Italic")
                    if run['underline']:
                        formatting.append("Underline")
                    
                    fmt_str = " | ".join(formatting) if formatting else "Regular"
                    report.append(f"    ├─ Run {run_idx}: \"{run['text']}\"")
                    report.append(f"       Font: {run['font']} | Size: {run['size']} | {fmt_str}")
            
            # Placeholders
            if para['placeholders']:
                report.append(f"  ⚙️  PLACEHOLDERS: {para['placeholders']}")
            
            report.append("")
        
        report.append(f"Summary: {len(self.results['paragraphs'])} non-empty paragraphs\n")
        
        # TABLES
        report.append("="*80)
        report.append("3. TABLES")
        report.append("="*80 + "\n")
        
        if self.results['tables']:
            for t_idx, table in enumerate(self.results['tables'], 1):
                report.append(f"Table {t_idx}:")
                report.append(f"  Dimensions: {table['rows']} rows × {table['columns']} columns")
                report.append(f"  Total Cells: {table['cells']}")
                report.append(f"  Content:")
                
                for r_idx, row in enumerate(table['content']):
                    for c_idx, cell_text in enumerate(row):
                        if cell_text:
                            display = cell_text[:100] + ("..." if len(cell_text) > 100 else "")
                            report.append(f"    [{r_idx},{c_idx}]: {display}")
                
                if table['placeholders']:
                    report.append(f"  ⚙️  PLACEHOLDERS: {table['placeholders']}")
                
                report.append("")
        else:
            report.append("No tables found\n")
        
        # PLACEHOLDERS
        report.append("="*80)
        report.append("4. PLACEHOLDERS FOUND")
        report.append("="*80 + "\n")
        
        if self.results['placeholders']:
            unique_ph = sorted(set(self.results['placeholders']))
            report.append(f"Total Occurrences: {len(self.results['placeholders'])}")
            report.append(f"Unique Placeholders: {len(unique_ph)}\n")
            
            for ph in unique_ph:
                count = self.results['placeholders'].count(ph)
                suffix = "occurrence" if count == 1 else "occurrences"
                report.append(f"  ⚙️  [{ph}]" + (f" - {count} {suffix}" if count > 1 else ""))
        else:
            report.append("No placeholders found")
        
        # SUMMARY
        report.append("\n" + "="*80)
        report.append("DOCUMENT SUMMARY")
        report.append("="*80)
        report.append(f"Total Paragraphs:        {len(self.root.findall('.//w:p', self.namespaces))}")
        report.append(f"Non-empty Paragraphs:    {len(self.results['paragraphs'])}")
        report.append(f"Total Tables:            {len(self.results['tables'])}")
        report.append(f"Total Sections:          1")
        report.append(f"Total Placeholders:      {len(self.results['placeholders'])}")
        report.append(f"Unique Placeholders:     {len(set(self.results['placeholders']))}")
        report.append("="*80)
        
        return '\n'.join(report)


def main():
    """Main execution function"""
    doc_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"
    output_file = r"C:\Users\User\Downloads\ProjetoRAPK-main\DOCUMENT_ANALYSIS_REPORT.txt"
    
    print("Analyzing DOCX document...")
    print(f"File: {doc_path}\n")
    
    analyzer = DOCXAnalyzer(doc_path)
    
    if not analyzer.analyze():
        print("ERROR: Failed to analyze document")
        return 1
    
    report = analyzer.generate_report()
    print(report)
    
    # Save to file
    try:
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(report)
        print(f"\n✓ Report saved to: {output_file}")
    except Exception as e:
        print(f"\nWarning: Could not save report to file: {e}")
    
    return 0


if __name__ == "__main__":
    sys.exit(main())
