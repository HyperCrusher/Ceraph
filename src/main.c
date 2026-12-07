#include "raylib.h"

#define RAYLIB_NUKLEAR_IMPLEMENTATION
#include "raylib-nuklear.h"

int main(void) {
  SetConfigFlags(FLAG_WINDOW_RESIZABLE);
  InitWindow(1200, 900, "Ceraph");
  SetTargetFPS(60);

  Font font = LoadFontEx("assets/WorkSans-Regular.ttf", 20, NULL, 0);
  SetTextureFilter(font.texture, TEXTURE_FILTER_BILINEAR);

  struct nk_context *ctx = InitNuklearEx(font, 20);
  int clicks = 0;

  while (!WindowShouldClose()) {
    UpdateNuklear(ctx);

    if (nk_begin(ctx, "Build/Render test", nk_rect(20, 20, 260, 110),
                 NK_WINDOW_BORDER | NK_WINDOW_TITLE)) {
      nk_layout_row_dynamic(ctx, 36, 1);
      if (nk_button_label(ctx, TextFormat("Clicked %d times", clicks))) {
        clicks++;
      }
    }
    nk_end(ctx);

    BeginDrawing();
    ClearBackground(DARKBLUE);
    DrawNuklear(ctx);
    EndDrawing();
  }

  UnloadNuklear(ctx);
  CloseWindow();
  return 0;
}
