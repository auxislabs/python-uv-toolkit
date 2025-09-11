# Publishing Guide - Python UV Toolkit

## 📦 Publishing to Both Marketplaces

### VS Code Marketplace
```bash
# Package and publish to VS Code
npx @vscode/vsce package
npx @vscode/vsce publish
```

### Cursor Marketplace (Open VSX)
```bash
# Package and publish to Cursor
npx @vscode/vsce package
./publish-ovsx.sh
```

## 🔑 Authentication Methods

### Option 1: Environment Variable (Recommended)
```bash
export OVSX_PAT="your-token-here"
./publish-ovsx.sh
```

### Option 2: Interactive Prompt
```bash
./publish-ovsx.sh
# Script will prompt for token
```

## 🚀 Complete Release Workflow

### 1. Update Version
```bash
# Edit package.json version field
# Update CHANGELOG.md
```

### 2. Build and Test
```bash
npm run compile
npm test  # if you have tests
```

### 3. Package
```bash
npx @vscode/vsce package
```

### 4. Publish to Both Marketplaces
```bash
# VS Code
npx @vscode/vsce publish

# Cursor
./publish-ovsx.sh
```

### 5. Commit and Tag
```bash
git add .
git commit -m "Release v1.0.0"
git tag v1.0.0
git push origin master --tags
```

### 6. Create GitHub Release
```bash
# Automated release (recommended)
./create-github-release.sh

# Manual release
gh release create v1.0.0 python-uv-toolkit-1.0.0.vsix --title "Release Title"
```

**📋 For detailed GitHub release workflow, see [GITHUB-RELEASES.md](GITHUB-RELEASES.md)**

## 📊 Published Locations

- **VS Code**: https://marketplace.visualstudio.com/items?itemName=AuxisLabs.python-uv-toolkit
- **Open VSX**: https://open-vsx.org/extension/AuxisLabs/python-uv-toolkit
- **GitHub**: https://github.com/auxislabs/python-uv-toolkit

## 🔧 Token Management

### Get Open VSX Token
1. Visit: https://open-vsx.org/user-settings/tokens
2. Generate new token
3. Copy and store securely

### Security Best Practices
- ✅ Never commit tokens to git
- ✅ Use environment variables
- ✅ Rotate tokens periodically
- ✅ Use script prompts for manual publishing
