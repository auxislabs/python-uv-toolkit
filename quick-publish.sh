#!/bin/bash
# Quick publish to Open VSX with token prompt

echo "🚀 Quick Publish to Open VSX (Cursor Marketplace)"
echo ""
read -p "🔑 Enter your Open VSX token: " TOKEN
echo ""

echo "📝 Creating namespace 'AuxisLabs'..."
ovsx create-namespace AuxisLabs --pat $TOKEN

echo ""
echo "📦 Publishing python-uv-toolkit-1.0.0.vsix..."
ovsx publish python-uv-toolkit-1.0.0.vsix --pat $TOKEN

echo ""
echo "✅ Done! Your extension should appear in Cursor marketplace soon!"
echo "🔍 Search 'Python UV Toolkit' in Cursor Extensions"
