#!/bin/bash
# Complete namespace fix - creates extension under matching namespace

echo "🔧 Creating extension under matching namespace to eliminate warning"
echo ""

# Get your Open VSX token
echo "🔑 Enter your Open VSX token:"
read -s TOKEN

echo ""
echo "📝 Creating 'auxislabs' namespace (if not exists)..."
ovsx create-namespace auxislabs --pat $TOKEN

echo ""
echo "📦 Publishing to matching namespace..."
ovsx publish python-uv-toolkit-1.0.1.vsix --pat $TOKEN

echo ""
echo "✅ Extension should now be: auxislabs.python-uv-toolkit"
echo "🔗 View at: https://open-vsx.org/extension/auxislabs/python-uv-toolkit"
echo ""
echo "🎯 This creates a new extension entry with zero verification warnings!"
