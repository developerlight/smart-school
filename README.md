# Smart School Management System

Selamat datang di Smart School Management System, sebuah aplikasi seluler komprehensif yang dirancang untuk mendigitalkan dan menyederhanakan operasional sekolah. Aplikasi ini menyediakan platform terpusat untuk tiga peran pengguna utama: **Admin**, **Guru**, dan **Siswa**.

Dibangun dengan Flutter dan Firebase, proyek ini dirancang sebagai contoh aplikasi yang modern, skalabel, dan mudah dipelihara, mengikuti praktik terbaik dalam pengembangan aplikasi seluler.

## ✨ Fitur Utama

### 👤 Admin
- **Dasbor Komprehensif:** Ringkasan statistik jumlah siswa, guru, dan kelas secara *real-time*.
- **Manajemen Guru & Siswa (CRUD):** Kemampuan untuk menambah, melihat, mengedit, dan menghapus data guru dan siswa.
- **Manajemen Kelas (CRUD):** Kemampuan untuk membuat, mengedit, dan menghapus kelas, serta menunjuk wali kelas.
- **Manajemen Keanggotaan Kelas:** Antarmuka untuk memasukkan dan mengeluarkan siswa dari kelas.

### 👨‍🏫 Guru (Wali Kelas)
- **Dasbor Fungsional:** Menampilkan informasi kelas yang diampu dan daftar lengkap siswa di kelas tersebut secara *real-time*.
- **Akses Terbatas:** Guru hanya dapat melihat informasi yang relevan dengan perannya sebagai wali kelas.

### 🎓 Siswa
- **Dasbor Informatif:** Menampilkan detail data diri (Nama, NIS), informasi kelas, dan nama wali kelas secara *real-time*.
- **Status Kelas Dinamis:** Siswa yang belum terdaftar di kelas akan melihat pesan informatif yang mengarahkan mereka untuk menghubungi admin.

### 🌐 Fitur Umum
- **Otentikasi Berbasis Peran:** Sistem login yang aman menggunakan Firebase Authentication, yang mengarahkan pengguna ke dasbor yang sesuai dengan peran mereka.
- **Navigasi Modern:** Pengalaman pengguna yang mulus dengan sistem navigasi terpusat menggunakan `go_router`.
- **UI/UX yang Dipoles:** Antarmuka yang bersih, modern, dan responsif dengan animasi, indikator pemuatan, dan penanganan status *error* yang baik.

## 🚀 Teknologi yang Digunakan

- **Frontend:** Flutter
- **Backend:** Firebase (Authentication, Cloud Firestore)
- **Manajemen State:** `provider`
- **Navigasi:** `go_router`

## 📁 Struktur Proyek

Proyek ini mengadopsi pendekatan arsitektur berbasis fitur (*feature-first*), di mana setiap fitur utama (seperti `auth`, `admin`, `teacher`, `student`) memiliki direktorinya sendiri. Struktur ini sangat skalabel dan membuat kode lebih mudah ditemukan dan dikelola.

```
lib/
└── src/
    ├── features/         # Direktori utama untuk semua fitur
    │   ├── admin/          # Fitur khusus Admin
    │   ├── auth/           # Fitur otentikasi (login, logout)
    │   ├── student/        # Fitur khusus Siswa
    │   └── teacher/        # Fitur khusus Guru
    │
    ├── core/             # Logika inti, konstanta, atau utilitas
    │
    ├── shared/           # Widget atau layanan yang digunakan di banyak fitur
    │
    └── app/              # Konfigurasi aplikasi inti (router, tema)
```

## ⚙️ Panduan Menjalankan Proyek

Untuk menjalankan proyek ini secara lokal, ikuti langkah-langkah berikut:

1.  **Pastikan Flutter terinstal** di mesin Anda. Jika belum, ikuti [panduan instalasi Flutter](https://flutter.dev/docs/get-started/install).
2.  **Konfigurasi Proyek Firebase:**
    *   Buat proyek baru di [Firebase Console](https://console.firebase.google.com/).
    *   Tambahkan aplikasi Flutter ke proyek Firebase Anda.
    *   Ikuti instruksi untuk menginstal Firebase CLI dan konfigurasikan proyek Anda menggunakan `flutterfire configure`.
    *   Pastikan untuk mengaktifkan **Authentication** (dengan metode Email/Password) dan **Cloud Firestore**.
3.  **Kloning Repository:**
    ```bash
    git clone https://github.com/username/smart_school_system.git
    cd smart_school_system
    ```
4.  **Instal Dependensi:**
    ```bash
    flutter pub get
    ```
5.  **Jalankan Aplikasi:**
    ```bash
    flutter run
    ```

## Akun Demo

Untuk mencoba aplikasi, Anda dapat menggunakan akun demo berikut setelah membuat datanya di Firebase Authentication dan Firestore:

-   **Admin:** `admin@demo.com`
-   **Guru:** `teacher@demo.com`
-   **Siswa:** `student@demo.com`

(Pastikan untuk menambahkan data yang sesuai di koleksi `users`, `teachers`, dan `students` di Firestore agar peran dan data terkait dapat berfungsi dengan benar).
