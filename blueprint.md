# Blueprint: Smart School Management System

## 1. Ikhtisar

**Smart School Management System** adalah aplikasi seluler komprehensif yang dirancang untuk menyederhanakan dan mendigitalkan manajemen sekolah. Dengan menyediakan platform terpusat untuk **Admin**, **Guru**, dan **Siswa**, aplikasi ini bertujuan untuk meningkatkan efisiensi, transparansi, dan komunikasi di lingkungan pendidikan.

- **Teknologi Utama:** Flutter (Frontend), Firebase (Backend: Auth, Firestore).
- **Arsitektur:** Mengadopsi prinsip-prinsip Clean Architecture dengan struktur folder berbasis fitur (*feature-first*) untuk memastikan skalabilitas dan kemudahan pemeliharaan.
- **Manajemen State:** Provider, solusi yang ringan dan kuat untuk manajemen state dan *dependency injection*.

## 2. Rencana & Kemajuan Saat Ini

### Fase 10: Manajemen Tahun Ajaran (Baru)

*   **Tujuan:** Membangun fitur fundamental untuk mengelola Tahun Ajaran. Ini adalah data master inti yang akan menjadi dasar untuk semua data transaksional seperti penjadwalan, absensi, dan penilaian.
*   **Rencana Aksi:**
    1.  **Model & Provider:** Membuat model `AcademicYear` dan `AcademicYearProvider` untuk operasi CRUD serta logika untuk menetapkan tahun ajaran aktif.
    2.  **Halaman Manajemen:** Membuat halaman di mana admin dapat melihat daftar semua tahun ajaran, menambahkan yang baru, menghapus, dan yang paling penting, menetapkan satu tahun ajaran sebagai **aktif**.
    3.  **Integrasi Dasbor & Rute:** Mengintegrasikan halaman baru ke dalam dasbor admin dan sistem navigasi aplikasi.

### Fase 9: Manajemen Mata Pelajaran (CRUD)

*   **Tujuan:** Membangun fondasi untuk data master "Mata Pelajaran". Fitur ini memungkinkan admin untuk mengelola daftar mata pelajaran yang akan digunakan di seluruh sistem, seperti pada fitur penjadwalan atau penilaian di masa depan.
*   **Rencana Aksi:**
    1.  **Model & Provider:** Membuat model data `Subject` dan `SubjectProvider` untuk menangani operasi CRUD (Create, Read, Update, Delete) ke Firestore.
    2.  **Halaman Manajemen:** Membuat halaman utama untuk menampilkan daftar semua mata pelajaran, lengkap dengan tombol aksi (tambah, edit, hapus).
    3.  **Formulir Input:** Mendesain dan mengimplementasikan formulir untuk menambah dan mengedit mata pelajaran.
    4.  **Integrasi Navigasi:** Mendaftarkan halaman-halaman baru ke dalam `go_router` dan menambahkan entri navigasi di dasbor admin.

### Fase 8: Finalisasi & Penyerahan Proyek

*   **Tujuan:** Menyelesaikan siklus pengembangan dengan membersihkan kode, memoles UI, dan membuat dokumentasi akhir. Ini akan memastikan proyek berada dalam kondisi yang sangat baik, mudah dipahami, dan siap untuk pengembangan di masa depan atau diserahkan kepada tim lain.
*   **Rencana Aksi:**
    1.  **Pembersihan Kode & Refactoring:** Meninjau kembali seluruh basis kode untuk menghapus kode yang tidak terpakai, memperbaiki inkonsistensi, dan melakukan refactoring kecil untuk meningkatkan keterbacaan dan efisiensi.
    2.  **Pemolesan UI Akhir:** Melakukan peninjauan visual menyeluruh pada setiap halaman untuk memastikan konsistensi tema, tata letak, dan pengalaman pengguna yang mulus di seluruh aplikasi.
    3.  **Pembuatan Dokumentasi Proyek (`README.md`):** Membuat file `README.md` yang komprehensif di root proyek, yang menjelaskan tujuan proyek, fitur-fitur utama, struktur folder, dan cara menjalankan aplikasi secara lokal.
    4.  **Finalisasi Blueprint:** Memastikan dokumen `blueprint.md` ini sepenuhnya mencerminkan semua fitur yang telah diimplementasikan dan berfungsi sebagai catatan historis pengembangan yang akurat.

## 3. Fitur yang Telah Diimplementasikan

### Fase 7: Dasbor Siswa yang Lebih Informatif (Selesai)

*   **Hasil:**
    *   **Dasbor Siswa Dinamis:** `StudentHomePage` diubah menjadi dasbor yang sepenuhnya dinamis, menampilkan data siswa, kelas, dan wali kelas secara *real-time* dari Firestore.
    *   **Provider Real-time:** Fungsi `getStreamedClassById` ditambahkan untuk memastikan data kelas di dasbor siswa selalu sinkron dengan backend.
    *   **Pengalaman Pengguna Cerdas:** Aplikasi secara cerdas menangani kasus di mana siswa belum ditugaskan ke kelas, memberikan umpan balik yang jelas.

### Fase 6: Dasbor Guru Fungsional (Selesai)

*   **Hasil:**
    *   **Dasbor Guru Dinamis:** `TeacherHomePage` dirombak total menjadi dasbor fungsional yang menampilkan data kelas dan daftar siswa secara *real-time* untuk guru yang menjadi wali kelas.

### Fase 5: Manajemen Siswa di Dalam Kelas (Selesai)

*   **Hasil:**
    *   **Halaman Detail Kelas & Manajemen Siswa:** Dibuat halaman `ClassDetailsPage` yang memungkinkan admin untuk menambah dan mengeluarkan siswa dari kelas menggunakan operasi *batch writes* yang aman.

### Fase 4: CRUD Lengkap untuk Manajemen Kelas & Peningkatan Dasbor (Selesai)

*   **Hasil:**
    *   **Fitur Edit & Hapus Kelas:** Siklus CRUD untuk kelas diselesaikan, dengan logika cerdas untuk menjaga integritas data siswa.
    *   **Desain Ulang Dasbor Siswa (Statis):** Halaman utama siswa dirombak menjadi dasbor informatif (desain awal, belum terhubung data).

### Fase 3: Modernisasi UI/UX & Manajemen Guru (Selesai)

*   **Hasil:**
    *   **Manajemen Guru (CRUD Lengkap):** Admin dapat menambah, melihat, mengedit, dan menghapus data guru.
    *   **Peningkatan UI/UX Global:** Dasbor admin dan halaman formulir didesain ulang. Animasi dan *loading skeleton* diimplementasikan.

### Fase 2: Otentikasi & Manajemen Peran (Selesai)

*   **Hasil:**
    *   **Login & Logout Fungsional:** Otentikasi pengguna melalui Firebase dan navigasi berbasis peran (Admin, Guru, Siswa).

### Fase 1: Inisialisasi Proyek (Selesai)

*   **Hasil:**
    *   **Struktur Proyek Profesional:** Fondasi proyek dibangun dengan Clean Architecture, `go_router`, dan `provider`.
