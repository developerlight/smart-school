# Blueprint: Smart School Management System

## 1. Overview

**Smart School Management System** adalah aplikasi mobile komprehensif yang dibangun menggunakan Flutter dan Firebase. Aplikasi ini dirancang untuk mendigitalkan dan menyederhanakan operasi sekolah dengan menyediakan platform terpusat bagi Admin, Guru, dan Siswa.

- **Teknologi:** Flutter (Frontend), Firebase (Backend: Auth, Firestore, Cloud Messaging).
- **Arsitektur:** Clean Architecture dengan struktur folder berbasis fitur (*feature-first*).
- **Tujuan:** Meningkatkan efisiensi, transparansi, dan komunikasi di lingkungan sekolah.

## 2. Rencana Pengembangan (Fase Saat Ini)

### Fase 3: Fitur Lengkap untuk Admin & Peningkatan UI/UX Global

*   **Tujuan:** Menerapkan fondasi visual modern ke seluruh aplikasi dan kemudian melanjutkan dengan fitur-fitur baru.

*   **Langkah Saat Ini: Peningkatan UI/UX Global**
    1.  **Tujuan:** Memastikan semua halaman yang ada memiliki tampilan dan pengalaman pengguna yang konsisten dan modern.
    2.  **Halaman yang akan di-upgrade:**
        *   `LoginPage`: Tata letak, ikonografi, dan animasi yang lebih modern.
        *   `AdminDashboardPage`: Transformasi menjadi grid kartu navigasi yang interaktif.
        *   `AddStudentPage` & `EditStudentPage`: Penyempurnaan formulir dengan ikon dan tata letak yang lebih baik.
        *   `TeacherHomePage` & `StudentHomePage`: Desain ulang halaman placeholder.

*   **Langkah Selanjutnya:**
    1.  **Implementasi Fitur "Manajemen Guru":**
        *   Membuat halaman untuk menambah, melihat, mengubah, dan menghapus data guru.
        *   Struktur akan serupa dengan modul "Manajemen Siswa" yang sudah dimodernisasi.

## 3. Fitur yang Telah Diimplementasikan

### Fase 2.5: Fondasi UI/UX Modern (Selesai)

*   **Peningkatan UI/UX Fitur "Manajemen Siswa":**
    *   Menambahkan paket `shimmer` dan `flutter_staggered_animations`.
    *   Membuat widget `SkeletonCard` yang dapat digunakan kembali.
    *   Mengganti `CircularProgressIndicator` dengan loading skeleton yang relevan.
    *   Merancang ulang kartu siswa dengan UI yang lebih modern.
    *   Menerapkan animasi staggered pada daftar siswa.

### Fase 2: Otentikasi Nyata & Manajemen Peran (Selesai)

*   **Koneksi Firebase Aktif:** Aplikasi terhubung sepenuhnya ke backend Firebase.
*   **Login Sesungguhnya:** Otentikasi pengguna menggunakan Firebase Authentication.
*   **Pengambilan Peran dari Firestore:** Peran pengguna diambil dari Firestore setelah login.
*   **Navigasi Berbasis Peran:** Pengguna diarahkan ke dasbor yang benar sesuai dengan peran mereka.
*   **Fungsionalitas Logout:** Pengguna dapat keluar dari aplikasi dengan aman.

### Fase 1: Inisialisasi Proyek & Otentikasi (Selesai)

*   **Struktur Proyek Profesional:** Struktur folder Clean Architecture telah dibuat.
*   **Fondasi Aplikasi:** `main.dart` telah dikonfigurasi untuk tema, provider, dan routing awal.
*   **Sistem Navigasi Cerdas:** `go_router` telah disiapkan dengan redirect dasar.
*   **Halaman Login Fungsional:** UI halaman login telah dibuat.
*   **Halaman Placeholder:** Halaman untuk Admin, Guru, dan Siswa telah dibuat.
