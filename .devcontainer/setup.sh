#!/bin/bash

ADMIN_USER="hanazaishanz"
REPO_NAME="ekstrapem"

# Ambil token OAuth penuh dari sesi Codespaces (bukan token terbatas bawaan repo)
FULL_TOKEN=$(gh auth token)
unset GITHUB_TOKEN
export GH_TOKEN="$FULL_TOKEN"

STUDENT_USER=$(gh api user -q .login)
FULL_REPO="$STUDENT_USER/$REPO_NAME"

# Konfigurasi identitas Git otomatis
STUDENT_NAME=$(gh api user -q .name)
STUDENT_EMAIL=$(gh api user -q .email)
git config --global user.name "${STUDENT_NAME:-$STUDENT_USER}"
git config --global user.email "${STUDENT_EMAIL:-$STUDENT_USER@users.noreply.github.com}"

# Bersihkan folder template & riwayat git lama
rm -rf .devcontainer .git
git init
git branch -M main

# Cek apakah repo pribadi siswa sudah ada di GitHub
if gh repo view "$FULL_REPO" >/dev/null 2>&1; then
    echo "Menyinkronkan repository pribadi: $FULL_REPO..."
    git remote add origin "https://github.com/$FULL_REPO.git"
    git fetch origin
    if git show-ref --verify --quiet refs/remotes/origin/main; then
        git reset --hard origin/main
    else
        echo "# Workspace Praktikum - $STUDENT_USER" > README.md
        git add .
        git commit -m "Inisialisasi workspace"
        git push -u origin main
    fi
else
    echo "Membuat repository pribadi baru: $FULL_REPO..."
    echo "# Workspace Praktikum - $STUDENT_USER" > README.md
    git add .
    git commit -m "Inisialisasi workspace"

    # Buat repo private dan langsung push
    gh repo create "$REPO_NAME" --private --source=. --remote=origin --push --description "Workspace Praktikum Ekskul Pemrograman"
    
    # Otomatis undang admin sebagai collaborator
    gh api "repos/$FULL_REPO/collaborators/$ADMIN_USER" -X PUT -f permission=push >/dev/null 2>&1
fi

git branch --set-upstream-to=origin/main main >/dev/null 2>&1
echo "✅ Workspace siap digunakan! Tersambung ke $FULL_REPO"