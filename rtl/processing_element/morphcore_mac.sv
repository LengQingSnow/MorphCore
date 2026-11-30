module morphcore_mac (
  input  wire               clk,
  input  wire               rst_n,
  input  wire               start_valid,
  output wire               start_ready,
  input  wire        [1:0]  start_mode,
  input  wire        [4:0]  term_count,
  input  wire               in_valid,
  output wire               in_ready,
  input  wire        [15:0] a,
  input  wire        [15:0] b,
  output logic              out_valid,
  output logic signed [35:0] result
);
  logic active_q;
  logic [1:0] mode_q;
  logic [4:0] count_q, sent_q, completed_q;
  logic signed [35:0] acc_q;

  wire pe_ready, pe_out_valid;
  wire signed [31:0] pe_result;
  wire pe_accept_enabled = rst_n && active_q && (sent_q < count_q);
  wire pe_in_valid = pe_accept_enabled && in_valid;

  assign start_ready = rst_n && !active_q && (start_mode != 2'b11) &&
                       (term_count != 5'd0) && (term_count <= 5'd16);
  assign in_ready = pe_accept_enabled && pe_ready;

  reconfigurable_pe_multicycle u_pe (
    .clk(clk), .rst_n(rst_n), .in_valid(pe_in_valid), .in_ready(pe_ready),
    .a(a), .b(b), .mode(mode_q), .out_valid(pe_out_valid), .result(pe_result)
  );

  wire signed [35:0] extended_product = {{4{pe_result[31]}}, pe_result};
  wire signed [35:0] acc_next = acc_q + extended_product;
  wire [4:0] completed_next = completed_q + 5'd1;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      active_q    <= 1'b0;
      mode_q      <= 2'b0;
      count_q     <= 5'b0;
      sent_q      <= 5'b0;
      completed_q <= 5'b0;
      acc_q       <= 36'sd0;
      result      <= 36'sd0;
      out_valid   <= 1'b0;
    end else begin
      out_valid <= 1'b0;
      if (start_valid && start_ready) begin
        active_q    <= 1'b1;
        mode_q      <= start_mode;
        count_q     <= term_count;
        sent_q      <= 5'd0;
        completed_q <= 5'd0;
        acc_q       <= 36'sd0;
      end else if (active_q) begin
        // These events are independent: the PE can accept a new term
        // on the same edge that the MAC consumes its previous result.
        if (in_valid && in_ready)
          sent_q <= sent_q + 5'd1;
        if (pe_out_valid) begin
          completed_q <= completed_next;
          acc_q       <= acc_next;
          if (completed_next == count_q) begin
            result    <= acc_next;
            out_valid <= 1'b1;
            active_q  <= 1'b0;
          end
        end
      end
    end
  end
endmodule
