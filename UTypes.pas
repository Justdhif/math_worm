unit UTypes;

interface

uses
  SDL3;

const
  // Ukuran logika koordinat sistem permainan (resolusi dasar retro)
  LOGICAL_WIDTH   = 800;
  LOGICAL_HEIGHT  = 600;

  // Ukuran default jendela aplikasi (lebih besar & pas di monitor modern, mendukung resize)
  WINDOW_WIDTH    = 1024;
  WINDOW_HEIGHT   = 768;

  // Ukuran per petak grid (24x24 piksel)
  CELL_SIZE       = 24;

  // Aturan cacing
  MAX_WORM_LENGTH = 500;
  START_LENGTH    = 3;

  // Gameplay
  MAX_FOODS       = 3;
  MAX_LIVES       = 3;

  // State permainan
  STATE_MENU      = 0;
  STATE_PLAYING   = 1;
  STATE_GAMEOVER  = 2;

  // Font bitmap 5x7: urutan glyph mengikuti karakter di FONT_BITMAP_CHARS
  FONT_BITMAP_CHARS = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ+-*=?:! ';
  FONT_BITMAP: array[0..43, 0..6] of Byte = (
    (%01110, %10001, %10011, %10101, %11001, %10001, %01110),
    (%00100, %01100, %00100, %00100, %00100, %00100, %01110),
    (%01110, %10001, %00001, %00010, %00100, %01000, %11111),
    (%11110, %00001, %00001, %01110, %00001, %00001, %11110),
    (%00010, %00110, %01010, %10010, %11111, %00010, %00010),
    (%11111, %10000, %11110, %00001, %00001, %10001, %01110),
    (%00110, %01000, %10000, %11110, %10001, %10001, %01110),
    (%11111, %00001, %00010, %00100, %01000, %01000, %01000),
    (%01110, %10001, %10001, %01110, %10001, %10001, %01110),
    (%01110, %10001, %10001, %01111, %00001, %00010, %01100),
    (%01110, %10001, %10001, %11111, %10001, %10001, %10001),
    (%11110, %10001, %10001, %11110, %10001, %10001, %11110),
    (%01110, %10001, %10000, %10000, %10000, %10001, %01110),
    (%11110, %10001, %10001, %10001, %10001, %10001, %11110),
    (%11111, %10000, %10000, %11110, %10000, %10000, %11111),
    (%11111, %10000, %10000, %11110, %10000, %10000, %10000),
    (%01110, %10001, %10000, %10111, %10001, %10001, %01111),
    (%10001, %10001, %10001, %11111, %10001, %10001, %10001),
    (%01110, %00100, %00100, %00100, %00100, %00100, %01110),
    (%00111, %00010, %00010, %00010, %00010, %10010, %01100),
    (%10001, %10010, %10100, %11000, %10100, %10010, %10001),
    (%10000, %10000, %10000, %10000, %10000, %10000, %11111),
    (%10001, %11011, %10101, %10101, %10001, %10001, %10001),
    (%10001, %11001, %10101, %10011, %10001, %10001, %10001),
    (%01110, %10001, %10001, %10001, %10001, %10001, %01110),
    (%11110, %10001, %10001, %11110, %10000, %10000, %10000),
    (%01110, %10001, %10001, %10001, %10101, %10010, %01101),
    (%11110, %10001, %10001, %11110, %10100, %10010, %10001),
    (%01111, %10000, %10000, %01110, %00001, %00001, %11110),
    (%11111, %00100, %00100, %00100, %00100, %00100, %00100),
    (%10001, %10001, %10001, %10001, %10001, %10001, %01110),
    (%10001, %10001, %10001, %10001, %10001, %01010, %00100),
    (%10001, %10001, %10001, %10101, %10101, %10101, %01010),
    (%10001, %10001, %01010, %00100, %01010, %10001, %10001),
    (%10001, %10001, %01010, %00100, %00100, %00100, %00100),
    (%11111, %00001, %00010, %00100, %01000, %10000, %11111),
    (%00000, %00100, %00100, %11111, %00100, %00100, %00000),
    (%00000, %00000, %00000, %11111, %00000, %00000, %00000),
    (%00000, %10001, %01010, %00100, %01010, %10001, %00000),
    (%00000, %00000, %11111, %00000, %11111, %00000, %00000),
    (%01110, %10001, %00001, %00010, %00100, %00000, %00100),
    (%00000, %00100, %00000, %00000, %00000, %00100, %00000),
    (%00100, %00100, %00100, %00100, %00100, %00000, %00100),
    (%00000, %00000, %00000, %00000, %00000, %00000, %00000)
  );

type
  // Koordinat 2D pada grid
  TPoint = record
    x, y: Integer;
  end;

  // Data cacing (posisi ruas, panjang, dan arah)
  TWorm = record
    segments: array[0..MAX_WORM_LENGTH - 1] of TPoint;
    length: Integer;
    dx, dy: Integer;
    nextDX, nextDY: Integer;
  end;

  // Data posisi makanan di arena
  TFoodState = record
    pos: array[0..MAX_FOODS - 1] of TPoint;
  end;

  // Teks umpan balik sementara (Benar/Salah)
  TFeedback = record
    text: String;
    timer: Integer;
    r, g, b: Byte;
  end;

  // Data soal matematika dan pilihan jawaban
  TMathQuestion = record
    op1, op2: Integer;
    opChar: Char;
    correctAnswer: Integer;
    numChoices: Integer;
    choices: array[0..MAX_FOODS - 1] of Integer;
    correctChoiceIndex: Integer;
  end;

  // Seluruh state permainan
  TGame = record
    area: TSDL_FRect;
    worm: TWorm;
    foods: TFoodState;
    question: TMathQuestion;
    lives: Integer;
    state: Integer;
    gameOverReason: String;
    feedback: TFeedback;
  end;

function NumberToString(n: Integer): String;

implementation

function NumberToString(n: Integer): String;
var
  s: String;
begin
  Str(n, s);
  NumberToString := s;
end;

end.
