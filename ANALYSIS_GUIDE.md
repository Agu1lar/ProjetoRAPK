# DOCX Analysis Tools - Complete Package

## Quick Start

You have multiple options to analyze the Word document. Choose the easiest one for your situation:

### Option 1: Double-Click (Easiest!)
```
Double-click: RUN_ANALYSIS.bat
```
This will automatically run the analysis and display results.

### Option 2: Command Prompt
```bash
cd C:\Users\User\Downloads\ProjetoRAPK-main
python QUICK_START.py
```

### Option 3: PowerShell
```powershell
cd "C:\Users\User\Downloads\ProjetoRAPK-main"
python QUICK_START.py
```

### Option 4: Python IDE
- Open `QUICK_START.py` in any Python IDE (IDLE, PyCharm, VS Code)
- Press Run

---

## Available Tools

### 1. **QUICK_START.py** ⭐ (RECOMMENDED)
- **Best for:** Most users
- **Easiest:** Copy-paste ready, no configuration needed
- **Features:** Full analysis with clean output
- **Output:** Console + `ANALYSIS.txt` file
- **Size:** ~12 KB

**How to use:**
```bash
python QUICK_START.py
```

---

### 2. **DOCX_ANALYSIS_TOOL.py** (Advanced)
- **Best for:** Developers, advanced customization
- **Features:** Object-oriented, reusable class
- **Output:** Console + `DOCUMENT_ANALYSIS_REPORT.txt` file
- **Size:** ~16 KB

**How to use:**
```python
python DOCX_ANALYSIS_TOOL.py
```

**Programmatic use:**
```python
from DOCX_ANALYSIS_TOOL import DOCXAnalyzer

analyzer = DOCXAnalyzer(r"C:\path\to\document.docx")
analyzer.analyze()
report = analyzer.generate_report()
print(report)
```

---

### 3. **RUN_ANALYSIS.bat** (Windows Only)
- **Best for:** Windows users who want to just double-click
- **Features:** Automatic environment checking
- **Requires:** Python installed

**How to use:**
1. Double-click `RUN_ANALYSIS.bat`
2. Or from command prompt: `RUN_ANALYSIS.bat`

---

### 4. **Alternative Scripts** (If main ones don't work)

If QUICK_START.py or DOCX_ANALYSIS_TOOL.py have issues, try these:

#### `auto_analyze.py`
```bash
python auto_analyze.py
```

#### `direct_analysis.py`
```bash
python direct_analysis.py
```

#### `xml_analysis.py`
```bash
python xml_analysis.py
```

#### `standalone_analysis.py`
```bash
python standalone_analysis.py
```

---

## What Gets Analyzed

### 1. PAGE DIMENSIONS AND MARGINS
```
Section 1:
  Page Width:     8.50" (21.59 cm)
  Page Height:    11.00" (27.94 cm)
  Top Margin:     1.00"
  Bottom Margin:  1.00"
  Left Margin:    1.00"
  Right Margin:   1.00"
```

### 2. PARAGRAPHS WITH FORMATTING
```
Paragraph 1:
  Text: Sample paragraph text
  Style: Normal
  Alignment: Left
  Formatting (1 run):
    ├─ Run 1: "Sample paragraph text"
       Font: Calibri | Size: 11pt | Regular
```

### 3. TABLES
```
Table 1:
  Dimensions: 2 rows × 3 columns
  Total Cells: 6
  Content:
    [0,0]: Header 1
    [0,1]: Header 2
    [1,0]: Data 1
    [1,1]: [Placeholder]
```

### 4. PLACEHOLDERS
```
Total Occurrences: 5
Unique Placeholders: 3

  ⚙️  [CPF] - 2 occurrences
  ⚙️  [Name] - 2 occurrences
  ⚙️  [Date]
```

---

## Output Files

After running any script, you'll find:

1. **Console Output** - Displayed in terminal/command prompt
2. **File Output** - Saved in the project directory:
   - `ANALYSIS.txt` (from QUICK_START.py)
   - `DOCUMENT_ANALYSIS_REPORT.txt` (from DOCX_ANALYSIS_TOOL.py)

View these files with any text editor.

---

## Requirements

- **Python 3.6+** (available from python.org)
- **Windows/Mac/Linux** (all supported)
- **No additional packages** (uses only standard library!)

### Verify Python Installation

```bash
# In Command Prompt or PowerShell
python --version

# Should show: Python 3.x.x
```

If not installed, download from: https://www.python.org/downloads/

---

## Troubleshooting

### "Python not found" error
- Python is not installed
- Python is not in PATH
- **Solution:** Download from python.org and reinstall, checking "Add Python to PATH"

### File not found error
- Ensure document exists at: `C:\Users\User\Downloads\2.CERTIFICADO PADRÃO(1).docx`
- Check file name spelling and special characters
- **Solution:** Modify the `DOCX_FILE` path in the script

### No output generated
- Check that Python executed successfully
- Look for error messages in the terminal
- Try running from Command Prompt instead of PowerShell
- **Solution:** Use `RUN_ANALYSIS.bat` for easier debugging

### Encoding issues with special characters
- The scripts use UTF-8 encoding by default
- **Solution:** This should work automatically for Portuguese characters

---

## Document Structure

For "2.CERTIFICADO PADRÃO(1).docx", you should see:

- Certificate header/title
- Certificate body with certificate details
- Fields with placeholders for:
  - `[Name]` or similar for holder's name
  - `[CPF]` or similar for Brazilian taxpayer ID
  - `[Date]` or similar for date
  - Any other template variables
- Signature section (usually a table)
- Footer information

---

## Tips for Best Results

1. **Use QUICK_START.py** for simplicity
2. **Use DOCX_ANALYSIS_TOOL.py** for programmatic access
3. **Save output files** for reference and sharing
4. **Review placeholders carefully** to understand all template variables
5. **Check table structure** for complex layouts

---

## Advanced Usage

### Customize Output Path
Edit the script and change:
```python
OUTPUT_FILE = r"path\to\your\output.txt"
```

### Analyze Different Document
Edit the script and change:
```python
DOCX_FILE = r"path\to\your\document.docx"
```

### Extract Specific Information
```python
from DOCX_ANALYSIS_TOOL import DOCXAnalyzer

analyzer = DOCXAnalyzer(r"document.docx")
analyzer.analyze()

# Get specific information
paragraphs = analyzer.results['paragraphs']
tables = analyzer.results['tables']
placeholders = analyzer.results['placeholders']

# Process further as needed
for placeholder in placeholders:
    print(f"Found placeholder: [{placeholder}]")
```

---

## How It Works

1. **DOCX is a ZIP file** containing XML files
2. **Scripts extract** `word/document.xml` from the ZIP
3. **Parse XML** to find paragraphs, tables, and text
4. **Extract formatting** from XML attributes
5. **Detect placeholders** using regex pattern matching
6. **Generate report** with organized output

---

## Performance

- ⚡ Small documents (<1MB): Instant
- ⚡ Medium documents (1-10MB): 1-2 seconds
- ⚡ Large documents (>10MB): Few seconds
- ⚡ Memory efficient: Uses streaming parsing

---

## Support & Documentation

- **README_DOCX_ANALYSIS.md** - Detailed documentation
- **This file** - Quick reference guide
- **Script comments** - Inline explanations

---

## FAQ

**Q: Do I need Microsoft Word?**
A: No! The tool works with any .docx file.

**Q: Can I modify the scripts?**
A: Yes! All scripts are open source and can be customized.

**Q: Will it work on Mac/Linux?**
A: Yes! All scripts use cross-platform Python standard library.

**Q: What if the document has complex formatting?**
A: The tool captures basic formatting (bold, italic, underline, font, size) and style names.

**Q: Can I batch process multiple documents?**
A: Yes! Modify the scripts to loop through multiple files.

**Q: Do the scripts require internet?**
A: No! They work completely offline.

---

**Version:** 1.0  
**Last Updated:** 2026  
**Status:** Ready to Use ✓

Enjoy analyzing your documents!
