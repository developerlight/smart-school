# Blueprint: Smart School Management System

## 1. Ikhtisar

**Smart School Management System** adalah aplikasi seluler komprehensif yang dirancang untuk menyederhanakan dan mendigitalkan manajemen sekolah. Dengan menyediakan platform terpusat untuk **Admin**, **Guru**, dan **Siswa**, aplikasi ini bertujuan untuk meningkatkan efisiensi, transparansi, dan komunikasi di lingkungan pendidikan.

- **Teknologi Utama:** Flutter (Frontend), Firebase (Backend: Auth, Firestore).
- **Arsitektur:** Mengadopsi prinsip-prinsip Clean Architecture dengan struktur folder berbasis fitur (*feature-first*) untuk memastikan skalabilitas dan kemudahan pemeliharaan.
- **Manajemen State:** Provider, solusi yang ringan dan kuat untuk manajemen state dan *dependency injection*.

## 2. Rencana & Kemajuan Saat Ini

### Fase 4: CRUD Lengkap untuk Manajemen Kelas & Peningkatan Dasbor (Selesai)

*   **Tujuan:** Menyelesaikan siklus penuh *Create, Read, Update, Delete* (CRUD) untuk fitur "Manajemen Kelas" dan menyempurnakan pengalaman pengguna di halaman utama siswa.
*   **Hasil:**
    *   **Fitur Edit Kelas:** Admin sekarang dapat mengedit nama kelas dan menugaskan ulang wali kelas melalui halaman "Edit Kelas" yang baru.
    *   **Fitur Hapus Kelas dengan Logika Cerdas:** Bug kritis telah diperbaiki. Menghapus kelas sekarang secara otomatis menghapus `classId` dari semua siswa yang menjadi anggota, memastikan integritas data.
    *   **Penyempurnaan Tema Global:** Tema aplikasi, terutama untuk komponen formulir (`InputDecoration`, `Dropdown`), telah disempurnakan untuk tampilan yang lebih modern dan konsisten.
    *   **Desain Ulang Dasbor Siswa:** Halaman utama siswa telah dirombak total menjadi dasbor yang lebih informatif, menampilkan kartu untuk informasi kelas, detail siswa, dan menu akademik yang jelas.
    *   **Peningkatan Provider:** *Helper* baru (`findStudentByName`, `findClassById`) ditambahkan ke provider untuk meningkatkan efisiensi pengambilan data.

## 3. Fitur yang Telah Diimplementasikan

### Fase 3: Modernisasi UI/UX & Manajemen Guru (Selesai)

*   **Manajemen Guru (CRUD Lengkap):** Admin dapat menambah, melihat, mengedit, dan menghapus data guru.
*   **Peningkatan UI/UX Global:**
    *   **Peningkatan Formulir:** Halaman `AddStudentPage`, `EditStudentPage`, dan halaman formulir lainnya ditingkatkan dengan ikon, tata letak yang lebih baik, dan konsistensi visual.
    *   **Desain Ulang Dasbor Admin:** `AdminDashboardPage` diubah menjadi *grid* kartu navigasi yang interaktif dan modern.
    *   **Pembaruan Halaman Utama:** Halaman placeholder untuk `TeacherHomePage` dan `StudentHomePage` didesain ulang.
    *   **Animasi & Loading Skeleton:** `shimmer` dan `flutter_staggered_animations` diimplementasikan untuk memberikan umpan balik visual yang lebih baik saat data dimuat.

### Fase 2: Otentikasi & Manajemen Peran (Selesai)

*   **Koneksi Firebase:** Aplikasi terhubung sepenuhnya ke backend Firebase.
*   **Login & Logout Fungsional:** Pengguna dapat melakukan otentikasi melalui Firebase Authentication dan keluar dengan aman.
*   **Navigasi Berbasis Peran:** Pengguna diarahkan secara otomatis ke dasbor yang sesuai (Admin, Guru, atau Siswa) setelah login berhasil.

### Fase 1: Inisialisasi Proyek (Selesai)

*   **Struktur Proyek Profesional:** Fondasi proyek dibangun menggunakan Clean Architecture.
*   **Konfigurasi Inti:** `main.dart` dikonfigurasi dengan tema, provider, dan sistem navigasi `go_router`.
*   **Halaman Awal:** Halaman login dan dasbor placeholder untuk setiap peran telah dibuat.
