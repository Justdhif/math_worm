unit UGameRenderer;

interface

uses
  SDL3, SDL3_image, SysUtils, UTypes, UFont, UGameLogic;

procedure InitFoodTexture(renderer: PSDL_Renderer);
procedure ShutdownFoodTexture;
procedure RenderGame(renderer: PSDL_Renderer; var g: TGame);

implementation

var
  foodTexture: PSDL_Texture = nil;

procedure InitFoodTexture(renderer: PSDL_Renderer);
var
  foodPath: AnsiString;
begin
  foodPath := AnsiString(ExtractFilePath(ParamStr(0)) + 'assets\food.png');
  foodTexture := IMG_LoadTexture(renderer, PAnsiChar(foodPath));
  if foodTexture = nil then
  begin
    WriteLn('Error: Gagal memuat gambar makanan (', SDL_GetError, ').');
    Halt(1);
  end;
end;

procedure ShutdownFoodTexture;
begin
  if foodTexture <> nil then
  begin
    SDL_DestroyTexture(foodTexture);
    foodTexture := nil;
  end;
end;

// Menggambar header atas (soal matematika dan nyawa)
procedure DrawTopBar(renderer: PSDL_Renderer; var g: TGame);
var
  i, hx: Integer;
  questionStr: String;
begin
  SDL_SetRenderDrawColor(renderer, 255, 215, 50, 255);
  DrawText(renderer, 'SKOR: ' + NumberToString(g.score), 45, 28, 2);

  // Soal matematika
  questionStr := 'SOAL: ' + NumberToString(g.question.op1) + ' ' +
                 g.question.opChar + ' ' +
                 NumberToString(g.question.op2) + ' = ?';
  SDL_SetRenderDrawColor(renderer, 80, 225, 255, 255);
  DrawTextCentered(renderer, questionStr, 400, 24, 3);

  // Ikon hati nyawa
  SDL_SetRenderDrawColor(renderer, 180, 190, 205, 255);
  DrawText(renderer, 'NYAWA:', 615, 28, 2);

  hx := 685;
  for i := 1 to MAX_LIVES do
  begin
    DrawHeart(renderer, hx, 26, 3, i <= g.lives);
    hx := hx + 24;
  end;

  // Notifikasi singkat (Benar / Salah)
  if g.feedback.timer > 0 then
  begin
    SDL_SetRenderDrawColor(renderer, g.feedback.r, g.feedback.g, g.feedback.b, 255);
    DrawTextCentered(renderer, g.feedback.text, 400, 58, 2);
    Dec(g.feedback.timer);
  end;
end;

// Menggambar area permainan dan batas arena
procedure DrawArena(renderer: PSDL_Renderer; const g: TGame);
begin
  // Background arena
  SDL_SetRenderDrawColor(renderer, 28, 36, 48, 255);
  SDL_RenderFillRect(renderer, @g.area);

  // Garis tepi arena
  SDL_SetRenderDrawColor(renderer, 55, 68, 88, 255);
  SDL_RenderRect(renderer, @g.area);
end;

// Menggambar makanan dengan angka di dalamnya
procedure DrawFoods(renderer: PSDL_Renderer; const g: TGame);
var
  k: Integer;
  foodRect: TSDL_FRect;
  numStr: String;
  tw, tx, ty: Integer;
begin
  for k := 0 to g.question.numChoices - 1 do
  begin
    foodRect.x := g.foods.pos[k].x - ((FOOD_SIZE - CELL_SIZE) div 2);
    foodRect.y := g.foods.pos[k].y - ((FOOD_SIZE - CELL_SIZE) div 2);
    foodRect.w := FOOD_SIZE;
    foodRect.h := FOOD_SIZE;

    // Gambar makanan
    if not SDL_RenderTexture(renderer, foodTexture, nil, @foodRect) then
    begin
      WriteLn('Error: Gagal menggambar makanan (', SDL_GetError, ').');
      Halt(1);
    end;

    // Angka di tengah kotak
    numStr := NumberToString(g.question.choices[k]);
    tw := GetTextWidth(numStr, 2);
    tx := g.foods.pos[k].x + (CELL_SIZE - tw) div 2;
    ty := g.foods.pos[k].y + (CELL_SIZE - 10) div 2;

    SDL_SetRenderDrawColor(renderer, 20, 24, 32, 255);
    DrawText(renderer, numStr, tx, ty, 2);
  end;
end;

// Menggambar badan, kepala, dan mata ular
procedure DrawWorm(renderer: PSDL_Renderer; const g: TGame);
var
  j: Integer;
  wormRect: TSDL_FRect;
  eye1, eye2: TSDL_FRect;
  headX, headY: Integer;
begin
  wormRect.w := CELL_SIZE;
  wormRect.h := CELL_SIZE;

  // Ruas badan
  for j := g.worm.length - 1 downto 1 do
  begin
    wormRect.x := g.worm.segments[j].x;
    wormRect.y := g.worm.segments[j].y;

    SDL_SetRenderDrawColor(renderer, 46, 204, 113, 255);
    SDL_RenderFillRect(renderer, @wormRect);
  end;

  // Kepala ular
  headX := g.worm.segments[0].x;
  headY := g.worm.segments[0].y;

  wormRect.x := headX;
  wormRect.y := headY;

  if g.state = STATE_GAMEOVER then
    SDL_SetRenderDrawColor(renderer, 235, 75, 85, 255)
  else
    SDL_SetRenderDrawColor(renderer, 80, 245, 140, 255);

  SDL_RenderFillRect(renderer, @wormRect);

  // Mata ular
  if g.state = STATE_GAMEOVER then
  begin
    // Mata silang saat game over
    SDL_SetRenderDrawColor(renderer, 255, 255, 255, 255);
    DrawText(renderer, 'X', headX + 3, headY + 4, 1);
    DrawText(renderer, 'X', headX + 13, headY + 4, 1);
  end
  else
  begin
    // Arah mata sesuai arah gerak
    eye1.w := 3; eye1.h := 3;
    eye2.w := 3; eye2.h := 3;

    if g.worm.dx > 0 then
    begin
      eye1.x := headX + 16; eye1.y := headY + 5;
      eye2.x := headX + 16; eye2.y := headY + 16;
    end
    else if g.worm.dx < 0 then
    begin
      eye1.x := headX + 5; eye1.y := headY + 5;
      eye2.x := headX + 5; eye2.y := headY + 16;
    end
    else if g.worm.dy < 0 then
    begin
      eye1.x := headX + 5; eye1.y := headY + 5;
      eye2.x := headX + 16; eye2.y := headY + 5;
    end
    else
    begin
      eye1.x := headX + 5; eye1.y := headY + 16;
      eye2.x := headX + 16; eye2.y := headY + 16;
    end;

    SDL_SetRenderDrawColor(renderer, 15, 20, 25, 255);
    SDL_RenderFillRect(renderer, @eye1);
    SDL_RenderFillRect(renderer, @eye2);
  end;
end;

// Layar Menu Utama (Start Menu)
procedure DrawMainMenu(renderer: PSDL_Renderer);
var
  i: Integer;
  instructions: array[0..3] of String;
begin
  SDL_SetRenderDrawColor(renderer, 15, 20, 30, 255);
  SDL_RenderClear(renderer);

  SDL_SetRenderDrawColor(renderer, 80, 245, 140, 255);
  DrawTextCentered(renderer, 'MATH WORM', 400, 85, 6);
  SDL_SetRenderDrawColor(renderer, 255, 215, 0, 255);
  DrawTextCentered(renderer, 'GAME EDUKASI MATEMATIKA', 400, 140, 2);

  instructions[0] := '1. JAWAB SOAL MATEMATIKA DI BAGIAN ATAS';
  instructions[1] := '2. MAKAN JAWABAN YANG BENAR UNTUK +1 RUAS ULAR';
  instructions[2] := '3. JAWABAN SALAH MENGURANGI 1 NYAWA';
  instructions[3] := '4. HINDARI MENABRAK BADAN SENDIRI';
  SDL_SetRenderDrawColor(renderer, 255, 255, 255, 255);
  DrawText(renderer, 'CARA BERMAIN', 160, 195, 2);
  for i := 0 to High(instructions) do
    DrawText(renderer, instructions[i], 180, 225 + i * 28, 2);

  SDL_SetRenderDrawColor(renderer, 80, 225, 255, 255);
  DrawText(renderer, 'KONTROL', 160, 365, 2);
  SDL_SetRenderDrawColor(renderer, 180, 195, 215, 255);
  DrawText(renderer, 'WASD / TOMBOL PANAH : MENGARAHKAN ULAR', 180, 395, 2);

  SDL_SetRenderDrawColor(renderer, 120, 255, 180, 255);
  DrawTextCentered(renderer, 'ENTER : MULAI', 400, 465, 3);
  SDL_SetRenderDrawColor(renderer, 140, 155, 175, 255);
  DrawTextCentered(renderer, 'ESC : KELUAR', 400, 505, 2);
end;

// Dialog pop-up layar Game Over
procedure DrawGameOverModal(renderer: PSDL_Renderer; const g: TGame);
var
  overlayRect: TSDL_FRect;
begin
  overlayRect := g.area;
  SDL_SetRenderDrawBlendMode(renderer, SDL_BLENDMODE_BLEND);
  SDL_SetRenderDrawColor(renderer, 10, 14, 22, 220);
  SDL_RenderFillRect(renderer, @overlayRect);

  SDL_SetRenderDrawColor(renderer, 255, 65, 85, 255);
  DrawTextCentered(renderer, 'GAME OVER', 400, 150, 6);
  SDL_SetRenderDrawColor(renderer, 255, 195, 65, 255);
  DrawTextCentered(renderer, g.gameOverReason, 400, 220, 2);

  SDL_SetRenderDrawColor(renderer, 180, 195, 215, 255);
  SDL_SetRenderDrawColor(renderer, 255, 215, 50, 255);
  DrawTextCentered(renderer, 'SKOR: ' + NumberToString(g.score), 400, 280, 2);
  SDL_SetRenderDrawColor(renderer, 180, 195, 215, 255);
  DrawTextCentered(renderer, 'PANJANG ULAR: ' + NumberToString(g.worm.length), 400, 315, 2);
  SDL_SetRenderDrawColor(renderer, 120, 255, 180, 255);
  DrawTextCentered(renderer, 'ENTER : MAIN LAGI', 400, 380, 2);
  SDL_SetRenderDrawColor(renderer, 140, 155, 175, 255);
  DrawTextCentered(renderer, 'M : MENU UTAMA    |    ESC : KELUAR', 400, 420, 2);
  SDL_SetRenderDrawBlendMode(renderer, SDL_BLENDMODE_NONE);
end;

procedure RenderGame(renderer: PSDL_Renderer; var g: TGame);
begin
  // Jika sedang di menu utama, gambar tampilan menu
  if g.state = STATE_MENU then
  begin
    DrawMainMenu(renderer);
    SDL_RenderPresent(renderer);
    Exit;
  end;

  // Latar belakang game
  SDL_SetRenderDrawColor(renderer, 15, 20, 30, 255);
  SDL_RenderClear(renderer);

  DrawTopBar(renderer, g);
  DrawArena(renderer, g);
  DrawFoods(renderer, g);
  DrawWorm(renderer, g);

  if g.state = STATE_GAMEOVER then
    DrawGameOverModal(renderer, g);

  SDL_RenderPresent(renderer);
end;

end.
