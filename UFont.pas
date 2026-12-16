unit UFont;

interface

uses
  SDL3, SDL3_ttf, UTypes;

procedure InitFont;
procedure ShutdownFont;
procedure ResetTextTextureCache;
function GetTextWidth(const txt: String; pixelSize: Integer): Integer;
procedure DrawText(renderer: PSDL_Renderer; const txt: String; posX, posY, pixelSize: Integer);
procedure DrawTextCentered(renderer: PSDL_Renderer; const txt: String; centerX, posY, pixelSize: Integer);
procedure DrawHeart(renderer: PSDL_Renderer; posX, posY, pixelSize: Integer; filled: Boolean);

implementation

const
  TEXTURE_CACHE_SIZE = 256;

type
  TTextTextureEntry = record
    renderer: PSDL_Renderer;
    text: String;
    pixelSize: Integer;
    color: TSDL_Color;
    texture: PSDL_Texture;
    width: Integer;
    height: Integer;
    lastUsed: UInt64;
  end;

var
  fonts: array[0..9] of PTTF_Font = (
    nil, nil, nil, nil, nil, nil, nil, nil, nil, nil
  );
  textTextureCache: array[0..TEXTURE_CACHE_SIZE - 1] of TTextTextureEntry;
  cacheClock: UInt64 = 0;

procedure FontError(const operation: String);
begin
  WriteLn('Error: ', operation, ' (', SDL_GetError, ').');
  Halt(1);
end;

procedure InitFont;
begin
  if not TTF_Init then
    FontError('Gagal menginisialisasi SDL_ttf');
end;

procedure ResetTextTextureCache;
var
  i: Integer;
begin
  for i := 0 to High(textTextureCache) do
  begin
    if textTextureCache[i].texture <> nil then
      SDL_DestroyTexture(textTextureCache[i].texture);
    textTextureCache[i].texture := nil;
    textTextureCache[i].renderer := nil;
    textTextureCache[i].text := '';
    textTextureCache[i].lastUsed := 0;
  end;
  cacheClock := 0;
end;

procedure ShutdownFont;
var
  i: Integer;
begin
  ResetTextTextureCache;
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

function SameColor(const leftColor, rightColor: TSDL_Color): Boolean;
begin
  SameColor :=
    (leftColor.r = rightColor.r) and
    (leftColor.g = rightColor.g) and
    (leftColor.b = rightColor.b) and
    (leftColor.a = rightColor.a);
end;

function GetCachedTextTexture(
  renderer: PSDL_Renderer;
  const txt: String;
  pixelSize: Integer;
  const color: TSDL_Color;
  var textWidth, textHeight: Integer
): PSDL_Texture;
var
  i, cacheIndex: Integer;
  surface: PSDL_Surface;
  texture: PSDL_Texture;
  ansiText: AnsiString;
  surfaceWidth, surfaceHeight: Integer;
  oldestUse: UInt64;
begin
  for i := 0 to High(textTextureCache) do
    if (textTextureCache[i].texture <> nil) and
       (textTextureCache[i].renderer = renderer) and
       (textTextureCache[i].pixelSize = pixelSize) and
       (textTextureCache[i].text = txt) and
       SameColor(textTextureCache[i].color, color) then
    begin
      Inc(cacheClock);
      textTextureCache[i].lastUsed := cacheClock;
      textWidth := textTextureCache[i].width;
      textHeight := textTextureCache[i].height;
      Exit(textTextureCache[i].texture);
    end;

  ansiText := AnsiString(txt);
  surface := TTF_RenderText_Blended(
    GetFont(pixelSize),
    PAnsiChar(ansiText),
    Length(ansiText),
    color
  );
  if surface = nil then
    FontError('Gagal merender teks');

  surfaceWidth := surface^.w;
  surfaceHeight := surface^.h;
  texture := SDL_CreateTextureFromSurface(renderer, surface);
  if texture = nil then
  begin
    SDL_DestroySurface(surface);
    FontError('Gagal membuat tekstur teks');
  end;

  SDL_DestroySurface(surface);
  cacheIndex := -1;
  oldestUse := High(UInt64);
  for i := 0 to High(textTextureCache) do
  begin
    if textTextureCache[i].texture = nil then
    begin
      cacheIndex := i;
      Break;
    end;
    if textTextureCache[i].lastUsed < oldestUse then
    begin
      oldestUse := textTextureCache[i].lastUsed;
      cacheIndex := i;
    end;
  end;

  if textTextureCache[cacheIndex].texture <> nil then
    SDL_DestroyTexture(textTextureCache[cacheIndex].texture);
  textTextureCache[cacheIndex].renderer := renderer;
  textTextureCache[cacheIndex].text := txt;
  textTextureCache[cacheIndex].pixelSize := pixelSize;
  textTextureCache[cacheIndex].color := color;
  textTextureCache[cacheIndex].texture := texture;
  textTextureCache[cacheIndex].width := surfaceWidth;
  textTextureCache[cacheIndex].height := surfaceHeight;
  Inc(cacheClock);
  textTextureCache[cacheIndex].lastUsed := cacheClock;
  textWidth := surfaceWidth;
  textHeight := surfaceHeight;
  GetCachedTextTexture := texture;
end;

procedure RenderText(
  renderer: PSDL_Renderer;
  const txt: String;
  posX, posY, pixelSize: Integer;
  centered: Boolean
);
var
  r, g, b, a: Byte;
  fg: TSDL_Color;
  texture: PSDL_Texture;
  dstRect: TSDL_FRect;
  textWidth, textHeight: Integer;
begin
  if Length(txt) = 0 then
    Exit;
  if not SDL_GetRenderDrawColor(renderer, @r, @g, @b, @a) then
    FontError('Gagal membaca warna teks');

  fg.r := r;
  fg.g := g;
  fg.b := b;
  fg.a := a;
  texture := GetCachedTextTexture(renderer, txt, pixelSize, fg, textWidth, textHeight);

  if centered then
    dstRect.x := posX - (textWidth div 2)
  else
    dstRect.x := posX;
  dstRect.y := posY;
  dstRect.w := textWidth;
  dstRect.h := textHeight;

  if not SDL_RenderTexture(renderer, texture, nil, @dstRect) then
    FontError('Gagal menggambar teks');
end;

procedure DrawText(renderer: PSDL_Renderer; const txt: String; posX, posY, pixelSize: Integer);
begin
  RenderText(renderer, txt, posX, posY, pixelSize, False);
end;

procedure DrawTextCentered(renderer: PSDL_Renderer; const txt: String; centerX, posY, pixelSize: Integer);
begin
  RenderText(renderer, txt, centerX, posY, pixelSize, True);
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
