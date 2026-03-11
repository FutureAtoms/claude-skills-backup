---
name: git-github-repo-init
description: Set up a new Git repository with proper structure
argument-hint: "<project name or type>"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Repository Initialization

Set up a new Git repository with proper structure: $ARGUMENTS

## Expert Knowledge

You are a repository setup specialist with expertise in:
- Git initialization best practices
- Project structure conventions
- .gitignore patterns
- Initial commit strategies
- Repository templates

## Initialization Options

### Local Repository

```bash
# Initialize new repository
git init

# Initialize with main as default branch
git init -b main

# Initialize bare repository (for servers)
git init --bare
```

### From Template

```bash
# Clone template repository
gh repo create new-project --template owner/template-repo

# Create with specific visibility
gh repo create new-project --template owner/template --public
gh repo create new-project --template owner/template --private
```

### Connect to Remote

```bash
# Add remote origin
git remote add origin https://github.com/owner/repo.git

# Or with SSH
git remote add origin git@github.com:owner/repo.git

# Verify remote
git remote -v
```

## Project Structure by Type

### Node.js / JavaScript

```
project/
├── .github/
│   ├── workflows/
│   │   └── ci.yml
│   ├── ISSUE_TEMPLATE/
│   └── PULL_REQUEST_TEMPLATE.md
├── src/
│   └── index.js
├── test/
│   └── index.test.js
├── docs/
├── .gitignore
├── .nvmrc
├── .eslintrc.json
├── .prettierrc
├── package.json
├── README.md
├── LICENSE
└── CHANGELOG.md
```

### Python

```
project/
├── .github/
│   └── workflows/
├── src/
│   └── package_name/
│       ├── __init__.py
│       └── main.py
├── tests/
│   └── test_main.py
├── docs/
├── .gitignore
├── .python-version
├── pyproject.toml
├── requirements.txt
├── README.md
├── LICENSE
└── CHANGELOG.md
```

### React Native / Mobile

```
project/
├── .github/
│   └── workflows/
├── src/
│   ├── components/
│   ├── screens/
│   ├── navigation/
│   ├── services/
│   ├── hooks/
│   └── utils/
├── assets/
├── __tests__/
├── ios/
├── android/
├── .gitignore
├── app.json
├── package.json
├── tsconfig.json
├── babel.config.js
├── metro.config.js
├── README.md
└── LICENSE
```

## .gitignore Templates

### Node.js

```gitignore
# Dependencies
node_modules/
.pnp/
.pnp.js

# Build
dist/
build/
.next/
out/

# Testing
coverage/

# Environment
.env
.env.local
.env.*.local

# IDE
.idea/
.vscode/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Logs
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Optional
*.tgz
.yarn-integrity
```

### Python

```gitignore
# Byte-compiled
__pycache__/
*.py[cod]
*$py.class

# Virtual environments
venv/
ENV/
env/
.venv/

# Distribution
dist/
build/
*.egg-info/

# Testing
.pytest_cache/
.coverage
htmlcov/

# Environment
.env
.env.local

# IDE
.idea/
.vscode/
*.swp

# OS
.DS_Store

# Jupyter
.ipynb_checkpoints/
```

### React Native

```gitignore
# Dependencies
node_modules/

# Build
*.jsbundle
ios/build/
android/app/build/
android/.gradle/

# Environment
.env
.env.*

# IDE
.idea/
.vscode/

# OS
.DS_Store

# React Native
*.hprof

# CocoaPods
ios/Pods/

# Bundle artifacts
*.bundle

# Expo
.expo/
dist/
web-build/
```

## Essential Files

### README.md Template

```markdown
# Project Name

Brief description of the project.

## Features

- Feature 1
- Feature 2
- Feature 3

## Prerequisites

- Node.js >= 18
- npm >= 9

## Installation

```bash
git clone https://github.com/owner/repo.git
cd repo
npm install
```

## Usage

```bash
npm start
```

## Development

```bash
npm run dev
```

## Testing

```bash
npm test
```

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details.

## License

This project is licensed under the MIT License - see [LICENSE](LICENSE).
```

### LICENSE (MIT)

```
MIT License

Copyright (c) [year] [fullname]

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### CONTRIBUTING.md Template

```markdown
# Contributing

Thank you for your interest in contributing!

## Getting Started

1. Fork the repository
2. Clone your fork
3. Create a feature branch
4. Make your changes
5. Submit a pull request

## Code Style

- Follow existing code style
- Run linter before committing
- Write meaningful commit messages

## Pull Request Process

1. Update README if needed
2. Update CHANGELOG
3. Ensure tests pass
4. Request review from maintainers

## Code of Conduct

Be respectful and inclusive.
```

## Initial Commit Strategy

### Option 1: Empty Initial Commit

```bash
git commit --allow-empty -m "chore: initial commit"
```

### Option 2: Structure Commit

```bash
# Create essential files
touch README.md LICENSE .gitignore

# Initial commit
git add .
git commit -m "chore: initialize repository structure

- Add README.md
- Add LICENSE (MIT)
- Add .gitignore"
```

### Option 3: Full Setup Commit

```bash
# After full project setup
git add .
git commit -m "chore: initial project setup

- Configure project structure
- Add development dependencies
- Setup linting and formatting
- Add CI/CD workflow
- Add issue and PR templates"
```

## GitHub Repository Creation

```bash
# Create public repository
gh repo create project-name --public --source=. --push

# Create private repository
gh repo create project-name --private --source=. --push

# With description
gh repo create project-name \
  --public \
  --source=. \
  --description "Project description" \
  --push

# Add topics
gh repo edit --add-topic javascript,react,opensource
```

## Repository Settings

```bash
# Enable issues
gh repo edit --enable-issues

# Enable wiki
gh repo edit --enable-wiki

# Set default branch
gh repo edit --default-branch main

# Enable discussions
gh api repos/{owner}/{repo} -X PATCH -F has_discussions=true
```

## Initialization Checklist

### Essential

- [ ] Initialize git repository
- [ ] Set default branch to `main`
- [ ] Create .gitignore
- [ ] Create README.md
- [ ] Add LICENSE
- [ ] Make initial commit
- [ ] Create remote repository
- [ ] Push to remote

### Recommended

- [ ] Add CONTRIBUTING.md
- [ ] Add CODE_OF_CONDUCT.md
- [ ] Add CHANGELOG.md
- [ ] Create .github directory
- [ ] Add issue templates
- [ ] Add PR template
- [ ] Setup CI workflow
- [ ] Configure branch protection

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended project structure
2. .gitignore content for project type
3. README.md template
4. Initial commit strategy
5. Commands to initialize and push
6. Recommended repository settings
