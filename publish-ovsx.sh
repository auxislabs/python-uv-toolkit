#!/bin/bash
# Publish Python UV Toolkit to Open VSX (Cursor Marketplace)
# Safe script without hardcoded tokens

echo "🚀 Publishing Python UV Toolkit to Open VSX (Cursor Marketplace)"
echo ""

# Check if VSIX file exists
VSIX_FILE=$(ls python-uv-toolkit-*.vsix 2>/dev/null | head -1)
if [ -z "$VSIX_FILE" ]; then
    echo "❌ No .vsix package found!"
    echo "💡 Run: npx @vscode/vsce package"
    exit 1
fi

echo "📦 Found package: $VSIX_FILE"
echo ""

# Check for token in environment variable first
if [ -z "$OVSX_PAT" ]; then
    echo "🔑 Enter your Open VSX Personal Access Token:"
    echo "💡 Get it from: https://open-vsx.org/user-settings/tokens"
    read -s -p "Token: " TOKEN
    echo ""
else
    echo "🔑 Using token from OVSX_PAT environment variable"
    TOKEN=$OVSX_PAT
fi

echo ""
echo "📤 Publishing to Open VSX..."

# Publish the extension
ovsx publish "$VSIX_FILE" --pat "$TOKEN"

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Successfully published to Open VSX!"
    echo "🎯 Extension: AuxisLabs.python-uv-toolkit"
    echo "🔗 View at: https://open-vsx.org/extension/AuxisLabs/python-uv-toolkit"
    echo ""
    echo "⏰ Extension will appear in Cursor Extensions within 5-30 minutes"
    echo "🔍 Users can search 'Python UV Toolkit' in Cursor marketplace"
else
    echo ""
    echo "❌ Publication failed!"
    echo "💡 Check your token and try again"
fi
