unit UFont;

interface

uses
  SDL3;

function InitFont: Boolean;
procedure QuitFont;
function GetTextWidth(const txt: String; pixelSize: Integer): Integer;
procedure DrawText(renderer: PSDL_Renderer; const txt: String; posX, posY, pixelSize: Integer);
procedure DrawTextCentered(renderer: PSDL_Renderer; const txt: String; centerX, posY, pixelSize: Integer);
procedure DrawHeart(renderer: PSDL_Renderer; posX, posY, pixelSize: Integer; filled: Boolean);

implementation

uses
  SDL3_ttf, SysUtils;

var
  gameFont: PTTF_Font;

procedure FontError(const operation: String);
begin
  WriteLn('Error: ', operation, ' (', SDL_GetError, ').');
  Halt(1);
end;

procedure SetFontSize(pixelSize: Integer);
begin
  if gameFont = nil then
    FontError('Font belum diinisialisasi');
  if pixelSize <= 0 then
    FontError('Ukuran teks tidak valid');
  if not TTF_SetFontSize(gameFont, pixelSize * 5) then
    FontError('Gagal mengatur ukuran font');
end;

function InitFont: Boolean;
var
  basePath: PAnsiChar;
  fontPath: AnsiString;
begin
  gameFont := nil;
  if not TTF_Init then
    Exit(False);

  basePath := SDL_GetBasePath;
  if basePath = nil then
  begin
    TTF_Quit;
    Exit(False);
  end;

  fontPath := IncludeTrailingPathDelimiter(String(basePath)) +
    'assets' + PathDelim + 'Roboto.ttf';
  SDL_free(basePath);

  gameFont := TTF_OpenFont(PAnsiChar(fontPath), 16);
  if gameFont = nil then
    TTF_Quit;
  InitFont := gameFont <> nil;
end;

procedure QuitFont;
begin
  if gameFont <> nil then
  begin
    TTF_CloseFont(gameFont);
    gameFont := nil;
    TTF_Quit;
  end;
end;

function GetTextWidth(const txt: String; pixelSize: Integer): Integer;
var
  textBytes: AnsiString;
  textWidth, textHeight: Integer;
begin
  if Length(txt) = 0 then
    Exit(0);

  SetFontSize(pixelSize);
  textBytes := AnsiString(txt);
  if not TTF_GetStringSize(gameFont, PAnsiChar(textBytes), Length(textBytes),
    @textWidth, @textHeight) then
    FontError('Gagal menghitung lebar teks');
  GetTextWidth := textWidth;
end;

procedure DrawText(renderer: PSDL_Renderer; const txt: String; posX, posY, pixelSize: Integer);
var
  textBytes: AnsiString;
  textWidth, textHeight: Integer;
  color: TSDL_Color;
  surface: PSDL_Surface;
  texture: PSDL_Texture;
  destination: TSDL_FRect;
begin
  if Length(txt) = 0 then
    Exit;

  SetFontSize(pixelSize);
  textBytes := AnsiString(txt);
  if not TTF_GetStringSize(gameFont, PAnsiChar(textBytes), Length(textBytes),
    @textWidth, @textHeight) then
    FontError('Gagal menghitung ukuran teks');
  if not SDL_GetRenderDrawColor(renderer, @color.r, @color.g, @color.b, @color.a) then
    FontError('Gagal membaca warna teks');

  surface := TTF_RenderText_Blended(gameFont, PAnsiChar(textBytes), Length(textBytes), color);
  if surface = nil then
    FontError('Gagal merender teks');

  texture := SDL_CreateTextureFromSurface(renderer, surface);
  SDL_DestroySurface(surface);
  if texture = nil then
    FontError('Gagal membuat tekstur teks');

  destination.x := posX;
  destination.y := posY;
  destination.w := textWidth;
  destination.h := textHeight;
  if not SDL_RenderTexture(renderer, texture, nil, @destination) then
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
