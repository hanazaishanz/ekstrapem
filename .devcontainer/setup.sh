#!/bin/bash

ADMIN_USER="hanazaishanz"
REPO_NAME="ekstrapem"

# Ambil token OAuth penuh dari sesi Codespaces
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

# Buat perintah pintasan 'kumpul' agar siswa mudah menyimpan & mengirim tugas
sudo tee /usr/local/bin/kumpul > /dev/null << 'EOF'
#!/bin/bash
cd /workspaces/ekstrapem || exit 1

if [[ -z $(git status --porcelain) ]]; then
    echo "ℹ️ Tidak ada perubahan file baru untuk dikumpulkan."
    exit 0
fi

PESAN="${*:-Update tugas $(date '+%d-%m-%Y %H:%M')}"
git add .
git commit -m "$PESAN"
if git push; then
    echo "✅ Tugas berhasil dikumpulkan ke GitHub!"
else
    echo "❌ Gagal mengirim tugas. Cek koneksi internet kamu lalu ketik 'kumpul' lagi."
fi
EOF
sudo chmod +x /usr/local/bin/kumpul

echo "✅ Workspace siap digunakan! Ketik 'kumpul' di terminal kapan saja untuk menyimpan tugas."