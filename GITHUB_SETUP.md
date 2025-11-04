# 🚀 GitHub Setup Instructions

Quick guide to push HayTree Bug Bounty Toolkit to your GitHub repository.

---

## 📋 Prerequisites

- Git installed (`git --version`)
- GitHub account
- SSH key configured OR GitHub Personal Access Token

---

## 🎯 Quick Setup (5 minutes)

### Step 1: Initialize Git Repository

```bash
cd ~/Tools/HayTreeBugbounty

# Initialize git (if not already done)
git init

# Add all files
git add .

# Create initial commit
git commit -m "Initial commit: HayTree Bug Bounty Toolkit v1.0.0

- Passive reconnaissance tool with 3 scan modes
- 9 custom nuclei templates (zero false positives)
- Complete documentation and bug report templates
- Automated installation scripts
- macOS optimized"
```

### Step 2: Create GitHub Repository

**Option A: Via GitHub Website (Recommended)**

1. Go to: https://github.com/new
2. Repository name: `HayTreeBugbounty`
3. Description: `Streamlined passive reconnaissance toolkit for bug bounty hunters`
4. **Keep it Public** (or Private if you prefer)
5. **DO NOT** initialize with README, .gitignore, or license (we already have these!)
6. Click **"Create repository"**

**Option B: Via GitHub CLI**

```bash
gh repo create HayTreeBugbounty --public --source=. --remote=origin
```

### Step 3: Connect to GitHub

```bash
# Add remote repository
git remote add origin https://github.com/curthayman/HayTreeBugbounty.git

# Verify remote
git remote -v
```

### Step 4: Push to GitHub

```bash
# Push to GitHub
git push -u origin main

# Or if your branch is called 'master':
git push -u origin master
```

**If you get an error about branch names:**
```bash
# Rename branch to main if needed
git branch -M main
git push -u origin main
```

---

## 🔑 Authentication Options

### Option 1: HTTPS with Personal Access Token (Easiest)

1. Go to: https://github.com/settings/tokens
2. Click **"Generate new token (classic)"**
3. Give it a name: `HayTreeBugbounty`
4. Select scopes: `repo` (all)
5. Click **"Generate token"**
6. **Copy the token** (you won't see it again!)

When pushing, use the token as your password:
```bash
git push -u origin main
# Username: curthayman
# Password: [paste your token here]
```

### Option 2: SSH (More Secure)

**Check if you have SSH keys:**
```bash
ls -la ~/.ssh
```

**If no SSH keys, create one:**
```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
```

**Add SSH key to GitHub:**
```bash
# Copy public key to clipboard
cat ~/.ssh/id_ed25519.pub | pbcopy

# Or display it
cat ~/.ssh/id_ed25519.pub
```

1. Go to: https://github.com/settings/keys
2. Click **"New SSH key"**
3. Paste your public key
4. Click **"Add SSH key"**

**Then use SSH URL:**
```bash
git remote set-url origin git@github.com:curthayman/HayTreeBugbounty.git
git push -u origin main
```

---

## ✅ Verification

After pushing, visit:
```
https://github.com/curthayman/HayTreeBugbounty
```

You should see:
- ✅ Professional README with badges
- ✅ All source files
- ✅ Custom nuclei templates
- ✅ Documentation files
- ✅ License file

---

## 📝 Future Updates

When you make changes:

```bash
# Stage changes
git add .

# Commit with message
git commit -m "Description of changes"

# Push to GitHub
git push
```

**Example workflow:**
```bash
# Add new template
git add custom-nuclei-templates/new-template.yaml
git commit -m "Add new XSS detection template"
git push

# Update documentation
git add README.md
git commit -m "Update README with new examples"
git push
```

---

## 🏷️ Creating Releases

When you want to tag a version:

```bash
# Tag version
git tag -a v1.0.0 -m "Release v1.0.0: Initial public release"

# Push tags
git push --tags
```

Then create a release on GitHub:
1. Go to: https://github.com/curthayman/HayTreeBugbounty/releases
2. Click **"Draft a new release"**
3. Select tag: `v1.0.0`
4. Title: `v1.0.0 - Initial Release`
5. Describe changes
6. Click **"Publish release"**

---

## 🎨 Making Your Repository Stand Out

### Add Topics

Go to your repository and add these topics:
- `bug-bounty`
- `security-tools`
- `reconnaissance`
- `nuclei-templates`
- `passive-recon`
- `pentesting`
- `cybersecurity`

### Add Repository Description

Set description:
```
Streamlined passive reconnaissance toolkit for bug bounty hunters. Fast, efficient, and network-friendly.
```

### Add Website (Optional)

Add link to your bug bounty profile or portfolio

---

## 🐛 Troubleshooting

### "fatal: not a git repository"
```bash
git init
```

### "remote origin already exists"
```bash
git remote remove origin
git remote add origin https://github.com/curthayman/HayTreeBugbounty.git
```

### "permission denied"
```bash
# Check SSH connection
ssh -T git@github.com

# Or use HTTPS instead
git remote set-url origin https://github.com/curthayman/HayTreeBugbounty.git
```

### "fatal: The current branch has no upstream branch"
```bash
git push -u origin main
```

---

## 📊 Repository Stats

After setup, you can add to your README:
- Star count
- Fork count
- Issues/PRs
- Contributors

These will automatically update!

---

## 🌟 Promoting Your Repository

1. **Share on Twitter/LinkedIn** with #bugbounty #security
2. **Post in r/bugbounty** on Reddit
3. **Share in Bug Bounty Discord servers**
4. **Add to Awesome lists** on GitHub

---

**Questions?**

Open an issue on GitHub: https://github.com/curthayman/HayTreeBugbounty/issues

---

**Ready to push? Run these commands:**

```bash
cd ~/Tools/HayTreeBugbounty
git add .
git commit -m "Initial commit: HayTree Bug Bounty Toolkit v1.0.0"
git remote add origin https://github.com/curthayman/HayTreeBugbounty.git
git push -u origin main
```

🎉 **Done!**
