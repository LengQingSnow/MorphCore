// 32-bit, word-aligned peripheral register bank. Each accepted request gets one reply.
module morphcore_peripherals (
  input wire clk_i, rst_ni, req_i, we_i,
  input wire [31:0] addr_i, wdata_i,
  input wire [3:0] be_i,
  output wire gnt_o,
  output logic valid_o, err_o,
  output logic [31:0] rdata_o,
  input wire uart_rx_i,
  output wire uart_tx_o,
  input wire [7:0] gpio_i,
  output logic [7:0] gpio_o,
  output wire timer_irq_o, external_irq_o,
  input wire npu_done_i, dma_ready_i, dma_busy_i, dma_done_i, dma_error_i,
  output logic dma_start_o,
  output logic [31:0] dma_src_o, dma_dst_o, dma_words_o
);
  import morphcore_map_pkg::*;
  localparam [31:0] UART=UART_BASE, GPIO=GPIO_BASE, TIMER=TIMER_BASE, IRQ=IRQ_BASE, DMA=DMA_BASE;
  wire [31:0] mask = {{8{be_i[3]}},{8{be_i[2]}},{8{be_i[1]}},{8{be_i[0]}}};
  wire [31:0] masked_write = wdata_i & mask;
  assign gnt_o = rst_ni && req_i && !valid_o;
  wire write_fire = gnt_o && we_i;
  wire read_fire = gnt_o && !we_i;

  logic [15:0] uart_div, tx_count, rx_count;
  logic [9:0] tx_shift;
  logic [3:0] tx_left;
  wire tx_idle = tx_left == 0;
  assign uart_tx_o = tx_idle || tx_shift[0];

  typedef enum logic [1:0] {RX_IDLE, RX_START, RX_BITS, RX_STOP} rx_state_t;
  rx_state_t rx_state;
  logic rx_meta, rx_sync, rx_valid, rx_overrun, rx_frame;
  logic [2:0] rx_bit;
  logic [7:0] rx_shift, rx_data;
  wire rx_pop = read_fire && addr_i == UART+4 && rx_valid && be_i[0];
  wire rx_finish = rx_state == RX_STOP && rx_count == 0;
  wire [31:0] div_new = ({16'b0,uart_div} & ~mask) | masked_write;
  wire div_ok = tx_idle && rx_state == RX_IDLE && rx_sync &&
                div_new[31:16] == 0 && div_new[15:0] >= 16'd4;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      uart_div <= 16'd868;
      tx_count <= 0;
      tx_shift <= '1;
      tx_left <= 0;
      rx_meta <= 1;
      rx_sync <= 1;
      rx_state <= RX_IDLE;
      rx_count <= 0;
      rx_bit <= 0;
      rx_shift <= 0;
      rx_data <= 0;
      rx_valid <= 0;
      rx_overrun <= 0;
      rx_frame <= 0;
    end else begin
      rx_meta <= uart_rx_i;
      rx_sync <= rx_meta;
      if (write_fire && addr_i == UART+12 && div_ok) uart_div <= div_new[15:0];
      if (write_fire && addr_i == UART && be_i[0] && tx_idle) begin
        tx_shift <= {1'b1,wdata_i[7:0],1'b0};
        tx_count <= uart_div - 16'd1;
        tx_left <= 10;
      end else if (!tx_idle) begin
        if (tx_count == 0) begin
          tx_count <= uart_div - 16'd1;
          tx_shift <= {1'b1,tx_shift[9:1]};
          tx_left <= tx_left - 1'b1;
        end else tx_count <= tx_count - 1'b1;
      end

      if (rx_pop) rx_valid <= 0;
      if (write_fire && addr_i == UART+8 && (masked_write & ~32'hc) == 0) begin
        if (masked_write[2]) rx_overrun <= 0;
        if (masked_write[3]) rx_frame <= 0;
      end
      if (rx_state == RX_IDLE) begin
        if (!rx_sync) begin
          rx_state <= RX_START;
          rx_count <= (uart_div >> 1) - 1'b1;
        end
      end else if (rx_count != 0) rx_count <= rx_count - 1'b1;
      else begin
        rx_count <= uart_div - 1'b1;
        case (rx_state)
          RX_START: begin
            rx_bit <= 0;
            rx_state <= rx_sync ? RX_IDLE : RX_BITS;
          end
          RX_BITS: begin
            rx_shift[rx_bit] <= rx_sync;
            rx_bit <= rx_bit + 1'b1;
            if (rx_bit == 7) rx_state <= RX_STOP;
          end
          RX_STOP: rx_state <= RX_IDLE;
          default: rx_state <= RX_IDLE;
        endcase
      end
      if (rx_finish) begin
        if (!rx_sync) rx_frame <= 1;
        else if (!rx_valid || rx_pop) begin
          rx_data <= rx_shift;
          rx_valid <= 1;
        end else rx_overrun <= 1;
      end
    end
  end

  logic [7:0] gpio_meta, gpio_sync;
  logic [31:0] timer_count, timer_compare;
  logic [1:0] timer_ctrl;
  logic timer_pending;
  wire [31:0] next_count = timer_count + 1'b1;
  wire timer_matches = timer_ctrl[0] && next_count == timer_compare &&
                       !(write_fire && addr_i == TIMER);
  assign timer_irq_o = timer_pending && timer_ctrl[1];
  logic [2:0] irq_last, irq_pending, irq_enable;
  wire [2:0] irq_sources = {npu_done_i,dma_error_i,dma_done_i};
  wire [2:0] irq_clear = (write_fire && addr_i == IRQ && masked_write[31:3] == 0) ?
                          masked_write[2:0] : 3'b0;
  assign external_irq_o = |(irq_pending & irq_enable);
  wire dma_idle = dma_ready_i && !dma_busy_i && !dma_start_o;

  logic [31:0] read_value;
  logic bad;
  always @* begin
    read_value = 0;
    bad = 0;
    case (addr_i)
      UART:    bad = !we_i || !be_i[0] || !tx_idle;
      UART+4:  begin bad = we_i || !be_i[0] || !rx_valid; read_value = {24'd0,rx_data}; end
      UART+8:  begin bad = we_i && (masked_write & ~32'hc) != 0;
                     read_value = {27'd0,(rx_state != RX_IDLE || !rx_sync),rx_frame,rx_overrun,rx_valid,tx_idle}; end
      UART+12: begin bad = we_i && !div_ok; read_value = {16'd0,uart_div}; end
      GPIO:    read_value = {24'd0,gpio_o};
      GPIO+4:  begin bad = we_i; read_value = {24'd0,gpio_sync}; end
      TIMER:   read_value = timer_count;
      TIMER+4: read_value = timer_compare;
      TIMER+8: begin bad = we_i && masked_write[31:2] != 0; read_value = {30'd0,timer_ctrl}; end
      TIMER+12:begin bad = we_i && masked_write[31:1] != 0; read_value = {31'd0,timer_pending}; end
      IRQ:     begin bad = we_i && masked_write[31:3] != 0; read_value = {29'd0,irq_pending}; end
      IRQ+4:   begin bad = we_i && masked_write[31:3] != 0; read_value = {29'd0,irq_enable}; end
      DMA:     begin bad = we_i && !dma_idle; read_value = dma_src_o; end
      DMA+4:   begin bad = we_i && !dma_idle; read_value = dma_dst_o; end
      DMA+8:   begin bad = we_i && !dma_idle; read_value = dma_words_o; end
      DMA+12:  bad = !we_i || masked_write[31:1] != 0 || (masked_write[0] && !dma_idle);
      DMA+16:  begin bad = we_i; read_value = {29'd0,dma_error_i,dma_done_i,dma_busy_i}; end
      default: bad = 1;
    endcase
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      valid_o <= 0;
      err_o <= 0;
      rdata_o <= 0;
      gpio_o <= 0;
      gpio_meta <= 0;
      gpio_sync <= 0;
      timer_count <= 0;
      timer_compare <= 0;
      timer_ctrl <= 0;
      timer_pending <= 0;
      irq_last <= 0;
      irq_pending <= 0;
      irq_enable <= 0;
      dma_start_o <= 0;
      dma_src_o <= 0;
      dma_dst_o <= 0;
      dma_words_o <= 0;
    end else begin
      valid_o <= gnt_o;
      err_o <= gnt_o && bad;
      rdata_o <= (read_fire && !bad) ? read_value : 32'd0;
      gpio_meta <= gpio_i;
      gpio_sync <= gpio_meta;
      if (timer_ctrl[0]) timer_count <= next_count;
      irq_last <= irq_sources;
      irq_pending <= (irq_pending & ~irq_clear) | (irq_sources & ~irq_last);
      dma_start_o <= 0;
      if (write_fire && !bad) begin
        case (addr_i)
          GPIO:     if (be_i[0]) gpio_o <= wdata_i[7:0];
          TIMER:    timer_count <= (timer_count & ~mask) | masked_write;
          TIMER+4:  timer_compare <= (timer_compare & ~mask) | masked_write;
          TIMER+8:  if (be_i[0]) timer_ctrl <= wdata_i[1:0];
          TIMER+12: if (masked_write[0]) timer_pending <= 0;
          IRQ+4:    if (be_i[0]) irq_enable <= wdata_i[2:0];
          DMA:      dma_src_o <= (dma_src_o & ~mask) | masked_write;
          DMA+4:    dma_dst_o <= (dma_dst_o & ~mask) | masked_write;
          DMA+8:    dma_words_o <= (dma_words_o & ~mask) | masked_write;
          DMA+12:   dma_start_o <= masked_write[0];
          default: ;
        endcase
      end
      if (timer_matches) timer_pending <= 1;
    end
  end
endmodule
