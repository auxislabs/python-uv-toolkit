#!/bin/bash
# Automated GitHub Release Script for Python UV Toolkit
# Creates GitHub release with extension build artifact

set -e  # Exit on any error

echo "🚀 Creating GitHub Release for Python UV Toolkit"
echo ""

# Get version from package.json
VERSION=$(node -p "require('./package.json').version")
TAG="v$VERSION"

echo "📦 Version: $VERSION"
echo "🏷️  Tag: $TAG"
echo ""

# Check if GitHub CLI is authenticated
if ! gh auth status &>/dev/null; then
    echo "❌ GitHub CLI not authenticated!"
    echo "💡 Run: gh auth login"
    exit 1
fi

# Check if tag exists
if git rev-parse "$TAG" >/dev/null 2>&1; then
    echo "✅ Tag $TAG exists"
else
    echo "❌ Tag $TAG not found!"
    echo ""
    echo "🔧 Creating tag..."
    git tag "$TAG"
    git push origin "$TAG"
    echo "✅ Tag created and pushed"
fi

echo ""

# Check for VSIX file
VSIX_FILE="python-uv-toolkit-$VERSION.vsix"
if [ ! -f "$VSIX_FILE" ]; then
    echo "❌ Package file not found: $VSIX_FILE"
    echo ""
    echo "🔨 Building package..."
    npm run compile
    npx @vscode/vsce package
    
    if [ ! -f "$VSIX_FILE" ]; then
        echo "❌ Failed to create package!"
        exit 1
    fi
    echo "✅ Package created"
fi

echo "📦 Found package: $VSIX_FILE ($(ls -lh "$VSIX_FILE" | awk '{print $5}'))"
echo ""

# Check if release already exists
if gh release view "$TAG" &>/dev/null; then
    echo "⚠️  Release $TAG already exists!"
    read -p "🔄 Do you want to delete and recreate it? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🗑️  Deleting existing release..."
        gh release delete "$TAG" --yes
        echo "✅ Existing release deleted"
    else
        echo "❌ Aborted - release already exists"
        exit 1
    fi
fi

echo ""

# Generate release notes from CHANGELOG.md if it exists
RELEASE_NOTES=""
if [ -f "CHANGELOG.md" ]; then
    echo "📝 Extracting release notes from CHANGELOG.md..."
    # Extract notes for current version (between current version header and next version/end)
    RELEASE_NOTES=$(awk "/## \[$VERSION\]/ {found=1; next} /## \[/ && found {exit} found" CHANGELOG.md)
fi

# Create temporary release notes file
cat > temp_release_notes.md << EOF
# Python UV Toolkit $TAG

## 🎯 Release Highlights
$(if [ -n "$RELEASE_NOTES" ]; then echo "$RELEASE_NOTES"; else echo "- See [CHANGELOG.md](CHANGELOG.md) for detailed changes"; fi)

## 📦 Installation Options

### VS Code Marketplace
1. Open VS Code
2. Go to Extensions (\`Ctrl+Shift+X\` / \`Cmd+Shift+X\`)
3. Search **"Python UV Toolkit"**
4. Click **Install**

### Cursor Marketplace  
1. Open Cursor
2. Go to Extensions (\`Ctrl+Shift+X\` / \`Cmd+Shift+X\`)
3. Search **"Python UV Toolkit"**
4. Click **Install**

### Manual Installation
1. Download \`$VSIX_FILE\` below
2. Open VS Code or Cursor
3. Run \`Extensions: Install from VSIX...\` command
4. Select the downloaded file

## 🔗 Useful Links
- **Repository**: https://github.com/auxislabs/python-uv-toolkit
- **VS Code Marketplace**: https://marketplace.visualstudio.com/items?itemName=AuxisLabs.python-uv-toolkit
- **Open VSX (Cursor)**: https://open-vsx.org/extension/AuxisLabs/python-uv-toolkit
- **Issues & Feedback**: https://github.com/auxislabs/python-uv-toolkit/issues

## 📋 Technical Details
- **VS Code Compatibility**: v1.99.0+
- **Package Size**: $(ls -lh "$VSIX_FILE" | awk '{print $5}')
- **Publisher**: AuxisLabs

---
**Enjoy streamlined Python development with UV!** 🐍⚡
EOF

# Create release
echo "🚀 Creating GitHub release..."
echo ""

gh release create "$TAG" "$VSIX_FILE" \
  --title "Python UV Toolkit $TAG" \
  --notes-file temp_release_notes.md

# Cleanup
rm temp_release_notes.md

echo ""
echo "✅ Release created successfully!"
echo "🔗 View at: https://github.com/auxislabs/python-uv-toolkit/releases/tag/$TAG"
echo ""
echo "📊 Release Summary:"
echo "   📦 Package: $VSIX_FILE"
echo "   🏷️  Tag: $TAG"
echo "   📝 Notes: Generated from CHANGELOG.md"
echo ""
echo "🎉 Ready for download and distribution!"
