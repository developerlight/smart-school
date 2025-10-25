# Blueprint: Smart School Management System

## 1. Overview

**Smart School Management System** adalah aplikasi mobile komprehensif yang dibangun menggunakan Flutter dan Firebase. Aplikasi ini dirancang untuk mendigitalkan dan menyederhanakan operasi sekolah dengan menyediakan platform terpusat bagi Admin, Guru, dan Siswa.

- **Teknologi:** Flutter (Frontend), Firebase (Backend: Auth, Firestore, Cloud Messaging).
- **Arsitektur:** Clean Architecture dengan struktur folder berbasis fitur (*feature-first*).
- **Tujuan:** Meningkatkan efisiensi, transparansi, dan komunikasi di lingkungan sekolah.

## 2. Rencana Pengembangan (Fase Saat Ini)

### Fase 3: Fitur Lengkap untuk Admin

*   **Tujuan:** Membangun semua alat yang dibutuhkan Admin untuk mengelola data master dan menyempurnakan pengalaman pengguna.
*   **Langkah Selanjutnya:**
    1.  **Implementasi Fitur "Manajemen Guru":**
        *   Membuat halaman untuk menambah, melihat, mengubah, dan menghapus data guru.
        *   Struktur akan serupa dengan modul "Manajemen Siswa".

*   **Langkah Saat Ini:**
    1.  **(SELESAI) Peningkatan UI/UX Fitur "Manajemen Siswa":**
        *   **Tujuan:** Memodernisasi tampilan dan pengalaman pengguna sebelum mereplikasi pola ke fitur lain.
        *   **Implementasi:**
            *   Menambahkan paket `shimmer` untuk efek loading skeleton.
            *   Menambahkan paket `flutter_staggered_animations` untuk animasi daftar.
            *   Membuat widget `SkeletonCard` yang dapat digunakan kembali.
            *   Mengganti `CircularProgressIndicator` dengan loading skeleton yang relevan.
            *   Merancang ulang kartu siswa dengan UI yang lebih modern dan tata letak yang lebih baik.
            *   Menerapkan animasi staggered (bertahap) pada daftar siswa agar muncul dengan elegan.

## 3. Fitur yang Telah Diimplementasikan

### Fase 2: Otentikasi Nyata & Manajemen Peran (Selesai)

*   **Koneksi Firebase Aktif:** Aplikasi terhubung sepenuhnya ke backend Firebase.
*   **Login Sesungguhnya:** Otentikasi pengguna menggunakan Firebase Authentication.
*   **Pengambilan Peran dari Firestore:** Peran pengguna (admin, teacher, student) diambil dari Firestore setelah login.
*   **Navigasi Berbasis Peran:** Pengguna diarahkan ke dasbor yang benar sesuai dengan peran mereka.
*   **Fungsionalitas Logout:** Pengguna dapat keluar dari aplikasi dengan aman.
*   **Penyelesaian Masalah State Management:**
    *   `StudentProvider` dijadikan provider global di `main.dart`.
    *   Struktur navigasi disederhanakan menggunakan `GoRoute` bertingkat.
    *   Halaman `add` dan `edit` menggunakan `context.pop()` untuk navigasi yang konsisten.
    *   Halaman daftar siswa diubah menjadi `StatefulWidget` untuk pengambilan data awal yang efisien.

### Fase 1: Inisialisasi Proyek & Otentikasi (Selesai)

*   **Struktur Proyek Profesional:** Struktur folder Clean Architecture telah dibuat.
*   **Fondasi Aplikasi:** `main.dart` telah dikonfigurasi untuk tema, provider, dan routing awal.
*   **Sistem Navigasi Cerdas:** `go_router` telah disiapkan dengan redirect dasar.
*   **Halaman Login Fungsional:** UI halaman login telah dibuat.
*   **Halaman Placeholder:** Halaman untuk Admin, Guru, dan Siswa telah dibuat.
