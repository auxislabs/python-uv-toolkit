# GitHub Releases Guide - Python UV Toolkit

## 📋 Prerequisites

### Required Tools
- [x] **Git** - Version control
- [x] **Node.js & npm** - For building the extension
- [x] **GitHub CLI (gh)** - For creating releases from command line
- [x] **GitHub Account** - With repository access
- [x] **Personal Access Token** - With appropriate permissions

### Install GitHub CLI
```bash
# macOS (using Homebrew)
brew install gh

# Windows (using Chocolatey)
choco install gh

# Linux (Debian/Ubuntu)
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update
sudo apt install gh
```

### GitHub Authentication Setup
```bash
# Authenticate GitHub CLI
gh auth login

# Follow the prompts:
# 1. Choose "GitHub.com"
# 2. Choose "HTTPS" 
# 3. Authenticate Git: Yes
# 4. Choose authentication method (Token recommended)
# 5. Paste your Personal Access Token
```

### GitHub Token Permissions
Your Personal Access Token needs these scopes:
- [x] `repo` - Full repository access
- [x] `workflow` - GitHub Actions workflow access
- [x] `write:packages` - Package publishing (if needed)

**Get Token**: [https://github.com/settings/tokens](https://github.com/settings/tokens)

## 🚀 Release Workflow

### Step 1: Prepare Release
```bash
# 1. Update version in package.json
# 2. Update CHANGELOG.md with new version
# 3. Commit changes
git add .
git commit -m "Release v1.0.0: [description]"
git push origin master

# 4. Create version tag
git tag v1.0.0
git push origin v1.0.0
```

### Step 2: Build Extension Package
```bash
# Compile TypeScript
npm run compile

# Create extension package
npx @vscode/vsce package

# Verify package created
ls -la *.vsix
```

### Step 3: Create GitHub Release
```bash
# Method 1: Using release script
./create-github-release.sh

# Method 2: Manual command
gh release create v1.0.0 python-uv-toolkit-1.0.0.vsix \
  --title "Python UV Toolkit v1.0.0 - [Release Title]" \
  --notes "Release description here"

# Method 3: With release notes file
gh release create v1.0.0 python-uv-toolkit-1.0.0.vsix \
  --title "Python UV Toolkit v1.0.0" \
  --notes-file RELEASE_NOTES.md
```

## 🛠️ Automated Release Script

### Create Release Script
```bash
#!/bin/bash
# File: create-github-release.sh

set -e  # Exit on any error

echo "🚀 Creating GitHub Release for Python UV Toolkit"

# Get version from package.json
VERSION=$(node -p "require('./package.json').version")
TAG="v$VERSION"

echo "📦 Version: $VERSION"
echo "🏷️  Tag: $TAG"

# Check if tag exists
if git rev-parse "$TAG" >/dev/null 2>&1; then
    echo "✅ Tag $TAG exists"
else
    echo "❌ Tag $TAG not found. Create it first:"
    echo "   git tag $TAG"
    echo "   git push origin $TAG"
    exit 1
fi

# Check for VSIX file
VSIX_FILE="python-uv-toolkit-$VERSION.vsix"
if [ ! -f "$VSIX_FILE" ]; then
    echo "❌ Package file not found: $VSIX_FILE"
    echo "💡 Run: npx @vscode/vsce package"
    exit 1
fi

echo "📦 Found package: $VSIX_FILE"

# Generate release notes
cat > temp_release_notes.md << EOF
# Python UV Toolkit $TAG

## 🎯 What's New
- [Add release highlights here]

## 📦 Installation
- **VS Code**: Search "Python UV Toolkit" in Extensions
- **Cursor**: Search "Python UV Toolkit" in Extensions  
- **Manual**: Download .vsix file below

## 🔗 Links
- **Repository**: https://github.com/auxislabs/python-uv-toolkit
- **VS Code Marketplace**: https://marketplace.visualstudio.com/items?itemName=AuxisLabs.python-uv-toolkit
- **Open VSX (Cursor)**: https://open-vsx.org/extension/AuxisLabs/python-uv-toolkit

See [CHANGELOG.md](CHANGELOG.md) for detailed changes.
EOF

# Create release
echo "🚀 Creating GitHub release..."
gh release create "$TAG" "$VSIX_FILE" \
  --title "Python UV Toolkit $TAG" \
  --notes-file temp_release_notes.md

# Cleanup
rm temp_release_notes.md

echo "✅ Release created successfully!"
echo "🔗 View at: https://github.com/auxislabs/python-uv-toolkit/releases/tag/$TAG"
```

### Make Script Executable
```bash
chmod +x create-github-release.sh
```

## 📝 Release Notes Template

### Create Template File
```markdown
# Python UV Toolkit v1.0.0

## 🎯 What's New
- [Feature 1]: Description
- [Feature 2]: Description
- [Bug Fix]: Description

## 🔄 Changes
- **Added**: New features
- **Changed**: Modified features  
- **Fixed**: Bug fixes
- **Removed**: Deprecated features

## 🔧 Technical Details
- **VS Code Compatibility**: v1.99.0+
- **Package Size**: [X] KB
- **Dependencies**: Updated/Added

## 📦 Installation Methods

### VS Code Marketplace
1. Open VS Code
2. Go to Extensions (`Ctrl+Shift+X`)
3. Search "Python UV Toolkit"
4. Click Install

### Cursor Marketplace
1. Open Cursor
2. Go to Extensions (`Ctrl+Shift+X`)
3. Search "Python UV Toolkit"
4. Click Install

### Manual Installation
1. Download `python-uv-toolkit-1.0.0.vsix` below
2. Open VS Code/Cursor
3. Run `Extensions: Install from VSIX...`
4. Select downloaded file

## 🔗 Links
- **Repository**: https://github.com/auxislabs/python-uv-toolkit
- **Issues**: https://github.com/auxislabs/python-uv-toolkit/issues
- **Changelog**: [CHANGELOG.md](CHANGELOG.md)

## 🙏 Thanks
Thanks to all contributors and users!
```

## 📊 Release Management Best Practices

### Version Numbering
- **Major** (1.0.0): Breaking changes, major new features
- **Minor** (1.1.0): New features, backwards compatible
- **Patch** (1.0.1): Bug fixes, small improvements

### Release Checklist
- [x] Update version in `package.json`
- [x] Update `CHANGELOG.md`
- [x] Test extension functionality
- [x] Build and test package (`npx @vscode/vsce package`)
- [x] Commit all changes
- [x] Create and push git tag
- [x] Create GitHub release with build artifact
- [x] Verify release is accessible
- [x] Update marketplace listings if needed

### Security Considerations
- ✅ Never commit tokens to repository
- ✅ Use environment variables for sensitive data
- ✅ Rotate tokens periodically
- ✅ Review release artifacts before publishing
- ✅ Use signed commits for releases

## 🔍 Troubleshooting

### Common Issues

#### Authentication Failed
```bash
# Re-authenticate GitHub CLI
gh auth logout
gh auth login
```

#### Tag Already Exists
```bash
# Delete local tag
git tag -d v1.0.0

# Delete remote tag  
git push origin --delete v1.0.0

# Recreate tag
git tag v1.0.0
git push origin v1.0.0
```

#### Package Not Found
```bash
# Verify package exists
ls -la *.vsix

# Rebuild if missing
npm run compile
npx @vscode/vsce package
```

#### Release Already Exists
```bash
# Delete existing release
gh release delete v1.0.0

# Recreate release
gh release create v1.0.0 python-uv-toolkit-1.0.0.vsix --title "New Title"
```

## 📚 Additional Resources

- [GitHub CLI Documentation](https://cli.github.com/manual/)
- [GitHub Releases Guide](https://docs.github.com/en/repositories/releasing-projects-on-github)
- [VS Code Extension Publishing](https://code.visualstudio.com/api/working-with-extensions/publishing-extension)
- [Semantic Versioning](https://semver.org/)

---

**Happy Releasing!** 🚀
