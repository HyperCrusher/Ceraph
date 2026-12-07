WIN_APP   := Ceraph
LINUX_APP := ceraph

SRC    := $(wildcard src/*.c)
CFLAGS := -std=c17 -Wall -Wextra -Iinclude -MMD -MP

ifdef RELEASE
MODE        := release
CFLAGS      += -O2 -DNDEBUG
WIN_LDFLAGS := -mwindows
else
MODE        := debug
CFLAGS      += -g -O0
SAN         := -fsanitize=address,undefined
endif

# ---- Windows (cross-compiled with mingw-w64) -------------------------------
WIN_CC     := x86_64-w64-mingw32-gcc
RAYLIB_WIN := vendor/raylib-6.2_win64_mingw-w64
WIN_DIR    := build/$(MODE)/windows
WIN_OBJ    := $(SRC:src/%.c=$(WIN_DIR)/%.o)
WIN_LIBS   := -L$(RAYLIB_WIN)/lib -lraylib -lopengl32 -lgdi32 -lwinmm

# ---- Linux -----------------------------------------------------------------
CC         := gcc
LINUX_DIR  := build/$(MODE)/linux
LINUX_OBJ  := $(SRC:src/%.c=$(LINUX_DIR)/%.o)
LINUX_LIBS := -lraylib -lGL -lm -lpthread -ldl -lrt -lX11

.PHONY: all windows linux release run dev clean

all: windows linux
windows: $(WIN_DIR)/$(WIN_APP).exe
linux: $(LINUX_DIR)/$(LINUX_APP)

release:
	$(MAKE) RELEASE=1 all

run: windows
	./$(WIN_DIR)/$(WIN_APP).exe

dev: linux
	ASAN_OPTIONS=detect_leaks=0 ./$(LINUX_DIR)/$(LINUX_APP)

clean:
	rm -rf build

$(WIN_DIR)/$(WIN_APP).exe: $(WIN_OBJ)
	$(WIN_CC) $^ -o $@ $(WIN_LIBS) $(WIN_LDFLAGS)

$(LINUX_DIR)/$(LINUX_APP): $(LINUX_OBJ)
	$(CC) $^ -o $@ $(SAN) $(LINUX_LIBS)

$(WIN_DIR)/%.o: src/%.c | $(WIN_DIR)
	$(WIN_CC) $(CFLAGS) -I$(RAYLIB_WIN)/include -c $< -o $@

$(LINUX_DIR)/%.o: src/%.c | $(LINUX_DIR)
	$(CC) $(CFLAGS) $(SAN) -c $< -o $@

$(WIN_DIR) $(LINUX_DIR):
	mkdir -p $@

-include $(WIN_OBJ:.o=.d) $(LINUX_OBJ:.o=.d)
