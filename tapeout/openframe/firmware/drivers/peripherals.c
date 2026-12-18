#include "peripherals.h"
#include "../include/morphcore_map.h"

#define REG32(a) (*(volatile uint32_t *)(uintptr_t)(a))


uint32_t mc_uart_status(void) { return REG32(MC_UART_BASE + 8u); }

int mc_uart_set_divisor(uint16_t clocks_per_bit) {
  if (clocks_per_bit < 4u) return MC_IO_INVALID;
  if ((mc_uart_status() & (MC_UART_RX_BUSY | MC_UART_TX_READY)) != MC_UART_TX_READY)
    return MC_IO_BUSY;
  // Configure before the peer starts transmitting; RX must also be idle.
  REG32(MC_UART_BASE + 12u) = clocks_per_bit;
  return MC_IO_OK;
}

int mc_uart_write(uint8_t byte, uint32_t poll_limit) {
  while (poll_limit--) {
    if (mc_uart_status() & MC_UART_TX_READY) {
      REG32(MC_UART_BASE) = byte;
      return MC_IO_OK;
    }
  }
  return MC_IO_TIMEOUT;
}

int mc_uart_read(uint8_t *value, uint32_t poll_limit) {
  if (!value) return MC_IO_INVALID;
  while (poll_limit--) {
    uint32_t status = mc_uart_status();
    if (status & (MC_UART_FRAME_ERROR | MC_UART_OVERRUN)) return MC_IO_ERROR;
    if (status & MC_UART_RX_VALID) {
      *value = (uint8_t)REG32(MC_UART_BASE + 4u);
      return MC_IO_OK;
    }
  }
  return MC_IO_TIMEOUT;
}

void mc_uart_clear_errors(uint32_t flags) {
  REG32(MC_UART_BASE + 8u) = flags & (MC_UART_FRAME_ERROR | MC_UART_OVERRUN);
}
void mc_gpio_write(uint8_t value) { REG32(MC_GPIO_BASE) = value; }
uint8_t mc_gpio_read(void) { return (uint8_t)REG32(MC_GPIO_BASE + 4u); }
uint32_t mc_timer_count(void) { return REG32(MC_TIMER_BASE); }

void mc_timer_arm(uint32_t ticks) {
  REG32(MC_TIMER_BASE + 8u) = 0;
  REG32(MC_TIMER_BASE) = 0;
  REG32(MC_TIMER_BASE + 4u) = ticks;
  mc_timer_ack();
  REG32(MC_TIMER_BASE + 8u) = 3u;
}
void mc_timer_stop(void) { REG32(MC_TIMER_BASE + 8u) = 0; }
void mc_timer_ack(void) { REG32(MC_TIMER_BASE + 12u) = 1u; }
uint32_t mc_irq_pending(void) { return REG32(MC_IRQ_BASE); }
void mc_irq_enable(uint32_t mask) { REG32(MC_IRQ_BASE + 4u) = mask & 7u; }
void mc_irq_clear(uint32_t mask) { REG32(MC_IRQ_BASE) = mask & 7u; }
uint32_t mc_dma_status(void) { return REG32(MC_DMA_BASE + 16u); }

int mc_dma_start(uint32_t source, uint32_t destination, uint32_t words) {
  if (!words || ((source | destination) & 3u))
    return MC_IO_INVALID;
  if (words - 1u > (UINT32_MAX-source)/4u || words - 1u > (UINT32_MAX-destination)/4u)
    return MC_IO_INVALID;
  if (mc_dma_status() & MC_DMA_BUSY) return MC_IO_BUSY;
  REG32(MC_DMA_BASE) = source;
  REG32(MC_DMA_BASE + 4u) = destination;
  REG32(MC_DMA_BASE + 8u) = words;
  REG32(MC_DMA_BASE + 12u) = 1u;
  return MC_IO_OK;
}

int mc_dma_wait(uint32_t poll_limit) {
  while (poll_limit--) {
    uint32_t status = mc_dma_status();
    if (status & MC_DMA_ERROR) return MC_IO_ERROR;
    if (status & MC_DMA_DONE) return MC_IO_OK;
  }
  return MC_IO_TIMEOUT;
}
