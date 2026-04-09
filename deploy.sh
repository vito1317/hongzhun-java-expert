#!/bin/bash

# Hongzhun Java Expert Skill - One-Click Deploy Script
# This script initializes the skill directory and pushes it to GitHub.

set -e

SKILL_DIR="$HOME/.openclaw/workspace/skills/hongzhun-java-expert"
REPO_URL="https://github.com/vito1317/hongzhun-java-expert"

echo "🚀 Starting deployment for Hongzhun Java Expert Skill..."

if [ ! -d "$SKILL_DIR" ]; then
    echo "❌ Error: Skill directory $SKILL_DIR not found!"
    exit 1
fi

cd "$SKILL_DIR"

# Initialize git if not already initialized
if [ ! -d ".git" ]; then
    echo "🔧 Initializing Git repository..."
    git init
fi

# Add all files
echo "📦 Adding all skill files..."
git add .

# Commit changes
echo "📝 Committing changes..."
git commit -m "feat: initial release of hongzhun-java-expert skill"

# Set branch to main
git branch -M main

# Push to GitHub
echo "📤 Pushing to GitHub at $REPO_URL..."
# Check if remote origin already exists
if git remote | grep -q "origin"; then
    git remote set-url origin "$REPO_URL"
else
    git remote add origin "$REPO_URL"
fi

git push -u origin main

echo "✅ Deployment complete! Your skill is now live on GitHub."
echo "🔗 Repository: $REPO_URL"
