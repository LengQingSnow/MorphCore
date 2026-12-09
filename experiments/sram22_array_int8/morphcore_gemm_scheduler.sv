module morphcore_gemm_scheduler (
  input  wire        clk, rst_n,
  input  wire        job_valid,
  output wire        job_ready, job_busy,
  input  wire [10:0] job_m, job_n,
  input  wire [9:0]  job_k,
  input  wire [31:0] job_a_base, job_b_base,
  output logic       job_done, job_error,

  output wire        dma_start,
  input  wire        dma_ready, dma_done, dma_error,
  output logic [32:0] load_a0, load_a1, load_b0, load_b1,
  output logic       load_bank, load_tail,
  output logic [3:0] row_mask, col_mask,

  output wire        ctrl_req_valid,
  input  wire        ctrl_req_ready,
  output wire        ctrl_req_write,
  output wire [31:0] ctrl_req_addr, ctrl_req_data,
  input  wire        ctrl_rsp_valid, ctrl_rsp_error,
  input  wire [31:0] ctrl_rsp_data,
  output wire        ctrl_rsp_ready,

  output wire        result_valid,
  input  wire        result_ready,
  output wire [10:0] result_row, result_col,
  output wire signed [47:0] result_data
);
  typedef enum logic [3:0] {
    IDLE, PREPARE, LOAD_FIRST, WAIT_LOAD, START_ARRAY, PREFETCH,
    WAIT_ARRAY, READ_PART, ADD_PART, EMIT, NEXT_TILE
  } state_t;
  state_t state_q;

  logic [10:0] m_q, n_q, row_base_q, col_base_q;
  logic [9:0] k_q, load_remaining_q, active_remaining_q;
  logic [32:0] a_tile_q, b_tile_q;
  logic [31:0] b_base_q;
  logic active_bank_q, first_block_q, ctrl_pending_q;
  logic [3:0] lane_q;

  // 784 signed INT8 products fit in 25 signed bits; the public output is 48 bits.
  logic signed [24:0] sums [0:15];
  logic signed [24:0] old_part_q, new_part_q;
  wire signed [24:0] selected_sum = sums[lane_q];

  wire dimensions_ok = job_m != 0 && job_m <= 11'd1024 &&
                       job_n != 0 && job_n <= 11'd1024 &&
                       job_k != 0 && job_k <= 10'd784 &&
                       job_a_base[1:0] == 0 && job_b_base[1:0] == 0;
  wire [10:0] rows_left = m_q - row_base_q;
  wire [10:0] cols_left = n_q - col_base_q;
  wire [10:0] next_row = row_base_q + 11'd4;
  wire [10:0] next_col = col_base_q + 11'd4;
  wire [32:0] tile_stride = {21'b0, k_q, 2'b00};
  wire last_row = lane_q[3:2] == 2'd3 || {9'b0, lane_q[3:2]} + 11'd1 == rows_left;
  wire last_col = lane_q[1:0] == 2'd3 || {9'b0, lane_q[1:0]} + 11'd1 == cols_left;

  assign job_ready = rst_n && state_q == IDLE;
  assign job_busy = rst_n && state_q != IDLE;
  assign dma_start = rst_n && (state_q == LOAD_FIRST || state_q == PREFETCH);
  assign ctrl_req_valid = rst_n && !ctrl_pending_q &&
                          (state_q == START_ARRAY || state_q == WAIT_ARRAY || state_q == READ_PART);
  assign ctrl_req_write = state_q == START_ARRAY;
  assign ctrl_req_addr = state_q == START_ARRAY ? 32'h10 :
                         state_q == WAIT_ARRAY ? 32'h14 : {26'h1, lane_q, 2'b00};
  assign ctrl_req_data = {30'b0, active_bank_q, 1'b1};
  assign ctrl_rsp_ready = rst_n && ctrl_pending_q;

  assign result_valid = rst_n && state_q == EMIT;
  assign result_row = row_base_q + {9'b0, lane_q[3:2]};
  assign result_col = col_base_q + {9'b0, lane_q[1:0]};
  assign result_data = {{23{selected_sum[24]}}, selected_sum};

  // A first K chunk overwrites every lane before the tile can emit a result.
  // Capture both addends one cycle before the addition to split the mux and carry paths.
  always_ff @(posedge clk)
    if (rst_n && state_q == ADD_PART)
      sums[lane_q] <= old_part_q + new_part_q;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state_q <= IDLE;
      ctrl_pending_q <= 1'b0;
      job_done <= 1'b0;
      job_error <= 1'b0;
      lane_q <= '0;
      row_base_q <= '0;
      col_base_q <= '0;
      row_mask <= '0;
      col_mask <= '0;
      load_bank <= 1'b0;
      load_tail <= 1'b0;
    end else if (ctrl_req_valid && ctrl_req_ready) begin
      ctrl_pending_q <= 1'b1;
    end else if (ctrl_rsp_valid && ctrl_rsp_ready) begin
      ctrl_pending_q <= 1'b0;
      if (ctrl_rsp_error) begin
        job_error <= 1'b1;
        state_q <= IDLE;
      end else begin
        case (state_q)
          START_ARRAY: begin
            if (active_remaining_q > 10'd2) begin
              load_a0 <= load_a0 + 33'd8;
              load_a1 <= load_a1 + 33'd8;
              load_b0 <= load_b0 + 33'd8;
              load_b1 <= load_b1 + 33'd8;
              load_remaining_q <= active_remaining_q - 10'd2;
              load_tail <= active_remaining_q == 10'd3;
              load_bank <= !active_bank_q;
              state_q <= PREFETCH;
            end else
              state_q <= WAIT_ARRAY;
          end
          WAIT_ARRAY: if (ctrl_rsp_data[1]) begin
            lane_q <= '0;
            state_q <= READ_PART;
          end
          READ_PART: begin
            old_part_q <= first_block_q ? 25'sd0 : selected_sum;
            new_part_q <= ctrl_rsp_data[24:0];
            state_q <= ADD_PART;
          end
          default: begin job_error <= 1'b1; state_q <= IDLE; end
        endcase
      end
    end else begin
      case (state_q)
        IDLE: if (job_valid && job_ready) begin
          job_done <= 1'b0;
          job_error <= !dimensions_ok;
          if (dimensions_ok) begin
            m_q <= job_m;
            n_q <= job_n;
            k_q <= job_k;
            b_base_q <= job_b_base;
            a_tile_q <= {1'b0, job_a_base};
            b_tile_q <= {1'b0, job_b_base};
            row_base_q <= '0;
            col_base_q <= '0;
            state_q <= PREPARE;
          end
        end
        PREPARE: begin
          for (int lane = 0; lane < 4; lane++) begin
            row_mask[lane] <= rows_left > 11'(lane);
            col_mask[lane] <= cols_left > 11'(lane);
          end
          first_block_q <= 1'b1;
          load_a0 <= a_tile_q;
          load_a1 <= a_tile_q + 33'd4;
          load_b0 <= b_tile_q;
          load_b1 <= b_tile_q + 33'd4;
          load_remaining_q <= k_q;
          load_tail <= k_q == 10'd1;
          load_bank <= 1'b0;
          state_q <= LOAD_FIRST;
        end
        LOAD_FIRST: if (dma_ready) state_q <= WAIT_LOAD;
        PREFETCH: if (dma_ready) state_q <= WAIT_ARRAY;
        WAIT_LOAD: begin
          if (dma_error) begin
            job_error <= 1'b1;
            state_q <= IDLE;
          end else if (dma_done) begin
            active_bank_q <= load_bank;
            active_remaining_q <= load_remaining_q;
            state_q <= START_ARRAY;
          end
        end
        ADD_PART: begin
          lane_q <= lane_q + 4'd1;
          if (lane_q == 4'd15) begin
            first_block_q <= 1'b0;
            state_q <= active_remaining_q > 10'd2 ? WAIT_LOAD : EMIT;
          end else
            state_q <= READ_PART;
        end
        EMIT: if (result_ready) begin
          if (last_col && last_row)
            state_q <= NEXT_TILE;
          else if (last_col)
            lane_q <= {lane_q[3:2] + 2'd1, 2'b00};
          else
            lane_q <= lane_q + 4'd1;
        end
        NEXT_TILE: begin
          if (next_col < n_q) begin
            col_base_q <= next_col;
            b_tile_q <= b_tile_q + tile_stride;
            state_q <= PREPARE;
          end else if (next_row < m_q) begin
            col_base_q <= '0;
            row_base_q <= next_row;
            a_tile_q <= a_tile_q + tile_stride;
            b_tile_q <= {1'b0, b_base_q};
            state_q <= PREPARE;
          end else begin
            job_done <= 1'b1;
            state_q <= IDLE;
          end
        end
        default: ;
      endcase
    end
  end
endmodule
