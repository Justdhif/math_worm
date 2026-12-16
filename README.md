# 🐛 Math Worm

## 1. Project Header

**Game ular edukasi matematika** — jawab soal, arahkan cacing ke pilihan yang benar, dan kumpulkan skor.

[![Free Pascal](https://img.shields.io/badge/Language-Free%20Pascal-blue.svg)](https://www.freepascal.org/)
[![SDL3](https://img.shields.io/badge/Graphics-SDL3-red.svg)](https://www.libsdl.org/)
[![Platform](https://img.shields.io/badge/Platform-Windows-lightgrey.svg)](#-8-getting-started)

> Proyek tugas akhir mata kuliah Pemrograman Dasar
> Repository: [Justdhif/math_worm](https://github.com/Justdhif/math_worm)

## 2. Overview

Math Worm menggabungkan permainan ular klasik dengan latihan aritmatika. Pemain menggerakkan cacing untuk memakan salah satu dari tiga pilihan jawaban pada arena. Tujuannya adalah memilih jawaban yang benar sambil menghindari badan cacing sendiri.

Game ditulis dengan Free Pascal dan SDL3. Program memakai koordinat logika 800 × 600, dengan jendela awal 2048 × 1536 yang dapat diubah ukurannya.

## 3. Features

- Soal penjumlahan, pengurangan, perkalian, dan pembagian.
- Tiga pilihan jawaban dengan posisi yang diacak.
- Jawaban benar menambah **10 skor** dan satu ruas cacing.
- Jawaban salah mengurangi satu dari tiga nyawa.
- Arena dengan mekanik tembus batas (*wrap-around*).
- Kondisi Game Over saat nyawa habis atau cacing menabrak badannya sendiri.
- Menu utama, notifikasi jawaban, tampilan skor, dan kontrol keyboard.
- Tekstur teks digunakan ulang melalui cache terbatas untuk mengurangi alokasi berulang.

### Kontrol

| Tombol | Aksi |
| --- | --- |
| W / ↑ | Bergerak ke atas |
| S / ↓ | Bergerak ke bawah |
| A / ← | Bergerak ke kiri |
| D / → | Bergerak ke kanan |
| Enter | Mulai permainan atau bermain lagi |
| M | Kembali ke menu dari Game Over |
| Esc | Keluar |

## 4. Preview

| Menu Utama | Game Mode |
| --- | --- |
| <img src="assets/preview/main_menu.png" alt="Menu utama Math Worm" width="100%"> | <img src="assets/preview/game_mode.png" alt="Gameplay Math Worm" width="100%"> |

| Game Over 1 — Menabrak badan sendiri | Game Over 2 — Nyawa habis |
| --- | --- |
| <img src="assets/preview/game_over_1.png" alt="Game Over karena menabrak badan sendiri" width="100%"> | <img src="assets/preview/game_over_2.png" alt="Game Over karena nyawa habis" width="100%"> |

## 5. Tech Stack

- **Bahasa:** Free Pascal
- **Grafis dan input:** SDL3
- **Memuat gambar:** SDL3_image
- **Rendering teks:** SDL3_ttf
- **Platform target:** Windows
- **Compiler:** Free Pascal Compiler (`fpc`)

File runtime SDL yang disertakan di root proyek:

- `SDL3.dll`
- `SDL3_image.dll`
- `SDL3_ttf.dll`

Compiler Free Pascal dan DLL SDL harus menggunakan arsitektur yang cocok. Font memakai `C:\Windows\Fonts\segoeuib.ttf`, dengan `arialbd.ttf` sebagai fallback.

## 6. Architecture

Program utama mengatur siklus event, update, dan render. Logika permainan dan tampilan dipisahkan ke unit masing-masing.

```mermaid
flowchart TD
    Player[Pemain] --> Main[MathWorm.pas<br/>Event loop dan koordinasi]
    Main --> Logic[UGameLogic.pas<br/>Gerakan, skor, nyawa, tabrakan]
    Logic --> Math[UMathEngine.pas<br/>Soal dan pilihan jawaban]
    Main --> Renderer[UGameRenderer.pas<br/>Menu dan tampilan game]
    Renderer --> Font[UFont.pas<br/>Teks dan cache tekstur]
    Renderer --> Image[SDL3_image<br/>Aset makanan]
    Logic --> Types[UTypes.pas<br/>Struktur data dan konstanta]
    Renderer --> Types
```

## 7. Project Structure

```text
math_worm/
├── MathWorm.pas          # Program utama, inisialisasi SDL3, event loop
├── UTypes.pas            # Tipe data permainan dan konstanta
├── UMathEngine.pas       # Generator soal dan pilihan jawaban
├── UGameLogic.pas        # Gerakan cacing, skor, nyawa, dan kondisi game
├── UGameRenderer.pas     # Menggambar menu, arena, cacing, dan HUD
├── UFont.pas             # Font, cache tekstur teks, dan ikon hati
├── assets/
│   ├── food.png          # Tekstur makanan
│   └── preview/
│       ├── main_menu.png # Screenshot layar menu utama
│       ├── game_mode.png # Screenshot gameplay
│       ├── game_over_1.png # Game Over karena menabrak badan sendiri
│       └── game_over_2.png # Game Over karena nyawa habis
├── lib/
│   └── SDL3-for-Pascal/
│       ├── units/        # Binding SDL3 untuk Free Pascal
│       ├── examples/
│       └── tests/
├── SDL3.dll
├── SDL3_image.dll
├── SDL3_ttf.dll
├── MathWorm.exe          # Binary Windows yang disertakan
├── *.o, *.ppu            # Artefak hasil kompilasi Free Pascal
└── README.md
```

## 8. Getting Started

### Persyaratan

- Windows
- Free Pascal Compiler
- File DLL SDL3 yang sesuai dengan arsitektur compiler
- Folder `assets` berada di sebelah executable agar `assets\food.png` dapat dimuat

### Kompilasi

Buka PowerShell di folder proyek, lalu jalankan:

```powershell
fpc -Fu"lib\SDL3-for-Pascal\units" MathWorm.pas
```

Kompiler akan menghasilkan `MathWorm.exe` di folder proyek.

### Menjalankan

```powershell
.\MathWorm.exe
```

Atau jalankan `MathWorm.exe` yang sudah tersedia di folder proyek.
