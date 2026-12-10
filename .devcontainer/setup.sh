#!/bin/bash

# --- KONFIGURASI ADMIN ---
ADMIN_USER="hanazaishanz"
REPO_NAME="ekstrapem"

# Ambil username GitHub siswa
STUDENT_USER=$(gh api user -q .login)
FULL_REPO="$STUDENT_USER/$REPO_NAME"

# Konfigurasi identitas Git otomatis
STUDENT_NAME=$(gh api user -q .name)
STUDENT_EMAIL=$(gh api user -q .email)
git config --global user.name "${STUDENT_NAME:-$STUDENT_USER}"
git config --global user.email "${STUDENT_EMAIL:-$STUDENT_USER@users.noreply.github.com}"

# Bersihkan folder template & riwayat git bawaan terlebih dahulu
rm -rf .devcontainer .git
git init
git branch -M main

# Cek apakah siswa sudah punya repo tugas pribadi sebelumnya
if gh repo view "$FULL_REPO" >/dev/null 2>&1; then
    echo "Repository pribadi ditemukan ($FULL_REPO). Menyinkronkan progres terakhir..."
    git remote add origin "https://github.com/$FULL_REPO.git"
    git fetch origin
    
    # Tarik file jika branch main sudah ada isinya; jika repo masih kosong, buat commit awal
    if git show-ref --verify --quiet refs/remotes/origin/main; then
        git reset --hard origin/main
    else
        echo "# Workspace Praktikum - $STUDENT_USER" > README.md
        git add .
        git commit -m "Inisialisasi ulang workspace"
        git push -u origin main
    fi
else
    echo "Membuat repository pribadi baru: $FULL_REPO..."
    gh repo create "$REPO_NAME" --private --description "Workspace Praktikum Ekskul Pemrograman"
    
    # Otomatis undang admin sebagai collaborator
    gh api "repos/$FULL_REPO/collaborators/$ADMIN_USER" -X PUT -f permission=push >/dev/null 2>&1
    
    echo "# Workspace Praktikum - $STUDENT_USER" > README.md
    git remote add origin "https://github.com/$FULL_REPO.git"
    git add .
    git commit -m "Inisialisasi workspace"
    git push -u origin main
fi

# Pastikan cabang lokal melacak origin/main agar siswa cukup ketik 'git push'
git branch --set-upstream-to=origin/main main >/dev/null 2>&1

echo "✅ Workspace siap digunakan! Tersambung ke $FULL_REPO"