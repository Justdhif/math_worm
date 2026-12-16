unit UTypes;

interface

uses
  SDL3;

const
  // Ukuran logika koordinat sistem permainan
  LOGICAL_WIDTH   = 800;
  LOGICAL_HEIGHT  = 600;

  // Ukuran default jendela aplikasi
  WINDOW_WIDTH    = 2048;
  WINDOW_HEIGHT   = 1536;

  // Ukuran per petak grid (24x24 piksel)
  CELL_SIZE       = 24;
  // Ukuran tampilan gambar makanan (lebih besar dari sel grid)
  FOOD_SIZE       = 36;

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
    score: Integer;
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
