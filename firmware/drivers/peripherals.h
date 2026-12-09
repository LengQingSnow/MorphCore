#ifndef MORPHCORE_PERIPHERALS_H
#define MORPHCORE_PERIPHERALS_H

#include <stdint.h>

enum {
  MC_IO_OK = 0,
  MC_IO_TIMEOUT = -1,
  MC_IO_INVALID = -2,
  MC_IO_BUSY = -3,
  MC_IO_ERROR = -4
};
enum {
  MC_UART_TX_READY = 1u, MC_UART_RX_VALID = 2u,
  MC_UART_OVERRUN = 4u, MC_UART_FRAME_ERROR = 8u, MC_UART_RX_BUSY = 16u,
  MC_IRQ_DMA_DONE = 1u, MC_IRQ_DMA_ERROR = 2u, MC_IRQ_NPU_DONE = 4u,
  MC_DMA_BUSY = 1u, MC_DMA_DONE = 2u, MC_DMA_ERROR = 4u
};

uint32_t mc_uart_status(void);
int mc_uart_set_divisor(uint16_t clocks_per_bit);
int mc_uart_write(uint8_t byte, uint32_t poll_limit);
int mc_uart_read(uint8_t *value, uint32_t poll_limit);
void mc_uart_clear_errors(uint32_t flags);
void mc_gpio_write(uint8_t value);
uint8_t mc_gpio_read(void);
uint32_t mc_timer_count(void);
void mc_timer_arm(uint32_t ticks);
void mc_timer_stop(void);
void mc_timer_ack(void);
uint32_t mc_irq_pending(void);
void mc_irq_enable(uint32_t mask);
void mc_irq_clear(uint32_t mask);
uint32_t mc_dma_status(void);
int mc_dma_start(uint32_t source, uint32_t destination, uint32_t words);
int mc_dma_wait(uint32_t poll_limit);

#endif
