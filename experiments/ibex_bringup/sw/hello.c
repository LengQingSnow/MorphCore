#include <stdint.h>

const char greeting[] = "Hello MorphCore\n";
static volatile uint32_t data_cookie = 0xc001c0de;
static volatile uint32_t bss_cookie;

int hello_main(void) {
  if (data_cookie != 0xc001c0de || bss_cookie != 0) return 1;
  volatile uint32_t *word = (volatile uint32_t *)0x10000000;
  volatile uint8_t *byte = (volatile uint8_t *)word;
  volatile uint16_t *half = (volatile uint16_t *)word;
  *word = 0x11223344;
  byte[1] = 0xa5;
  half[1] = 0xbeef;
  if (*word != 0xbeefa544 || byte[1] != 0xa5 || half[1] != 0xbeef) return 2;

  const volatile char *p = greeting;
  volatile uint8_t *tx = (volatile uint8_t *)0x20000000;
  while (*p) {
    *tx = *p;
    ++p;
  }
  return 0;
}
