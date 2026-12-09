module morphcore_tile_scheduler (
  input  wire        clk, rst_n,
  input  wire        job_valid,
  output wire        job_ready, job_busy,
  input  wire [31:0] job_src_addr,
  output logic       job_done, job_error,

  output wire        bus_req_valid,
  input  wire        bus_req_ready,
  output logic       bus_req_write,
  output logic [31:0] bus_req_addr, bus_req_data,
  input  wire        bus_rsp_valid, bus_rsp_error,
  input  wire [31:0] bus_rsp_data,
  output wire        bus_rsp_ready,

  output wire        result_valid,
  input  wire        result_ready,
  output wire        result_tile,
  output logic [3:0] result_lane,
  output logic [31:0] result_data
);
  localparam logic [31:0] RAM = 32'h1000_0000;
  localparam logic [31:0] DMA_SRC = 32'h3000_0000, DMA_DST = 32'h3000_0004;
  localparam logic [31:0] DMA_LEN = 32'h3000_0008, DMA_CTRL = 32'h3000_000c;
  localparam logic [31:0] DMA_STATUS = 32'h3000_0010;
  localparam logic [31:0] NPU = 32'h4000_0000, NPU_BANK1 = 32'h4000_0020;
  localparam logic [31:0] NPU_CTRL = 32'h4000_0010, NPU_STATUS = 32'h4000_0014;
  localparam logic [31:0] NPU_RESULT = 32'h4000_0040;

  typedef enum logic [3:0] {
    IDLE, LEFT_SRC, LEFT_DST, COPY_LEN, LEFT_COPY, LEFT_WAIT,
    RIGHT_SRC, RIGHT_DST, TILE_START, RIGHT_COPY, TILE_WAIT,
    TILE_READ, TILE_EMIT, RIGHT_WAIT
  } state_t;
  state_t state_q;
  logic response_pending_q;
  logic [5:0] left_offset_q, right_offset_q;
  logic tile_q;

  // Each tile uses four packed words. The source RAM is one 64-byte aperture.
  wire source_ok = job_src_addr[31:6] == RAM[31:6] &&
                   job_src_addr[1:0] == 2'b00 && job_src_addr[5:0] <= 6'd32;
  assign job_ready = rst_n && state_q == IDLE;
  assign job_busy = rst_n && state_q != IDLE;
  assign result_valid = rst_n && state_q == TILE_EMIT;
  assign result_tile = tile_q;
  assign bus_req_valid = job_busy && !result_valid && !response_pending_q;
  assign bus_rsp_ready = rst_n && response_pending_q;

  always_comb begin
    bus_req_write = 1'b1;
    bus_req_addr = '0;
    bus_req_data = '0;
    case (state_q)
      LEFT_SRC:   begin bus_req_addr = DMA_SRC; bus_req_data = {RAM[31:6], left_offset_q}; end
      LEFT_DST:   begin bus_req_addr = DMA_DST; bus_req_data = NPU; end
      COPY_LEN:   begin bus_req_addr = DMA_LEN; bus_req_data = 32'd4; end
      RIGHT_SRC:  begin bus_req_addr = DMA_SRC; bus_req_data = {RAM[31:6], right_offset_q}; end
      RIGHT_DST:  begin bus_req_addr = DMA_DST; bus_req_data = NPU_BANK1; end
      LEFT_COPY,
      RIGHT_COPY: begin bus_req_addr = DMA_CTRL; bus_req_data = 32'd1; end
      TILE_START: begin bus_req_addr = NPU_CTRL; bus_req_data = {30'b0, tile_q, 1'b1}; end
      LEFT_WAIT,
      RIGHT_WAIT: begin bus_req_addr = DMA_STATUS; bus_req_write = 1'b0; end
      TILE_WAIT:  begin bus_req_addr = NPU_STATUS; bus_req_write = 1'b0; end
      TILE_READ:  begin
        bus_req_addr = {NPU_RESULT[31:6], result_lane, 2'b00};
        bus_req_write = 1'b0;
      end
      default: bus_req_write = 1'b0;
    endcase
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state_q <= IDLE;
      response_pending_q <= 1'b0;
      left_offset_q <= '0;
      right_offset_q <= '0;
      tile_q <= 1'b0;
      result_lane <= '0;
      result_data <= '0;
      job_done <= 1'b0;
      job_error <= 1'b0;
    end else if (job_valid && job_ready) begin
      job_done <= 1'b0;
      job_error <= !source_ok;
      if (source_ok) begin
        left_offset_q <= job_src_addr[5:0];
        right_offset_q <= job_src_addr[5:0] + 6'd16;
        tile_q <= 1'b0;
        result_lane <= '0;
        state_q <= LEFT_SRC;
      end
    end else if (result_valid && result_ready) begin
      if (result_lane != 4'd15) begin
        result_lane <= result_lane + 4'd1;
        state_q <= TILE_READ;
      end else if (tile_q) begin
        state_q <= IDLE;
        job_done <= 1'b1;
      end else begin
        // The current tile has been accepted, so it is safe to replace it.
        result_lane <= '0;
        state_q <= RIGHT_WAIT;
      end
    end else if (bus_req_valid && bus_req_ready) begin
      response_pending_q <= 1'b1;
    end else if (bus_rsp_valid && bus_rsp_ready) begin
      response_pending_q <= 1'b0;
      if (bus_rsp_error || ((state_q == LEFT_WAIT || state_q == RIGHT_WAIT) && bus_rsp_data[2])) begin
        state_q <= IDLE;
        job_error <= 1'b1;
      end else begin
        case (state_q)
          LEFT_SRC:  state_q <= LEFT_DST;
          LEFT_DST:  state_q <= COPY_LEN;
          COPY_LEN:  state_q <= LEFT_COPY;
          LEFT_COPY: state_q <= LEFT_WAIT;
          // Configure the second transfer before starting computation.
          LEFT_WAIT: if (bus_rsp_data[1]) state_q <= RIGHT_SRC;
          RIGHT_SRC: state_q <= RIGHT_DST;
          RIGHT_DST: state_q <= TILE_START;
          TILE_START: state_q <= tile_q ? TILE_WAIT : RIGHT_COPY;
          RIGHT_COPY: state_q <= TILE_WAIT;
          TILE_WAIT: if (bus_rsp_data[1]) state_q <= TILE_READ;
          TILE_READ: begin
            result_data <= bus_rsp_data;
            state_q <= TILE_EMIT;
          end
          RIGHT_WAIT: if (bus_rsp_data[1]) begin
            tile_q <= 1'b1;
            state_q <= TILE_START;
          end
          default: begin state_q <= IDLE; job_error <= 1'b1; end
        endcase
      end
    end
  end
endmodule
