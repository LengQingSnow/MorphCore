#pragma once
#include <stdint.h>
#include "morphcore_map.h"
#include "peripherals.h"
#include "npu.h"
#define WORD(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define DMA_STAGING_WORDS 784
extern uint32_t staging[DMA_STAGING_WORDS];
void put_byte(uint8_t byte);
void put_text(const char *text);
void put_hex(uint32_t value);
void fail(uint32_t code);
void copy_words(uint32_t from,uint32_t to,uint32_t words);
void inference(void);
