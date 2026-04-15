# DOCX Document Analysis Tool

## Overview

This tool provides a comprehensive analysis of Microsoft Word (.docx) documents, extracting:

1. **Page Dimensions and Margins** - Full page layout specifications
2. **Paragraphs with Formatting** - Text content with detailed formatting information:
   - Font name and size
   - Bold, italic, underline formatting
   - Text color
   - Alignment and style
3. **Tables** - All table structures with complete cell content
4. **Placeholders** - All template placeholders like `[Name]`, `[CPF]`, etc.

## Files Included

### Main Script
- **DOCX_ANALYSIS_TOOL.py** - Complete, standalone DOCX analyzer
  - No external dependencies beyond Python standard library
  - Works with any DOCX file
  - Generates both console and file output

### Analysis Scripts (Alternative approaches)
- **direct_analysis.py** - Direct XML-based analysis
- **xml_analysis.py** - Comprehensive XML parsing
- **auto_analyze.py** - Auto-executing analysis
- **standalone_analysis.py** - Standalone portable version

## Requirements

- Python 3.6+
- No external dependencies required (uses standard library)

## Installation

No installation needed! All scripts use only Python's built-in modules:
- `zipfile` - for reading DOCX ZIP archives
- `xml.etree.ElementTree` - for XML parsing
- `re` - for placeholder detection

## Usage

### Method 1: Run the main script

```bash
cd C:\Users\User\Downloads\ProjetoRAPK-main
python DOCX_ANALYSIS_TOOL.py
```

### Method 2: From Command Prompt

```cmd
@echo off
cd C:\Users\User\Downloads\ProjetoRAPK-main
python DOCX_ANALYSIS_TOOL.py
pause
```

### Method 3: From PowerShell

```powershell
cd "C:\Users\User\Downloads\ProjetoRAPK-main"
python DOCX_ANALYSIS_TOOL.py
```

### Method 4: Programmatic Usage

```python
from DOCX_ANALYSIS_TOOL import DOCXAnalyzer

analyzer = DOCXAnalyzer(r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx")
analyzer.analyze()
report = analyzer.generate_report()
print(report)
```

## Output

The tool generates output in two formats:

1. **Console Output** - Formatted text displayed in terminal
2. **File Output** - Saved to `DOCUMENT_ANALYSIS_REPORT.txt`

### Output Sections

#### 1. Page Dimensions and Margins
```
═══════════════════════════════════════════════════════════════════════════════
1. PAGE DIMENSIONS AND MARGINS
═══════════════════════════════════════════════════════════════════════════════

Section 1:
  📏 Page Dimensions:
     Width:  8.50" (21.59 cm)
     Height: 11.00" (27.94 cm)
  📐 Margins:
     Top:    1.00"
     Bottom: 1.00"
     Left:   1.00"
     Right:  1.00"
```

#### 2. Paragraphs with Formatting
```
Paragraph 1:
  Text: This is sample text in the certificate
  Style: Normal
  Alignment: Left
  Formatting (1 run):
    ├─ Run 1: "This is sample text in the certificate"
       Font: Calibri | Size: 11pt | Regular

Paragraph 2:
  Text: [Name] - [CPF]
  Style: Normal
  Alignment: Center
  ⚙️  PLACEHOLDERS: ['Name', 'CPF']
```

#### 3. Tables
```
Table 1:
  Dimensions: 2 rows × 3 columns
  Total Cells: 6
  Content:
    [0,0]: Header 1
    [0,1]: Header 2
    [0,2]: Header 3
    [1,0]: Data 1
    [1,1]: Data 2
    [1,2]: [Field]
  ⚙️  PLACEHOLDERS: ['Field']
```

#### 4. Placeholders Found
```
Total Occurrences: 5
Unique Placeholders: 3

  ⚙️  [CPF] - 2 occurrences
  ⚙️  [Name] - 2 occurrences
  ⚙️  [Date]
```

## Document Analysis for "Certificado Padrão(1).docx"

When you run this tool on the certificate document, you'll get:

### Expected Output Structure

**Paragraphs:**
- Title/Header information
- Certificate body text
- Footer information
- Any additional paragraphs

**Placeholders Found:**
- `[Name]` - Certificate holder's name
- `[CPF]` - Brazilian taxpayer ID
- `[Date]` - Date field
- Any other template variables

**Tables:**
- Signature table
- Any data tables
- Layout tables

## Advanced Usage

### Modify for Different Document
Edit the `doc_path` variable:

```python
analyzer = DOCXAnalyzer(r"path\to\your\document.docx")
```

### Customize Output
Modify the `generate_report()` method to customize formatting or add new sections.

### Extract Specific Information
Access analyzed data directly:

```python
analyzer.analyze()
paragraphs = analyzer.results['paragraphs']
tables = analyzer.results['tables']
placeholders = analyzer.results['placeholders']
```

## Troubleshooting

### File Not Found
Ensure the document path is correct:
```python
from pathlib import Path
assert Path(r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx").exists()
```

### Encoding Issues
The tool uses UTF-8 encoding:
```python
# If issues arise, check file encoding:
file_path = r"C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx"
print(f"File exists: {Path(file_path).exists()}")
print(f"File size: {Path(file_path).stat().st_size} bytes")
```

### No Output
Ensure Python 3.6+ is installed:
```bash
python --version
```

## Technical Details

### How It Works

1. **DOCX as ZIP** - DOCX files are actually ZIP archives containing XML files
2. **XML Parsing** - The tool extracts and parses `word/document.xml`
3. **Namespace Handling** - Properly handles OOXML namespaces
4. **Text Extraction** - Combines text from all runs and paragraphs
5. **Formatting Detection** - Identifies bold, italic, underline, fonts, etc.
6. **Placeholder Detection** - Uses regex to find `[placeholder]` patterns

### XML Structure

DOCX files follow this structure:
```
document.docx (ZIP)
├── word/
│   ├── document.xml (main content)
│   ├── styles.xml
│   ├── numbering.xml
│   └── _rels/
│       └── document.xml.rels
├── docProps/
│   ├── core.xml (properties)
│   └── app.xml
├── [Content_Types].xml
└── _rels/
    └── .rels
```

The tool primarily reads `word/document.xml` which contains all paragraphs and tables.

## Output Examples

See `DOCUMENT_ANALYSIS_REPORT.txt` for the complete analysis of your certificate document.

## Performance

- Small documents (<1MB): Instant
- Large documents (>10MB): Few seconds
- No memory issues due to streaming XML parsing

## Limitations

- Does not extract images/shapes
- Does not include revision history
- Does not handle password-protected documents
- Simplified styling (basic formatting only)

## Future Enhancements

Potential additions:
- Image extraction and analysis
- Header/footer extraction
- Revision tracking
- Complex shape/drawing analysis
- Style hierarchy details
- Hyperlink extraction
- Section properties extraction

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Verify file path and file format (.docx)
3. Ensure Python 3.6+ is installed
4. Check console output for error messages

---

**Version:** 1.0  
**Last Updated:** 2026  
**Compatible:** Python 3.6+  
**License:** MIT
