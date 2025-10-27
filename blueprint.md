# Blueprint: Smart School Management System

## 1. Ikhtisar

**Smart School Management System** adalah aplikasi seluler komprehensif yang dirancang untuk menyederhanakan dan mendigitalkan manajemen sekolah. Dengan menyediakan platform terpusat untuk **Admin**, **Guru**, dan **Siswa**, aplikasi ini bertujuan untuk meningkatkan efisiensi, transparansi, dan komunikasi di lingkungan pendidikan.

- **Teknologi Utama:** Flutter (Frontend), Firebase (Backend: Auth, Firestore).
- **Arsitektur:** Mengadopsi prinsip-prinsip Clean Architecture dengan struktur folder berbasis fitur (*feature-first*) untuk memastikan skalabilitas dan kemudahan pemeliharaan.
- **Manajemen State:** Provider, solusi yang ringan dan kuat untuk manajemen state dan *dependency injection*.

## 2. Rencana Pengembangan Saat Ini

### Fase 8: Manajemen Jadwal Pelajaran (Baru)

*   **Tujuan:** Menghubungkan semua data master (Kelas, Guru, Mata Pelajaran, Tahun Ajaran) dengan membuat fitur penjadwalan. Ini adalah fitur inti yang akan memungkinkan admin untuk menetapkan jadwal pelajaran yang lengkap untuk setiap kelas.
*   **Rencana Aksi:**
    1.  **Model & UI Desain:** Membuat model data `ClassSchedule` dan merancang UI yang intuitif untuk menampilkan jadwal pelajaran per kelas (kemungkinan dikelompokkan per hari).
    2.  **Halaman Manajemen:** Membuat halaman di mana admin dapat memilih kelas terlebih dahulu, kemudian melihat dan mengelola jadwal untuk kelas tersebut.
    3.  **Formulir Jadwal:** Mendesain formulir untuk menambah atau mengedit entri jadwal, lengkap dengan dropdown untuk memilih Hari, Mata Pelajaran, Guru, serta input untuk Jam Mulai dan Jam Selesai.
    4.  **Provider & Logika Bisnis:** Membuat `ScheduleProvider` yang akan menangani semua logika CRUD (Create, Read, Update, Delete) untuk jadwal pelajaran, serta mengambil data yang relevan (seperti daftar guru dan mata pelajaran) untuk ditampilkan di formulir.
    5.  **Integrasi:** Menambahkan menu "Manajemen Jadwal" di dasbor admin dan mendaftarkan semua rute yang diperlukan di `go_router`.

## 3. Fitur yang Telah Diimplementasikan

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
