// Compare scores in their wide signed domain before output saturation.
module morphcore_argmax (
  input  wire        clk, rst_n,
  input  wire        clear, update,
  input  wire [48:0] score,
  input  wire [10:0] index,
  output logic       best_valid,
  output logic [10:0] best_index
);
  logic [48:0] best_score_q;
  wire higher = $signed(score[48:24]) > $signed(best_score_q[48:24]) ||
                (score[48:24] == best_score_q[48:24] && score[23:0] > best_score_q[23:0]);
  always_ff @(posedge clk) begin
    if (!rst_n || clear) begin
      best_valid <= 1'b0;
      best_index <= '0;
    end else if (update && (!best_valid || higher || (score == best_score_q && index < best_index))) begin
      best_valid <= 1'b1;
      best_index <= index;
      best_score_q <= score;
    end
  end
endmodule
