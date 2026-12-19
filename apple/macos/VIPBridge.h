#include <stdint.h>
#include <stddef.h>
int hb_init(const char *resources);
int hb_command(const char *name);
int hb_key(int key, int down);
int hb_rom(const uint8_t *data, size_t size, const char *name);
int hb_frame(uint8_t *pixels, size_t size);
const char *hb_state(void);
const char *hb_error(void);
int hb_demo(const char *name);
const char *hb_memory(int address);
