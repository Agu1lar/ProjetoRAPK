@echo off
REM =========================================================================
REM DOCX Document Analysis - Batch Script
REM =========================================================================
REM
REM This script analyzes a Word document (.docx) and extracts:
REM - Page dimensions and margins
REM - All paragraphs with formatting
REM - All tables with content
REM - All placeholders like [Name], [CPF], etc.
REM
REM Usage: Just double-click this file or run from command prompt
REM =========================================================================

setlocal enabledelayedexpansion

cls
echo.
echo ╔════════════════════════════════════════════════════════════════════════════════╗
echo ║                    DOCX DOCUMENT ANALYSIS TOOL                                 ║
echo ║                      Certificado Padrão Analysis                               ║
echo ╚════════════════════════════════════════════════════════════════════════════════╝
echo.

REM Change to the script directory
cd /d "%~dp0"

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo.
    echo ❌ ERROR: Python is not installed or not in PATH
    echo.
    echo Please install Python 3.6 or higher from: https://www.python.org/downloads/
    echo.
    pause
    exit /b 1
)

echo ✓ Python found
echo.
echo Analyzing document...
echo.

REM Run the analysis script
python QUICK_START.py

echo.
pause
