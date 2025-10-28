# Blueprint: Smart School Management System

## 1. Ikhtisar

**Smart School Management System** adalah aplikasi seluler komprehensif yang dirancang untuk menyederhanakan dan mendigitalkan manajemen sekolah. Dengan menyediakan platform terpusat untuk **Admin**, **Guru**, dan **Siswa**, aplikasi ini bertujuan untuk meningkatkan efisiensi, transparansi, dan komunikasi di lingkungan pendidikan.

- **Teknologi Utama:** Flutter (Frontend), Firebase (Backend: Auth, Firestore).
- **Arsitektur:** Mengadopsi prinsip-prinsip Clean Architecture dengan struktur folder berbasis fitur (*feature-first*) untuk memastikan skalabilitas dan kemudahan pemeliharaan.
- **Manajemen State:** Provider, solusi yang ringan dan kuat untuk manajemen state dan *dependency injection*.

## 2. Rencana Pengembangan Saat Ini

### Fase 9: Manajemen Absensi (Baru)

*   **Tujuan:** Memberikan kemampuan kepada guru (terutama wali kelas) untuk mencatat kehadiran siswa setiap hari. Ini adalah fitur transaksional pertama yang akan membuat aplikasi menjadi alat operasional harian yang aktif.
*   **Rencana Aksi:**
    1.  **Model & Struktur Data:** Membuat entitas `Attendance` dan mendefinisikan struktur koleksi `attendances` di Firestore. Setiap entri akan mencatat `studentId`, `classId`, `date`, `status`, dan `notes`.
    2.  **Provider & Logika Bisnis:** Mengembangkan `AttendanceProvider` yang akan menangani logika untuk mengambil daftar siswa di kelas, menyimpan data absensi, dan mengambil riwayat absensi.
    3.  **UI Absensi untuk Guru:** Mendesain halaman di mana wali kelas dapat melihat daftar siswanya dan dengan mudah menandai status kehadiran (Hadir, Sakit, Izin, Alpa) untuk tanggal yang dipilih.
    4.  **Integrasi Dasbor Guru:** Menambahkan menu atau tombol "Manajemen Absensi" pada dasbor guru.
    5.  **Navigasi & Rute:** Mendaftarkan semua rute yang diperlukan untuk fitur absensi di `go_router`.

## 3. Fitur yang Telah Diimplementasikan

### Fase 8: Manajemen Jadwal Pelajaran (Selesai)
*   **Hasil:** Admin dapat membuat, melihat, mengedit, dan menghapus jadwal pelajaran untuk setiap kelas. Fitur ini secara cerdas menghubungkan data Guru, Mata Pelajaran, dan Kelas, serta menyediakan antarmuka yang jelas dan terorganisir, dikelompokkan per hari.

### Fase 7: Manajemen Tahun Ajaran (Selesai)
*   **Hasil:** Admin kini dapat mengelola (CRUD) data master tahun ajaran. Fitur krusial untuk menetapkan satu tahun ajaran sebagai "aktif" telah diimplementasikan, memastikan bahwa fitur penjadwalan dan absensi di masa depan beroperasi dalam konteks tahun ajaran yang benar.

### Fase 6: Manajemen Mata Pelajaran (Selesai)
*   **Hasil:** Admin dapat mengelola (CRUD) data master untuk semua mata pelajaran di sekolah. Ini menjadi dasar penting untuk fitur penjadwalan.

### Fase 5: Manajemen Siswa di Dalam Kelas (Selesai)
*   **Hasil:** Dibuat halaman `ClassDetailsPage` yang memungkinkan admin untuk menambah dan mengeluarkan siswa dari sebuah kelas. Operasi ini menggunakan *batch writes* untuk memastikan konsistensi data.

### Fase 4: CRUD Lengkap untuk Manajemen Kelas (Selesai)
*   **Hasil:** Admin dapat membuat, membaca, memperbarui, dan menghapus data kelas. Logika bisnis ditambahkan untuk mencegah penghapusan kelas yang masih memiliki siswa.

### Fase 3: Modernisasi UI/UX & Manajemen Guru (Selesai)
*   **Hasil:**
    *   **Manajemen Guru (CRUD Lengkap):** Admin dapat menambah, melihat, mengedit, dan menghapus data guru.
    *   **Peningkatan UI/UX Global:** Dasbor admin dan halaman formulir didesain ulang dengan komponen modern, animasi, dan *loading skeleton* untuk pengalaman pengguna yang lebih baik.

### Fase 2: Otentikasi & Manajemen Peran (Selesai)
*   **Hasil:** Sistem otentikasi pengguna melalui Firebase Auth telah dibuat. Pengguna dapat login dan akan diarahkan ke dasbor yang sesuai dengan peran mereka (Admin, Guru, Siswa).

### Fase 1: Inisialisasi Proyek (Selesai)
*   **Hasil:** Fondasi proyek dibangun menggunakan Flutter dengan arsitektur yang bersih (*Clean Architecture*). `go_router` diimplementasikan untuk navigasi, dan `provider` dipilih untuk manajemen state.
