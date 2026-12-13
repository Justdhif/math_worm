unit UFont;

interface

uses
  SDL3, UTypes;

function GetTextWidth(const txt: String; pixelSize: Integer): Integer;
procedure DrawText(renderer: PSDL_Renderer; const txt: String; posX, posY, pixelSize: Integer);
procedure DrawTextCentered(renderer: PSDL_Renderer; const txt: String; centerX, posY, pixelSize: Integer);
procedure DrawHeart(renderer: PSDL_Renderer; posX, posY, pixelSize: Integer; filled: Boolean);

implementation

procedure FontError(const operation: String);
begin
  WriteLn('Error: ', operation, ' (', SDL_GetError, ').');
  Halt(1);
end;

function GetTextWidth(const txt: String; pixelSize: Integer): Integer;
begin
  if Length(txt) = 0 then
    Exit(0);
  if pixelSize <= 0 then
    FontError('Ukuran teks tidak valid');
  GetTextWidth := (Length(txt) * 6 - 1) * pixelSize;
end;

procedure DrawText(renderer: PSDL_Renderer; const txt: String; posX, posY, pixelSize: Integer);
var
  i, row, column, glyphIndex: Integer;
  r, g, b, a: Byte;
  pixelRect: TSDL_FRect;
begin
  if Length(txt) = 0 then
    Exit;
  if pixelSize <= 0 then
    FontError('Ukuran teks tidak valid');
  if not SDL_GetRenderDrawColor(renderer, @r, @g, @b, @a) then
    FontError('Gagal membaca warna teks');

  for i := 1 to Length(txt) do
  begin
    glyphIndex := Pos(UpCase(txt[i]), FONT_BITMAP_CHARS) - 1;
    if glyphIndex < 0 then
      Continue;

    for row := 0 to 6 do
      for column := 0 to 4 do
        if (FONT_BITMAP[glyphIndex, row] and (1 shl (4 - column))) <> 0 then
        begin
          pixelRect.x := posX + ((i - 1) * 6 + column) * pixelSize;
          pixelRect.y := posY + row * pixelSize;
          pixelRect.w := pixelSize;
          pixelRect.h := pixelSize;
          if not SDL_RenderFillRect(renderer, @pixelRect) then
            FontError('Gagal menggambar teks');
        end;
  end;
end;

procedure DrawTextCentered(renderer: PSDL_Renderer; const txt: String; centerX, posY, pixelSize: Integer);
var
  width: Integer;
begin
  width := GetTextWidth(txt, pixelSize);
  DrawText(renderer, txt, centerX - (width div 2), posY, pixelSize);
end;

procedure DrawHeart(renderer: PSDL_Renderer; posX, posY, pixelSize: Integer; filled: Boolean);
var
  r, c: Integer;
  pixelRect: TSDL_FRect;
  rowVal: Byte;
  rows: array[0..4] of Byte;
begin
  if filled then
  begin
    rows[0] := 10;
    rows[1] := 31;
    rows[2] := 31;
    rows[3] := 14;
    rows[4] := 4;
    SDL_SetRenderDrawColor(renderer, 255, 60, 80, 255);
  end
  else
  begin
    rows[0] := 10;
    rows[1] := 21;
    rows[2] := 17;
    rows[3] := 10;
    rows[4] := 4;
    SDL_SetRenderDrawColor(renderer, 80, 80, 95, 255);
  end;

  for r := 0 to 4 do
  begin
    rowVal := rows[r];
    for c := 0 to 4 do
    begin
      if (rowVal and (1 shl (4 - c))) <> 0 then
      begin
        pixelRect.x := posX + c * pixelSize;
        pixelRect.y := posY + r * pixelSize;
        pixelRect.w := pixelSize;
        pixelRect.h := pixelSize;
        SDL_RenderFillRect(renderer, @pixelRect);
      end;
    end;
  end;
end;

end.
