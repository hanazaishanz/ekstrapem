#!/bin/bash

# Pastikan Git dan gh memakai kredensial penuh milik siswa (bukan token terbatas kontainer)
unset GITHUB_TOKEN
gh auth setup-git

REPO_NAME="ekstrapem"
STUDENT_USER=$(gh api user -q .login)
FULL_REPO="$STUDENT_USER/$REPO_NAME"

# Konfigurasi identitas Git otomatis
STUDENT_NAME=$(gh api user -q .name)
STUDENT_EMAIL=$(gh api user -q .email)
git config --global user.name "${STUDENT_NAME:-$STUDENT_USER}"
git config --global user.email "${STUDENT_EMAIL:-$STUDENT_USER@users.noreply.github.com}"

# Bersihkan folder template & sambungkan ke repo pribadi siswa
rm -rf .devcontainer .git
git init
git branch -M main
git remote add origin "https://github.com/$FULL_REPO.git"
git fetch origin
git reset --hard origin/main
git branch --set-upstream-to=origin/main main

# Buat perintah pintasan 'kumpul'
sudo tee /usr/local/bin/kumpul > /dev/null << 'EOF'
#!/bin/bash
cd /workspaces/ekstrapem || exit 1
unset GITHUB_TOKEN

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

echo "✅ Workspace siap digunakan! Tersambung ke $FULL_REPO"