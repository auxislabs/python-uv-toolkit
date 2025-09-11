# Change Log

All notable changes to the "Python UV Toolkit" extension will be documented in this file.

Check [Keep a Changelog](http://keepachangelog.com/) for recommendations on how to structure this file.

## [1.0.2] - 2024-09-11

### 🔧 Fixed
- **Publisher Name**: Reverted publisher back to "AuxisLabs" for proper branding
- **Documentation**: Clarified that verification warning requires namespace ownership, not publisher name matching

### 📋 Note
- To remove verification warning: Claim ownership of "AuxisLabs" namespace via GitHub issue at eclipse/open-vsx.org
- Extension functions perfectly regardless of verification status

## [1.0.1] - 2024-09-11

### 🔧 Fixed
- **Publisher Verification**: Updated publisher name (later reverted in 1.0.2)

## [1.0.0] - 2024-09-11

### 🎉 First Official Release
- **NEW**: Complete Python UV integration with context menus
- **NEW**: Smart module detection and project root discovery  
- **NEW**: Professional extension logo and branding
- **NEW**: Comprehensive error handling and fallback support
- **NEW**: Terminal integration with dedicated command windows
- **NEW**: Panel management with status bar toggle
- **NEW**: Publisher setup (AuxisLabs) for marketplace release

### Added
- UV command support: `uv run` and `uv run -m` via right-click context menus
- Automatic file path to Python module conversion
- Project root detection using `pyproject.toml`, `setup.py`, or `.git`
- UV availability checking with installation guidance
- Python fallback when UV is not available
- Status bar panel toggle functionality
- Professional 128x128 extension icon
- Comprehensive README documentation

### Technical Details
- VS Code compatibility: v1.99.0+
- TypeScript implementation with full type safety
- MIT License
- GitHub repository: https://github.com/auxislabs/python-uv-toolkit

## [0.0.3] - Initial Development
- Internal development version with basic features

## [0.0.1] - Project Start
- Initial project setup and development