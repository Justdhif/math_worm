program MathWorm;

uses
  SDL3,
  UTypes,
  UGameLogic,
  UGameRenderer,
  UFont;

var
  window: PSDL_Window;
  renderer: PSDL_Renderer;
  event: TSDL_Event;
  game: TGame;
  running: Boolean;
  lastMove, currentTime: UInt64;
  frameStart, frameElapsed: UInt64;
  frameDelay: UInt32;

begin
  Randomize;

  if not SDL_Init(SDL_INIT_VIDEO) then
  begin
    WriteLn('Error: Gagal inisialisasi SDL3 (', SDL_GetError, ').');
    Halt(1);
  end;

  InitFont;

  window := SDL_CreateWindow(
    'Math Worm - Game Cacing Edukasi Matematika',
    WINDOW_WIDTH,
    WINDOW_HEIGHT,
    SDL_WINDOW_RESIZABLE
  );

  if window = nil then
  begin
    WriteLn('Error: Gagal membuat jendela (', SDL_GetError, ').');
    SDL_Quit;
    Halt(1);
  end;

  SDL_SetWindowPosition(window, SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED);

  renderer := SDL_CreateRenderer(window, nil);
  if renderer = nil then
  begin
    WriteLn('Error: Gagal membuat renderer (', SDL_GetError, ').');
    SDL_DestroyWindow(window);
    SDL_Quit;
    Halt(1);
  end;

  if not SDL_SetRenderVSync(renderer, 1) then
    WriteLn('Peringatan: VSync tidak tersedia (', SDL_GetError, '); pembatas FPS tetap digunakan.');

  SDL_SetRenderLogicalPresentation(renderer, LOGICAL_WIDTH, LOGICAL_HEIGHT, SDL_LOGICAL_PRESENTATION_LETTERBOX);

  InitFoodTexture(renderer);
  InitGame(game);

  running := True;
  lastMove := SDL_GetTicks;

  { Siklus utama game: Penanganan Event -> Update Logika -> Render Grafis }
  while running do
  begin
    frameStart := SDL_GetTicks;
    while SDL_PollEvent(@event) do
    begin
      if event.type_ = SDL_EVENT_QUIT then
        running := False;

      if event.type_ = SDL_EVENT_RENDER_DEVICE_RESET then
      begin
        ResetTextTextureCache;
        ShutdownFoodTexture;
        InitFoodTexture(renderer);
      end;

      if event.type_ = SDL_EVENT_RENDER_DEVICE_LOST then
      begin
        WriteLn('Error: Perangkat render GPU hilang (', SDL_GetError, ').');
        running := False;
      end;

      if event.type_ = SDL_EVENT_KEY_DOWN then
      begin
        case game.state of
          STATE_MENU:
          begin
            case event.key.key of
              SDLK_RETURN, SDLK_KP_ENTER:
                StartNewGame(game);
              SDLK_ESCAPE:
                running := False;
            end;
          end;

          STATE_PLAYING:
          begin
            case event.key.key of
              SDLK_ESCAPE:
                running := False;
              SDLK_UP, SDLK_w:
                ChangeDirection(game, 0, -CELL_SIZE);
              SDLK_DOWN, SDLK_s:
                ChangeDirection(game, 0, CELL_SIZE);
              SDLK_LEFT, SDLK_a:
                ChangeDirection(game, -CELL_SIZE, 0);
              SDLK_RIGHT, SDLK_d:
                ChangeDirection(game, CELL_SIZE, 0);
            end;
          end;

          STATE_GAMEOVER:
          begin
            case event.key.key of
              SDLK_RETURN, SDLK_KP_ENTER:
                StartNewGame(game);
              SDLK_m:
                game.state := STATE_MENU;
              SDLK_ESCAPE:
                running := False;
            end;
          end;
        end;
      end;
    end;

    if not running then
      Break;

    currentTime := SDL_GetTicks;
    if (game.state = STATE_PLAYING) and (currentTime - lastMove >= 150) then
    begin
      lastMove := currentTime;
      UpdateGameStep(game);
    end;

    RenderGame(renderer, game);
    currentTime := SDL_GetTicks;
    frameElapsed := currentTime - frameStart;
    if frameElapsed < 16 then
    begin
      frameDelay := UInt32(16 - frameElapsed);
      SDL_Delay(frameDelay);
    end;
  end;

  ShutdownFoodTexture;
  ShutdownFont;
  SDL_DestroyRenderer(renderer);
  SDL_DestroyWindow(window);
  SDL_Quit;
end.
