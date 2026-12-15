/* Pandory DX cabinet keys: every button of both players, from the real engine/sdl/control.h.
 * Built for the PC (never for the device); see keys_test.sh. */
#include <stdio.h>
#include <string.h>
#define PANDORYDX 1
#define SDL2 1
#include "SDL_scancode.h"
#include "types.h"
#ifndef MAX_BUFFER_LEN
#define MAX_BUFFER_LEN 256
#endif
#ifndef CONTROL_HEADER
#define CONTROL_HEADER "../../../engine/sdl/control.h"
#endif
#include CONTROL_HEADER

struct row { const char *name; int got; int want; };

int main(void)
{
    struct row r[] = {
        {"P1 up", CONTROL_DEFAULT1_UP, SDL_SCANCODE_UP},       {"P2 up", CONTROL_DEFAULT2_UP, SDL_SCANCODE_PAGEUP},
        {"P1 down", CONTROL_DEFAULT1_DOWN, SDL_SCANCODE_DOWN}, {"P2 down", CONTROL_DEFAULT2_DOWN, SDL_SCANCODE_PAGEDOWN},
        {"P1 left", CONTROL_DEFAULT1_LEFT, SDL_SCANCODE_LEFT}, {"P2 left", CONTROL_DEFAULT2_LEFT, SDL_SCANCODE_HOME},
        {"P1 right", CONTROL_DEFAULT1_RIGHT, SDL_SCANCODE_RIGHT}, {"P2 right", CONTROL_DEFAULT2_RIGHT, SDL_SCANCODE_END},
        {"P1 button 1", CONTROL_DEFAULT1_FIRE1, SDL_SCANCODE_A}, {"P2 button 1", CONTROL_DEFAULT2_FIRE1, SDL_SCANCODE_K},
        {"P1 button 2", CONTROL_DEFAULT1_FIRE2, SDL_SCANCODE_B}, {"P2 button 2", CONTROL_DEFAULT2_FIRE2, SDL_SCANCODE_L},
        {"P1 button 3", CONTROL_DEFAULT1_FIRE3, SDL_SCANCODE_C}, {"P2 button 3", CONTROL_DEFAULT2_FIRE3, SDL_SCANCODE_M},
        {"P1 button 4", CONTROL_DEFAULT1_FIRE4, SDL_SCANCODE_D}, {"P2 button 4", CONTROL_DEFAULT2_FIRE4, SDL_SCANCODE_N},
        {"P1 button 5", CONTROL_DEFAULT1_FIRE5, SDL_SCANCODE_E}, {"P2 button 5", CONTROL_DEFAULT2_FIRE5, SDL_SCANCODE_O},
        {"P1 button 6", CONTROL_DEFAULT1_FIRE6, SDL_SCANCODE_F}, {"P2 button 6", CONTROL_DEFAULT2_FIRE6, SDL_SCANCODE_P},
        {"P1 Start", CONTROL_DEFAULT1_START, SDL_SCANCODE_1},    {"P2 Start", CONTROL_DEFAULT2_START, SDL_SCANCODE_2},
        {"P1 Select (Escape)", CONTROL_ESC, SDL_SCANCODE_I},     {"P2 Select (Escape)", CONTROL_ESC2, SDL_SCANCODE_9},
    };
    int n = (int)(sizeof r / sizeof r[0]), i, j, bad = 0;
    for (i = 0; i < n; i++)
        if (r[i].got != r[i].want) { printf("FAIL: %s is scancode %d, want %d\n", r[i].name, r[i].got, r[i].want); bad++; }
    for (i = 0; i < n; i++)
        for (j = i + 1; j < n; j++)
            if (r[i].got == r[j].got) { printf("FAIL: %s and %s share scancode %d\n", r[i].name, r[j].name, r[i].got); bad++; }
    if (bad) { printf("keys_test: %d FAILED\n", bad); return 1; }
    printf("keys_test: %d cabinet keys ok (both players, all different)\n", n);
    return 0;
}
