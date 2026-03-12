#!/bin/bash
# core/detect/framework.sh
# Auto-detect project framework based on config files

FRAMEWORK="unknown"

if [ -f "package.json" ]; then
  # Cek apakah Next.js atau React atau Node biasa
  if grep -q '"next"' package.json; then
    FRAMEWORK="nextjs"
  elif grep -q '"react"' package.json; then
    FRAMEWORK="react"
  else
    FRAMEWORK="nodejs"
  fi

elif [ -f "composer.json" ]; then
  # Cek apakah Laravel atau PHP biasa
  if grep -q '"laravel/framework"' composer.json; then
    FRAMEWORK="laravel"
  else
    FRAMEWORK="php"
  fi

elif [ -f "requirements.txt" ] || [ -f "pyproject.toml" ] || [ -f "setup.py" ]; then
  # Cek apakah Django, Flask, atau Python biasa
  if [ -f "manage.py" ]; then
    FRAMEWORK="django"
  elif grep -q "flask" requirements.txt 2>/dev/null || grep -q "flask" pyproject.toml 2>/dev/null; then
    FRAMEWORK="flask"
  else
    FRAMEWORK="python"
  fi

elif [ -f "Gemfile" ]; then
  if grep -q "rails" Gemfile; then
    FRAMEWORK="rails"
  else
    FRAMEWORK="ruby"
  fi

elif [ -f "go.mod" ]; then
  FRAMEWORK="go"

elif [ -f "Cargo.toml" ]; then
  FRAMEWORK="rust"

elif [ -f "pom.xml" ] || [ -f "build.gradle" ]; then
  FRAMEWORK="java"
fi

echo "Detected framework: $FRAMEWORK"
echo "framework=$FRAMEWORK" >> $GITHUB_OUTPUT