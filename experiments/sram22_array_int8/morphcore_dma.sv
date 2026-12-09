module morphcore_dma (
  input  wire        clk,
  input  wire        rst_n,
  input  wire        start_valid,
  output wire        start_ready,
  input  wire [31:0] cfg_src_addr,
  input  wire [31:0] cfg_dst_addr,
  input  wire [31:0] cfg_word_count,
  output wire        busy,
  output logic       done,
  output logic       error,

  output wire        rd_req_valid,
  input  wire        rd_req_ready,
  output logic [31:0] rd_req_addr,
  input  wire        rd_rsp_valid,
  output wire        rd_rsp_ready,
  input  wire [31:0] rd_rsp_data,
  input  wire        rd_rsp_error,

  output wire        wr_req_valid,
  input  wire        wr_req_ready,
  output logic [31:0] wr_req_addr,
  output logic [31:0] wr_req_data,
  output wire [3:0]  wr_req_strb,
  input  wire        wr_rsp_valid,
  output wire        wr_rsp_ready,
  input  wire        wr_rsp_error
);
  typedef enum logic [2:0] {IDLE, READ_REQ, READ_RSP, WRITE_REQ, WRITE_RSP} state_t;
  state_t state_q;
  logic [31:0] remaining_q;

  assign start_ready = rst_n && state_q == IDLE;
  assign busy = rst_n && state_q != IDLE;
  assign rd_req_valid = rst_n && state_q == READ_REQ;
  assign rd_rsp_ready = rst_n && state_q == READ_RSP;
  assign wr_req_valid = rst_n && state_q == WRITE_REQ;
  assign wr_rsp_ready = rst_n && state_q == WRITE_RSP;
  assign wr_req_strb = 4'hf;

  // Byte addresses are word-aligned. Reject commands whose last word would wrap.
  wire [31:0] last_word_offset = cfg_word_count - 32'd1;
  wire command_valid = cfg_word_count != 32'd0 &&
                       cfg_src_addr[1:0] == 2'b00 && cfg_dst_addr[1:0] == 2'b00 &&
                       last_word_offset <= {2'b00, ~cfg_src_addr[31:2]} &&
                       last_word_offset <= {2'b00, ~cfg_dst_addr[31:2]};

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state_q <= IDLE;
      remaining_q <= 32'b0;
      rd_req_addr <= 32'b0;
      wr_req_addr <= 32'b0;
      wr_req_data <= 32'b0;
      done <= 1'b0;
      error <= 1'b0;
    end else begin
      case (state_q)
        IDLE: if (start_valid) begin
          done <= 1'b0;
          error <= !command_valid;
          if (command_valid) begin
            rd_req_addr <= cfg_src_addr;
            wr_req_addr <= cfg_dst_addr;
            remaining_q <= cfg_word_count;
            state_q <= READ_REQ;
          end
        end

        READ_REQ: if (rd_req_ready) state_q <= READ_RSP;

        READ_RSP: if (rd_rsp_valid) begin
          if (rd_rsp_error) begin
            error <= 1'b1;
            state_q <= IDLE;
          end else begin
            wr_req_data <= rd_rsp_data;
            state_q <= WRITE_REQ;
          end
        end

        WRITE_REQ: if (wr_req_ready) state_q <= WRITE_RSP;

        WRITE_RSP: if (wr_rsp_valid) begin
          if (wr_rsp_error) begin
            error <= 1'b1;
            state_q <= IDLE;
          end else if (remaining_q == 32'd1) begin
            remaining_q <= 32'd0;
            done <= 1'b1;
            state_q <= IDLE;
          end else begin
            // Advance only when the destination confirms the current write.
            remaining_q <= remaining_q - 32'd1;
            rd_req_addr <= rd_req_addr + 32'd4;
            wr_req_addr <= wr_req_addr + 32'd4;
            state_q <= READ_REQ;
          end
        end

        default: state_q <= IDLE;
      endcase
    end
  end
endmodule
