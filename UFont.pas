unit UFont;

interface

uses
  SDL3, SDL3_ttf, UTypes;

procedure InitFont;
procedure ShutdownFont;
function GetTextWidth(const txt: String; pixelSize: Integer): Integer;
procedure DrawText(renderer: PSDL_Renderer; const txt: String; posX, posY, pixelSize: Integer);
procedure DrawTextCentered(renderer: PSDL_Renderer; const txt: String; centerX, posY, pixelSize: Integer);
procedure DrawHeart(renderer: PSDL_Renderer; posX, posY, pixelSize: Integer; filled: Boolean);

implementation

var
  fonts: array[0..9] of PTTF_Font = (
    nil, nil, nil, nil, nil, nil, nil, nil, nil, nil
  );

procedure FontError(const operation: String);
begin
  WriteLn('Error: ', operation, ' (', SDL_GetError, ').');
  Halt(1);
end;

procedure InitFont;
const
  FontPath = 'C:\Windows\Fonts\segoeuib.ttf';
begin
  if not TTF_Init then
    FontError('Gagal menginisialisasi SDL_ttf');
end;

procedure ShutdownFont;
var
  i: Integer;
begin
  for i := 0 to High(fonts) do
    if fonts[i] <> nil then
    begin
      TTF_CloseFont(fonts[i]);
      fonts[i] := nil;
    end;
  TTF_Quit;
end;

function GetFont(pixelSize: Integer): PTTF_Font;
var
  i: Integer;
  fontSize: Integer;
  fontPath: PAnsiChar;
begin
  if pixelSize <= 0 then
    FontError('Ukuran teks tidak valid');

  i := pixelSize;
  if i > High(fonts) then
    i := High(fonts);

  if fonts[i] = nil then
  begin
    fontSize := pixelSize * 8;
    fontPath := PAnsiChar('C:\Windows\Fonts\segoeuib.ttf');
    fonts[i] := TTF_OpenFont(fontPath, fontSize);
    if fonts[i] = nil then
    begin
      fontPath := PAnsiChar('C:\Windows\Fonts\arialbd.ttf');
      fonts[i] := TTF_OpenFont(fontPath, fontSize);
    end;
    if fonts[i] = nil then
      FontError('Gagal memuat font SDL');
  end;

  GetFont := fonts[i];
end;

function GetTextWidth(const txt: String; pixelSize: Integer): Integer;
var
  w, h: Integer;
  ansiText: AnsiString;
begin
  if Length(txt) = 0 then
    Exit(0);
  ansiText := AnsiString(txt);
  if not TTF_GetStringSize(GetFont(pixelSize), PAnsiChar(ansiText), Length(ansiText), @w, @h) then
    FontError('Gagal mengukur teks');
  GetTextWidth := w;
end;

procedure DrawText(renderer: PSDL_Renderer; const txt: String; posX, posY, pixelSize: Integer);
var
  r, g, b, a: Byte;
  fg: TSDL_Color;
  surface: PSDL_Surface;
  texture: PSDL_Texture;
  dstRect: TSDL_FRect;
  ansiText: AnsiString;
begin
  if Length(txt) = 0 then
    Exit;
  ansiText := AnsiString(txt);
  if not SDL_GetRenderDrawColor(renderer, @r, @g, @b, @a) then
    FontError('Gagal membaca warna teks');

  fg.r := r;
  fg.g := g;
  fg.b := b;
  fg.a := a;

  surface := TTF_RenderText_Blended(
    GetFont(pixelSize),
    PAnsiChar(ansiText),
    Length(ansiText),
    fg
  );
  if surface = nil then
    FontError('Gagal merender teks');

  texture := SDL_CreateTextureFromSurface(renderer, surface);
  if texture = nil then
  begin
    SDL_DestroySurface(surface);
    FontError('Gagal membuat tekstur teks');
  end;

  dstRect.x := posX;
  dstRect.y := posY;
  dstRect.w := surface^.w;
  dstRect.h := surface^.h;

  SDL_DestroySurface(surface);
  if not SDL_RenderTexture(renderer, texture, nil, @dstRect) then
  begin
    SDL_DestroyTexture(texture);
    FontError('Gagal menggambar teks');
  end;
  SDL_DestroyTexture(texture);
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
