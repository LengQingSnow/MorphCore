module prim_buf (
	in_i,
	out_o
);
	parameter signed [31:0] Width = 1;
	input [Width - 1:0] in_i;
	output wire [Width - 1:0] out_o;
	wire [Width - 1:0] inv;
	assign inv = ~in_i;
	assign out_o = ~inv;
endmodule
module prim_clock_gating (
	clk_i,
	en_i,
	test_en_i,
	clk_o
);
	reg _sv2v_0;
	parameter [0:0] NoFpgaGate = 1'b0;
	parameter [0:0] FpgaBufGlobal = 1'b1;
	input clk_i;
	input en_i;
	input test_en_i;
	output wire clk_o;
	reg en_latch;
	always @(*) begin
		if (_sv2v_0)
			;
		if (!clk_i)
			en_latch = en_i | test_en_i;
	end
	assign clk_o = en_latch & clk_i;
	initial _sv2v_0 = 0;
endmodule
module prim_flop (
	clk_i,
	rst_ni,
	d_i,
	q_o
);
	parameter signed [31:0] Width = 1;
	parameter [Width - 1:0] ResetValue = 0;
	input clk_i;
	input rst_ni;
	input [Width - 1:0] d_i;
	output reg [Width - 1:0] q_o;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			q_o <= ResetValue;
		else
			q_o <= d_i;
endmodule
module prim_xor2 (
	in0_i,
	in1_i,
	out_o
);
	parameter signed [31:0] Width = 1;
	input [Width - 1:0] in0_i;
	input [Width - 1:0] in1_i;
	output wire [Width - 1:0] out_o;
	assign out_o = in0_i ^ in1_i;
endmodule
module prim_secded_inv_22_16_dec (
	data_i,
	data_o,
	syndrome_o,
	err_o
);
	reg _sv2v_0;
	input [21:0] data_i;
	output reg [15:0] data_o;
	output reg [5:0] syndrome_o;
	output reg [1:0] err_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		syndrome_o[0] = ^((data_i ^ 22'h2a0000) & 22'h01496e);
		syndrome_o[1] = ^((data_i ^ 22'h2a0000) & 22'h02f20b);
		syndrome_o[2] = ^((data_i ^ 22'h2a0000) & 22'h048ed8);
		syndrome_o[3] = ^((data_i ^ 22'h2a0000) & 22'h087714);
		syndrome_o[4] = ^((data_i ^ 22'h2a0000) & 22'h10aca5);
		syndrome_o[5] = ^((data_i ^ 22'h2a0000) & 22'h2011f3);
		data_o[0] = (syndrome_o == 6'h32) ^ data_i[0];
		data_o[1] = (syndrome_o == 6'h23) ^ data_i[1];
		data_o[2] = (syndrome_o == 6'h19) ^ data_i[2];
		data_o[3] = (syndrome_o == 6'h07) ^ data_i[3];
		data_o[4] = (syndrome_o == 6'h2c) ^ data_i[4];
		data_o[5] = (syndrome_o == 6'h31) ^ data_i[5];
		data_o[6] = (syndrome_o == 6'h25) ^ data_i[6];
		data_o[7] = (syndrome_o == 6'h34) ^ data_i[7];
		data_o[8] = (syndrome_o == 6'h29) ^ data_i[8];
		data_o[9] = (syndrome_o == 6'h0e) ^ data_i[9];
		data_o[10] = (syndrome_o == 6'h1c) ^ data_i[10];
		data_o[11] = (syndrome_o == 6'h15) ^ data_i[11];
		data_o[12] = (syndrome_o == 6'h2a) ^ data_i[12];
		data_o[13] = (syndrome_o == 6'h1a) ^ data_i[13];
		data_o[14] = (syndrome_o == 6'h0b) ^ data_i[14];
		data_o[15] = (syndrome_o == 6'h16) ^ data_i[15];
		err_o[0] = ^syndrome_o;
		err_o[1] = |syndrome_o & ~err_o[0];
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_22_16_enc (
	data_i,
	data_o
);
	reg _sv2v_0;
	input [15:0] data_i;
	output reg [21:0] data_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		data_o[15:0] = data_i;
		data_o[16] = ^(data_i & 16'h496e);
		data_o[17] = ^(data_i & 16'hf20b) ^ 1'b1;
		data_o[18] = ^(data_i & 16'h8ed8);
		data_o[19] = ^(data_i & 16'h7714) ^ 1'b1;
		data_o[20] = ^(data_i & 16'haca5);
		data_o[21] = ^(data_i & 16'h11f3) ^ 1'b1;
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_28_22_dec (
	data_i,
	data_o,
	syndrome_o,
	err_o
);
	reg _sv2v_0;
	input [27:0] data_i;
	output reg [21:0] data_o;
	output reg [5:0] syndrome_o;
	output reg [1:0] err_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		syndrome_o[0] = ^((data_i ^ 28'ha800000) & 28'h07003ff);
		syndrome_o[1] = ^((data_i ^ 28'ha800000) & 28'h090fc0f);
		syndrome_o[2] = ^((data_i ^ 28'ha800000) & 28'h1271c71);
		syndrome_o[3] = ^((data_i ^ 28'ha800000) & 28'h23b6592);
		syndrome_o[4] = ^((data_i ^ 28'ha800000) & 28'h43daaa4);
		syndrome_o[5] = ^((data_i ^ 28'ha800000) & 28'h83ed348);
		data_o[0] = (syndrome_o == 6'h07) ^ data_i[0];
		data_o[1] = (syndrome_o == 6'h0b) ^ data_i[1];
		data_o[2] = (syndrome_o == 6'h13) ^ data_i[2];
		data_o[3] = (syndrome_o == 6'h23) ^ data_i[3];
		data_o[4] = (syndrome_o == 6'h0d) ^ data_i[4];
		data_o[5] = (syndrome_o == 6'h15) ^ data_i[5];
		data_o[6] = (syndrome_o == 6'h25) ^ data_i[6];
		data_o[7] = (syndrome_o == 6'h19) ^ data_i[7];
		data_o[8] = (syndrome_o == 6'h29) ^ data_i[8];
		data_o[9] = (syndrome_o == 6'h31) ^ data_i[9];
		data_o[10] = (syndrome_o == 6'h0e) ^ data_i[10];
		data_o[11] = (syndrome_o == 6'h16) ^ data_i[11];
		data_o[12] = (syndrome_o == 6'h26) ^ data_i[12];
		data_o[13] = (syndrome_o == 6'h1a) ^ data_i[13];
		data_o[14] = (syndrome_o == 6'h2a) ^ data_i[14];
		data_o[15] = (syndrome_o == 6'h32) ^ data_i[15];
		data_o[16] = (syndrome_o == 6'h1c) ^ data_i[16];
		data_o[17] = (syndrome_o == 6'h2c) ^ data_i[17];
		data_o[18] = (syndrome_o == 6'h34) ^ data_i[18];
		data_o[19] = (syndrome_o == 6'h38) ^ data_i[19];
		data_o[20] = (syndrome_o == 6'h3b) ^ data_i[20];
		data_o[21] = (syndrome_o == 6'h3d) ^ data_i[21];
		err_o[0] = ^syndrome_o;
		err_o[1] = |syndrome_o & ~err_o[0];
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_28_22_enc (
	data_i,
	data_o
);
	reg _sv2v_0;
	input [21:0] data_i;
	output reg [27:0] data_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		data_o[21:0] = data_i;
		data_o[22] = ^(data_i & 22'h3003ff);
		data_o[23] = ^(data_i & 22'h10fc0f) ^ 1'b1;
		data_o[24] = ^(data_i & 22'h271c71);
		data_o[25] = ^(data_i & 22'h3b6592) ^ 1'b1;
		data_o[26] = ^(data_i & 22'h3daaa4);
		data_o[27] = ^(data_i & 22'h3ed348) ^ 1'b1;
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_39_32_dec (
	data_i,
	data_o,
	syndrome_o,
	err_o
);
	reg _sv2v_0;
	input [38:0] data_i;
	output reg [31:0] data_o;
	output reg [6:0] syndrome_o;
	output reg [1:0] err_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		syndrome_o[0] = ^((data_i ^ 39'h2a00000000) & 39'h012606bd25);
		syndrome_o[1] = ^((data_i ^ 39'h2a00000000) & 39'h02deba8050);
		syndrome_o[2] = ^((data_i ^ 39'h2a00000000) & 39'h04413d89aa);
		syndrome_o[3] = ^((data_i ^ 39'h2a00000000) & 39'h0831234ed1);
		syndrome_o[4] = ^((data_i ^ 39'h2a00000000) & 39'h10c2c1323b);
		syndrome_o[5] = ^((data_i ^ 39'h2a00000000) & 39'h202dcc624c);
		syndrome_o[6] = ^((data_i ^ 39'h2a00000000) & 39'h4098505586);
		data_o[0] = (syndrome_o == 7'h19) ^ data_i[0];
		data_o[1] = (syndrome_o == 7'h54) ^ data_i[1];
		data_o[2] = (syndrome_o == 7'h61) ^ data_i[2];
		data_o[3] = (syndrome_o == 7'h34) ^ data_i[3];
		data_o[4] = (syndrome_o == 7'h1a) ^ data_i[4];
		data_o[5] = (syndrome_o == 7'h15) ^ data_i[5];
		data_o[6] = (syndrome_o == 7'h2a) ^ data_i[6];
		data_o[7] = (syndrome_o == 7'h4c) ^ data_i[7];
		data_o[8] = (syndrome_o == 7'h45) ^ data_i[8];
		data_o[9] = (syndrome_o == 7'h38) ^ data_i[9];
		data_o[10] = (syndrome_o == 7'h49) ^ data_i[10];
		data_o[11] = (syndrome_o == 7'h0d) ^ data_i[11];
		data_o[12] = (syndrome_o == 7'h51) ^ data_i[12];
		data_o[13] = (syndrome_o == 7'h31) ^ data_i[13];
		data_o[14] = (syndrome_o == 7'h68) ^ data_i[14];
		data_o[15] = (syndrome_o == 7'h07) ^ data_i[15];
		data_o[16] = (syndrome_o == 7'h1c) ^ data_i[16];
		data_o[17] = (syndrome_o == 7'h0b) ^ data_i[17];
		data_o[18] = (syndrome_o == 7'h25) ^ data_i[18];
		data_o[19] = (syndrome_o == 7'h26) ^ data_i[19];
		data_o[20] = (syndrome_o == 7'h46) ^ data_i[20];
		data_o[21] = (syndrome_o == 7'h0e) ^ data_i[21];
		data_o[22] = (syndrome_o == 7'h70) ^ data_i[22];
		data_o[23] = (syndrome_o == 7'h32) ^ data_i[23];
		data_o[24] = (syndrome_o == 7'h2c) ^ data_i[24];
		data_o[25] = (syndrome_o == 7'h13) ^ data_i[25];
		data_o[26] = (syndrome_o == 7'h23) ^ data_i[26];
		data_o[27] = (syndrome_o == 7'h62) ^ data_i[27];
		data_o[28] = (syndrome_o == 7'h4a) ^ data_i[28];
		data_o[29] = (syndrome_o == 7'h29) ^ data_i[29];
		data_o[30] = (syndrome_o == 7'h16) ^ data_i[30];
		data_o[31] = (syndrome_o == 7'h52) ^ data_i[31];
		err_o[0] = ^syndrome_o;
		err_o[1] = |syndrome_o & ~err_o[0];
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_39_32_enc (
	data_i,
	data_o
);
	reg _sv2v_0;
	input [31:0] data_i;
	output reg [38:0] data_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		data_o[31:0] = data_i;
		data_o[32] = ^(data_i & 32'h2606bd25);
		data_o[33] = ^(data_i & 32'hdeba8050) ^ 1'b1;
		data_o[34] = ^(data_i & 32'h413d89aa);
		data_o[35] = ^(data_i & 32'h31234ed1) ^ 1'b1;
		data_o[36] = ^(data_i & 32'hc2c1323b);
		data_o[37] = ^(data_i & 32'h2dcc624c) ^ 1'b1;
		data_o[38] = ^(data_i & 32'h98505586);
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_64_57_dec (
	data_i,
	data_o,
	syndrome_o,
	err_o
);
	reg _sv2v_0;
	input [63:0] data_i;
	output reg [56:0] data_o;
	output reg [6:0] syndrome_o;
	output reg [1:0] err_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		syndrome_o[0] = ^((data_i ^ 64'h5400000000000000) & 64'h0303fff800007fff);
		syndrome_o[1] = ^((data_i ^ 64'h5400000000000000) & 64'h057c1ff801ff801f);
		syndrome_o[2] = ^((data_i ^ 64'h5400000000000000) & 64'h09bde1f87e0781e1);
		syndrome_o[3] = ^((data_i ^ 64'h5400000000000000) & 64'h11deee3b8e388e22);
		syndrome_o[4] = ^((data_i ^ 64'h5400000000000000) & 64'h21ef76cdb2c93244);
		syndrome_o[5] = ^((data_i ^ 64'h5400000000000000) & 64'h41f7bb56d5525488);
		syndrome_o[6] = ^((data_i ^ 64'h5400000000000000) & 64'h81fbdda769a46910);
		data_o[0] = (syndrome_o == 7'h07) ^ data_i[0];
		data_o[1] = (syndrome_o == 7'h0b) ^ data_i[1];
		data_o[2] = (syndrome_o == 7'h13) ^ data_i[2];
		data_o[3] = (syndrome_o == 7'h23) ^ data_i[3];
		data_o[4] = (syndrome_o == 7'h43) ^ data_i[4];
		data_o[5] = (syndrome_o == 7'h0d) ^ data_i[5];
		data_o[6] = (syndrome_o == 7'h15) ^ data_i[6];
		data_o[7] = (syndrome_o == 7'h25) ^ data_i[7];
		data_o[8] = (syndrome_o == 7'h45) ^ data_i[8];
		data_o[9] = (syndrome_o == 7'h19) ^ data_i[9];
		data_o[10] = (syndrome_o == 7'h29) ^ data_i[10];
		data_o[11] = (syndrome_o == 7'h49) ^ data_i[11];
		data_o[12] = (syndrome_o == 7'h31) ^ data_i[12];
		data_o[13] = (syndrome_o == 7'h51) ^ data_i[13];
		data_o[14] = (syndrome_o == 7'h61) ^ data_i[14];
		data_o[15] = (syndrome_o == 7'h0e) ^ data_i[15];
		data_o[16] = (syndrome_o == 7'h16) ^ data_i[16];
		data_o[17] = (syndrome_o == 7'h26) ^ data_i[17];
		data_o[18] = (syndrome_o == 7'h46) ^ data_i[18];
		data_o[19] = (syndrome_o == 7'h1a) ^ data_i[19];
		data_o[20] = (syndrome_o == 7'h2a) ^ data_i[20];
		data_o[21] = (syndrome_o == 7'h4a) ^ data_i[21];
		data_o[22] = (syndrome_o == 7'h32) ^ data_i[22];
		data_o[23] = (syndrome_o == 7'h52) ^ data_i[23];
		data_o[24] = (syndrome_o == 7'h62) ^ data_i[24];
		data_o[25] = (syndrome_o == 7'h1c) ^ data_i[25];
		data_o[26] = (syndrome_o == 7'h2c) ^ data_i[26];
		data_o[27] = (syndrome_o == 7'h4c) ^ data_i[27];
		data_o[28] = (syndrome_o == 7'h34) ^ data_i[28];
		data_o[29] = (syndrome_o == 7'h54) ^ data_i[29];
		data_o[30] = (syndrome_o == 7'h64) ^ data_i[30];
		data_o[31] = (syndrome_o == 7'h38) ^ data_i[31];
		data_o[32] = (syndrome_o == 7'h58) ^ data_i[32];
		data_o[33] = (syndrome_o == 7'h68) ^ data_i[33];
		data_o[34] = (syndrome_o == 7'h70) ^ data_i[34];
		data_o[35] = (syndrome_o == 7'h1f) ^ data_i[35];
		data_o[36] = (syndrome_o == 7'h2f) ^ data_i[36];
		data_o[37] = (syndrome_o == 7'h4f) ^ data_i[37];
		data_o[38] = (syndrome_o == 7'h37) ^ data_i[38];
		data_o[39] = (syndrome_o == 7'h57) ^ data_i[39];
		data_o[40] = (syndrome_o == 7'h67) ^ data_i[40];
		data_o[41] = (syndrome_o == 7'h3b) ^ data_i[41];
		data_o[42] = (syndrome_o == 7'h5b) ^ data_i[42];
		data_o[43] = (syndrome_o == 7'h6b) ^ data_i[43];
		data_o[44] = (syndrome_o == 7'h73) ^ data_i[44];
		data_o[45] = (syndrome_o == 7'h3d) ^ data_i[45];
		data_o[46] = (syndrome_o == 7'h5d) ^ data_i[46];
		data_o[47] = (syndrome_o == 7'h6d) ^ data_i[47];
		data_o[48] = (syndrome_o == 7'h75) ^ data_i[48];
		data_o[49] = (syndrome_o == 7'h79) ^ data_i[49];
		data_o[50] = (syndrome_o == 7'h3e) ^ data_i[50];
		data_o[51] = (syndrome_o == 7'h5e) ^ data_i[51];
		data_o[52] = (syndrome_o == 7'h6e) ^ data_i[52];
		data_o[53] = (syndrome_o == 7'h76) ^ data_i[53];
		data_o[54] = (syndrome_o == 7'h7a) ^ data_i[54];
		data_o[55] = (syndrome_o == 7'h7c) ^ data_i[55];
		data_o[56] = (syndrome_o == 7'h7f) ^ data_i[56];
		err_o[0] = ^syndrome_o;
		err_o[1] = |syndrome_o & ~err_o[0];
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_64_57_enc (
	data_i,
	data_o
);
	reg _sv2v_0;
	input [56:0] data_i;
	output reg [63:0] data_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		data_o[56:0] = data_i;
		data_o[57] = ^(data_i & 57'h103fff800007fff);
		data_o[58] = ^(data_i & 57'h17c1ff801ff801f) ^ 1'b1;
		data_o[59] = ^(data_i & 57'h1bde1f87e0781e1);
		data_o[60] = ^(data_i & 57'h1deee3b8e388e22) ^ 1'b1;
		data_o[61] = ^(data_i & 57'h1ef76cdb2c93244);
		data_o[62] = ^(data_i & 57'h1f7bb56d5525488) ^ 1'b1;
		data_o[63] = ^(data_i & 57'h1fbdda769a46910);
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_hamming_22_16_dec (
	data_i,
	data_o,
	syndrome_o,
	err_o
);
	reg _sv2v_0;
	input [21:0] data_i;
	output reg [15:0] data_o;
	output reg [5:0] syndrome_o;
	output reg [1:0] err_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		syndrome_o[0] = ^((data_i ^ 22'h2a0000) & 22'h01ad5b);
		syndrome_o[1] = ^((data_i ^ 22'h2a0000) & 22'h02366d);
		syndrome_o[2] = ^((data_i ^ 22'h2a0000) & 22'h04c78e);
		syndrome_o[3] = ^((data_i ^ 22'h2a0000) & 22'h0807f0);
		syndrome_o[4] = ^((data_i ^ 22'h2a0000) & 22'h10f800);
		syndrome_o[5] = ^((data_i ^ 22'h2a0000) & 22'h3fffff);
		data_o[0] = (syndrome_o == 6'h23) ^ data_i[0];
		data_o[1] = (syndrome_o == 6'h25) ^ data_i[1];
		data_o[2] = (syndrome_o == 6'h26) ^ data_i[2];
		data_o[3] = (syndrome_o == 6'h27) ^ data_i[3];
		data_o[4] = (syndrome_o == 6'h29) ^ data_i[4];
		data_o[5] = (syndrome_o == 6'h2a) ^ data_i[5];
		data_o[6] = (syndrome_o == 6'h2b) ^ data_i[6];
		data_o[7] = (syndrome_o == 6'h2c) ^ data_i[7];
		data_o[8] = (syndrome_o == 6'h2d) ^ data_i[8];
		data_o[9] = (syndrome_o == 6'h2e) ^ data_i[9];
		data_o[10] = (syndrome_o == 6'h2f) ^ data_i[10];
		data_o[11] = (syndrome_o == 6'h31) ^ data_i[11];
		data_o[12] = (syndrome_o == 6'h32) ^ data_i[12];
		data_o[13] = (syndrome_o == 6'h33) ^ data_i[13];
		data_o[14] = (syndrome_o == 6'h34) ^ data_i[14];
		data_o[15] = (syndrome_o == 6'h35) ^ data_i[15];
		err_o[0] = syndrome_o[5];
		err_o[1] = |syndrome_o[4:0] & ~err_o[0];
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_hamming_22_16_enc (
	data_i,
	data_o
);
	reg _sv2v_0;
	input [15:0] data_i;
	output reg [21:0] data_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		data_o[15:0] = data_i;
		data_o[16] = ^(data_i & 16'had5b);
		data_o[17] = ^(data_i & 16'h366d) ^ 1'b1;
		data_o[18] = ^(data_i & 16'hc78e);
		data_o[19] = ^(data_i & 16'h07f0) ^ 1'b1;
		data_o[20] = ^(data_i & 16'hf800);
		data_o[21] = ^data_o[20:0] ^ 1'b1;
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_hamming_39_32_dec (
	data_i,
	data_o,
	syndrome_o,
	err_o
);
	reg _sv2v_0;
	input [38:0] data_i;
	output reg [31:0] data_o;
	output reg [6:0] syndrome_o;
	output reg [1:0] err_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		syndrome_o[0] = ^((data_i ^ 39'h2a00000000) & 39'h0156aaad5b);
		syndrome_o[1] = ^((data_i ^ 39'h2a00000000) & 39'h029b33366d);
		syndrome_o[2] = ^((data_i ^ 39'h2a00000000) & 39'h04e3c3c78e);
		syndrome_o[3] = ^((data_i ^ 39'h2a00000000) & 39'h0803fc07f0);
		syndrome_o[4] = ^((data_i ^ 39'h2a00000000) & 39'h1003fff800);
		syndrome_o[5] = ^((data_i ^ 39'h2a00000000) & 39'h20fc000000);
		syndrome_o[6] = ^((data_i ^ 39'h2a00000000) & 39'h7fffffffff);
		data_o[0] = (syndrome_o == 7'h43) ^ data_i[0];
		data_o[1] = (syndrome_o == 7'h45) ^ data_i[1];
		data_o[2] = (syndrome_o == 7'h46) ^ data_i[2];
		data_o[3] = (syndrome_o == 7'h47) ^ data_i[3];
		data_o[4] = (syndrome_o == 7'h49) ^ data_i[4];
		data_o[5] = (syndrome_o == 7'h4a) ^ data_i[5];
		data_o[6] = (syndrome_o == 7'h4b) ^ data_i[6];
		data_o[7] = (syndrome_o == 7'h4c) ^ data_i[7];
		data_o[8] = (syndrome_o == 7'h4d) ^ data_i[8];
		data_o[9] = (syndrome_o == 7'h4e) ^ data_i[9];
		data_o[10] = (syndrome_o == 7'h4f) ^ data_i[10];
		data_o[11] = (syndrome_o == 7'h51) ^ data_i[11];
		data_o[12] = (syndrome_o == 7'h52) ^ data_i[12];
		data_o[13] = (syndrome_o == 7'h53) ^ data_i[13];
		data_o[14] = (syndrome_o == 7'h54) ^ data_i[14];
		data_o[15] = (syndrome_o == 7'h55) ^ data_i[15];
		data_o[16] = (syndrome_o == 7'h56) ^ data_i[16];
		data_o[17] = (syndrome_o == 7'h57) ^ data_i[17];
		data_o[18] = (syndrome_o == 7'h58) ^ data_i[18];
		data_o[19] = (syndrome_o == 7'h59) ^ data_i[19];
		data_o[20] = (syndrome_o == 7'h5a) ^ data_i[20];
		data_o[21] = (syndrome_o == 7'h5b) ^ data_i[21];
		data_o[22] = (syndrome_o == 7'h5c) ^ data_i[22];
		data_o[23] = (syndrome_o == 7'h5d) ^ data_i[23];
		data_o[24] = (syndrome_o == 7'h5e) ^ data_i[24];
		data_o[25] = (syndrome_o == 7'h5f) ^ data_i[25];
		data_o[26] = (syndrome_o == 7'h61) ^ data_i[26];
		data_o[27] = (syndrome_o == 7'h62) ^ data_i[27];
		data_o[28] = (syndrome_o == 7'h63) ^ data_i[28];
		data_o[29] = (syndrome_o == 7'h64) ^ data_i[29];
		data_o[30] = (syndrome_o == 7'h65) ^ data_i[30];
		data_o[31] = (syndrome_o == 7'h66) ^ data_i[31];
		err_o[0] = syndrome_o[6];
		err_o[1] = |syndrome_o[5:0] & ~err_o[0];
	end
	initial _sv2v_0 = 0;
endmodule
module prim_secded_inv_hamming_39_32_enc (
	data_i,
	data_o
);
	reg _sv2v_0;
	input [31:0] data_i;
	output reg [38:0] data_o;
	always @(*) begin : p_encode
		if (_sv2v_0)
			;
		data_o[31:0] = data_i;
		data_o[32] = ^(data_i & 32'h56aaad5b);
		data_o[33] = ^(data_i & 32'h9b33366d) ^ 1'b1;
		data_o[34] = ^(data_i & 32'he3c3c78e);
		data_o[35] = ^(data_i & 32'h03fc07f0) ^ 1'b1;
		data_o[36] = ^(data_i & 32'h03fff800);
		data_o[37] = ^(data_i & 32'hfc000000) ^ 1'b1;
		data_o[38] = ^data_o[37:0] ^ 1'b1;
	end
	initial _sv2v_0 = 0;
endmodule
module ibex_icache (
	clk_i,
	rst_ni,
	req_i,
	branch_i,
	addr_i,
	ready_i,
	valid_o,
	rdata_o,
	addr_o,
	err_o,
	err_plus2_o,
	instr_req_o,
	instr_gnt_i,
	instr_addr_o,
	instr_rdata_i,
	instr_err_i,
	instr_rvalid_i,
	ic_tag_req_o,
	ic_tag_write_o,
	ic_tag_addr_o,
	ic_tag_wdata_o,
	ic_tag_rdata_i,
	ic_data_req_o,
	ic_data_write_o,
	ic_data_addr_o,
	ic_data_wdata_o,
	ic_data_rdata_i,
	ic_scr_key_valid_i,
	ic_scr_key_req_o,
	icache_enable_i,
	icache_inval_i,
	busy_o,
	ecc_error_o
);
	reg _sv2v_0;
	parameter [0:0] ICacheECC = 1'b0;
	parameter [0:0] ResetAll = 1'b0;
	localparam [31:0] ibex_pkg_BUS_SIZE = 32;
	parameter [31:0] BusSizeECC = ibex_pkg_BUS_SIZE;
	localparam [31:0] ibex_pkg_ADDR_W = 32;
	localparam [31:0] ibex_pkg_IC_LINE_SIZE = 64;
	localparam [31:0] ibex_pkg_IC_LINE_BYTES = 8;
	localparam [31:0] ibex_pkg_IC_NUM_WAYS = 2;
	localparam [31:0] ibex_pkg_IC_SIZE_BYTES = 4096;
	localparam [31:0] ibex_pkg_IC_NUM_LINES = (ibex_pkg_IC_SIZE_BYTES / ibex_pkg_IC_NUM_WAYS) / ibex_pkg_IC_LINE_BYTES;
	localparam [31:0] ibex_pkg_IC_INDEX_W = $clog2(ibex_pkg_IC_NUM_LINES);
	localparam [31:0] ibex_pkg_IC_LINE_W = 3;
	localparam [31:0] ibex_pkg_IC_TAG_SIZE = ((ibex_pkg_ADDR_W - ibex_pkg_IC_INDEX_W) - ibex_pkg_IC_LINE_W) + 1;
	parameter [31:0] TagSizeECC = ibex_pkg_IC_TAG_SIZE;
	parameter [31:0] LineSizeECC = ibex_pkg_IC_LINE_SIZE;
	parameter [0:0] BranchCache = 1'b0;
	parameter [0:0] TweakInfection = 1'b0;
	input wire clk_i;
	input wire rst_ni;
	input wire req_i;
	input wire branch_i;
	input wire [31:0] addr_i;
	input wire ready_i;
	output wire valid_o;
	output wire [31:0] rdata_o;
	output wire [31:0] addr_o;
	output wire err_o;
	output wire err_plus2_o;
	output wire instr_req_o;
	input wire instr_gnt_i;
	output wire [31:0] instr_addr_o;
	input wire [31:0] instr_rdata_i;
	input wire instr_err_i;
	input wire instr_rvalid_i;
	output wire [1:0] ic_tag_req_o;
	output wire ic_tag_write_o;
	output wire [ibex_pkg_IC_INDEX_W - 1:0] ic_tag_addr_o;
	output wire [TagSizeECC - 1:0] ic_tag_wdata_o;
	input wire [(ibex_pkg_IC_NUM_WAYS * TagSizeECC) - 1:0] ic_tag_rdata_i;
	output wire [1:0] ic_data_req_o;
	output wire ic_data_write_o;
	output wire [ibex_pkg_IC_INDEX_W - 1:0] ic_data_addr_o;
	output wire [LineSizeECC - 1:0] ic_data_wdata_o;
	input wire [(ibex_pkg_IC_NUM_WAYS * LineSizeECC) - 1:0] ic_data_rdata_i;
	input wire ic_scr_key_valid_i;
	output reg ic_scr_key_req_o;
	input wire icache_enable_i;
	input wire icache_inval_i;
	output wire busy_o;
	output wire ecc_error_o;
	localparam [31:0] NUM_FB = 4;
	localparam [31:0] FB_THRESHOLD = 2;
	wire [31:0] lookup_addr_aligned;
	wire [31:0] prefetch_addr_d;
	reg [31:0] prefetch_addr_q;
	wire prefetch_addr_en;
	wire lookup_throttle;
	wire lookup_req_ic0;
	wire [31:0] lookup_addr_ic0;
	wire [ibex_pkg_IC_INDEX_W - 1:0] lookup_index_ic0;
	wire fill_req_ic0;
	wire [ibex_pkg_IC_INDEX_W - 1:0] fill_index_ic0;
	wire [ibex_pkg_IC_TAG_SIZE - 1:0] fill_tag_ic0;
	wire [63:0] fill_wdata_ic0;
	wire lookup_grant_ic0;
	wire lookup_actual_ic0;
	wire fill_grant_ic0;
	wire tag_req_ic0;
	wire [ibex_pkg_IC_INDEX_W - 1:0] tag_index_ic0;
	wire [1:0] tag_banks_ic0;
	wire tag_write_ic0;
	wire [TagSizeECC - 1:0] tag_wdata_ic0;
	wire data_req_ic0;
	wire [ibex_pkg_IC_INDEX_W - 1:0] data_index_ic0;
	wire [1:0] data_banks_ic0;
	wire data_write_ic0;
	wire [LineSizeECC - 1:0] data_wdata_ic0;
	reg [LineSizeECC - 1:0] data_tweak_lw_ic0;
	reg [LineSizeECC - 1:0] data_tweak_lw_ic1;
	reg [TagSizeECC - 1:0] tag_tweak_lw_ic0;
	reg [TagSizeECC - 1:0] tag_tweak_lw_ic1;
	wire [TagSizeECC - 1:0] tag_rdata_ic1 [0:1];
	reg [LineSizeECC - 1:0] hit_data_ecc_ic1;
	wire [63:0] hit_data_ic1;
	reg lookup_valid_ic1;
	localparam [31:0] ibex_pkg_IC_INDEX_HI = (ibex_pkg_IC_INDEX_W + ibex_pkg_IC_LINE_W) - 1;
	reg [31:ibex_pkg_IC_INDEX_HI + 1] lookup_addr_ic1;
	wire [1:0] tag_match_ic1;
	wire [1:0] hit_way_ic1;
	wire tag_hit_ic1;
	wire [1:0] tag_invalid_ic1;
	wire [1:0] lowest_invalid_way_ic1;
	wire [1:0] round_robin_way_ic1;
	reg [1:0] round_robin_way_q;
	wire [1:0] sel_way_ic1;
	wire ecc_err_ic1;
	wire ecc_write_req;
	wire [1:0] ecc_write_ways;
	wire [ibex_pkg_IC_INDEX_W - 1:0] ecc_write_index;
	reg [1:0] fb_fill_level;
	wire fill_cache_new;
	wire fill_new_alloc;
	wire fill_spec_req;
	wire fill_spec_done;
	wire fill_spec_hold;
	wire [(NUM_FB * NUM_FB) - 1:0] fill_older_d;
	reg [(NUM_FB * NUM_FB) - 1:0] fill_older_q;
	wire [3:0] fill_alloc_sel;
	wire [3:0] fill_alloc;
	wire [3:0] fill_busy_d;
	reg [3:0] fill_busy_q;
	wire [3:0] fill_done;
	reg [3:0] fill_in_ic1;
	wire [3:0] fill_stale_d;
	reg [3:0] fill_stale_q;
	wire [3:0] fill_cache_d;
	reg [3:0] fill_cache_q;
	wire [3:0] fill_hit_ic1;
	wire [3:0] fill_hit_d;
	reg [3:0] fill_hit_q;
	localparam [31:0] ibex_pkg_BUS_BYTES = 4;
	localparam [31:0] ibex_pkg_IC_LINE_BEATS = ibex_pkg_IC_LINE_BYTES / ibex_pkg_BUS_BYTES;
	localparam [31:0] ibex_pkg_IC_LINE_BEATS_W = $clog2(ibex_pkg_IC_LINE_BEATS);
	wire [(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (NUM_FB * (ibex_pkg_IC_LINE_BEATS_W + 1)) - 1 : (NUM_FB * (1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W - 1)):(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W + 0)] fill_ext_cnt_d;
	reg [(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (NUM_FB * (ibex_pkg_IC_LINE_BEATS_W + 1)) - 1 : (NUM_FB * (1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W - 1)):(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W + 0)] fill_ext_cnt_q;
	wire [3:0] fill_ext_hold_d;
	reg [3:0] fill_ext_hold_q;
	wire [3:0] fill_ext_done_d;
	reg [3:0] fill_ext_done_q;
	wire [(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (NUM_FB * (ibex_pkg_IC_LINE_BEATS_W + 1)) - 1 : (NUM_FB * (1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W - 1)):(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W + 0)] fill_rvd_cnt_d;
	reg [(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (NUM_FB * (ibex_pkg_IC_LINE_BEATS_W + 1)) - 1 : (NUM_FB * (1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W - 1)):(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W + 0)] fill_rvd_cnt_q;
	wire [3:0] fill_rvd_done;
	wire [3:0] fill_ram_done_d;
	reg [3:0] fill_ram_done_q;
	wire [3:0] fill_out_grant;
	wire [(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (NUM_FB * (ibex_pkg_IC_LINE_BEATS_W + 1)) - 1 : (NUM_FB * (1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W - 1)):(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W + 0)] fill_out_cnt_d;
	reg [(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (NUM_FB * (ibex_pkg_IC_LINE_BEATS_W + 1)) - 1 : (NUM_FB * (1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W - 1)):(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W + 0)] fill_out_cnt_q;
	wire [3:0] fill_out_done;
	wire [3:0] fill_ext_req;
	wire [3:0] fill_rvd_exp;
	wire [3:0] fill_ram_req;
	wire [3:0] fill_out_req;
	wire [3:0] fill_data_sel;
	wire [3:0] fill_data_reg;
	wire [3:0] fill_data_hit;
	wire [3:0] fill_data_rvd;
	wire [(NUM_FB * ibex_pkg_IC_LINE_BEATS_W) - 1:0] fill_ext_off;
	wire [(NUM_FB * ibex_pkg_IC_LINE_BEATS_W) - 1:0] fill_rvd_off;
	wire [(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (NUM_FB * (ibex_pkg_IC_LINE_BEATS_W + 1)) - 1 : (NUM_FB * (1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W - 1)):(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W + 0)] fill_ext_beat;
	wire [(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (NUM_FB * (ibex_pkg_IC_LINE_BEATS_W + 1)) - 1 : (NUM_FB * (1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W - 1)):(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W + 0)] fill_rvd_beat;
	wire [3:0] fill_ext_arb;
	wire [3:0] fill_ram_arb;
	wire [3:0] fill_out_arb;
	wire [3:0] fill_rvd_arb;
	wire [3:0] fill_entry_en;
	wire [3:0] fill_addr_en;
	wire [3:0] fill_way_en;
	wire [(NUM_FB * ibex_pkg_IC_LINE_BEATS) - 1:0] fill_data_en;
	wire [(NUM_FB * ibex_pkg_IC_LINE_BEATS) - 1:0] fill_err_d;
	reg [(NUM_FB * ibex_pkg_IC_LINE_BEATS) - 1:0] fill_err_q;
	reg [31:0] fill_addr_q [0:3];
	reg [1:0] fill_way_q [0:3];
	wire [63:0] fill_data_d [0:3];
	reg [63:0] fill_data_q [0:3];
	localparam [31:0] ibex_pkg_BUS_W = 2;
	reg [31:ibex_pkg_BUS_W] fill_ext_req_addr;
	reg [31:0] fill_ram_req_addr;
	reg [1:0] fill_ram_req_way;
	reg [63:0] fill_ram_req_data;
	reg [63:0] fill_out_data;
	reg [ibex_pkg_IC_LINE_BEATS - 1:0] fill_out_err;
	wire instr_req;
	wire [31:ibex_pkg_BUS_W] instr_addr;
	wire skid_complete_instr;
	wire skid_ready;
	wire output_compressed;
	wire skid_valid_d;
	reg skid_valid_q;
	wire skid_en;
	wire [15:0] skid_data_d;
	reg [15:0] skid_data_q;
	reg skid_err_q;
	wire output_valid;
	wire addr_incr_two;
	wire output_addr_en;
	wire [31:1] output_addr_incr;
	wire [31:1] output_addr_d;
	reg [31:1] output_addr_q;
	reg [15:0] output_data_lo;
	reg [15:0] output_data_hi;
	wire data_valid;
	wire output_ready;
	wire [63:0] line_data;
	wire [ibex_pkg_IC_LINE_BEATS - 1:0] line_err;
	reg [31:0] line_data_muxed;
	reg line_err_muxed;
	wire [31:0] output_data;
	wire output_err;
	reg [1:0] inval_state_q;
	reg [1:0] inval_state_d;
	reg inval_write_req;
	reg inval_block_cache;
	reg [ibex_pkg_IC_INDEX_W - 1:0] inval_index_d;
	reg [ibex_pkg_IC_INDEX_W - 1:0] inval_index_q;
	reg inval_index_en;
	wire inval_active;
	assign lookup_addr_aligned = {lookup_addr_ic0[31:ibex_pkg_IC_LINE_W], {ibex_pkg_IC_LINE_W {1'b0}}};
	assign prefetch_addr_d = (lookup_grant_ic0 ? lookup_addr_aligned + {{(ibex_pkg_ADDR_W - ibex_pkg_IC_LINE_W) - 1 {1'b0}}, 1'b1, {ibex_pkg_IC_LINE_W {1'b0}}} : addr_i);
	assign prefetch_addr_en = branch_i | lookup_grant_ic0;
	generate
		if (ResetAll) begin : g_prefetch_addr_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					prefetch_addr_q <= 1'sb0;
				else if (prefetch_addr_en)
					prefetch_addr_q <= prefetch_addr_d;
		end
		else begin : g_prefetch_addr_nr
			always @(posedge clk_i)
				if (prefetch_addr_en)
					prefetch_addr_q <= prefetch_addr_d;
		end
	endgenerate
	assign lookup_throttle = fb_fill_level > FB_THRESHOLD[1:0];
	assign lookup_req_ic0 = ((req_i & ~&fill_busy_q) & (branch_i | ~lookup_throttle)) & ~ecc_write_req;
	assign lookup_addr_ic0 = (branch_i ? addr_i : prefetch_addr_q);
	assign lookup_index_ic0 = lookup_addr_ic0[ibex_pkg_IC_INDEX_HI:ibex_pkg_IC_LINE_W];
	assign fill_req_ic0 = |fill_ram_req;
	assign fill_index_ic0 = fill_ram_req_addr[ibex_pkg_IC_INDEX_HI:ibex_pkg_IC_LINE_W];
	assign fill_tag_ic0 = {~inval_write_req & ~ecc_write_req, fill_ram_req_addr[31:ibex_pkg_IC_INDEX_HI + 1]};
	assign fill_wdata_ic0 = fill_ram_req_data;
	assign lookup_grant_ic0 = lookup_req_ic0;
	assign fill_grant_ic0 = ((fill_req_ic0 & ~lookup_req_ic0) & ~inval_write_req) & ~ecc_write_req;
	assign lookup_actual_ic0 = (lookup_grant_ic0 & icache_enable_i) & ~inval_block_cache;
	assign tag_req_ic0 = ((lookup_req_ic0 | fill_req_ic0) | inval_write_req) | ecc_write_req;
	assign tag_index_ic0 = (inval_write_req ? inval_index_q : (ecc_write_req ? ecc_write_index : (fill_grant_ic0 ? fill_index_ic0 : lookup_index_ic0)));
	assign tag_banks_ic0 = (ecc_write_req ? ecc_write_ways : (fill_grant_ic0 ? fill_ram_req_way : {ibex_pkg_IC_NUM_WAYS {1'b1}}));
	assign tag_write_ic0 = (fill_grant_ic0 | inval_write_req) | ecc_write_req;
	assign data_req_ic0 = lookup_req_ic0 | fill_req_ic0;
	assign data_index_ic0 = tag_index_ic0;
	assign data_banks_ic0 = tag_banks_ic0;
	assign data_write_ic0 = tag_write_ic0;
	generate
		if (ICacheECC) begin : gen_ecc_wdata
			wire [21:0] tag_ecc_input_padded;
			wire [27:0] tag_ecc_output_padded;
			wire [22 - ibex_pkg_IC_TAG_SIZE:0] unused_tag_ecc_output;
			assign tag_ecc_input_padded = {{22 - ibex_pkg_IC_TAG_SIZE {1'b0}}, fill_tag_ic0};
			assign unused_tag_ecc_output = tag_ecc_output_padded[21:ibex_pkg_IC_TAG_SIZE - 1];
			prim_secded_inv_28_22_enc tag_ecc_enc(
				.data_i(tag_ecc_input_padded),
				.data_o(tag_ecc_output_padded)
			);
			assign tag_wdata_ic0 = {tag_ecc_output_padded[27:22], tag_ecc_output_padded[ibex_pkg_IC_TAG_SIZE - 1:0]};
			genvar _gv_bank_1;
			for (_gv_bank_1 = 0; _gv_bank_1 < ibex_pkg_IC_LINE_BEATS; _gv_bank_1 = _gv_bank_1 + 1) begin : gen_ecc_banks
				localparam bank = _gv_bank_1;
				prim_secded_inv_39_32_enc data_ecc_enc(
					.data_i(fill_wdata_ic0[bank * ibex_pkg_BUS_SIZE+:ibex_pkg_BUS_SIZE]),
					.data_o(data_wdata_ic0[bank * BusSizeECC+:BusSizeECC])
				);
			end
		end
		else begin : gen_noecc_wdata
			assign tag_wdata_ic0 = fill_tag_ic0;
			assign data_wdata_ic0 = fill_wdata_ic0;
		end
	endgenerate
	localparam [31:0] ibex_pkg_IC_DATA_ECC_SIZE = 7;
	localparam [31:0] ibex_pkg_IC_TAG_ECC_SIZE = 6;
	function automatic [LineSizeECC - 1:0] sv2v_cast_033B0;
		input reg [LineSizeECC - 1:0] inp;
		sv2v_cast_033B0 = inp;
	endfunction
	function automatic [TagSizeECC - 1:0] sv2v_cast_0CBAD;
		input reg [TagSizeECC - 1:0] inp;
		sv2v_cast_0CBAD = inp;
	endfunction
	generate
		if (TweakInfection) begin : gen_tweak_infection
			wire [31:0] data_address_ic0;
			wire [(ibex_pkg_ADDR_W - ibex_pkg_IC_LINE_W) - 1:0] data_tweak_ic0;
			assign data_address_ic0 = (inval_write_req ? {32 {1'sb0}} : (ecc_write_req ? {32 {1'sb0}} : (fill_grant_ic0 ? fill_ram_req_addr : lookup_addr_ic0)));
			assign data_tweak_ic0 = data_address_ic0[31:ibex_pkg_IC_LINE_W];
			wire unused_data_address_ic0;
			assign unused_data_address_ic0 = ^data_address_ic0[2:0];
			if (ICacheECC) begin : gen_ecc_tweak
				always @(*) begin
					if (_sv2v_0)
						;
					data_tweak_lw_ic0 = 1'sb0;
					begin : sv2v_autoblock_1
						reg signed [31:0] i;
						for (i = 0; i < ibex_pkg_IC_LINE_BEATS; i = i + 1)
							data_tweak_lw_ic0 = data_tweak_lw_ic0 | (sv2v_cast_033B0({data_tweak_ic0, {ibex_pkg_IC_LINE_W {1'b0}}}) << (i * (ibex_pkg_ADDR_W + ibex_pkg_IC_DATA_ECC_SIZE)));
					end
				end
			end
			else begin : gen_no_ecc_tweak
				always @(*) begin
					if (_sv2v_0)
						;
					data_tweak_lw_ic0 = 1'sb0;
					begin : sv2v_autoblock_2
						reg signed [31:0] i;
						for (i = 0; i < ibex_pkg_IC_LINE_BEATS; i = i + 1)
							data_tweak_lw_ic0 = data_tweak_lw_ic0 | (sv2v_cast_033B0({data_tweak_ic0, {ibex_pkg_IC_LINE_W {1'b0}}}) << (i * ibex_pkg_ADDR_W));
					end
				end
			end
			reg [(ibex_pkg_ADDR_W - ibex_pkg_IC_LINE_W) - 1:0] data_tweak_ic1;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					data_tweak_ic1 <= 1'sb0;
				else if (data_req_ic0)
					data_tweak_ic1 <= data_tweak_ic0;
			if (ICacheECC) begin : gen_ecc_tweak_ic1
				always @(*) begin
					if (_sv2v_0)
						;
					data_tweak_lw_ic1 = 1'sb0;
					begin : sv2v_autoblock_3
						reg signed [31:0] i;
						for (i = 0; i < ibex_pkg_IC_LINE_BEATS; i = i + 1)
							data_tweak_lw_ic1 = data_tweak_lw_ic1 | (sv2v_cast_033B0({data_tweak_ic1, {ibex_pkg_IC_LINE_W {1'b0}}}) << (i * (ibex_pkg_ADDR_W + ibex_pkg_IC_DATA_ECC_SIZE)));
					end
				end
			end
			else begin : gen_no_ecc_tweak_ic1
				always @(*) begin
					if (_sv2v_0)
						;
					data_tweak_lw_ic1 = 1'sb0;
					begin : sv2v_autoblock_4
						reg signed [31:0] i;
						for (i = 0; i < ibex_pkg_IC_LINE_BEATS; i = i + 1)
							data_tweak_lw_ic1 = data_tweak_lw_ic1 | (sv2v_cast_033B0({data_tweak_ic1, {ibex_pkg_IC_LINE_W {1'b0}}}) << (i * ibex_pkg_ADDR_W));
					end
				end
			end
			if (ICacheECC) begin : gen_ecc_tag_tweak
				always @(*) begin
					if (_sv2v_0)
						;
					tag_tweak_lw_ic0 = 1'sb0;
					begin : sv2v_autoblock_5
						reg signed [31:0] i;
						for (i = 0; i < ibex_pkg_IC_LINE_BEATS; i = i + 1)
							tag_tweak_lw_ic0 = tag_tweak_lw_ic0 | (sv2v_cast_0CBAD({tag_index_ic0}) << (i * (ibex_pkg_IC_INDEX_W + ibex_pkg_IC_TAG_ECC_SIZE)));
					end
				end
			end
			else begin : gen_no_ecc_tag_tweak
				always @(*) begin
					if (_sv2v_0)
						;
					tag_tweak_lw_ic0 = 1'sb0;
					begin : sv2v_autoblock_6
						reg signed [31:0] i;
						for (i = 0; i < ibex_pkg_IC_LINE_BEATS; i = i + 1)
							tag_tweak_lw_ic0 = tag_tweak_lw_ic0 | (sv2v_cast_0CBAD({tag_index_ic0}) << (i * ibex_pkg_IC_INDEX_W));
					end
				end
			end
			reg [ibex_pkg_IC_INDEX_W - 1:0] tag_index_ic1;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					tag_index_ic1 <= 1'sb0;
				else if (tag_req_ic0)
					tag_index_ic1 <= tag_index_ic0;
			if (ICacheECC) begin : gen_ecc_tag_tweak_ic1
				always @(*) begin
					if (_sv2v_0)
						;
					tag_tweak_lw_ic1 = 1'sb0;
					begin : sv2v_autoblock_7
						reg signed [31:0] i;
						for (i = 0; i < ibex_pkg_IC_LINE_BEATS; i = i + 1)
							tag_tweak_lw_ic1 = tag_tweak_lw_ic1 | (sv2v_cast_0CBAD({tag_index_ic1}) << (i * (ibex_pkg_IC_INDEX_W + ibex_pkg_IC_TAG_ECC_SIZE)));
					end
				end
			end
			else begin : gen_no_ecc_tag_tweak_ic1
				always @(*) begin
					if (_sv2v_0)
						;
					tag_tweak_lw_ic1 = 1'sb0;
					begin : sv2v_autoblock_8
						reg signed [31:0] i;
						for (i = 0; i < ibex_pkg_IC_LINE_BEATS; i = i + 1)
							tag_tweak_lw_ic1 = tag_tweak_lw_ic1 | (sv2v_cast_0CBAD({tag_index_ic1}) << (i * ibex_pkg_IC_INDEX_W));
					end
				end
			end
		end
		else begin : gen_no_tweak_infection
			wire [LineSizeECC:1] sv2v_tmp_96204;
			assign sv2v_tmp_96204 = 1'sb0;
			always @(*) data_tweak_lw_ic0 = sv2v_tmp_96204;
			wire [LineSizeECC:1] sv2v_tmp_B4405;
			assign sv2v_tmp_B4405 = 1'sb0;
			always @(*) data_tweak_lw_ic1 = sv2v_tmp_B4405;
			wire [TagSizeECC:1] sv2v_tmp_6DFE7;
			assign sv2v_tmp_6DFE7 = 1'sb0;
			always @(*) tag_tweak_lw_ic0 = sv2v_tmp_6DFE7;
			wire [TagSizeECC:1] sv2v_tmp_39166;
			assign sv2v_tmp_39166 = 1'sb0;
			always @(*) tag_tweak_lw_ic1 = sv2v_tmp_39166;
		end
	endgenerate
	assign ic_tag_req_o = {ibex_pkg_IC_NUM_WAYS {tag_req_ic0}} & tag_banks_ic0;
	assign ic_tag_write_o = tag_write_ic0;
	assign ic_tag_addr_o = tag_index_ic0;
	assign ic_tag_wdata_o = tag_wdata_ic0 ^ tag_tweak_lw_ic0;
	genvar _gv_way_1;
	generate
		for (_gv_way_1 = 0; _gv_way_1 < ibex_pkg_IC_NUM_WAYS; _gv_way_1 = _gv_way_1 + 1) begin : gen_tag_untweak
			localparam way = _gv_way_1;
			assign tag_rdata_ic1[way] = ic_tag_rdata_i[(1 - way) * TagSizeECC+:TagSizeECC] ^ tag_tweak_lw_ic1;
		end
	endgenerate
	assign ic_data_req_o = {ibex_pkg_IC_NUM_WAYS {data_req_ic0}} & data_banks_ic0;
	assign ic_data_write_o = data_write_ic0;
	assign ic_data_addr_o = data_index_ic0;
	assign ic_data_wdata_o = data_wdata_ic0 ^ data_tweak_lw_ic0;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			lookup_valid_ic1 <= 1'b0;
		else
			lookup_valid_ic1 <= lookup_actual_ic0;
	generate
		if (ResetAll) begin : g_lookup_addr_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					lookup_addr_ic1 <= 1'sb0;
					fill_in_ic1 <= 1'sb0;
				end
				else if (lookup_grant_ic0) begin
					lookup_addr_ic1 <= lookup_addr_ic0[31:ibex_pkg_IC_INDEX_HI + 1];
					fill_in_ic1 <= fill_alloc_sel;
				end
		end
		else begin : g_lookup_addr_nr
			always @(posedge clk_i)
				if (lookup_grant_ic0) begin
					lookup_addr_ic1 <= lookup_addr_ic0[31:ibex_pkg_IC_INDEX_HI + 1];
					fill_in_ic1 <= fill_alloc_sel;
				end
		end
	endgenerate
	genvar _gv_way_2;
	generate
		for (_gv_way_2 = 0; _gv_way_2 < ibex_pkg_IC_NUM_WAYS; _gv_way_2 = _gv_way_2 + 1) begin : gen_tag_match
			localparam way = _gv_way_2;
			assign tag_match_ic1[way] = tag_rdata_ic1[way][ibex_pkg_IC_TAG_SIZE - 1:0] == {1'b1, lookup_addr_ic1[31:ibex_pkg_IC_INDEX_HI + 1]};
			assign tag_invalid_ic1[way] = ~tag_rdata_ic1[way][ibex_pkg_IC_TAG_SIZE - 1];
		end
	endgenerate
	assign tag_hit_ic1 = |tag_match_ic1;
	assign hit_way_ic1[0] = tag_match_ic1[0];
	genvar _gv_way_3;
	generate
		for (_gv_way_3 = 1; _gv_way_3 < ibex_pkg_IC_NUM_WAYS; _gv_way_3 = _gv_way_3 + 1) begin : gen_hit_way
			localparam way = _gv_way_3;
			assign hit_way_ic1[way] = tag_match_ic1[way] & ~|tag_match_ic1[way - 1:0];
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		hit_data_ecc_ic1 = 'b0;
		begin : sv2v_autoblock_9
			reg signed [31:0] way;
			for (way = 0; way < ibex_pkg_IC_NUM_WAYS; way = way + 1)
				if (hit_way_ic1[way])
					hit_data_ecc_ic1 = hit_data_ecc_ic1 | (ic_data_rdata_i[(1 - way) * LineSizeECC+:LineSizeECC] ^ data_tweak_lw_ic1);
		end
	end
	assign lowest_invalid_way_ic1[0] = tag_invalid_ic1[0];
	assign round_robin_way_ic1[0] = round_robin_way_q[1];
	genvar _gv_way_4;
	generate
		for (_gv_way_4 = 1; _gv_way_4 < ibex_pkg_IC_NUM_WAYS; _gv_way_4 = _gv_way_4 + 1) begin : gen_lowest_way
			localparam way = _gv_way_4;
			assign lowest_invalid_way_ic1[way] = tag_invalid_ic1[way] & ~|tag_invalid_ic1[way - 1:0];
			assign round_robin_way_ic1[way] = round_robin_way_q[way - 1];
		end
	endgenerate
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			round_robin_way_q <= 2'b01;
		else if (lookup_valid_ic1)
			round_robin_way_q <= round_robin_way_ic1;
	assign sel_way_ic1 = (|tag_invalid_ic1 ? lowest_invalid_way_ic1 : round_robin_way_q);
	generate
		if (ICacheECC) begin : gen_data_ecc_checking
			wire [1:0] tag_err_ic1;
			wire [(ibex_pkg_IC_LINE_BEATS * 2) - 1:0] data_err_ic1;
			wire ecc_correction_write_d;
			reg ecc_correction_write_q;
			wire [1:0] ecc_correction_ways_d;
			reg [1:0] ecc_correction_ways_q;
			reg [ibex_pkg_IC_INDEX_W - 1:0] lookup_index_ic1;
			reg [ibex_pkg_IC_INDEX_W - 1:0] ecc_correction_index_q;
			genvar _gv_way_5;
			for (_gv_way_5 = 0; _gv_way_5 < ibex_pkg_IC_NUM_WAYS; _gv_way_5 = _gv_way_5 + 1) begin : gen_tag_ecc
				localparam way = _gv_way_5;
				wire [1:0] tag_err_bank_ic1;
				wire [27:0] tag_rdata_padded_ic1;
				assign tag_rdata_padded_ic1 = {tag_rdata_ic1[way][TagSizeECC - 1-:6], {22 - ibex_pkg_IC_TAG_SIZE {1'b0}}, tag_rdata_ic1[way][ibex_pkg_IC_TAG_SIZE - 1:0]};
				prim_secded_inv_28_22_dec data_ecc_dec(
					.data_i(tag_rdata_padded_ic1),
					.data_o(),
					.syndrome_o(),
					.err_o(tag_err_bank_ic1)
				);
				assign tag_err_ic1[way] = |tag_err_bank_ic1;
			end
			genvar _gv_bank_2;
			for (_gv_bank_2 = 0; _gv_bank_2 < ibex_pkg_IC_LINE_BEATS; _gv_bank_2 = _gv_bank_2 + 1) begin : gen_ecc_banks
				localparam bank = _gv_bank_2;
				prim_secded_inv_39_32_dec data_ecc_dec(
					.data_i(hit_data_ecc_ic1[bank * BusSizeECC+:BusSizeECC]),
					.data_o(),
					.syndrome_o(),
					.err_o(data_err_ic1[bank * 2+:2])
				);
				assign hit_data_ic1[bank * ibex_pkg_BUS_SIZE+:ibex_pkg_BUS_SIZE] = hit_data_ecc_ic1[bank * BusSizeECC+:ibex_pkg_BUS_SIZE];
			end
			assign ecc_err_ic1 = lookup_valid_ic1 & ((|data_err_ic1 & tag_hit_ic1) | (|tag_err_ic1));
			assign ecc_correction_ways_d = {ibex_pkg_IC_NUM_WAYS {|tag_err_ic1}} | (tag_match_ic1 & {ibex_pkg_IC_NUM_WAYS {|data_err_ic1}});
			assign ecc_correction_write_d = ecc_err_ic1;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					ecc_correction_write_q <= 1'b0;
				else
					ecc_correction_write_q <= ecc_correction_write_d;
			if (ResetAll) begin : g_lookup_ind_ra
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						lookup_index_ic1 <= 1'sb0;
					else if (lookup_grant_ic0)
						lookup_index_ic1 <= lookup_addr_ic0[ibex_pkg_IC_INDEX_HI-:ibex_pkg_IC_INDEX_W];
			end
			else begin : g_lookup_ind_nr
				always @(posedge clk_i)
					if (lookup_grant_ic0)
						lookup_index_ic1 <= lookup_addr_ic0[ibex_pkg_IC_INDEX_HI-:ibex_pkg_IC_INDEX_W];
			end
			if (ResetAll) begin : g_ecc_correction_ra
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni) begin
						ecc_correction_ways_q <= 1'sb0;
						ecc_correction_index_q <= 1'sb0;
					end
					else if (ecc_err_ic1) begin
						ecc_correction_ways_q <= ecc_correction_ways_d;
						ecc_correction_index_q <= lookup_index_ic1;
					end
			end
			else begin : g_ecc_correction_nr
				always @(posedge clk_i)
					if (ecc_err_ic1) begin
						ecc_correction_ways_q <= ecc_correction_ways_d;
						ecc_correction_index_q <= lookup_index_ic1;
					end
			end
			assign ecc_write_req = ecc_correction_write_q;
			assign ecc_write_ways = ecc_correction_ways_q;
			assign ecc_write_index = ecc_correction_index_q;
			assign ecc_error_o = ecc_err_ic1;
		end
		else begin : gen_no_data_ecc
			assign ecc_err_ic1 = 1'b0;
			assign ecc_write_req = 1'b0;
			assign ecc_write_ways = 1'sb0;
			assign ecc_write_index = 1'sb0;
			assign hit_data_ic1 = hit_data_ecc_ic1;
			assign ecc_error_o = 1'b0;
		end
		if (BranchCache) begin : gen_caching_logic
			localparam [31:0] CACHE_AHEAD = 2;
			localparam [31:0] CACHE_CNT_W = 2;
			wire cache_cnt_dec;
			wire [1:0] cache_cnt_d;
			reg [1:0] cache_cnt_q;
			assign cache_cnt_dec = lookup_grant_ic0 & |cache_cnt_q;
			assign cache_cnt_d = (branch_i ? CACHE_AHEAD[1:0] : cache_cnt_q - {1'b0, cache_cnt_dec});
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					cache_cnt_q <= 1'sb0;
				else
					cache_cnt_q <= cache_cnt_d;
			assign fill_cache_new = ((branch_i | (|cache_cnt_q)) & icache_enable_i) & ~inval_block_cache;
		end
		else begin : gen_cache_all
			assign fill_cache_new = icache_enable_i & ~inval_block_cache;
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		fb_fill_level = 1'sb0;
		begin : sv2v_autoblock_10
			reg signed [31:0] i;
			for (i = 0; i < NUM_FB; i = i + 1)
				if (fill_busy_q[i] & ~fill_stale_q[i])
					fb_fill_level = fb_fill_level + 2'b01;
		end
	end
	assign fill_new_alloc = lookup_grant_ic0;
	assign fill_spec_req = (~icache_enable_i | branch_i) & ~|fill_ext_req;
	assign fill_spec_done = fill_spec_req & instr_gnt_i;
	assign fill_spec_hold = fill_spec_req & ~instr_gnt_i;
	genvar _gv_fb_1;
	generate
		for (_gv_fb_1 = 0; _gv_fb_1 < NUM_FB; _gv_fb_1 = _gv_fb_1 + 1) begin : gen_fbs
			localparam fb = _gv_fb_1;
			if (fb == 0) begin : gen_fb_zero
				assign fill_alloc_sel[fb] = ~fill_busy_q[fb];
			end
			else begin : gen_fb_rest
				assign fill_alloc_sel[fb] = ~fill_busy_q[fb] & (&fill_busy_q[fb - 1:0]);
			end
			assign fill_alloc[fb] = fill_alloc_sel[fb] & fill_new_alloc;
			assign fill_busy_d[fb] = fill_alloc[fb] | (fill_busy_q[fb] & ~fill_done[fb]);
			assign fill_older_d[fb * NUM_FB+:NUM_FB] = (fill_alloc[fb] ? fill_busy_q : fill_older_q[fb * NUM_FB+:NUM_FB]) & ~fill_done;
			assign fill_done[fb] = ((((fill_ram_done_q[fb] | fill_hit_q[fb]) | ~fill_cache_q[fb]) | (|fill_err_q[fb * ibex_pkg_IC_LINE_BEATS+:ibex_pkg_IC_LINE_BEATS])) & ((fill_out_done[fb] | fill_stale_q[fb]) | branch_i)) & fill_rvd_done[fb];
			assign fill_stale_d[fb] = fill_busy_q[fb] & (branch_i | fill_stale_q[fb]);
			assign fill_cache_d[fb] = (fill_alloc[fb] & fill_cache_new) | (((fill_cache_q[fb] & fill_busy_q[fb]) & icache_enable_i) & ~icache_inval_i);
			assign fill_hit_ic1[fb] = ((lookup_valid_ic1 & fill_in_ic1[fb]) & tag_hit_ic1) & ~ecc_err_ic1;
			assign fill_hit_d[fb] = fill_hit_ic1[fb] | (fill_hit_q[fb] & fill_busy_q[fb]);
			assign fill_ext_req[fb] = fill_busy_q[fb] & ~fill_ext_done_d[fb];
			assign fill_ext_cnt_d[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] = (fill_alloc[fb] ? {{ibex_pkg_IC_LINE_BEATS_W {1'b0}}, fill_spec_done} : fill_ext_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] + {{ibex_pkg_IC_LINE_BEATS_W {1'b0}}, fill_ext_arb[fb] & instr_gnt_i});
			assign fill_ext_hold_d[fb] = (fill_alloc[fb] & fill_spec_hold) | (fill_ext_arb[fb] & ~instr_gnt_i);
			assign fill_ext_done_d[fb] = ((((fill_ext_cnt_q[(fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : ibex_pkg_IC_LINE_BEATS_W - ibex_pkg_IC_LINE_BEATS_W)] | fill_hit_ic1[fb]) | fill_hit_q[fb]) | (~fill_cache_q[fb] & ((branch_i | fill_stale_q[fb]) | fill_ext_beat[(fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : ibex_pkg_IC_LINE_BEATS_W - ibex_pkg_IC_LINE_BEATS_W)]))) & ~fill_ext_hold_q[fb]) & fill_busy_q[fb];
			assign fill_rvd_exp[fb] = fill_busy_q[fb] & ~fill_rvd_done[fb];
			assign fill_rvd_cnt_d[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] = (fill_alloc[fb] ? {(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W) * 1 {1'sb0}} : fill_rvd_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] + {{ibex_pkg_IC_LINE_BEATS_W {1'b0}}, fill_rvd_arb[fb]});
			assign fill_rvd_done[fb] = (fill_ext_done_q[fb] & ~fill_ext_hold_q[fb]) & (fill_rvd_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] == fill_ext_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)]);
			assign fill_out_req[fb] = ((fill_busy_q[fb] & ~fill_stale_q[fb]) & ~fill_out_done[fb]) & (((fill_hit_ic1[fb] | fill_hit_q[fb]) | (fill_rvd_beat[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] > fill_out_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)])) | fill_rvd_arb[fb]);
			assign fill_out_grant[fb] = fill_out_arb[fb] & output_ready;
			assign fill_out_cnt_d[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] = (fill_alloc[fb] ? {1'b0, lookup_addr_ic0[2:ibex_pkg_BUS_W]} : fill_out_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] + {{ibex_pkg_IC_LINE_BEATS_W {1'b0}}, fill_out_grant[fb]});
			assign fill_out_done[fb] = fill_out_cnt_q[(fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : ibex_pkg_IC_LINE_BEATS_W - ibex_pkg_IC_LINE_BEATS_W)];
			assign fill_ram_req[fb] = ((((fill_busy_q[fb] & fill_rvd_cnt_q[(fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : ibex_pkg_IC_LINE_BEATS_W - ibex_pkg_IC_LINE_BEATS_W)]) & ~fill_hit_q[fb]) & fill_cache_q[fb]) & ~|fill_err_q[fb * ibex_pkg_IC_LINE_BEATS+:ibex_pkg_IC_LINE_BEATS]) & ~fill_ram_done_q[fb];
			assign fill_ram_done_d[fb] = fill_ram_arb[fb] | (fill_ram_done_q[fb] & fill_busy_q[fb]);
			assign fill_ext_beat[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] = {1'b0, fill_addr_q[fb][2:ibex_pkg_BUS_W]} + fill_ext_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : (ibex_pkg_IC_LINE_BEATS_W + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1) : ibex_pkg_IC_LINE_BEATS_W - (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : (ibex_pkg_IC_LINE_BEATS_W + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1)) : (((fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : (ibex_pkg_IC_LINE_BEATS_W + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1) : ibex_pkg_IC_LINE_BEATS_W - (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : (ibex_pkg_IC_LINE_BEATS_W + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1))) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1)-:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)];
			assign fill_ext_off[fb * ibex_pkg_IC_LINE_BEATS_W+:ibex_pkg_IC_LINE_BEATS_W] = fill_ext_beat[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W - 1 : ibex_pkg_IC_LINE_BEATS_W - (ibex_pkg_IC_LINE_BEATS_W - 1)) : (((fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W - 1 : ibex_pkg_IC_LINE_BEATS_W - (ibex_pkg_IC_LINE_BEATS_W - 1))) + ibex_pkg_IC_LINE_BEATS_W) - 1)-:ibex_pkg_IC_LINE_BEATS_W];
			assign fill_rvd_beat[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] = {1'b0, fill_addr_q[fb][2:ibex_pkg_BUS_W]} + fill_rvd_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : (ibex_pkg_IC_LINE_BEATS_W + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1) : ibex_pkg_IC_LINE_BEATS_W - (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : (ibex_pkg_IC_LINE_BEATS_W + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1)) : (((fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : (ibex_pkg_IC_LINE_BEATS_W + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1) : ibex_pkg_IC_LINE_BEATS_W - (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W : (ibex_pkg_IC_LINE_BEATS_W + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1))) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) - 1)-:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)];
			assign fill_rvd_off[fb * ibex_pkg_IC_LINE_BEATS_W+:ibex_pkg_IC_LINE_BEATS_W] = fill_rvd_beat[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W - 1 : ibex_pkg_IC_LINE_BEATS_W - (ibex_pkg_IC_LINE_BEATS_W - 1)) : (((fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)) + (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W - 1 : ibex_pkg_IC_LINE_BEATS_W - (ibex_pkg_IC_LINE_BEATS_W - 1))) + ibex_pkg_IC_LINE_BEATS_W) - 1)-:ibex_pkg_IC_LINE_BEATS_W];
			assign fill_ext_arb[fb] = fill_ext_req[fb] & ~|(fill_ext_req & fill_older_q[fb * NUM_FB+:NUM_FB]);
			assign fill_ram_arb[fb] = (fill_ram_req[fb] & fill_grant_ic0) & ~|(fill_ram_req & fill_older_q[fb * NUM_FB+:NUM_FB]);
			assign fill_data_sel[fb] = ~|(((fill_busy_q & ~fill_out_done) & ~fill_stale_q) & fill_older_q[fb * NUM_FB+:NUM_FB]);
			assign fill_out_arb[fb] = fill_out_req[fb] & fill_data_sel[fb];
			assign fill_rvd_arb[fb] = (instr_rvalid_i & fill_rvd_exp[fb]) & ~|(fill_rvd_exp & fill_older_q[fb * NUM_FB+:NUM_FB]);
			assign fill_data_reg[fb] = (((fill_busy_q[fb] & ~fill_stale_q[fb]) & ~fill_out_done[fb]) & fill_data_sel[fb]) & (((fill_rvd_beat[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] > fill_out_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)]) | fill_hit_q[fb]) | (|fill_err_q[fb * ibex_pkg_IC_LINE_BEATS+:ibex_pkg_IC_LINE_BEATS]));
			assign fill_data_hit[fb] = (fill_busy_q[fb] & fill_hit_ic1[fb]) & fill_data_sel[fb];
			assign fill_data_rvd[fb] = ((((((fill_busy_q[fb] & fill_rvd_arb[fb]) & ~fill_hit_q[fb]) & ~fill_hit_ic1[fb]) & ~fill_stale_q[fb]) & ~fill_out_done[fb]) & (fill_rvd_beat[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] == fill_out_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)])) & fill_data_sel[fb];
			assign fill_entry_en[fb] = fill_alloc[fb] | fill_busy_q[fb];
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					fill_busy_q[fb] <= 1'b0;
					fill_older_q[fb * NUM_FB+:NUM_FB] <= 1'sb0;
					fill_stale_q[fb] <= 1'b0;
					fill_cache_q[fb] <= 1'b0;
					fill_hit_q[fb] <= 1'b0;
					fill_ext_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] <= 1'sb0;
					fill_ext_hold_q[fb] <= 1'b0;
					fill_ext_done_q[fb] <= 1'b0;
					fill_rvd_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] <= 1'sb0;
					fill_ram_done_q[fb] <= 1'b0;
					fill_out_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] <= 1'sb0;
				end
				else if (fill_entry_en[fb]) begin
					fill_busy_q[fb] <= fill_busy_d[fb];
					fill_older_q[fb * NUM_FB+:NUM_FB] <= fill_older_d[fb * NUM_FB+:NUM_FB];
					fill_stale_q[fb] <= fill_stale_d[fb];
					fill_cache_q[fb] <= fill_cache_d[fb];
					fill_hit_q[fb] <= fill_hit_d[fb];
					fill_ext_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] <= fill_ext_cnt_d[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)];
					fill_ext_hold_q[fb] <= fill_ext_hold_d[fb];
					fill_ext_done_q[fb] <= fill_ext_done_d[fb];
					fill_rvd_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] <= fill_rvd_cnt_d[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)];
					fill_ram_done_q[fb] <= fill_ram_done_d[fb];
					fill_out_cnt_q[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)] <= fill_out_cnt_d[(ibex_pkg_IC_LINE_BEATS_W >= 0 ? 0 : ibex_pkg_IC_LINE_BEATS_W) + (fb * (ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W))+:(ibex_pkg_IC_LINE_BEATS_W >= 0 ? ibex_pkg_IC_LINE_BEATS_W + 1 : 1 - ibex_pkg_IC_LINE_BEATS_W)];
				end
			assign fill_addr_en[fb] = fill_alloc[fb];
			assign fill_way_en[fb] = lookup_valid_ic1 & fill_in_ic1[fb];
			if (ResetAll) begin : g_fill_addr_ra
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						fill_addr_q[fb] <= 1'sb0;
					else if (fill_addr_en[fb])
						fill_addr_q[fb] <= lookup_addr_ic0;
			end
			else begin : g_fill_addr_nr
				always @(posedge clk_i)
					if (fill_addr_en[fb])
						fill_addr_q[fb] <= lookup_addr_ic0;
			end
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					fill_way_q[fb] <= 1'sb0;
				else if (fill_way_en[fb])
					fill_way_q[fb] <= sel_way_ic1;
			assign fill_data_d[fb] = (fill_hit_ic1[fb] ? hit_data_ic1 : {ibex_pkg_IC_LINE_BEATS {instr_rdata_i}});
			genvar _gv_b_1;
			for (_gv_b_1 = 0; _gv_b_1 < ibex_pkg_IC_LINE_BEATS; _gv_b_1 = _gv_b_1 + 1) begin : gen_data_buf
				localparam b = _gv_b_1;
				assign fill_err_d[(fb * ibex_pkg_IC_LINE_BEATS) + b] = ((fill_rvd_arb[fb] & instr_err_i) & (fill_rvd_off[fb * ibex_pkg_IC_LINE_BEATS_W+:ibex_pkg_IC_LINE_BEATS_W] == b[ibex_pkg_IC_LINE_BEATS_W - 1:0])) | (fill_busy_q[fb] & fill_err_q[(fb * ibex_pkg_IC_LINE_BEATS) + b]);
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						fill_err_q[(fb * ibex_pkg_IC_LINE_BEATS) + b] <= 1'sb0;
					else if (fill_entry_en[fb])
						fill_err_q[(fb * ibex_pkg_IC_LINE_BEATS) + b] <= fill_err_d[(fb * ibex_pkg_IC_LINE_BEATS) + b];
				assign fill_data_en[(fb * ibex_pkg_IC_LINE_BEATS) + b] = fill_hit_ic1[fb] | ((fill_rvd_arb[fb] & ~fill_hit_q[fb]) & (fill_rvd_off[fb * ibex_pkg_IC_LINE_BEATS_W+:ibex_pkg_IC_LINE_BEATS_W] == b[ibex_pkg_IC_LINE_BEATS_W - 1:0]));
				if (ResetAll) begin : g_fill_data_ra
					always @(posedge clk_i or negedge rst_ni)
						if (!rst_ni)
							fill_data_q[fb][b * ibex_pkg_BUS_SIZE+:ibex_pkg_BUS_SIZE] <= 1'sb0;
						else if (fill_data_en[(fb * ibex_pkg_IC_LINE_BEATS) + b])
							fill_data_q[fb][b * ibex_pkg_BUS_SIZE+:ibex_pkg_BUS_SIZE] <= fill_data_d[fb][b * ibex_pkg_BUS_SIZE+:ibex_pkg_BUS_SIZE];
				end
				else begin : g_fill_data_nr
					always @(posedge clk_i)
						if (fill_data_en[(fb * ibex_pkg_IC_LINE_BEATS) + b])
							fill_data_q[fb][b * ibex_pkg_BUS_SIZE+:ibex_pkg_BUS_SIZE] <= fill_data_d[fb][b * ibex_pkg_BUS_SIZE+:ibex_pkg_BUS_SIZE];
				end
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		fill_ext_req_addr = 1'sb0;
		begin : sv2v_autoblock_11
			reg signed [31:0] i;
			for (i = 0; i < NUM_FB; i = i + 1)
				if (fill_ext_arb[i])
					fill_ext_req_addr = fill_ext_req_addr | {fill_addr_q[i][31:ibex_pkg_IC_LINE_W], fill_ext_off[i * ibex_pkg_IC_LINE_BEATS_W+:ibex_pkg_IC_LINE_BEATS_W]};
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		fill_ram_req_addr = 1'sb0;
		fill_ram_req_way = 1'sb0;
		fill_ram_req_data = 1'sb0;
		begin : sv2v_autoblock_12
			reg signed [31:0] i;
			for (i = 0; i < NUM_FB; i = i + 1)
				if (fill_ram_arb[i]) begin
					fill_ram_req_addr = fill_ram_req_addr | fill_addr_q[i];
					fill_ram_req_way = fill_ram_req_way | fill_way_q[i];
					fill_ram_req_data = fill_ram_req_data | fill_data_q[i];
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		fill_out_data = 1'sb0;
		fill_out_err = 1'sb0;
		begin : sv2v_autoblock_13
			reg signed [31:0] i;
			for (i = 0; i < NUM_FB; i = i + 1)
				if (fill_data_reg[i]) begin
					fill_out_data = fill_out_data | fill_data_q[i];
					fill_out_err = fill_out_err | (fill_err_q[i * ibex_pkg_IC_LINE_BEATS+:ibex_pkg_IC_LINE_BEATS] & ~{ibex_pkg_IC_LINE_BEATS {fill_hit_q[i]}});
				end
		end
	end
	assign instr_req = ((~icache_enable_i | branch_i) & lookup_grant_ic0) | (|fill_ext_req);
	assign instr_addr = (|fill_ext_req ? fill_ext_req_addr : lookup_addr_ic0[31:ibex_pkg_BUS_W]);
	assign instr_req_o = instr_req;
	assign instr_addr_o = {instr_addr[31:ibex_pkg_BUS_W], {ibex_pkg_BUS_W {1'b0}}};
	assign line_data = (|fill_data_hit ? hit_data_ic1 : fill_out_data);
	assign line_err = (|fill_data_hit ? {ibex_pkg_IC_LINE_BEATS {1'b0}} : fill_out_err);
	always @(*) begin
		if (_sv2v_0)
			;
		line_data_muxed = 1'sb0;
		line_err_muxed = 1'b0;
		begin : sv2v_autoblock_14
			reg [31:0] i;
			for (i = 0; i < ibex_pkg_IC_LINE_BEATS; i = i + 1)
				if ((output_addr_q[2:ibex_pkg_BUS_W] + {{ibex_pkg_IC_LINE_BEATS_W - 1 {1'b0}}, skid_valid_q}) == i[ibex_pkg_IC_LINE_BEATS_W - 1:0]) begin
					line_data_muxed = line_data_muxed | line_data[i * 32+:32];
					line_err_muxed = line_err_muxed | line_err[i];
				end
		end
	end
	assign output_data = (|fill_data_rvd ? instr_rdata_i : line_data_muxed);
	assign output_err = (|fill_data_rvd ? instr_err_i : line_err_muxed);
	assign data_valid = |fill_out_arb;
	assign skid_data_d = output_data[31:16];
	assign skid_en = data_valid & (ready_i | skid_ready);
	generate
		if (ResetAll) begin : g_skid_data_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					skid_data_q <= 1'sb0;
					skid_err_q <= 1'sb0;
				end
				else if (skid_en) begin
					skid_data_q <= skid_data_d;
					skid_err_q <= output_err;
				end
		end
		else begin : g_skid_data_nr
			always @(posedge clk_i)
				if (skid_en) begin
					skid_data_q <= skid_data_d;
					skid_err_q <= output_err;
				end
		end
	endgenerate
	assign skid_complete_instr = skid_valid_q & ((skid_data_q[1:0] != 2'b11) | skid_err_q);
	assign skid_ready = (output_addr_q[1] & ~skid_valid_q) & (~output_compressed | output_err);
	assign output_ready = (ready_i | skid_ready) & ~skid_complete_instr;
	assign output_compressed = rdata_o[1:0] != 2'b11;
	assign skid_valid_d = (branch_i ? 1'b0 : (skid_valid_q ? ~(ready_i & ((skid_data_q[1:0] != 2'b11) | skid_err_q)) : data_valid & ((output_addr_q[1] & (~output_compressed | output_err)) | (((~output_addr_q[1] & output_compressed) & ~output_err) & ready_i))));
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			skid_valid_q <= 1'b0;
		else
			skid_valid_q <= skid_valid_d;
	assign output_valid = skid_complete_instr | (data_valid & (((~output_addr_q[1] | skid_valid_q) | output_err) | (output_data[17:16] != 2'b11)));
	assign output_addr_en = branch_i | (ready_i & valid_o);
	assign addr_incr_two = output_compressed & ~err_o;
	assign output_addr_incr = output_addr_q[31:1] + {29'd0, ~addr_incr_two, addr_incr_two};
	assign output_addr_d = (branch_i ? addr_i[31:1] : output_addr_incr);
	generate
		if (ResetAll) begin : g_output_addr_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					output_addr_q <= 1'sb0;
				else if (output_addr_en)
					output_addr_q <= output_addr_d;
		end
		else begin : g_output_addr_nr
			always @(posedge clk_i)
				if (output_addr_en)
					output_addr_q <= output_addr_d;
		end
	endgenerate
	localparam [31:0] ibex_pkg_IC_OUTPUT_BEATS = 2;
	always @(*) begin
		if (_sv2v_0)
			;
		output_data_lo = 1'sb0;
		begin : sv2v_autoblock_15
			reg [31:0] i;
			for (i = 0; i < ibex_pkg_IC_OUTPUT_BEATS; i = i + 1)
				if (output_addr_q[1:1] == i[0:0])
					output_data_lo = output_data_lo | output_data[i * 16+:16];
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		output_data_hi = 1'sb0;
		begin : sv2v_autoblock_16
			reg [31:0] i;
			for (i = 0; i < 1; i = i + 1)
				if (output_addr_q[1:1] == i[0:0])
					output_data_hi = output_data_hi | output_data[(i + 1) * 16+:16];
		end
		if (&output_addr_q[1:1])
			output_data_hi = output_data_hi | output_data[15:0];
	end
	assign valid_o = output_valid;
	assign rdata_o = {output_data_hi, (skid_valid_q ? skid_data_q : output_data_lo)};
	assign addr_o = {output_addr_q, 1'b0};
	assign err_o = (skid_valid_q & skid_err_q) | (~skid_complete_instr & output_err);
	assign err_plus2_o = skid_valid_q & ~skid_err_q;
	always @(*) begin
		if (_sv2v_0)
			;
		inval_state_d = inval_state_q;
		inval_index_d = inval_index_q;
		inval_index_en = 1'b0;
		inval_write_req = 1'b0;
		ic_scr_key_req_o = 1'b0;
		inval_block_cache = 1'b1;
		(* full_case, parallel_case *)
		case (inval_state_q)
			2'd0: begin
				inval_state_d = 2'd1;
				if (~ic_scr_key_valid_i)
					ic_scr_key_req_o = 1'b1;
			end
			2'd1:
				if (ic_scr_key_valid_i) begin
					inval_state_d = 2'd2;
					inval_index_d = 1'sb0;
					inval_index_en = 1'b1;
				end
			2'd2: begin
				inval_write_req = 1'b1;
				inval_index_d = inval_index_q + {{ibex_pkg_IC_INDEX_W - 1 {1'b0}}, 1'b1};
				inval_index_en = 1'b1;
				if (icache_inval_i) begin
					ic_scr_key_req_o = 1'b1;
					inval_state_d = 2'd1;
				end
				else if (&inval_index_q)
					inval_state_d = 2'd3;
			end
			2'd3:
				if (icache_inval_i) begin
					ic_scr_key_req_o = 1'b1;
					inval_state_d = 2'd1;
				end
				else
					inval_block_cache = 1'b0;
			default:
				;
		endcase
	end
	assign inval_active = inval_state_q != 2'd3;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			inval_state_q <= 2'd0;
		else
			inval_state_q <= inval_state_d;
	generate
		if (ResetAll) begin : g_inval_index_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					inval_index_q <= 1'sb0;
				else if (inval_index_en)
					inval_index_q <= inval_index_d;
		end
		else begin : g_inval_index_nr
			always @(posedge clk_i)
				if (inval_index_en)
					inval_index_q <= inval_index_d;
		end
	endgenerate
	assign busy_o = inval_active | (|(fill_busy_q & ~fill_rvd_done));
	initial _sv2v_0 = 0;
endmodule
module prim_subst_perm (
	data_i,
	key_i,
	data_o
);
	reg _sv2v_0;
	parameter signed [31:0] DataWidth = 64;
	parameter signed [31:0] NumRounds = 31;
	parameter [0:0] Decrypt = 0;
	input [DataWidth - 1:0] data_i;
	input [DataWidth - 1:0] key_i;
	output wire [DataWidth - 1:0] data_o;
	reg [(NumRounds >= 0 ? ((NumRounds + 1) * DataWidth) - 1 : ((1 - NumRounds) * DataWidth) + ((NumRounds * DataWidth) - 1)):(NumRounds >= 0 ? 0 : NumRounds * DataWidth)] data_state;
	wire [DataWidth * 1:1] sv2v_tmp_BB140;
	assign sv2v_tmp_BB140 = data_i;
	always @(*) data_state[(NumRounds >= 0 ? 0 : NumRounds) * DataWidth+:DataWidth] = sv2v_tmp_BB140;
	genvar _gv_r_1;
	localparam [63:0] prim_cipher_pkg_PRESENT_SBOX4 = 64'h21748fe3da09b65c;
	localparam [63:0] prim_cipher_pkg_PRESENT_SBOX4_INV = 64'ha970364bd21c8fe5;
	generate
		for (_gv_r_1 = 0; _gv_r_1 < NumRounds; _gv_r_1 = _gv_r_1 + 1) begin : gen_round
			localparam r = _gv_r_1;
			reg [DataWidth - 1:0] data_state_sbox;
			reg [DataWidth - 1:0] data_state_flipped;
			if (Decrypt) begin : gen_dec
				always @(*) begin : p_dec
					if (_sv2v_0)
						;
					data_state_sbox = data_state[(NumRounds >= 0 ? r : NumRounds - r) * DataWidth+:DataWidth] ^ key_i;
					data_state_flipped = data_state_sbox;
					begin : sv2v_autoblock_1
						reg signed [31:0] k;
						for (k = 0; k < (DataWidth / 2); k = k + 1)
							begin
								data_state_flipped[k * 2] = data_state_sbox[k];
								data_state_flipped[(k * 2) + 1] = data_state_sbox[k + (DataWidth / 2)];
							end
					end
					begin : sv2v_autoblock_2
						reg signed [31:0] k;
						for (k = 0; k < DataWidth; k = k + 1)
							data_state_sbox[(DataWidth - 1) - k] = data_state_flipped[k];
					end
					begin : sv2v_autoblock_3
						reg signed [31:0] k;
						for (k = 0; k < (DataWidth / 4); k = k + 1)
							data_state_sbox[k * 4+:4] = prim_cipher_pkg_PRESENT_SBOX4_INV[data_state_sbox[k * 4+:4] * 4+:4];
					end
					data_state[(NumRounds >= 0 ? r + 1 : NumRounds - (r + 1)) * DataWidth+:DataWidth] = data_state_sbox;
				end
			end
			else begin : gen_enc
				always @(*) begin : p_enc
					if (_sv2v_0)
						;
					data_state_sbox = data_state[(NumRounds >= 0 ? r : NumRounds - r) * DataWidth+:DataWidth] ^ key_i;
					begin : sv2v_autoblock_4
						reg signed [31:0] k;
						for (k = 0; k < (DataWidth / 4); k = k + 1)
							data_state_sbox[k * 4+:4] = prim_cipher_pkg_PRESENT_SBOX4[data_state_sbox[k * 4+:4] * 4+:4];
					end
					begin : sv2v_autoblock_5
						reg signed [31:0] k;
						for (k = 0; k < DataWidth; k = k + 1)
							data_state_flipped[(DataWidth - 1) - k] = data_state_sbox[k];
					end
					data_state_sbox = data_state_flipped;
					begin : sv2v_autoblock_6
						reg signed [31:0] k;
						for (k = 0; k < (DataWidth / 2); k = k + 1)
							begin
								data_state_sbox[k] = data_state_flipped[k * 2];
								data_state_sbox[k + (DataWidth / 2)] = data_state_flipped[(k * 2) + 1];
							end
					end
					data_state[(NumRounds >= 0 ? r + 1 : NumRounds - (r + 1)) * DataWidth+:DataWidth] = data_state_sbox;
				end
			end
		end
	endgenerate
	assign data_o = data_state[(NumRounds >= 0 ? NumRounds : NumRounds - NumRounds) * DataWidth+:DataWidth] ^ key_i;
	initial _sv2v_0 = 0;
endmodule
module prim_prince (
	clk_i,
	rst_ni,
	valid_i,
	data_i,
	key_i,
	dec_i,
	valid_o,
	data_o
);
	reg _sv2v_0;
	parameter signed [31:0] DataWidth = 64;
	parameter signed [31:0] KeyWidth = 128;
	parameter signed [31:0] NumRoundsHalf = 5;
	parameter [0:0] UseOldKeySched = 1'b0;
	parameter [0:0] HalfwayDataReg = 1'b0;
	parameter [0:0] HalfwayKeyReg = 1'b0;
	input clk_i;
	input rst_ni;
	input valid_i;
	input [DataWidth - 1:0] data_i;
	input [KeyWidth - 1:0] key_i;
	input dec_i;
	output wire valid_o;
	output reg [DataWidth - 1:0] data_o;
	reg [DataWidth - 1:0] k0;
	reg [DataWidth - 1:0] k0_prime_d;
	reg [DataWidth - 1:0] k1_d;
	reg [DataWidth - 1:0] k0_new_d;
	reg [DataWidth - 1:0] k0_prime_q;
	reg [DataWidth - 1:0] k1_q;
	reg [DataWidth - 1:0] k0_new_q;
	localparam [63:0] prim_cipher_pkg_PRINCE_ALPHA_CONST = 64'hc0ac29b7c97c50dd;
	always @(*) begin : p_key_expansion
		if (_sv2v_0)
			;
		k0 = key_i[(2 * DataWidth) - 1:DataWidth];
		k0_prime_d = {k0[0], k0[DataWidth - 1:2], k0[DataWidth - 1] ^ k0[1]};
		k1_d = key_i[DataWidth - 1:0];
		if (dec_i) begin
			k0 = k0_prime_d;
			k0_prime_d = key_i[(2 * DataWidth) - 1:DataWidth];
			k1_d = k1_d ^ prim_cipher_pkg_PRINCE_ALPHA_CONST[DataWidth - 1:0];
		end
	end
	generate
		if (UseOldKeySched) begin : gen_legacy_keyschedule
			wire [DataWidth:1] sv2v_tmp_003C5;
			assign sv2v_tmp_003C5 = k1_d;
			always @(*) k0_new_d = sv2v_tmp_003C5;
		end
		else begin : gen_new_keyschedule
			always @(*) begin : p_new_keyschedule_k0_alpha
				if (_sv2v_0)
					;
				k0_new_d = key_i[(2 * DataWidth) - 1:DataWidth];
				if (dec_i)
					k0_new_d = k0_new_d ^ prim_cipher_pkg_PRINCE_ALPHA_CONST[DataWidth - 1:0];
			end
		end
		if (HalfwayKeyReg) begin : gen_key_reg
			always @(posedge clk_i or negedge rst_ni) begin : p_key_reg
				if (!rst_ni) begin
					k1_q <= 1'sb0;
					k0_prime_q <= 1'sb0;
					k0_new_q <= 1'sb0;
				end
				else if (valid_i) begin
					k1_q <= k1_d;
					k0_prime_q <= k0_prime_d;
					k0_new_q <= k0_new_d;
				end
			end
		end
		else begin : gen_no_key_reg
			wire [DataWidth:1] sv2v_tmp_6E066;
			assign sv2v_tmp_6E066 = k1_d;
			always @(*) k1_q = sv2v_tmp_6E066;
			wire [DataWidth:1] sv2v_tmp_BD8CA;
			assign sv2v_tmp_BD8CA = k0_prime_d;
			always @(*) k0_prime_q = sv2v_tmp_BD8CA;
			wire [DataWidth:1] sv2v_tmp_A995E;
			assign sv2v_tmp_A995E = k0_new_d;
			always @(*) k0_new_q = sv2v_tmp_A995E;
		end
	endgenerate
	reg [(NumRoundsHalf >= 0 ? ((NumRoundsHalf + 1) * DataWidth) - 1 : ((1 - NumRoundsHalf) * DataWidth) + ((NumRoundsHalf * DataWidth) - 1)):(NumRoundsHalf >= 0 ? 0 : NumRoundsHalf * DataWidth)] data_state_lo;
	reg [(NumRoundsHalf >= 0 ? ((NumRoundsHalf + 1) * DataWidth) - 1 : ((1 - NumRoundsHalf) * DataWidth) + ((NumRoundsHalf * DataWidth) - 1)):(NumRoundsHalf >= 0 ? 0 : NumRoundsHalf * DataWidth)] data_state_hi;
	localparam [767:0] prim_cipher_pkg_PRINCE_ROUND_CONST = 768'hc0ac29b7c97c50ddd3b5a399ca0c239964a51195e0e3610dc882d32f25323c5485840851f1ac43aa7ef84f78fd955cb1be5466cf34e90c6c452821e638d01377082efa98ec4e6c89a4093822299f31d013198a2e037073440000000000000000;
	always @(*) begin : p_pre_round_xor
		if (_sv2v_0)
			;
		data_state_lo[(NumRoundsHalf >= 0 ? 0 : NumRoundsHalf) * DataWidth+:DataWidth] = data_i ^ k0;
		data_state_lo[(NumRoundsHalf >= 0 ? 0 : NumRoundsHalf) * DataWidth+:DataWidth] = data_state_lo[(NumRoundsHalf >= 0 ? 0 : NumRoundsHalf) * DataWidth+:DataWidth] ^ k1_d;
		data_state_lo[(NumRoundsHalf >= 0 ? 0 : NumRoundsHalf) * DataWidth+:DataWidth] = data_state_lo[(NumRoundsHalf >= 0 ? 0 : NumRoundsHalf) * DataWidth+:DataWidth] ^ prim_cipher_pkg_PRINCE_ROUND_CONST[DataWidth - 1-:DataWidth];
	end
	genvar _gv_k_2;
	localparam [63:0] prim_cipher_pkg_PRINCE_SBOX4 = 64'h4d5e087619ca23fb;
	localparam [63:0] prim_cipher_pkg_PRINCE_SHIFT_ROWS64 = 64'hfa50b61c72d83e94;
	localparam [15:0] prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST0 = 16'h7bde;
	localparam [15:0] prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST1 = 16'hbde7;
	localparam [15:0] prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST2 = 16'hde7b;
	localparam [15:0] prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST3 = 16'he7bd;
	function automatic [3:0] prim_cipher_pkg_prince_nibble_red16;
		input reg [15:0] vect;
		prim_cipher_pkg_prince_nibble_red16 = ((vect[0+:4] ^ vect[4+:4]) ^ vect[8+:4]) ^ vect[12+:4];
	endfunction
	function automatic [31:0] prim_cipher_pkg_prince_mult_prime_32bit;
		input reg [31:0] state_in;
		reg [31:0] state_out;
		begin
			state_out[0+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[0+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST3);
			state_out[4+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[0+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST2);
			state_out[8+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[0+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST1);
			state_out[12+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[0+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST0);
			state_out[16+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[16+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST0);
			state_out[20+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[16+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST3);
			state_out[24+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[16+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST2);
			state_out[28+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[16+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST1);
			prim_cipher_pkg_prince_mult_prime_32bit = state_out;
		end
	endfunction
	function automatic [63:0] prim_cipher_pkg_prince_mult_prime_64bit;
		input reg [63:0] state_in;
		reg [63:0] state_out;
		begin
			state_out[0+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[0+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST3);
			state_out[4+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[0+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST2);
			state_out[8+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[0+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST1);
			state_out[12+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[0+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST0);
			state_out[16+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[16+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST0);
			state_out[20+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[16+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST3);
			state_out[24+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[16+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST2);
			state_out[28+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[16+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST1);
			state_out[32+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[32+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST0);
			state_out[36+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[32+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST3);
			state_out[40+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[32+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST2);
			state_out[44+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[32+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST1);
			state_out[48+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[48+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST3);
			state_out[52+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[48+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST2);
			state_out[56+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[48+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST1);
			state_out[60+:4] = prim_cipher_pkg_prince_nibble_red16(state_in[48+:16] & prim_cipher_pkg_PRINCE_SHIFT_ROWS_CONST0);
			prim_cipher_pkg_prince_mult_prime_64bit = state_out;
		end
	endfunction
	function automatic [31:0] prim_cipher_pkg_prince_shiftrows_32bit;
		input reg [31:0] state_in;
		input reg [63:0] shifts;
		reg [31:0] state_out;
		begin
			begin : sv2v_autoblock_1
				reg signed [31:0] k;
				for (k = 0; k < 16; k = k + 1)
					state_out[k * 2+:2] = state_in[shifts[k * 4+:4] * 2+:2];
			end
			prim_cipher_pkg_prince_shiftrows_32bit = state_out;
		end
	endfunction
	function automatic [63:0] prim_cipher_pkg_prince_shiftrows_64bit;
		input reg [63:0] state_in;
		input reg [63:0] shifts;
		reg [63:0] state_out;
		begin
			begin : sv2v_autoblock_2
				reg signed [31:0] k;
				for (k = 0; k < 16; k = k + 1)
					state_out[k * 4+:4] = state_in[shifts[k * 4+:4] * 4+:4];
			end
			prim_cipher_pkg_prince_shiftrows_64bit = state_out;
		end
	endfunction
	function automatic [7:0] prim_cipher_pkg_sbox4_8bit;
		input reg [7:0] state_in;
		input reg [63:0] sbox4;
		reg [7:0] state_out;
		begin
			begin : sv2v_autoblock_3
				reg signed [31:0] k;
				for (k = 0; k < 2; k = k + 1)
					state_out[k * 4+:4] = sbox4[state_in[k * 4+:4] * 4+:4];
			end
			prim_cipher_pkg_sbox4_8bit = state_out;
		end
	endfunction
	function automatic [31:0] prim_cipher_pkg_sbox4_32bit;
		input reg [31:0] state_in;
		input reg [63:0] sbox4;
		reg [31:0] state_out;
		begin
			begin : sv2v_autoblock_4
				reg signed [31:0] k;
				for (k = 0; k < 4; k = k + 1)
					state_out[k * 8+:8] = prim_cipher_pkg_sbox4_8bit(state_in[k * 8+:8], sbox4);
			end
			prim_cipher_pkg_sbox4_32bit = state_out;
		end
	endfunction
	function automatic [63:0] prim_cipher_pkg_sbox4_64bit;
		input reg [63:0] state_in;
		input reg [63:0] sbox4;
		reg [63:0] state_out;
		begin
			begin : sv2v_autoblock_5
				reg signed [31:0] k;
				for (k = 0; k < 8; k = k + 1)
					state_out[k * 8+:8] = prim_cipher_pkg_sbox4_8bit(state_in[k * 8+:8], sbox4);
			end
			prim_cipher_pkg_sbox4_64bit = state_out;
		end
	endfunction
	generate
		for (_gv_k_2 = 1; _gv_k_2 <= NumRoundsHalf; _gv_k_2 = _gv_k_2 + 1) begin : gen_fwd_pass
			localparam k = _gv_k_2;
			reg [DataWidth - 1:0] data_state_round;
			if (DataWidth == 64) begin : gen_fwd_d64
				always @(*) begin : p_fwd_d64
					if (_sv2v_0)
						;
					data_state_round = prim_cipher_pkg_sbox4_64bit(data_state_lo[(NumRoundsHalf >= 0 ? k - 1 : NumRoundsHalf - (k - 1)) * DataWidth+:DataWidth], prim_cipher_pkg_PRINCE_SBOX4);
					data_state_round = prim_cipher_pkg_prince_mult_prime_64bit(data_state_round);
					data_state_round = prim_cipher_pkg_prince_shiftrows_64bit(data_state_round, prim_cipher_pkg_PRINCE_SHIFT_ROWS64);
				end
			end
			else begin : gen_fwd_d32
				always @(*) begin : p_fwd_d32
					if (_sv2v_0)
						;
					data_state_round = prim_cipher_pkg_sbox4_32bit(data_state_lo[(NumRoundsHalf >= 0 ? k - 1 : NumRoundsHalf - (k - 1)) * DataWidth+:DataWidth], prim_cipher_pkg_PRINCE_SBOX4);
					data_state_round = prim_cipher_pkg_prince_mult_prime_32bit(data_state_round);
					data_state_round = prim_cipher_pkg_prince_shiftrows_32bit(data_state_round, prim_cipher_pkg_PRINCE_SHIFT_ROWS64);
				end
			end
			wire [DataWidth - 1:0] data_state_xor;
			assign data_state_xor = data_state_round ^ prim_cipher_pkg_PRINCE_ROUND_CONST[(k * 64) + (DataWidth - 1)-:DataWidth];
			if ((k % 2) == 1) begin : gen_fwd_key_odd
				wire [DataWidth * 1:1] sv2v_tmp_6624A;
				assign sv2v_tmp_6624A = data_state_xor ^ k0_new_d;
				always @(*) data_state_lo[(NumRoundsHalf >= 0 ? k : NumRoundsHalf - k) * DataWidth+:DataWidth] = sv2v_tmp_6624A;
			end
			else begin : gen_fwd_key_even
				wire [DataWidth * 1:1] sv2v_tmp_BC4CC;
				assign sv2v_tmp_BC4CC = data_state_xor ^ k1_d;
				always @(*) data_state_lo[(NumRoundsHalf >= 0 ? k : NumRoundsHalf - k) * DataWidth+:DataWidth] = sv2v_tmp_BC4CC;
			end
		end
	endgenerate
	reg [DataWidth - 1:0] data_state_middle_d;
	reg [DataWidth - 1:0] data_state_middle_q;
	reg [DataWidth - 1:0] data_state_middle;
	localparam [63:0] prim_cipher_pkg_PRINCE_SBOX4_INV = 64'h1ce5046a98df237b;
	generate
		if (DataWidth == 64) begin : gen_middle_d64
			always @(*) begin : p_middle_d64
				if (_sv2v_0)
					;
				data_state_middle_d = prim_cipher_pkg_sbox4_64bit(data_state_lo[(NumRoundsHalf >= 0 ? NumRoundsHalf : NumRoundsHalf - NumRoundsHalf) * DataWidth+:DataWidth], prim_cipher_pkg_PRINCE_SBOX4);
				data_state_middle = prim_cipher_pkg_prince_mult_prime_64bit(data_state_middle_q);
				data_state_middle = prim_cipher_pkg_sbox4_64bit(data_state_middle, prim_cipher_pkg_PRINCE_SBOX4_INV);
			end
		end
		else begin : gen_middle_d32
			always @(*) begin : p_middle_d32
				if (_sv2v_0)
					;
				data_state_middle_d = prim_cipher_pkg_sbox4_32bit(data_state_middle[NumRoundsHalf], prim_cipher_pkg_PRINCE_SBOX4);
				data_state_middle = prim_cipher_pkg_prince_mult_prime_32bit(data_state_middle_q);
				data_state_middle = prim_cipher_pkg_sbox4_32bit(data_state_middle, prim_cipher_pkg_PRINCE_SBOX4_INV);
			end
		end
		if (HalfwayDataReg) begin : gen_data_reg
			reg valid_q;
			always @(posedge clk_i or negedge rst_ni) begin : p_data_reg
				if (!rst_ni) begin
					valid_q <= 1'b0;
					data_state_middle_q <= 1'sb0;
				end
				else begin
					valid_q <= valid_i;
					if (valid_i)
						data_state_middle_q <= data_state_middle_d;
				end
			end
			assign valid_o = valid_q;
		end
		else begin : gen_no_data_reg
			wire [DataWidth:1] sv2v_tmp_F3D64;
			assign sv2v_tmp_F3D64 = data_state_middle_d;
			always @(*) data_state_middle_q = sv2v_tmp_F3D64;
			assign valid_o = valid_i;
		end
	endgenerate
	wire [DataWidth * 1:1] sv2v_tmp_AD9CC;
	assign sv2v_tmp_AD9CC = data_state_middle;
	always @(*) data_state_hi[(NumRoundsHalf >= 0 ? 0 : NumRoundsHalf) * DataWidth+:DataWidth] = sv2v_tmp_AD9CC;
	genvar _gv_k_3;
	localparam [63:0] prim_cipher_pkg_PRINCE_SHIFT_ROWS64_INV = 64'hf258be147ad0369c;
	generate
		for (_gv_k_3 = 1; _gv_k_3 <= NumRoundsHalf; _gv_k_3 = _gv_k_3 + 1) begin : gen_bwd_pass
			localparam k = _gv_k_3;
			wire [DataWidth - 1:0] data_state_xor0;
			wire [DataWidth - 1:0] data_state_xor1;
			if ((((NumRoundsHalf + k) + 1) % 2) == 1) begin : gen_bkwd_key_odd
				assign data_state_xor0 = data_state_hi[(NumRoundsHalf >= 0 ? k - 1 : NumRoundsHalf - (k - 1)) * DataWidth+:DataWidth] ^ k0_new_q;
			end
			else begin : gen_bkwd_key_even
				assign data_state_xor0 = data_state_hi[(NumRoundsHalf >= 0 ? k - 1 : NumRoundsHalf - (k - 1)) * DataWidth+:DataWidth] ^ k1_q;
			end
			assign data_state_xor1 = data_state_xor0 ^ prim_cipher_pkg_PRINCE_ROUND_CONST[(((10 - NumRoundsHalf) + k) * 64) + (DataWidth - 1)-:DataWidth];
			reg [DataWidth - 1:0] data_state_bwd;
			if (DataWidth == 64) begin : gen_bwd_d64
				always @(*) begin : p_bwd_d64
					if (_sv2v_0)
						;
					data_state_bwd = prim_cipher_pkg_prince_shiftrows_64bit(data_state_xor1, prim_cipher_pkg_PRINCE_SHIFT_ROWS64_INV);
					data_state_bwd = prim_cipher_pkg_prince_mult_prime_64bit(data_state_bwd);
					data_state_hi[(NumRoundsHalf >= 0 ? k : NumRoundsHalf - k) * DataWidth+:DataWidth] = prim_cipher_pkg_sbox4_64bit(data_state_bwd, prim_cipher_pkg_PRINCE_SBOX4_INV);
				end
			end
			else begin : gen_bwd_d32
				always @(*) begin : p_bwd_d32
					if (_sv2v_0)
						;
					data_state_bwd = prim_cipher_pkg_prince_shiftrows_32bit(data_state_xor1, prim_cipher_pkg_PRINCE_SHIFT_ROWS64_INV);
					data_state_bwd = prim_cipher_pkg_prince_mult_prime_32bit(data_state_bwd);
					data_state_hi[(NumRoundsHalf >= 0 ? k : NumRoundsHalf - k) * DataWidth+:DataWidth] = prim_cipher_pkg_sbox4_32bit(data_state_bwd, prim_cipher_pkg_PRINCE_SBOX4_INV);
				end
			end
		end
	endgenerate
	always @(*) begin : p_post_round_xor
		if (_sv2v_0)
			;
		data_o = data_state_hi[(NumRoundsHalf >= 0 ? NumRoundsHalf : NumRoundsHalf - NumRoundsHalf) * DataWidth+:DataWidth] ^ prim_cipher_pkg_PRINCE_ROUND_CONST[DataWidth + 703-:DataWidth];
		data_o = data_o ^ k1_q;
		data_o = data_o ^ k0_prime_q;
	end
	initial _sv2v_0 = 0;
endmodule
module prim_count (
	clk_i,
	rst_ni,
	clr_i,
	set_i,
	set_cnt_i,
	incr_en_i,
	decr_en_i,
	step_i,
	commit_i,
	cnt_o,
	cnt_after_commit_o,
	err_o
);
	parameter signed [31:0] Width = 2;
	parameter [Width - 1:0] ResetValue = 1'sb0;
	parameter [0:0] EnableAlertTriggerSVA = 1;
	parameter [0:0] Saturate = 1'b1;
	parameter [3:0] PossibleActions = {4 {1'b1}};
	input clk_i;
	input rst_ni;
	input clr_i;
	input set_i;
	input [Width - 1:0] set_cnt_i;
	input incr_en_i;
	input decr_en_i;
	input [Width - 1:0] step_i;
	input commit_i;
	output wire [Width - 1:0] cnt_o;
	output wire [Width - 1:0] cnt_after_commit_o;
	output wire err_o;
	localparam signed [31:0] NumCnt = 2;
	localparam [(NumCnt * Width) - 1:0] ResetValues = {{Width {1'b1}} - ResetValue, ResetValue};
	wire [(NumCnt * Width) - 1:0] cnt_d;
	wire [(NumCnt * Width) - 1:0] cnt_d_committed;
	wire [(NumCnt * Width) - 1:0] cnt_q;
	wire [(NumCnt * Width) - 1:0] fpv_force;
	assign fpv_force = 1'sb0;
	genvar _gv_k_4;
	generate
		for (_gv_k_4 = 0; _gv_k_4 < NumCnt; _gv_k_4 = _gv_k_4 + 1) begin : gen_cnts
			localparam k = _gv_k_4;
			wire incr_en;
			wire decr_en;
			wire [Width - 1:0] set_val;
			if (k == 0) begin : gen_up_cnt
				assign incr_en = incr_en_i;
				assign decr_en = decr_en_i;
				assign set_val = set_cnt_i;
			end
			else begin : gen_dn_cnt
				assign incr_en = decr_en_i;
				assign decr_en = incr_en_i;
				assign set_val = {Width {1'b1}} - set_cnt_i;
			end
			wire [Width:0] ext_cnt;
			assign ext_cnt = (decr_en ? {1'b0, cnt_q[k * Width+:Width]} - {1'b0, step_i} : (incr_en ? {1'b0, cnt_q[k * Width+:Width]} + {1'b0, step_i} : {1'b0, cnt_q[k * Width+:Width]}));
			wire uflow;
			wire oflow;
			assign oflow = incr_en && ext_cnt[Width];
			assign uflow = decr_en && ext_cnt[Width];
			wire [Width - 1:0] cnt_sat;
			assign cnt_sat = (Saturate && uflow ? {Width {1'sb0}} : (Saturate && oflow ? {Width {1'b1}} : ext_cnt[Width - 1:0]));
			wire cnt_en;
			assign cnt_en = (incr_en ^ decr_en) && ((!Saturate || (incr_en && !(&cnt_q[k * Width+:Width]))) || (decr_en && (cnt_q[k * Width+:Width] != {Width * 1 {1'sb0}})));
			assign cnt_d[k * Width+:Width] = (clr_i ? ResetValues[k * Width+:Width] : (set_i ? set_val : (cnt_en ? cnt_sat : cnt_q[k * Width+:Width])));
			assign cnt_d_committed[k * Width+:Width] = (commit_i ? cnt_d[k * Width+:Width] : cnt_q[k * Width+:Width]);
			wire [Width - 1:0] cnt_unforced_q;
			prim_flop #(
				.Width(Width),
				.ResetValue(ResetValues[k * Width+:Width])
			) u_cnt_flop(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.d_i(cnt_d_committed[k * Width+:Width]),
				.q_o(cnt_unforced_q)
			);
			assign cnt_q[k * Width+:Width] = fpv_force[k * Width+:Width] + cnt_unforced_q;
		end
	endgenerate
	wire [Width:0] sum;
	assign sum = cnt_q[0+:Width] + cnt_q[Width+:Width];
	wire err_d;
	reg err_q;
	assign err_d = sum != {1'b0, {Width {1'b1}}};
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			err_q <= 1'b0;
		else
			err_q <= err_d;
	assign err_o = err_q;
	assign cnt_o = cnt_q[0+:Width];
	assign cnt_after_commit_o = cnt_d[0+:Width];
endmodule
module prim_clock_mux2 (
	clk0_i,
	clk1_i,
	sel_i,
	clk_o
);
	parameter [0:0] NoFpgaBufG = 1'b0;
	input clk0_i;
	input clk1_i;
	input sel_i;
	output wire clk_o;
	assign clk_o = (sel_i & clk1_i) | (~sel_i & clk0_i);
endmodule
module prim_flop_2sync (
	clk_i,
	rst_ni,
	d_i,
	q_o
);
	reg _sv2v_0;
	parameter signed [31:0] Width = 16;
	parameter [Width - 1:0] ResetValue = 1'sb0;
	parameter [0:0] EnablePrimCdcRand = 1;
	input clk_i;
	input rst_ni;
	input [Width - 1:0] d_i;
	output wire [Width - 1:0] q_o;
	reg [Width - 1:0] d_o;
	wire [Width - 1:0] intq;
	wire unused_sig;
	assign unused_sig = EnablePrimCdcRand;
	always @(*) begin
		if (_sv2v_0)
			;
		d_o = d_i;
	end
	prim_flop #(
		.Width(Width),
		.ResetValue(ResetValue)
	) u_sync_1(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.d_i(d_o),
		.q_o(intq)
	);
	prim_flop #(
		.Width(Width),
		.ResetValue(ResetValue)
	) u_sync_2(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.d_i(intq),
		.q_o(q_o)
	);
	initial _sv2v_0 = 0;
endmodule
module prim_ram_1p (
	clk_i,
	rst_ni,
	req_i,
	write_i,
	addr_i,
	wdata_i,
	wmask_i,
	rdata_o,
	cfg_i,
	cfg_o
);
	parameter signed [31:0] Width = 32;
	parameter signed [31:0] Depth = 128;
	parameter signed [31:0] DataBitsPerMask = 1;
	parameter MemInitFile = "";
	localparam signed [31:0] Aw = $clog2(Depth);
	input wire clk_i;
	input wire rst_ni;
	input wire req_i;
	input wire write_i;
	input wire [Aw - 1:0] addr_i;
	input wire [Width - 1:0] wdata_i;
	input wire [Width - 1:0] wmask_i;
	output reg [Width - 1:0] rdata_o;
	localparam [31:0] prim_ram_1p_pkg_Ram1pReqWidth = 32'd13;
	input wire [12:0] cfg_i;
	localparam [31:0] prim_ram_1p_pkg_Ram1pRspWidth = 32'd1;
	output wire [0:0] cfg_o;
	wire unused_signals;
	assign unused_signals = ^{cfg_i, rst_ni};
	localparam [0:0] prim_ram_1p_pkg_RAM_1P_CFG_RSP_DEFAULT = 1'sb0;
	assign cfg_o = prim_ram_1p_pkg_RAM_1P_CFG_RSP_DEFAULT;
	localparam signed [31:0] MaskWidth = Width / DataBitsPerMask;
	genvar _gv_k_5;
	reg [Width - 1:0] mem [0:Depth - 1];
	wire [Width - 1:0] wdata;
	assign wdata = (wdata_i & wmask_i) | (mem[addr_i] & ~wmask_i);
	always @(posedge clk_i)
		if (req_i) begin
			if (write_i)
				mem[addr_i] <= wdata;
			else
				rdata_o <= mem[addr_i];
		end
	initial if (MemInitFile != "") begin : gen_meminit
		$display("Initializing memory %m from file '%s'.", MemInitFile);
		$readmemh(MemInitFile, mem);
	end
endmodule
module prim_lfsr (
	clk_i,
	rst_ni,
	seed_en_i,
	seed_i,
	lfsr_en_i,
	entropy_i,
	state_o
);
	reg _sv2v_0;
	parameter LfsrType = "GAL_XOR";
	parameter [31:0] LfsrDw = 32;
	localparam [31:0] LfsrIdxDw = $clog2(LfsrDw);
	parameter [31:0] EntropyDw = 8;
	parameter [31:0] StateOutDw = 8;
	function automatic signed [LfsrDw - 1:0] sv2v_cast_C2EBB_signed;
		input reg signed [LfsrDw - 1:0] inp;
		sv2v_cast_C2EBB_signed = inp;
	endfunction
	parameter [LfsrDw - 1:0] DefaultSeed = sv2v_cast_C2EBB_signed(1);
	parameter [LfsrDw - 1:0] CustomCoeffs = 1'sb0;
	parameter [0:0] StatePermEn = 1'b0;
	parameter [(LfsrDw * LfsrIdxDw) - 1:0] StatePerm = 1'sb0;
	parameter [0:0] MaxLenSVA = 1'b1;
	parameter [0:0] LockupSVA = 1'b1;
	parameter [0:0] ExtSeedSVA = 1'b1;
	parameter [0:0] NonLinearOut = 1'b0;
	input clk_i;
	input rst_ni;
	input seed_en_i;
	input [LfsrDw - 1:0] seed_i;
	input lfsr_en_i;
	input [EntropyDw - 1:0] entropy_i;
	output wire [StateOutDw - 1:0] state_o;
	localparam [31:0] LUT_OFF = 3;
	localparam [27887:0] LFSR_COEFFS = 27888'h600000000000000000000000000000000000000000c0000000000000000000000000000000000000000140000000000000000000000000000000000000000300000000000000000000000000000000000000000600000000000000000000000000000000000000000b800000000000000000000000000000000000000011000000000000000000000000000000000000000024000000000000000000000000000000000000000050000000000000000000000000000000000000000082900000000000000000000000000000000000000100d00000000000000000000000000000000000000201500000000000000000000000000000000000000600000000000000000000000000000000000000000d008000000000000000000000000000000000000012000000000000000000000000000000000000000020400000000000000000000000000000000000000040023000000000000000000000000000000000000090000000000000000000000000000000000000000140000000000000000000000000000000000000000300000000000000000000000000000000000000000420000000000000000000000000000000000000000e1000000000000000000000000000000000000000120000000000000000000000000000000000000000200002300000000000000000000000000000000000400001300000000000000000000000000000000000900000000000000000000000000000000000000001400000000000000000000000000000000000000002000002900000000000000000000000000000000004800000000000000000000000000000000000000008020000300000000000000000000000000000000010008000000000000000000000000000000000000020400000300000000000000000000000000000000050000000000000000000000000000000000000000080100000000000000000000000000000000000000100000001f00000000000000000000000000000000200000003100000000000000000000000000000000440000000000000000000000000000000000000000a0001400000000000000000000000000000000000120000000000000000000000000000000000000000300000c00000000000000000000000000000000000630000000000000000000000000000000000000000c00000300000000000000000000000000000000001b0000000000000000000000000000000000000000300003000000000000000000000000000000000000420000000000000000000000000000000000000000c00000180000000000000000000000000000000001008000000000000000000000000000000000000003000000c00000000000000000000000000000000006000c000000000000000000000000000000000000090000000000000000000000000000000000000000180030000000000000000000000000000000000000300000000300000000000000000000000000000000400000400000000000000000000000000000000000c0000600000000000000000000000000000000000102000000000000000000000000000000000000000200004000000000000000000000000000000000000600003000000000000000000000000000000000000c0000000000000000000000000000000000000000180030000000000000000000000000000000000000300000000000003000000000000000000000000000600000000000000000000000000000000000000000d80000000000000000000000000000000000000001000040000000000000000000000000000000000003018000000000000000000000000000000000000006030000000000000000000000000000000000000008040000000000000000000000000000000000000014000002800000000000000000000000000000000030006000000000000000000000000000000000000041000000000000000000000000000000000000000082000000000104000000000000000000000000000100000080000000000000000000000000000000000300060000000000000000000000000000000000000601800000000000000000000000000000000000000c0000000180000000000000000000000000000000180000006000000000000000000000000000000000300006000000000000000000000000000000000000402000000000000000000000000000000000000000c000000006000000000000000000000000000000011000000000000000000000000000000000000000024000000048000000000000000000000000000000060000000000300000000000000000000000000000080040000000000000000000000000000000000000180000030000000000000000000000000000000000300300000000000000000000000000000000000000400200000000000000000000000000000000000000c000000000000000018000000000000000000000010000000004000000000000000000000000000000030000c000000000000000000000000000000000000600000000000000000000c00000000000000000000c00c0000000000000000000000000000000000000140000000000000000000000000000000000000000200001000000000000000000000000000000000000400800000000000000000000000000000000000000a000000000014000000000000000000000000000010400000000000000000000000000000000000000020040000000000000000000000000000000000000050000000000280000000000000000000000000000080000000040000000000000000000000000000000186000000000000000000000000000000000000000300000000000000000030000000000000000000000402000000000000000000000000000000000000000c03000000000000000000000000000000000000001000100000000000000000000000000000000000002000400000000000000000000000000000000000005000000000000000a000000000000000000000000080000001000000000000000000000000000000000186000000000000000000000000000000000000000300300000000000000000000000000000000000000401000000000000000000000000000000000000000a0000000001400000000000000000000000000000100800000000000000000000000000000000000000300000000000000000001800000000000000000000600180000000000000000000000000000000000000c00000000000000003000000000000000000000001400050000000000000000000000000000000000002000000010000000000000000000000000000000004040000000000000000000000000000000000000008100000000000000000000000001020000000000010000400000000000000000000000000000000000030000000000000060000000000000000000000000050000000000000000000000000000000000000000080000000040000000000000000000000000000000180000000000000000000000000300000000000000300000000300000000000000000000000000000000600000000000000000000000000000000000000000a0000014000000000000000000000000000000000108000000000000000000000000000000000000000240000000000000000000000000000000000000000600000000000c0000000000000000000000000000080000004000000000000000000000000000000000180000000000030000000000000000000000000000200000000000001000000000000000000000000000400800000000000000000000000000000000000000c00000000000000000000000000000060000000001000008000000000000000000000000000000000003060000000000000000000000000000000000000004a400000000000000000000000000000000000000080000004000000000000000000000000000000000180000003000000000000000000000000000000000200001000000000000000000000000000000000000600006000000000000000000000000000000000000c0000000000000000600000000000000000000000100000000000010000000000000000000000000000300000000000000600000000000000000000000000600000000300000000000000000000000000000000800000100000000000000000000000000000000001800000000000000000000000000c0000000000000200000000000010000000000000000000000000000480000000000000000000000000000000000000000c000000000000000600000000000000000000000018000000000000000000000000000000000000000028000000000000000000000000000000500000000060000000c000000000000000000000000000000000c00000000000000000000000000018000000000001800000600000000000000000000000000000000003000000c0000000000000000000000000000000000400000008000000000000000000000000000000000c0003000000000000000000000000000000000000100004000000000000000000000000000000000000300000000000000000000060000000000000000000600000000000000c00000000000000000000000000c00600000000000000000000000000000000000001800000060000000000000000000000000000000003000000000c0000000000000000000000000000000410000000000000000000000000000000000000000a00140000000000000000000000000000000000000;
	wire lockup;
	wire [LfsrDw - 1:0] lfsr_d;
	reg [LfsrDw - 1:0] lfsr_q;
	wire [LfsrDw - 1:0] next_lfsr_state;
	wire [LfsrDw - 1:0] coeffs;
	localparam [LfsrDw - 1:0] DefaultSeedLocal = DefaultSeed;
	function automatic [LfsrDw - 1:0] sv2v_cast_C2EBB;
		input reg [LfsrDw - 1:0] inp;
		sv2v_cast_C2EBB = inp;
	endfunction
	function automatic [63:0] sv2v_cast_64;
		input reg [63:0] inp;
		sv2v_cast_64 = inp;
	endfunction
	generate
		if (sv2v_cast_64(LfsrType) == 64'd20056519619399506) begin : gen_gal_xor
			if (CustomCoeffs > 0) begin : gen_custom
				assign coeffs = CustomCoeffs[LfsrDw - 1:0];
			end
			else begin : gen_lut
				assign coeffs = LFSR_COEFFS[((165 - (LfsrDw - LUT_OFF)) * 168) + (LfsrDw - 1)-:LfsrDw];
			end
			assign next_lfsr_state = (sv2v_cast_C2EBB(entropy_i) ^ ({LfsrDw {lfsr_q[0]}} & coeffs)) ^ (lfsr_q >> 1);
			assign lockup = ~(|lfsr_q);
		end
		else if (sv2v_cast_64(LfsrType) == "FIB_XNOR") begin : gen_fib_xnor
			if (CustomCoeffs > 0) begin : gen_custom
				assign coeffs = CustomCoeffs[LfsrDw - 1:0];
			end
			else begin : gen_lut
				assign coeffs = LFSR_COEFFS[((165 - (LfsrDw - LUT_OFF)) * 168) + (LfsrDw - 1)-:LfsrDw];
			end
			assign next_lfsr_state = sv2v_cast_C2EBB(entropy_i) ^ {lfsr_q[LfsrDw - 2:0], ~(^(lfsr_q & coeffs))};
			assign lockup = &lfsr_q;
		end
		else begin : gen_unknown_type
			assign coeffs = 1'sb0;
			assign next_lfsr_state = 1'sb0;
			assign lockup = 1'b0;
		end
	endgenerate
	assign lfsr_d = (seed_en_i ? seed_i : (lfsr_en_i && lockup ? DefaultSeedLocal : (lfsr_en_i ? next_lfsr_state : lfsr_q)));
	wire [LfsrDw - 1:0] sbox_out;
	localparam [63:0] prim_cipher_pkg_PRINCE_SBOX4 = 64'h4d5e087619ca23fb;
	generate
		if (NonLinearOut) begin : gen_out_non_linear
			localparam signed [31:0] NumSboxes = LfsrDw / 4;
			wire [((4 * NumSboxes) * LfsrIdxDw) - 1:0] matrix_indices;
			genvar _gv_j_1;
			for (_gv_j_1 = 0; _gv_j_1 < LfsrDw; _gv_j_1 = _gv_j_1 + 1) begin : gen_input_idx_map
				localparam j = _gv_j_1;
				assign matrix_indices[(((j / NumSboxes) * NumSboxes) + (j % NumSboxes)) * LfsrIdxDw+:LfsrIdxDw] = j;
			end
			reg [((4 * NumSboxes) * LfsrIdxDw) - 1:0] matrix_rotrev_indices;
			function automatic [(NumSboxes * LfsrIdxDw) - 1:0] lrotcol;
				input reg [(NumSboxes * LfsrIdxDw) - 1:0] col;
				input integer shift;
				reg [(NumSboxes * LfsrIdxDw) - 1:0] out;
				begin
					begin : sv2v_autoblock_1
						reg signed [31:0] k;
						for (k = 0; k < NumSboxes; k = k + 1)
							out[((k + shift) % NumSboxes) * LfsrIdxDw+:LfsrIdxDw] = col[k * LfsrIdxDw+:LfsrIdxDw];
					end
					lrotcol = out;
				end
			endfunction
			function automatic [(NumSboxes * LfsrIdxDw) - 1:0] revcol;
				input reg [(NumSboxes * LfsrIdxDw) - 1:0] col;
				reg [(0 + (NumSboxes * LfsrIdxDw)) - 1:0] _sv2v_strm_45112_inp;
				reg [(0 + (NumSboxes * LfsrIdxDw)) - 1:0] _sv2v_strm_45112_out;
				integer _sv2v_strm_45112_idx;
				begin
					_sv2v_strm_45112_inp = {col};
					for (_sv2v_strm_45112_idx = 0; _sv2v_strm_45112_idx <= ((0 + (NumSboxes * LfsrIdxDw)) - LfsrIdxDw); _sv2v_strm_45112_idx = _sv2v_strm_45112_idx + LfsrIdxDw)
						_sv2v_strm_45112_out[((0 + (NumSboxes * LfsrIdxDw)) - 1) - _sv2v_strm_45112_idx-:LfsrIdxDw] = _sv2v_strm_45112_inp[_sv2v_strm_45112_idx+:LfsrIdxDw];
					if (((0 + (NumSboxes * LfsrIdxDw)) % LfsrIdxDw) > 0)
						_sv2v_strm_45112_out[0+:(0 + (NumSboxes * LfsrIdxDw)) % LfsrIdxDw] = _sv2v_strm_45112_inp[_sv2v_strm_45112_idx+:(0 + (NumSboxes * LfsrIdxDw)) % LfsrIdxDw];
					revcol = ((0 + (NumSboxes * LfsrIdxDw)) <= (NumSboxes * LfsrIdxDw) ? _sv2v_strm_45112_out << ((NumSboxes * LfsrIdxDw) - (0 + (NumSboxes * LfsrIdxDw))) : _sv2v_strm_45112_out >> ((0 + (NumSboxes * LfsrIdxDw)) - (NumSboxes * LfsrIdxDw)));
				end
			endfunction
			always @(*) begin : p_rotrev
				if (_sv2v_0)
					;
				matrix_rotrev_indices[0+:LfsrIdxDw * NumSboxes] = matrix_indices[0+:LfsrIdxDw * NumSboxes];
				matrix_rotrev_indices[LfsrIdxDw * NumSboxes+:LfsrIdxDw * NumSboxes] = lrotcol(matrix_indices[LfsrIdxDw * NumSboxes+:LfsrIdxDw * NumSboxes], NumSboxes / 2);
				matrix_rotrev_indices[LfsrIdxDw * (2 * NumSboxes)+:LfsrIdxDw * NumSboxes] = revcol(matrix_indices[LfsrIdxDw * (2 * NumSboxes)+:LfsrIdxDw * NumSboxes]);
				matrix_rotrev_indices[LfsrIdxDw * (3 * NumSboxes)+:LfsrIdxDw * NumSboxes] = revcol(lrotcol(matrix_indices[LfsrIdxDw * (3 * NumSboxes)+:LfsrIdxDw * NumSboxes], 1));
			end
			wire [(LfsrDw * LfsrIdxDw) - 1:0] sbox_in_indices;
			genvar _gv_k_8;
			for (_gv_k_8 = 0; _gv_k_8 < LfsrDw; _gv_k_8 = _gv_k_8 + 1) begin : gen_reverse_upper
				localparam k = _gv_k_8;
				assign sbox_in_indices[k * LfsrIdxDw+:LfsrIdxDw] = matrix_rotrev_indices[(((k % 4) * NumSboxes) + (k / 4)) * LfsrIdxDw+:LfsrIdxDw];
			end
			genvar _gv_k_9;
			for (_gv_k_9 = 0; _gv_k_9 < NumSboxes; _gv_k_9 = _gv_k_9 + 1) begin : gen_sboxes
				localparam k = _gv_k_9;
				wire [3:0] sbox_in;
				assign sbox_in = {lfsr_q[sbox_in_indices[((k * 4) + 3) * LfsrIdxDw+:LfsrIdxDw]], lfsr_q[sbox_in_indices[((k * 4) + 2) * LfsrIdxDw+:LfsrIdxDw]], lfsr_q[sbox_in_indices[((k * 4) + 1) * LfsrIdxDw+:LfsrIdxDw]], lfsr_q[sbox_in_indices[((k * 4) + 0) * LfsrIdxDw+:LfsrIdxDw]]};
				assign sbox_out[k * 4+:4] = prim_cipher_pkg_PRINCE_SBOX4[sbox_in * 4+:4];
			end
		end
		else begin : gen_out_passthru
			assign sbox_out = lfsr_q;
		end
	endgenerate
	function automatic [StateOutDw - 1:0] sv2v_cast_7F415;
		input reg [StateOutDw - 1:0] inp;
		sv2v_cast_7F415 = inp;
	endfunction
	generate
		if (StatePermEn) begin : gen_state_perm
			genvar _gv_k_10;
			for (_gv_k_10 = 0; _gv_k_10 < StateOutDw; _gv_k_10 = _gv_k_10 + 1) begin : gen_perm_loop
				localparam k = _gv_k_10;
				assign state_o[k] = sbox_out[StatePerm[k * LfsrIdxDw+:LfsrIdxDw]];
			end
			if (LfsrDw > StateOutDw) begin : gen_tieoff_unused
				wire unused_sbox_out;
				assign unused_sbox_out = ^sbox_out;
			end
		end
		else begin : gen_no_state_perm
			assign state_o = sv2v_cast_7F415(sbox_out);
		end
	endgenerate
	always @(posedge clk_i or negedge rst_ni) begin : p_reg
		if (!rst_ni)
			lfsr_q <= DefaultSeedLocal;
		else
			lfsr_q <= lfsr_d;
	end
	initial _sv2v_0 = 0;
endmodule
module prim_sec_anchor_buf (
	in_i,
	out_o
);
	parameter signed [31:0] Width = 1;
	input [Width - 1:0] in_i;
	output wire [Width - 1:0] out_o;
	prim_buf #(.Width(Width)) u_secure_anchor_buf(
		.in_i(in_i),
		.out_o(out_o)
	);
endmodule
module stream_fork (
	clk_i,
	rst_ni,
	valid_i,
	ready_o,
	valid_o,
	ready_i
);
	reg _sv2v_0;
	parameter [31:0] N_OUP = 0;
	input wire clk_i;
	input wire rst_ni;
	input wire valid_i;
	output reg ready_o;
	output reg [N_OUP - 1:0] valid_o;
	input wire [N_OUP - 1:0] ready_i;
	reg [N_OUP - 1:0] oup_ready;
	wire [N_OUP - 1:0] all_ones;
	reg inp_state_d;
	reg inp_state_q;
	always @(*) begin
		if (_sv2v_0)
			;
		inp_state_d = inp_state_q;
		(* full_case, parallel_case *)
		case (inp_state_q)
			1'd0:
				if (valid_i) begin
					if ((valid_o == all_ones) && (ready_i == all_ones))
						ready_o = 1'b1;
					else begin
						ready_o = 1'b0;
						inp_state_d = 1'd1;
					end
				end
				else
					ready_o = 1'b0;
			1'd1:
				if (valid_i && (oup_ready == all_ones)) begin
					ready_o = 1'b1;
					inp_state_d = 1'd0;
				end
				else
					ready_o = 1'b0;
			default: begin
				inp_state_d = 1'd0;
				ready_o = 1'b0;
			end
		endcase
	end
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			inp_state_q <= 1'd0;
		else
			inp_state_q <= inp_state_d;
	genvar _gv_i_5;
	generate
		for (_gv_i_5 = 0; _gv_i_5 < N_OUP; _gv_i_5 = _gv_i_5 + 1) begin : gen_oup_state
			localparam i = _gv_i_5;
			reg oup_state_d;
			reg oup_state_q;
			always @(*) begin
				if (_sv2v_0)
					;
				oup_ready[i] = 1'b1;
				valid_o[i] = 1'b0;
				oup_state_d = oup_state_q;
				(* full_case, parallel_case *)
				case (oup_state_q)
					1'd0:
						if (valid_i) begin
							valid_o[i] = 1'b1;
							if (ready_i[i]) begin
								if (!ready_o)
									oup_state_d = 1'd1;
							end
							else
								oup_ready[i] = 1'b0;
						end
					1'd1:
						if (valid_i && ready_o)
							oup_state_d = 1'd0;
					default: oup_state_d = 1'd0;
				endcase
			end
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					oup_state_q <= 1'd0;
				else
					oup_state_q <= oup_state_d;
		end
	endgenerate
	assign all_ones = 1'sb1;
	initial _sv2v_0 = 0;
endmodule
module stream_join_dynamic (
	inp_valid_i,
	inp_ready_o,
	sel_i,
	oup_valid_o,
	oup_ready_i
);
	parameter [31:0] N_INP = 32'd0;
	input wire [N_INP - 1:0] inp_valid_i;
	output wire [N_INP - 1:0] inp_ready_o;
	input wire [N_INP - 1:0] sel_i;
	output wire oup_valid_o;
	input wire oup_ready_i;
	assign oup_valid_o = &(inp_valid_i | ~sel_i) && |sel_i;
	genvar _gv_i_6;
	generate
		for (_gv_i_6 = 0; _gv_i_6 < N_INP; _gv_i_6 = _gv_i_6 + 1) begin : gen_inp_ready
			localparam i = _gv_i_6;
			assign inp_ready_o[i] = (oup_valid_o & oup_ready_i) & sel_i[i];
		end
	endgenerate
endmodule
module prim_mubi4_sender (
	clk_i,
	rst_ni,
	mubi_i,
	mubi_o
);
	parameter [0:0] AsyncOn = 1;
	parameter [0:0] EnSecBuf = 0;
	localparam signed [31:0] prim_mubi_pkg_MuBi4Width = 4;
	function automatic [3:0] sv2v_cast_EECFA;
		input reg [3:0] inp;
		sv2v_cast_EECFA = inp;
	endfunction
	parameter [3:0] ResetValue = sv2v_cast_EECFA(4'h9);
	input clk_i;
	input rst_ni;
	input wire [3:0] mubi_i;
	output wire [3:0] mubi_o;
	wire [3:0] mubi;
	wire [3:0] mubi_int;
	wire [3:0] mubi_out;
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	assign mubi = sv2v_cast_4(mubi_i);
	generate
		if (AsyncOn) begin : gen_flops
			prim_flop #(
				.Width(prim_mubi_pkg_MuBi4Width),
				.ResetValue(sv2v_cast_4(ResetValue))
			) u_prim_flop(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.d_i(mubi),
				.q_o(mubi_int)
			);
		end
		else begin : gen_no_flops
			assign mubi_int = mubi;
			reg [3:0] unused_logic;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					unused_logic <= sv2v_cast_EECFA(4'h9);
				else
					unused_logic <= mubi_i;
		end
		if (EnSecBuf) begin : gen_sec_buf
			prim_sec_anchor_buf #(.Width(4)) u_prim_sec_buf(
				.in_i(mubi_int),
				.out_o(mubi_out)
			);
		end
		else if (!AsyncOn) begin : gen_prim_buf
			prim_buf #(.Width(4)) u_prim_buf(
				.in_i(mubi_int),
				.out_o(mubi_out)
			);
		end
		else begin : gen_feedthru
			assign mubi_out = mubi_int;
		end
	endgenerate
	assign mubi_o = sv2v_cast_EECFA(mubi_out);
endmodule
module prim_mubi4_sync (
	clk_i,
	rst_ni,
	mubi_i,
	mubi_o
);
	parameter signed [31:0] NumCopies = 1;
	parameter [0:0] AsyncOn = 1;
	parameter [0:0] StabilityCheck = 0;
	localparam signed [31:0] prim_mubi_pkg_MuBi4Width = 4;
	function automatic [3:0] sv2v_cast_EECFA;
		input reg [3:0] inp;
		sv2v_cast_EECFA = inp;
	endfunction
	parameter [3:0] ResetValue = sv2v_cast_EECFA(4'h9);
	input clk_i;
	input rst_ni;
	input wire [3:0] mubi_i;
	output wire [(NumCopies * prim_mubi_pkg_MuBi4Width) - 1:0] mubi_o;
	wire [3:0] mubi;
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	generate
		if (AsyncOn) begin : gen_flops
			wire [3:0] mubi_sync;
			prim_flop_2sync #(
				.Width(prim_mubi_pkg_MuBi4Width),
				.ResetValue(sv2v_cast_4(ResetValue))
			) u_prim_flop_2sync(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.d_i(sv2v_cast_4(mubi_i)),
				.q_o(mubi_sync)
			);
			if (StabilityCheck) begin : gen_stable_chks
				wire [3:0] mubi_q;
				prim_flop #(
					.Width(prim_mubi_pkg_MuBi4Width),
					.ResetValue(sv2v_cast_4(ResetValue))
				) u_prim_flop_3rd_stage(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.d_i(mubi_sync),
					.q_o(mubi_q)
				);
				wire [3:0] sig_unstable;
				prim_xor2 #(.Width(prim_mubi_pkg_MuBi4Width)) u_mubi_xor(
					.in0_i(mubi_sync),
					.in1_i(mubi_q),
					.out_o(sig_unstable)
				);
				wire [3:0] reset_value;
				assign reset_value = ResetValue;
				genvar _gv_k_11;
				for (_gv_k_11 = 0; _gv_k_11 < prim_mubi_pkg_MuBi4Width; _gv_k_11 = _gv_k_11 + 1) begin : gen_bufs_muxes
					localparam k = _gv_k_11;
					wire [3:0] sig_unstable_buf;
					prim_sec_anchor_buf #(.Width(prim_mubi_pkg_MuBi4Width)) u_sig_unstable_buf(
						.in_i(sig_unstable),
						.out_o(sig_unstable_buf)
					);
					assign mubi[k] = (|sig_unstable_buf ? reset_value[k] : mubi_q[k]);
				end
			end
			else begin : gen_no_stable_chks
				assign mubi = mubi_sync;
			end
		end
		else begin : gen_no_flops
			reg [3:0] unused_logic;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					unused_logic <= sv2v_cast_EECFA(4'h9);
				else
					unused_logic <= mubi_i;
			assign mubi = sv2v_cast_4(mubi_i);
		end
	endgenerate
	genvar _gv_j_2;
	generate
		for (_gv_j_2 = 0; _gv_j_2 < NumCopies; _gv_j_2 = _gv_j_2 + 1) begin : gen_buffs
			localparam j = _gv_j_2;
			wire [3:0] mubi_out;
			genvar _gv_k_12;
			for (_gv_k_12 = 0; _gv_k_12 < prim_mubi_pkg_MuBi4Width; _gv_k_12 = _gv_k_12 + 1) begin : gen_bits
				localparam k = _gv_k_12;
				prim_buf u_prim_buf(
					.in_i(mubi[k]),
					.out_o(mubi_out[k])
				);
			end
			assign mubi_o[j * prim_mubi_pkg_MuBi4Width+:prim_mubi_pkg_MuBi4Width] = sv2v_cast_EECFA(mubi_out);
		end
	endgenerate
endmodule
module prim_ram_1p_adv (
	clk_i,
	rst_ni,
	req_i,
	write_i,
	addr_i,
	wdata_i,
	wmask_i,
	rdata_o,
	rvalid_o,
	rerror_o,
	cfg_i,
	cfg_o,
	alert_o
);
	reg _sv2v_0;
	parameter signed [31:0] Depth = 512;
	parameter signed [31:0] InstDepth = Depth;
	parameter signed [31:0] Width = 32;
	parameter signed [31:0] DataBitsPerMask = 1;
	parameter MemInitFile = "";
	parameter [0:0] EnableECC = 0;
	parameter [0:0] EnableParity = 0;
	parameter [0:0] EnableInputPipeline = 0;
	parameter [0:0] EnableOutputPipeline = 0;
	parameter [0:0] HammingECC = 0;
	function automatic integer prim_util_pkg_vbits;
		input integer value;
		prim_util_pkg_vbits = (value == 1 ? 1 : $clog2(value));
	endfunction
	localparam signed [31:0] Aw = prim_util_pkg_vbits(Depth);
	function automatic integer prim_util_pkg_ceil_div;
		input integer dividend;
		input integer divisor;
		prim_util_pkg_ceil_div = ((dividend % divisor) != 0 ? (dividend / divisor) + 1 : dividend / divisor);
	endfunction
	localparam signed [31:0] NumRamInst = prim_util_pkg_ceil_div(Depth, InstDepth);
	localparam signed [31:0] InstAw = prim_util_pkg_vbits(InstDepth);
	input clk_i;
	input rst_ni;
	input req_i;
	input write_i;
	input [Aw - 1:0] addr_i;
	input [Width - 1:0] wdata_i;
	input [Width - 1:0] wmask_i;
	output wire [Width - 1:0] rdata_o;
	output wire rvalid_o;
	output wire [1:0] rerror_o;
	localparam [31:0] prim_ram_1p_pkg_Ram1pReqWidth = 32'd13;
	input wire [(NumRamInst * prim_ram_1p_pkg_Ram1pReqWidth) - 1:0] cfg_i;
	localparam [31:0] prim_ram_1p_pkg_Ram1pRspWidth = 32'd1;
	output wire [(NumRamInst * prim_ram_1p_pkg_Ram1pRspWidth) - 1:0] cfg_o;
	output wire alert_o;
	localparam signed [31:0] ParWidth = (EnableParity ? Width / 8 : (!EnableECC ? 0 : (Width <= 4 ? 4 : (Width <= 11 ? 5 : (Width <= 26 ? 6 : (Width <= 57 ? 7 : (Width <= 120 ? 8 : 8)))))));
	localparam signed [31:0] TotalWidth = Width + ParWidth;
	localparam signed [31:0] LocalDataBitsPerMask = (EnableParity ? 9 : (EnableECC ? TotalWidth : DataBitsPerMask));
	localparam signed [31:0] prim_mubi_pkg_MuBi4Width = 4;
	reg [3:0] req_q;
	wire [3:0] req_d;
	wire [3:0] req_buf_d;
	wire [3:0] req_buf_b_d;
	wire req_q_b;
	reg [3:0] write_q;
	wire [3:0] write_d;
	wire [3:0] write_buf_d;
	wire [3:0] write_buf_b_d;
	wire write_q_b;
	reg [Aw - 1:0] addr_q;
	wire [Aw - 1:0] addr_d;
	reg [TotalWidth - 1:0] wdata_q;
	reg [TotalWidth - 1:0] wdata_d;
	reg [TotalWidth - 1:0] wmask_q;
	reg [TotalWidth - 1:0] wmask_d;
	reg [3:0] rvalid_q;
	wire [3:0] rvalid_d;
	reg [3:0] rvalid_sram_q;
	wire [3:0] rvalid_sram_d;
	reg [Width - 1:0] rdata_q;
	reg [Width - 1:0] rdata_d;
	reg [TotalWidth - 1:0] rdata_sram;
	reg [1:0] rerror_q;
	reg [1:0] rerror_d;
	function automatic [3:0] sv2v_cast_EECFA;
		input reg [3:0] inp;
		sv2v_cast_EECFA = inp;
	endfunction
	function automatic prim_mubi_pkg_mubi4_test_true_loose;
		input reg [3:0] val;
		prim_mubi_pkg_mubi4_test_true_loose = sv2v_cast_EECFA(4'h9) != val;
	endfunction
	assign req_q_b = prim_mubi_pkg_mubi4_test_true_loose(req_q);
	assign write_q_b = prim_mubi_pkg_mubi4_test_true_loose(write_q);
	reg [NumRamInst - 1:0] inst_req_d;
	reg [NumRamInst - 1:0] inst_req_q;
	reg [NumRamInst - 1:0] rvalid_inst;
	wire [InstAw - 1:0] inst_addr;
	wire [(NumRamInst * Width) - 1:0] inst_rdata;
	assign inst_addr = addr_q[InstAw - 1:0];
	generate
		if (NumRamInst == 1) begin : gen_single_inst_req
			wire [1:1] sv2v_tmp_3FCAE;
			assign sv2v_tmp_3FCAE = req_q_b;
			always @(*) inst_req_d[0] = sv2v_tmp_3FCAE;
		end
		else begin : gen_multi_inst_req
			always @(*) begin
				if (_sv2v_0)
					;
				inst_req_d = 1'sb0;
				begin : sv2v_autoblock_1
					reg signed [31:0] i;
					for (i = 0; i < NumRamInst; i = i + 1)
						if (req_q_b && (i == addr_q[Aw - 1:InstAw]))
							inst_req_d[i] = 1'b1;
				end
			end
		end
	endgenerate
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			inst_req_q <= 1'sb0;
		else
			inst_req_q <= inst_req_d;
	genvar _gv_i_7;
	generate
		for (_gv_i_7 = 0; _gv_i_7 < NumRamInst; _gv_i_7 = _gv_i_7 + 1) begin : gen_ram_inst
			localparam i = _gv_i_7;
			prim_ram_1p #(
				.MemInitFile(MemInitFile),
				.Width(TotalWidth),
				.Depth(InstDepth),
				.DataBitsPerMask(LocalDataBitsPerMask)
			) u_mem(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.req_i(inst_req_d[i]),
				.write_i(write_q_b),
				.addr_i(inst_addr),
				.wdata_i(wdata_q),
				.wmask_i(wmask_q),
				.rdata_o(inst_rdata[i * Width+:Width]),
				.cfg_i(cfg_i[i * prim_ram_1p_pkg_Ram1pReqWidth+:prim_ram_1p_pkg_Ram1pReqWidth]),
				.cfg_o(cfg_o[i * prim_ram_1p_pkg_Ram1pRspWidth+:prim_ram_1p_pkg_Ram1pRspWidth])
			);
		end
	endgenerate
	function automatic [3:0] prim_mubi_pkg_mubi4_and;
		input reg [3:0] a;
		input reg [3:0] b;
		input reg [3:0] act;
		reg [3:0] a_in;
		reg [3:0] b_in;
		reg [3:0] act_in;
		reg [3:0] out;
		begin
			a_in = a;
			b_in = b;
			act_in = act;
			begin : sv2v_autoblock_2
				reg signed [31:0] k;
				for (k = 0; k < prim_mubi_pkg_MuBi4Width; k = k + 1)
					if (act_in[k])
						out[k] = a_in[k] && b_in[k];
					else
						out[k] = a_in[k] || b_in[k];
			end
			prim_mubi_pkg_mubi4_and = sv2v_cast_EECFA(out);
		end
	endfunction
	function automatic [3:0] prim_mubi_pkg_mubi4_and_hi;
		input reg [3:0] a;
		input reg [3:0] b;
		prim_mubi_pkg_mubi4_and_hi = prim_mubi_pkg_mubi4_and(a, b, sv2v_cast_EECFA(4'h6));
	endfunction
	function automatic [3:0] prim_mubi_pkg_mubi4_bool_to_mubi;
		input reg val;
		prim_mubi_pkg_mubi4_bool_to_mubi = (val ? sv2v_cast_EECFA(4'h6) : sv2v_cast_EECFA(4'h9));
	endfunction
	function automatic prim_mubi_pkg_mubi4_test_true_strict;
		input reg [3:0] val;
		prim_mubi_pkg_mubi4_test_true_strict = sv2v_cast_EECFA(4'h6) == val;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		rdata_sram = 1'sb0;
		begin : sv2v_autoblock_3
			reg signed [31:0] i;
			for (i = 0; i < NumRamInst; i = i + 1)
				begin
					rvalid_inst[i] = prim_mubi_pkg_mubi4_test_true_strict(prim_mubi_pkg_mubi4_and_hi(prim_mubi_pkg_mubi4_bool_to_mubi(inst_req_q[i]), rvalid_sram_q));
					if (rvalid_inst[i])
						rdata_sram = inst_rdata[i * Width+:Width];
				end
		end
	end
	assign rvalid_sram_d = prim_mubi_pkg_mubi4_and_hi(req_q, sv2v_cast_EECFA(~write_q));
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			rvalid_sram_q <= sv2v_cast_EECFA(4'h9);
		else
			rvalid_sram_q <= rvalid_sram_d;
	assign req_d = prim_mubi_pkg_mubi4_bool_to_mubi(req_i);
	assign write_d = prim_mubi_pkg_mubi4_bool_to_mubi(write_i);
	assign addr_d = addr_i;
	assign rvalid_o = prim_mubi_pkg_mubi4_test_true_loose(rvalid_q);
	assign rdata_o = rdata_q;
	assign rerror_o = rerror_q;
	prim_buf #(.Width(prim_mubi_pkg_MuBi4Width)) u_req_d_buf(
		.in_i(req_d),
		.out_o(req_buf_b_d)
	);
	assign req_buf_d = sv2v_cast_EECFA(req_buf_b_d);
	prim_buf #(.Width(prim_mubi_pkg_MuBi4Width)) u_write_d_buf(
		.in_i(write_d),
		.out_o(write_buf_b_d)
	);
	assign write_buf_d = sv2v_cast_EECFA(write_buf_b_d);
	generate
		if ((EnableParity == 0) && EnableECC) begin : gen_secded
			wire unused_wmask;
			assign unused_wmask = ^wmask_i;
			wire [TotalWidth:1] sv2v_tmp_93EFC;
			assign sv2v_tmp_93EFC = {TotalWidth {1'b1}};
			always @(*) wmask_d = sv2v_tmp_93EFC;
			if (Width == 16) begin : gen_secded_22_16
				if (HammingECC) begin : gen_hamming
					wire [TotalWidth:1] sv2v_tmp_u_enc_data_o;
					always @(*) wdata_d = sv2v_tmp_u_enc_data_o;
					prim_secded_inv_hamming_22_16_enc u_enc(
						.data_i(wdata_i),
						.data_o(sv2v_tmp_u_enc_data_o)
					);
					wire [Width * 1:1] sv2v_tmp_u_dec_data_o;
					always @(*) rdata_d[0+:Width] = sv2v_tmp_u_dec_data_o;
					wire [2:1] sv2v_tmp_u_dec_err_o;
					always @(*) rerror_d = sv2v_tmp_u_dec_err_o;
					prim_secded_inv_hamming_22_16_dec u_dec(
						.data_i(rdata_sram),
						.data_o(sv2v_tmp_u_dec_data_o),
						.syndrome_o(),
						.err_o(sv2v_tmp_u_dec_err_o)
					);
				end
				else begin : gen_hsiao
					wire [TotalWidth:1] sv2v_tmp_u_enc_data_o;
					always @(*) wdata_d = sv2v_tmp_u_enc_data_o;
					prim_secded_inv_22_16_enc u_enc(
						.data_i(wdata_i),
						.data_o(sv2v_tmp_u_enc_data_o)
					);
					wire [Width * 1:1] sv2v_tmp_u_dec_data_o;
					always @(*) rdata_d[0+:Width] = sv2v_tmp_u_dec_data_o;
					wire [2:1] sv2v_tmp_u_dec_err_o;
					always @(*) rerror_d = sv2v_tmp_u_dec_err_o;
					prim_secded_inv_22_16_dec u_dec(
						.data_i(rdata_sram),
						.data_o(sv2v_tmp_u_dec_data_o),
						.syndrome_o(),
						.err_o(sv2v_tmp_u_dec_err_o)
					);
				end
			end
			else if (Width == 32) begin : gen_secded_39_32
				if (HammingECC) begin : gen_hamming
					wire [TotalWidth:1] sv2v_tmp_u_enc_data_o;
					always @(*) wdata_d = sv2v_tmp_u_enc_data_o;
					prim_secded_inv_hamming_39_32_enc u_enc(
						.data_i(wdata_i),
						.data_o(sv2v_tmp_u_enc_data_o)
					);
					wire [Width * 1:1] sv2v_tmp_u_dec_data_o;
					always @(*) rdata_d[0+:Width] = sv2v_tmp_u_dec_data_o;
					wire [2:1] sv2v_tmp_u_dec_err_o;
					always @(*) rerror_d = sv2v_tmp_u_dec_err_o;
					prim_secded_inv_hamming_39_32_dec u_dec(
						.data_i(rdata_sram),
						.data_o(sv2v_tmp_u_dec_data_o),
						.syndrome_o(),
						.err_o(sv2v_tmp_u_dec_err_o)
					);
				end
				else begin : gen_hsiao
					wire [TotalWidth:1] sv2v_tmp_u_enc_data_o;
					always @(*) wdata_d = sv2v_tmp_u_enc_data_o;
					prim_secded_inv_39_32_enc u_enc(
						.data_i(wdata_i),
						.data_o(sv2v_tmp_u_enc_data_o)
					);
					wire [Width * 1:1] sv2v_tmp_u_dec_data_o;
					always @(*) rdata_d[0+:Width] = sv2v_tmp_u_dec_data_o;
					wire [2:1] sv2v_tmp_u_dec_err_o;
					always @(*) rerror_d = sv2v_tmp_u_dec_err_o;
					prim_secded_inv_39_32_dec u_dec(
						.data_i(rdata_sram),
						.data_o(sv2v_tmp_u_dec_data_o),
						.syndrome_o(),
						.err_o(sv2v_tmp_u_dec_err_o)
					);
				end
			end
		end
		else if (EnableParity) begin : gen_byte_parity
			always @(*) begin : p_parity
				if (_sv2v_0)
					;
				rerror_d = 1'sb0;
				begin : sv2v_autoblock_4
					reg signed [31:0] i;
					for (i = 0; i < (Width / 8); i = i + 1)
						begin
							wmask_d[i * 9+:8] = wmask_i[i * 8+:8];
							wdata_d[i * 9+:8] = wdata_i[i * 8+:8];
							rdata_d[i * 8+:8] = rdata_sram[i * 9+:8];
							wdata_d[(i * 9) + 8] = ~(^wdata_i[i * 8+:8]);
							wmask_d[(i * 9) + 8] = &wmask_i[i * 8+:8];
							rerror_d[1] = rerror_d[1] | ~(^{rdata_sram[i * 9+:8], rdata_sram[(i * 9) + 8]});
						end
				end
			end
		end
		else begin : gen_nosecded_noparity
			wire [TotalWidth:1] sv2v_tmp_37F44;
			assign sv2v_tmp_37F44 = wmask_i;
			always @(*) wmask_d = sv2v_tmp_37F44;
			wire [TotalWidth:1] sv2v_tmp_1BDC4;
			assign sv2v_tmp_1BDC4 = wdata_i;
			always @(*) wdata_d = sv2v_tmp_1BDC4;
			wire [Width:1] sv2v_tmp_97DCE;
			assign sv2v_tmp_97DCE = rdata_sram[0+:Width];
			always @(*) rdata_d = sv2v_tmp_97DCE;
			wire [2:1] sv2v_tmp_D120E;
			assign sv2v_tmp_D120E = 1'sb0;
			always @(*) rerror_d = sv2v_tmp_D120E;
		end
	endgenerate
	assign rvalid_d = rvalid_sram_q;
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	generate
		if (EnableInputPipeline) begin : gen_regslice_input
			if (EnableECC || EnableParity) begin : gen_prim_flop
				wire [4:1] sv2v_tmp_u_write_flop_q_o;
				always @(*) {write_q} = sv2v_tmp_u_write_flop_q_o;
				prim_flop #(
					.Width(prim_mubi_pkg_MuBi4Width),
					.ResetValue(sv2v_cast_4(sv2v_cast_EECFA(4'h9)))
				) u_write_flop(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.d_i(sv2v_cast_4(write_buf_d)),
					.q_o(sv2v_tmp_u_write_flop_q_o)
				);
				wire [4:1] sv2v_tmp_u_req_flop_q_o;
				always @(*) {req_q} = sv2v_tmp_u_req_flop_q_o;
				prim_flop #(
					.Width(prim_mubi_pkg_MuBi4Width),
					.ResetValue(sv2v_cast_4(sv2v_cast_EECFA(4'h9)))
				) u_req_flop(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.d_i(sv2v_cast_4(req_buf_d)),
					.q_o(sv2v_tmp_u_req_flop_q_o)
				);
			end
			else begin : gen_no_prim_flop
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni) begin
						write_q <= sv2v_cast_EECFA(4'h9);
						req_q <= sv2v_cast_EECFA(4'h9);
					end
					else begin
						write_q <= write_buf_d;
						req_q <= req_buf_d;
					end
			end
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					addr_q <= 1'sb0;
					wdata_q <= 1'sb0;
					wmask_q <= 1'sb0;
				end
				else begin
					addr_q <= addr_d;
					wdata_q <= wdata_d;
					wmask_q <= wmask_d;
				end
		end
		else begin : gen_dirconnect_input
			wire [4:1] sv2v_tmp_EB9D2;
			assign sv2v_tmp_EB9D2 = req_buf_d;
			always @(*) req_q = sv2v_tmp_EB9D2;
			wire [4:1] sv2v_tmp_793D6;
			assign sv2v_tmp_793D6 = write_buf_d;
			always @(*) write_q = sv2v_tmp_793D6;
			wire [Aw:1] sv2v_tmp_D98D2;
			assign sv2v_tmp_D98D2 = addr_d;
			always @(*) addr_q = sv2v_tmp_D98D2;
			wire [TotalWidth:1] sv2v_tmp_A9AFC;
			assign sv2v_tmp_A9AFC = wdata_d;
			always @(*) wdata_q = sv2v_tmp_A9AFC;
			wire [TotalWidth:1] sv2v_tmp_7467C;
			assign sv2v_tmp_7467C = wmask_d;
			always @(*) wmask_q = sv2v_tmp_7467C;
		end
		if (EnableOutputPipeline) begin : gen_regslice_output
			if (EnableECC || EnableParity) begin : gen_prim_rvalid_flop
				wire [4:1] sv2v_tmp_u_rvalid_flop_q_o;
				always @(*) {rvalid_q} = sv2v_tmp_u_rvalid_flop_q_o;
				prim_flop #(
					.Width(prim_mubi_pkg_MuBi4Width),
					.ResetValue(sv2v_cast_4(sv2v_cast_EECFA(4'h9)))
				) u_rvalid_flop(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.d_i(sv2v_cast_4(rvalid_d)),
					.q_o(sv2v_tmp_u_rvalid_flop_q_o)
				);
			end
			else begin : gen_no_prim_rvalid_flop
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						rvalid_q <= sv2v_cast_EECFA(4'h9);
					else
						rvalid_q <= rvalid_d;
			end
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					rdata_q <= 1'sb0;
					rerror_q <= 1'sb0;
				end
				else begin
					rdata_q <= rdata_d;
					rerror_q <= rerror_d & {2 {prim_mubi_pkg_mubi4_test_true_loose(rvalid_d)}};
				end
		end
		else begin : gen_dirconnect_output
			wire [4:1] sv2v_tmp_970DE;
			assign sv2v_tmp_970DE = rvalid_d;
			always @(*) rvalid_q = sv2v_tmp_970DE;
			wire [Width:1] sv2v_tmp_5ED9C;
			assign sv2v_tmp_5ED9C = rdata_d;
			always @(*) rdata_q = sv2v_tmp_5ED9C;
			wire [2:1] sv2v_tmp_DE00A;
			assign sv2v_tmp_DE00A = rerror_d & {2 {prim_mubi_pkg_mubi4_test_true_loose(rvalid_d)}};
			always @(*) rerror_q = sv2v_tmp_DE00A;
		end
	endgenerate
	function automatic prim_mubi_pkg_mubi4_test_invalid;
		input reg [3:0] val;
		prim_mubi_pkg_mubi4_test_invalid = ~(|{((sv2v_cast_EECFA(4'h6) ^ (val ^ val)) === (val ^ (sv2v_cast_EECFA(4'h6) ^ sv2v_cast_EECFA(4'h6)))) & ((((val ^ val) ^ (sv2v_cast_EECFA(4'h6) ^ sv2v_cast_EECFA(4'h6))) === (sv2v_cast_EECFA(4'h6) ^ sv2v_cast_EECFA(4'h6))) | 1'bx), ((sv2v_cast_EECFA(4'h9) ^ (val ^ val)) === (val ^ (sv2v_cast_EECFA(4'h9) ^ sv2v_cast_EECFA(4'h9)))) & ((((val ^ val) ^ (sv2v_cast_EECFA(4'h9) ^ sv2v_cast_EECFA(4'h9))) === (sv2v_cast_EECFA(4'h9) ^ sv2v_cast_EECFA(4'h9))) | 1'bx)});
	endfunction
	assign alert_o = ((prim_mubi_pkg_mubi4_test_invalid(req_q) | prim_mubi_pkg_mubi4_test_invalid(write_q)) | prim_mubi_pkg_mubi4_test_invalid(rvalid_q)) | prim_mubi_pkg_mubi4_test_invalid(rvalid_sram_q);
	initial _sv2v_0 = 0;
endmodule
module ibex_cheriot_ex (
	clk_i,
	rst_ni,
	cheriot_enable_i,
	debug_mode_i,
	fwd_we_i,
	fwd_waddr_i,
	fwd_wdata_i,
	fwd_wcap_i,
	rf_raddr_a_i,
	rf_rdata_a_i,
	rf_rcap_a_i,
	rf_raddr_b_i,
	rf_rdata_b_i,
	rf_rcap_b_i,
	rf_waddr_i,
	pcc_cap_i,
	pcc_cap_o,
	pc_id_i,
	branch_req_o,
	branch_req_spec_o,
	branch_target_o,
	cheriot_exec_id_i,
	instr_first_cycle_i,
	instr_valid_i,
	instr_is_cheriot_i,
	instr_is_rv32lsu_i,
	instr_is_compressed_i,
	cheriot_imm12_i,
	cheriot_imm20_i,
	cheriot_imm21_i,
	cheriot_cs2_dec_i,
	cheriot_operator_i,
	cheriot_cap_field_sel_i,
	cheriot_adder_a_sel_i,
	cheriot_adder_b_sel_i,
	cheriot_setaddr_sel_i,
	cheriot_setbounds_sel_i,
	cheriot_rf_we_o,
	result_data_o,
	result_cap_o,
	cheriot_ex_valid_o,
	cheriot_ex_err_o,
	cheriot_ex_err_info_o,
	cheriot_wb_err_o,
	cheriot_wb_err_info_o,
	lsu_req_o,
	lsu_cheriot_err_o,
	lsu_is_cap_o,
	lsu_lc_clrperm_o,
	lsu_we_o,
	lsu_addr_o,
	lsu_type_o,
	lsu_wdata_o,
	lsu_wcap_o,
	lsu_sign_ext_o,
	addr_incr_req_i,
	addr_last_i,
	rv32_lsu_req_i,
	rv32_lsu_we_i,
	rv32_lsu_type_i,
	rv32_lsu_wdata_i,
	rv32_lsu_sign_ext_i,
	rv32_lsu_addr_i,
	rv32_addr_incr_req_o,
	rv32_addr_last_o,
	csr_rdata_i,
	csr_rcap_i,
	csr_mstatus_mie_i,
	csr_access_o,
	csr_addr_o,
	csr_wdata_o,
	csr_wcap_o,
	csr_op_o,
	csr_op_en_o,
	csr_set_mie_o,
	csr_clr_mie_o,
	csr_mshwm_i,
	csr_mshwmb_i,
	csr_mshwm_set_o,
	csr_mshwm_new_o,
	csr_dbg_tclr_fault_i
);
	reg _sv2v_0;
	parameter [0:0] WritebackStage = 1'b0;
	input wire clk_i;
	input wire rst_ni;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	input wire debug_mode_i;
	input wire fwd_we_i;
	input wire [4:0] fwd_waddr_i;
	input wire [31:0] fwd_wdata_i;
	localparam [31:0] ibex_cheriot_pkg_CBOUND_W = 9;
	localparam [31:0] ibex_cheriot_pkg_CEXP_W = 4;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_W = 6;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_W = 3;
	input wire [34:0] fwd_wcap_i;
	input wire [4:0] rf_raddr_a_i;
	input wire [31:0] rf_rdata_a_i;
	input wire [34:0] rf_rcap_a_i;
	input wire [4:0] rf_raddr_b_i;
	input wire [31:0] rf_rdata_b_i;
	input wire [34:0] rf_rcap_b_i;
	input wire [4:0] rf_waddr_i;
	localparam [31:0] ibex_cheriot_pkg_ADDR_W = 32;
	input wire [111:0] pcc_cap_i;
	output reg [111:0] pcc_cap_o;
	input wire [31:0] pc_id_i;
	output wire branch_req_o;
	output wire branch_req_spec_o;
	output reg [31:0] branch_target_o;
	input wire cheriot_exec_id_i;
	input wire instr_first_cycle_i;
	input wire instr_valid_i;
	input wire instr_is_cheriot_i;
	input wire instr_is_rv32lsu_i;
	input wire instr_is_compressed_i;
	input wire [11:0] cheriot_imm12_i;
	input wire [19:0] cheriot_imm20_i;
	input wire [20:0] cheriot_imm21_i;
	input wire [4:0] cheriot_cs2_dec_i;
	input wire [25:0] cheriot_operator_i;
	input wire [2:0] cheriot_cap_field_sel_i;
	input wire [2:0] cheriot_adder_a_sel_i;
	input wire [1:0] cheriot_adder_b_sel_i;
	input wire [2:0] cheriot_setaddr_sel_i;
	input wire [2:0] cheriot_setbounds_sel_i;
	output wire cheriot_rf_we_o;
	output reg [31:0] result_data_o;
	output reg [34:0] result_cap_o;
	output wire cheriot_ex_valid_o;
	output wire cheriot_ex_err_o;
	output wire [11:0] cheriot_ex_err_info_o;
	output wire cheriot_wb_err_o;
	output wire [15:0] cheriot_wb_err_info_o;
	output wire lsu_req_o;
	output wire lsu_cheriot_err_o;
	output wire lsu_is_cap_o;
	output wire [2:0] lsu_lc_clrperm_o;
	output wire lsu_we_o;
	output wire [31:0] lsu_addr_o;
	output wire [1:0] lsu_type_o;
	output wire [31:0] lsu_wdata_o;
	output wire [34:0] lsu_wcap_o;
	output wire lsu_sign_ext_o;
	input wire addr_incr_req_i;
	input wire [31:0] addr_last_i;
	input wire rv32_lsu_req_i;
	input wire rv32_lsu_we_i;
	input wire [1:0] rv32_lsu_type_i;
	input wire [31:0] rv32_lsu_wdata_i;
	input wire rv32_lsu_sign_ext_i;
	input wire [31:0] rv32_lsu_addr_i;
	output wire rv32_addr_incr_req_o;
	output wire [31:0] rv32_addr_last_o;
	input wire [31:0] csr_rdata_i;
	input wire [34:0] csr_rcap_i;
	input wire csr_mstatus_mie_i;
	output reg csr_access_o;
	output reg [4:0] csr_addr_o;
	output reg [31:0] csr_wdata_o;
	output reg [34:0] csr_wcap_o;
	output reg [4:0] csr_op_o;
	output wire csr_op_en_o;
	output wire csr_set_mie_o;
	output wire csr_clr_mie_o;
	input wire [31:0] csr_mshwm_i;
	input wire [31:0] csr_mshwmb_i;
	output wire csr_mshwm_set_o;
	output wire [31:0] csr_mshwm_new_o;
	input wire csr_dbg_tclr_fault_i;
	wire cheriot_lsu_req;
	wire cheriot_lsu_we;
	wire [31:0] cheriot_lsu_addr;
	wire [31:0] cheriot_lsu_wdata;
	wire [34:0] cheriot_lsu_wcap;
	wire cheriot_lsu_err;
	wire cheriot_lsu_is_cap;
	wire [31:0] rf_rdata_a;
	reg [31:0] rf_rdata_ng_a;
	wire [31:0] rf_rdata_b;
	reg [31:0] rf_rdata_ng_b;
	wire [34:0] rf_rcap_a;
	reg [34:0] rf_rcap_ng_a;
	wire [34:0] rf_rcap_b;
	reg [34:0] rf_rcap_ng_b;
	wire [111:0] rf_fullcap_a;
	wire [111:0] rf_fullcap_b;
	reg [34:0] csc_wcap;
	wire is_load_cap;
	wire is_store_cap;
	wire is_cap;
	reg addr_bound_vio;
	reg perm_vio;
	reg perm_vio_slc;
	wire rv32_lsu_err;
	reg addr_bound_vio_rv32;
	reg perm_vio_rv32;
	localparam [31:0] ibex_cheriot_pkg_W_PVIO = 8;
	reg [7:0] perm_vio_vec;
	reg [7:0] perm_vio_vec_rv32;
	wire [31:0] cs1_addr_plusimm;
	wire [31:0] cs1_imm;
	reg [31:0] addr_result;
	reg cheriot_rf_we_raw;
	reg branch_req_raw;
	reg branch_req_spec_raw;
	reg csr_set_mie_raw;
	reg csr_clr_mie_raw;
	reg cheriot_ex_valid_raw;
	reg cheriot_ex_err_raw;
	reg csr_op_en_raw;
	reg cheriot_wb_err_raw;
	reg cheriot_wb_err_q;
	wire cheriot_wb_err_d;
	wire [2:0] cheriot_lsu_lc_clrperm;
	reg lc_cglg;
	reg lc_csdlm;
	reg lc_ctag;
	wire [31:0] pc_id_nxt;
	reg [111:0] setaddr1_outcap;
	reg [111:0] setbounds_outcap;
	reg [111:0] setbounds_rndn_outcap;
	reg [175:0] setbounds_result;
	reg [31:0] setbounds_maska;
	reg [31:0] setbounds_rlen;
	reg [15:0] cheriot_wb_err_info_q;
	reg [15:0] cheriot_wb_err_info_d;
	reg [4:0] cheriot_err_cause;
	reg [4:0] rv32_err_cause;
	wire [31:0] cpu_lsu_addr;
	wire [31:0] cpu_lsu_wdata;
	wire cpu_lsu_we;
	wire cpu_lsu_cheriot_err;
	wire cpu_lsu_is_cap;
	reg illegal_scr_addr;
	reg scr_legalization;
	reg [111:0] tfcap;
	reg [11:0] pmask;
	reg clr_sealed;
	reg instr_fault;
	reg is_write;
	reg [34:0] trcap;
	reg [2:0] seal_type;
	reg [31:0] tmp32a;
	reg [31:0] tmp32b;
	reg [111:0] tfcap1;
	reg [31:0] taddr1;
	reg [31:0] newlen;
	reg req_exact;
	reg [31:0] tmp_addr;
	reg [111:0] tfcap3;
	reg [31:0] rv32_top_offset;
	reg [32:0] rv32_top_bound;
	reg [31:0] rv32_base_bound;
	reg [31:0] rv32_base_chkaddr;
	reg rv32_top_vio;
	reg rv32_base_vio;
	reg [32:0] rv32_top_chkaddr;
	reg rv32_top_size_ok;
	reg [32:0] chk_top_bound;
	reg [31:0] chk_base_bound;
	reg [31:0] chk_base_chkaddr;
	reg [32:0] chk_top_chkaddr;
	reg chk_top_vio;
	reg chk_base_vio;
	reg chk_top_equal;
	reg chk_cs2_bad_type;
	reg chk_cs1_otype_0;
	reg chk_cs1_otype_1;
	reg chk_cs1_otype_45;
	reg chk_cs1_otype_23;
	always @(*) begin : fwd_data_merger
		if (_sv2v_0)
			;
		if (((rf_raddr_a_i == fwd_waddr_i) && fwd_we_i) && |rf_raddr_a_i) begin
			rf_rdata_ng_a = fwd_wdata_i;
			rf_rcap_ng_a = fwd_wcap_i;
		end
		else begin
			rf_rdata_ng_a = rf_rdata_a_i;
			rf_rcap_ng_a = rf_rcap_a_i;
		end
		if (((rf_raddr_b_i == fwd_waddr_i) && fwd_we_i) && |rf_raddr_b_i) begin
			rf_rdata_ng_b = fwd_wdata_i;
			rf_rcap_ng_b = fwd_wcap_i;
		end
		else begin
			rf_rdata_ng_b = rf_rdata_b_i;
			rf_rcap_ng_b = rf_rcap_b_i;
		end
	end
	function automatic [5:0] sv2v_cast_11B4E;
		input reg [5:0] inp;
		sv2v_cast_11B4E = inp;
	endfunction
	function automatic [2:0] sv2v_cast_A8DF2;
		input reg [2:0] inp;
		sv2v_cast_A8DF2 = inp;
	endfunction
	function automatic [3:0] sv2v_cast_C8DD4;
		input reg [3:0] inp;
		sv2v_cast_C8DD4 = inp;
	endfunction
	function automatic [8:0] sv2v_cast_B2D65;
		input reg [8:0] inp;
		sv2v_cast_B2D65 = inp;
	endfunction
	localparam [34:0] ibex_cheriot_pkg_NULL_CAP = {4'b0000, sv2v_cast_11B4E(1'sb0), sv2v_cast_A8DF2(1'sb0), sv2v_cast_C8DD4(1'sb0), sv2v_cast_B2D65(1'sb0), sv2v_cast_B2D65(1'sb0)};
	assign rf_rcap_a = (instr_is_cheriot_i | instr_is_rv32lsu_i ? rf_rcap_ng_a : ibex_cheriot_pkg_NULL_CAP);
	assign rf_rdata_a = (instr_is_cheriot_i | instr_is_rv32lsu_i ? rf_rdata_ng_a : 32'h00000000);
	assign rf_rcap_b = (instr_is_cheriot_i ? rf_rcap_ng_b : ibex_cheriot_pkg_NULL_CAP);
	assign rf_rdata_b = (instr_is_cheriot_i ? rf_rdata_ng_b : 32'h00000000);
	localparam [31:0] ibex_cheriot_pkg_EXP_W = 5;
	function automatic [32:0] ibex_cheriot_pkg_cheriot_expand_bound33;
		input reg [8:0] mant;
		input reg [1:0] cor;
		input reg [4:0] exp5;
		input reg [31:0] addr;
		reg [32:0] cor_val;
		reg [32:0] mask;
		reg [32:0] bound;
		reg [32:0] mant_ext;
		begin
			if (cor[1])
				cor_val = {33 {1'b1}};
			else
				cor_val = {32'h00000000, cor[0]};
			cor_val = (cor_val << exp5) << ibex_cheriot_pkg_CBOUND_W;
			mask = (33'h1ffffffff << exp5) << ibex_cheriot_pkg_CBOUND_W;
			bound = ({1'b0, addr} & mask) + cor_val;
			mant_ext = {24'h000000, mant};
			bound = bound | (mant_ext << exp5);
			ibex_cheriot_pkg_cheriot_expand_bound33 = bound;
		end
	endfunction
	localparam [3:0] ibex_cheriot_pkg_MAXCEXP = 4'd15;
	localparam [4:0] ibex_cheriot_pkg_MAXEXP = 5'd24;
	function automatic [4:0] ibex_cheriot_pkg_cheriot_expand_exp;
		input reg [3:0] cexp;
		ibex_cheriot_pkg_cheriot_expand_exp = (cexp == ibex_cheriot_pkg_MAXCEXP ? ibex_cheriot_pkg_MAXEXP : {1'b0, cexp});
	endfunction
	localparam [11:0] ibex_cheriot_pkg_PERM_EXE_IMSK = 12'h160;
	localparam [11:0] ibex_cheriot_pkg_PERM_MDO_IMSK = 12'h000;
	localparam [11:0] ibex_cheriot_pkg_PERM_MRO_IMSK = 12'h060;
	localparam [11:0] ibex_cheriot_pkg_PERM_MRW_IMSK = 12'h064;
	localparam [11:0] ibex_cheriot_pkg_PERM_MWO_IMSK = 12'h044;
	localparam [11:0] ibex_cheriot_pkg_PERM_SEA_IMSK = 12'h000;
	function automatic [11:0] ibex_cheriot_pkg_cheriot_expand_perms;
		input reg [5:0] cperms;
		reg [11:0] perms;
		begin
			perms = 1'sb0;
			if (cperms[4:3] == 2'b11) begin
				perms = ibex_cheriot_pkg_PERM_MRW_IMSK;
				perms[1] = cperms[0];
				perms[3] = cperms[1];
				perms[4] = cperms[2];
			end
			else if (cperms[4:2] == 3'b101) begin
				perms = ibex_cheriot_pkg_PERM_MRO_IMSK;
				perms[1] = cperms[0];
				perms[3] = cperms[1];
			end
			else if (cperms[4:0] == 5'b10000)
				perms = ibex_cheriot_pkg_PERM_MWO_IMSK;
			else if (cperms[4:2] == 3'b100) begin
				perms = ibex_cheriot_pkg_PERM_MDO_IMSK;
				perms[2] = cperms[0];
				perms[5] = cperms[1];
			end
			else if (cperms[4:3] == 2'b01) begin
				perms = ibex_cheriot_pkg_PERM_EXE_IMSK;
				perms[1] = cperms[0];
				perms[3] = cperms[1];
				perms[7] = cperms[2];
			end
			else if (cperms[4:3] == 2'b00) begin
				perms = ibex_cheriot_pkg_PERM_SEA_IMSK;
				perms[9] = cperms[0];
				perms[10] = cperms[1];
				perms[11] = cperms[2];
			end
			perms[0] = cperms[5];
			ibex_cheriot_pkg_cheriot_expand_perms = perms;
		end
	endfunction
	function automatic [1:0] ibex_cheriot_pkg_cheriot_get_base_correction;
		input reg [1:0] cap_cor;
		reg unused_top_cor_bit;
		begin
			unused_top_cor_bit = cap_cor[1];
			ibex_cheriot_pkg_cheriot_get_base_correction = {2 {cap_cor[0]}};
		end
	endfunction
	function automatic [1:0] ibex_cheriot_pkg_cheriot_get_top_correction;
		input reg [1:0] cap_cor;
		ibex_cheriot_pkg_cheriot_get_top_correction = {cap_cor[1] & cap_cor[0], cap_cor[1]};
	endfunction
	function automatic [31:0] sv2v_cast_32;
		input reg [31:0] inp;
		sv2v_cast_32 = inp;
	endfunction
	function automatic [111:0] ibex_cheriot_pkg_cheriot_decode_cap;
		input reg [34:0] cap;
		input reg [31:0] addr;
		reg [111:0] d;
		reg [4:0] exp5;
		begin
			exp5 = ibex_cheriot_pkg_cheriot_expand_exp(cap[21-:4]);
			d[34-:2] = cap[34-:2];
			d[32] = cap[32];
			d[31] = cap[31];
			d[30-:6] = cap[30-:6];
			d[24-:3] = cap[24-:3];
			d[21-:4] = cap[21-:4];
			d[17-:9] = cap[17-:9];
			d[8-:ibex_cheriot_pkg_CBOUND_W] = cap[8-:ibex_cheriot_pkg_CBOUND_W];
			d[46-:12] = ibex_cheriot_pkg_cheriot_expand_perms(cap[30-:6]);
			d[111-:33] = ibex_cheriot_pkg_cheriot_expand_bound33(cap[17-:9], ibex_cheriot_pkg_cheriot_get_top_correction(cap[34-:2]), exp5, addr);
			d[78-:32] = sv2v_cast_32(ibex_cheriot_pkg_cheriot_expand_bound33(cap[8-:ibex_cheriot_pkg_CBOUND_W], ibex_cheriot_pkg_cheriot_get_base_correction(cap[34-:2]), exp5, addr));
			ibex_cheriot_pkg_cheriot_decode_cap = d;
		end
	endfunction
	assign rf_fullcap_a = ibex_cheriot_pkg_cheriot_decode_cap(rf_rcap_a, rf_rdata_a);
	assign rf_fullcap_b = ibex_cheriot_pkg_cheriot_decode_cap(rf_rcap_b, rf_rdata_b);
	assign cheriot_rf_we_o = cheriot_rf_we_raw & cheriot_exec_id_i;
	assign branch_req_o = branch_req_raw & cheriot_exec_id_i;
	assign branch_req_spec_o = branch_req_spec_raw & cheriot_exec_id_i;
	assign csr_set_mie_o = csr_set_mie_raw & cheriot_exec_id_i;
	assign csr_clr_mie_o = csr_clr_mie_raw & cheriot_exec_id_i;
	assign csr_op_en_o = csr_op_en_raw & cheriot_exec_id_i;
	assign cheriot_ex_valid_o = cheriot_ex_valid_raw & cheriot_exec_id_i;
	assign cheriot_ex_err_o = (cheriot_ex_err_raw & cheriot_exec_id_i) & ~debug_mode_i;
	generate
		if (WritebackStage) begin : gen_err_wb_stage
			assign cheriot_wb_err_o = cheriot_wb_err_q;
		end
		else begin : gen_err_no_wb_stage
			assign cheriot_wb_err_o = cheriot_wb_err_d;
		end
	endgenerate
	assign cheriot_lsu_lc_clrperm = (debug_mode_i ? {3 {1'sb0}} : {lc_ctag, lc_csdlm, lc_cglg});
	localparam [4:0] ibex_cheriot_pkg_CHERIOT_SCR_MEPCC = 5'h1f;
	localparam [4:0] ibex_cheriot_pkg_CHERIOT_SCR_MTCC = 5'h1c;
	localparam [111:0] ibex_cheriot_pkg_NULL_DECODED_CAP = 112'b0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	localparam [2:0] ibex_cheriot_pkg_OTYPE_SENTRY_ID_BKWD = 3'd4;
	localparam [2:0] ibex_cheriot_pkg_OTYPE_SENTRY_ID_FWD = 3'd2;
	localparam [2:0] ibex_cheriot_pkg_OTYPE_SENTRY_IE_BKWD = 3'd5;
	localparam [2:0] ibex_cheriot_pkg_OTYPE_SENTRY_IE_FWD = 3'd3;
	localparam [31:0] ibex_cheriot_pkg_PERMS_W = 12;
	function automatic [31:0] ibex_cheriot_pkg_cheriot_cap_length;
		input reg [111:0] full_cap;
		reg [32:0] tmp33;
		reg [31:0] result;
		reg [111:0] unused_full_cap;
		begin
			unused_full_cap = full_cap;
			tmp33 = full_cap[111-:33] - {1'b0, full_cap[78-:32]};
			result = (tmp33[32] ? 32'hffffffff : tmp33[31:0]);
			ibex_cheriot_pkg_cheriot_cap_length = result;
		end
	endfunction
	localparam [31:0] ibex_cheriot_pkg_REGCAP_W = 35;
	function automatic [32:0] ibex_cheriot_pkg_cheriot_cap_to_mem;
		input reg [34:0] cap;
		reg [34:0] cap_bits;
		reg [1:0] unused_cap_corr;
		begin
			cap_bits = cap;
			unused_cap_corr = cap_bits[34:33];
			ibex_cheriot_pkg_cheriot_cap_to_mem = cap_bits[32:0];
		end
	endfunction
	function automatic ibex_cheriot_pkg_cheriot_caps_equal;
		input reg [111:0] cap_a;
		input reg [111:0] cap_b;
		input reg [31:0] addr_a;
		input reg [31:0] addr_b;
		reg [111:0] unused_cap_a;
		reg [111:0] unused_cap_b;
		begin
			unused_cap_a = cap_a;
			unused_cap_b = cap_b;
			ibex_cheriot_pkg_cheriot_caps_equal = (((((((cap_a[32] == cap_b[32]) && (cap_a[17-:9] == cap_b[17-:9])) && (cap_a[8-:ibex_cheriot_pkg_CBOUND_W] == cap_b[8-:ibex_cheriot_pkg_CBOUND_W])) && (cap_a[30-:6] == cap_b[30-:6])) && (cap_a[31] == cap_b[31])) && (cap_a[21-:4] == cap_b[21-:4])) && (cap_a[24-:3] == cap_b[24-:3])) && (addr_a == addr_b);
			ibex_cheriot_pkg_cheriot_caps_equal = ibex_cheriot_pkg_cheriot_caps_equal;
		end
	endfunction
	function automatic [11:0] sv2v_cast_C1AAB;
		input reg [11:0] inp;
		sv2v_cast_C1AAB = inp;
	endfunction
	function automatic ibex_cheriot_pkg_cheriot_perms_covers;
		input reg [11:0] p;
		input reg [11:0] mask;
		ibex_cheriot_pkg_cheriot_perms_covers = &(sv2v_cast_C1AAB(p) | ~sv2v_cast_C1AAB(mask));
	endfunction
	function automatic [5:0] ibex_cheriot_pkg_cheriot_compress_perms;
		input reg [11:0] perms;
		reg [5:0] cperms;
		begin
			cperms = 1'sb0;
			cperms[5] = perms[0];
			if (ibex_cheriot_pkg_cheriot_perms_covers(perms, ibex_cheriot_pkg_PERM_EXE_IMSK)) begin
				cperms[0] = perms[1];
				cperms[1] = perms[3];
				cperms[2] = perms[7];
				cperms[4:3] = 2'b01;
			end
			else if (ibex_cheriot_pkg_cheriot_perms_covers(perms, ibex_cheriot_pkg_PERM_MRW_IMSK)) begin
				cperms[0] = perms[1];
				cperms[1] = perms[3];
				cperms[2] = perms[4];
				cperms[4:3] = 2'b11;
			end
			else if (ibex_cheriot_pkg_cheriot_perms_covers(perms, ibex_cheriot_pkg_PERM_MRO_IMSK)) begin
				cperms[0] = perms[1];
				cperms[1] = perms[3];
				cperms[4:2] = 3'b101;
			end
			else if (ibex_cheriot_pkg_cheriot_perms_covers(perms, ibex_cheriot_pkg_PERM_MWO_IMSK))
				cperms[4:0] = 5'b10000;
			else if (perms[2] | perms[5]) begin
				cperms[0] = perms[2];
				cperms[1] = perms[5];
				cperms[4:2] = 3'b100;
			end
			else begin
				cperms[0] = perms[9];
				cperms[1] = perms[10];
				cperms[2] = perms[11];
				cperms[4:3] = 2'b00;
			end
			ibex_cheriot_pkg_cheriot_compress_perms = cperms;
		end
	endfunction
	function automatic [3:0] ibex_cheriot_pkg_cheriot_decode_otype;
		input reg [2:0] otype3;
		input reg perm_ex;
		reg [3:0] otype4;
		begin
			otype4 = {~perm_ex & (otype3 != 0), otype3};
			ibex_cheriot_pkg_cheriot_decode_otype = otype4;
		end
	endfunction
	function automatic [34:0] sv2v_cast_F2778;
		input reg [34:0] inp;
		sv2v_cast_F2778 = inp;
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_encode_cap;
		input reg [111:0] d;
		reg [111:0] unused_d;
		begin
			unused_d = d;
			ibex_cheriot_pkg_cheriot_encode_cap = sv2v_cast_F2778(d);
		end
	endfunction
	localparam [2:0] ibex_cheriot_pkg_OTYPE_UNSEALED = 3'd0;
	function automatic ibex_cheriot_pkg_cheriot_is_sealed;
		input reg [111:0] in_cap;
		reg result;
		reg [111:0] unused_in_cap;
		begin
			unused_in_cap = in_cap;
			result = in_cap[24-:3] != ibex_cheriot_pkg_OTYPE_UNSEALED;
			ibex_cheriot_pkg_cheriot_is_sealed = result;
		end
	endfunction
	localparam [31:0] ibex_cheriot_pkg_BASE_LO = 0;
	localparam [31:0] ibex_cheriot_pkg_TOP_LO = ibex_cheriot_pkg_BASE_LO + ibex_cheriot_pkg_CBOUND_W;
	localparam [31:0] ibex_cheriot_pkg_CEXP_LO = ibex_cheriot_pkg_TOP_LO + ibex_cheriot_pkg_CBOUND_W;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_LO = ibex_cheriot_pkg_CEXP_LO + ibex_cheriot_pkg_CEXP_W;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_LO = ibex_cheriot_pkg_OTYPE_LO + ibex_cheriot_pkg_OTYPE_W;
	localparam [31:0] ibex_cheriot_pkg_RSVD_LO = ibex_cheriot_pkg_CPERMS_LO + ibex_cheriot_pkg_CPERMS_W;
	function automatic [1:0] ibex_cheriot_pkg_cheriot_compute_corrections;
		input reg [8:0] top;
		input reg [8:0] base;
		input reg [8:0] addr;
		reg top_hi;
		reg addr_hi;
		begin
			top_hi = top < base;
			addr_hi = addr < base;
			ibex_cheriot_pkg_cheriot_compute_corrections = {top_hi ^ addr_hi, addr_hi};
		end
	endfunction
	function automatic [5:0] ibex_cheriot_pkg_cheriot_mask_loaded_cperms;
		input reg [5:0] cperms_in;
		input reg [2:0] clrperm;
		input reg valid_in;
		input reg sealed;
		reg [5:0] cperms_out;
		reg clr_gl;
		reg clr_lg;
		reg clr_sdlm;
		reg unused_ctag;
		begin
			unused_ctag = clrperm[2];
			clr_gl = clrperm[0] & valid_in;
			clr_lg = (clrperm[0] & valid_in) & ~sealed;
			clr_sdlm = (clrperm[1] & valid_in) & ~sealed;
			cperms_out = cperms_in;
			cperms_out[5] = cperms_in[5] & ~clr_gl;
			if (cperms_in[4:3] == 2'b11) begin
				cperms_out[0] = cperms_in[0] & ~clr_lg;
				cperms_out[1] = cperms_in[1] & ~clr_sdlm;
				cperms_out[4:2] = (clr_sdlm ? 3'b101 : cperms_in[4:2]);
			end
			else if (cperms_in[4:2] == 3'b101) begin
				cperms_out[0] = cperms_in[0] & ~clr_lg;
				cperms_out[1] = cperms_in[1] & ~clr_sdlm;
			end
			else if (cperms_in[4:0] == 5'b10000)
				cperms_out[4:0] = (clr_sdlm ? 5'h00 : cperms_in[4:0]);
			else if (cperms_in[4:2] == 3'b100) begin
				cperms_out[4] = ~(clr_sdlm & ~cperms_in[1]);
				cperms_out[0] = cperms_in[0] & ~clr_sdlm;
			end
			else if (cperms_in[4:3] == 2'b01) begin
				cperms_out[0] = cperms_in[0] & ~clr_lg;
				cperms_out[1] = cperms_in[1] & ~clr_sdlm;
			end
			ibex_cheriot_pkg_cheriot_mask_loaded_cperms = cperms_out;
		end
	endfunction
	function automatic [8:0] sv2v_cast_1CF2E;
		input reg [8:0] inp;
		sv2v_cast_1CF2E = inp;
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_mem_to_cap;
		input reg [32:0] cap_mw;
		input reg [32:0] addr33;
		input reg [2:0] clrperm;
		reg [34:0] cap;
		reg [4:0] exp5;
		reg [5:0] cperms_mem;
		reg [8:0] addrmi9;
		reg sealed;
		reg valid_in;
		begin
			valid_in = cap_mw[32] & addr33[32];
			cap[32] = valid_in & ~clrperm[2];
			cap[8-:ibex_cheriot_pkg_CBOUND_W] = cap_mw[ibex_cheriot_pkg_BASE_LO+:ibex_cheriot_pkg_CBOUND_W];
			cap[17-:9] = cap_mw[ibex_cheriot_pkg_TOP_LO+:ibex_cheriot_pkg_CBOUND_W];
			cap[21-:4] = cap_mw[ibex_cheriot_pkg_CEXP_LO+:ibex_cheriot_pkg_CEXP_W];
			cap[24-:3] = cap_mw[ibex_cheriot_pkg_OTYPE_LO+:ibex_cheriot_pkg_OTYPE_W];
			sealed = cap[24-:3] != ibex_cheriot_pkg_OTYPE_UNSEALED;
			cperms_mem = cap_mw[ibex_cheriot_pkg_CPERMS_LO+:ibex_cheriot_pkg_CPERMS_W];
			cap[30-:6] = ibex_cheriot_pkg_cheriot_mask_loaded_cperms(cperms_mem, clrperm, cap[32], sealed);
			exp5 = ibex_cheriot_pkg_cheriot_expand_exp(cap[21-:4]);
			addrmi9 = sv2v_cast_1CF2E(addr33[31:0] >> exp5);
			cap[34-:2] = ibex_cheriot_pkg_cheriot_compute_corrections(cap[17-:9], cap[8-:ibex_cheriot_pkg_CBOUND_W], addrmi9);
			cap[31] = cap_mw[ibex_cheriot_pkg_RSVD_LO];
			ibex_cheriot_pkg_cheriot_mem_to_cap = cap;
		end
	endfunction
	function automatic [111:0] ibex_cheriot_pkg_cheriot_seal;
		input reg [111:0] in_cap;
		input reg [2:0] new_otype;
		reg [111:0] out_cap;
		begin
			out_cap = in_cap;
			out_cap[24-:3] = new_otype;
			ibex_cheriot_pkg_cheriot_seal = out_cap;
		end
	endfunction
	function automatic [111:0] ibex_cheriot_pkg_cheriot_unseal;
		input reg [111:0] in_cap;
		reg [111:0] out_cap;
		begin
			out_cap = in_cap;
			out_cap[24-:3] = ibex_cheriot_pkg_OTYPE_UNSEALED;
			ibex_cheriot_pkg_cheriot_unseal = out_cap;
		end
	endfunction
	function automatic [11:0] sv2v_cast_12;
		input reg [11:0] inp;
		sv2v_cast_12 = inp;
	endfunction
	always @(*) begin : main_ex
		if (_sv2v_0)
			;
		cheriot_rf_we_raw = 1'b0;
		result_data_o = 32'h00000000;
		result_cap_o = ibex_cheriot_pkg_NULL_CAP;
		csc_wcap = ibex_cheriot_pkg_NULL_CAP;
		cheriot_ex_valid_raw = 1'b0;
		cheriot_ex_err_raw = 1'b0;
		cheriot_wb_err_raw = 1'b0;
		csr_access_o = 1'b0;
		csr_addr_o = 5'h00;
		csr_wdata_o = 32'h00000000;
		csr_wcap_o = ibex_cheriot_pkg_NULL_CAP;
		csr_op_o = 5'd0;
		csr_op_en_raw = 1'b0;
		scr_legalization = 1'b0;
		branch_req_raw = 1'b0;
		branch_req_spec_raw = 1'b0;
		csr_set_mie_raw = 1'b0;
		csr_clr_mie_raw = 1'b0;
		branch_target_o = 32'h00000000;
		pcc_cap_o = ibex_cheriot_pkg_NULL_DECODED_CAP;
		tfcap = ibex_cheriot_pkg_NULL_DECODED_CAP;
		lc_cglg = 1'b0;
		lc_csdlm = 1'b0;
		lc_ctag = 1'b0;
		(* full_case, parallel_case *)
		case (1'b1)
			cheriot_operator_i[0]: begin
				result_cap_o = ibex_cheriot_pkg_NULL_CAP;
				cheriot_rf_we_raw = 1'b1;
				cheriot_ex_valid_raw = 1'b1;
				(* full_case, parallel_case *)
				case (cheriot_cap_field_sel_i)
					3'h0: result_data_o = {20'h00000, rf_fullcap_a[46-:12]};
					3'h1: result_data_o = {28'h0000000, ibex_cheriot_pkg_cheriot_decode_otype(rf_fullcap_a[24-:3], rf_fullcap_a[43])};
					3'h2: result_data_o = rf_fullcap_a[78-:32];
					3'h7: result_data_o = (rf_fullcap_a[111] ? 32'hffffffff : rf_fullcap_a[110:79]);
					3'h3: result_data_o = ibex_cheriot_pkg_cheriot_cap_length(rf_fullcap_a);
					3'h4: result_data_o = {31'h00000000, rf_fullcap_a[32]};
					3'h5: result_data_o = rf_rdata_a;
					3'h6: result_data_o = sv2v_cast_32(ibex_cheriot_pkg_cheriot_cap_to_mem(rf_rcap_a));
					default: result_data_o = 32'h00000000;
				endcase
			end
			cheriot_operator_i[1] | cheriot_operator_i[2]: begin
				result_data_o = rf_rdata_a;
				if (cheriot_operator_i[1])
					result_cap_o = ibex_cheriot_pkg_cheriot_encode_cap(ibex_cheriot_pkg_cheriot_seal(rf_fullcap_a, rf_rdata_b[2:0]));
				else begin
					tfcap = ibex_cheriot_pkg_cheriot_unseal(rf_fullcap_a);
					tfcap[35] = rf_fullcap_a[35] & rf_fullcap_b[35];
					tfcap[30-:6] = ibex_cheriot_pkg_cheriot_compress_perms(tfcap[46-:12]);
					result_cap_o = ibex_cheriot_pkg_cheriot_encode_cap(tfcap);
				end
				result_cap_o[32] = (result_cap_o[32] & ~addr_bound_vio) & ~perm_vio;
				cheriot_rf_we_raw = 1'b1;
				cheriot_ex_valid_raw = 1'b1;
			end
			cheriot_operator_i[3]: begin
				result_data_o = rf_rdata_a;
				tfcap = rf_fullcap_a;
				tfcap[46-:12] = sv2v_cast_12(sv2v_cast_C1AAB(tfcap[46-:12]) & rf_rdata_b[11:0]);
				tfcap[30-:6] = ibex_cheriot_pkg_cheriot_compress_perms(tfcap[46-:12]);
				pmask = sv2v_cast_12(rf_rdata_b[11:0]);
				pmask[0] = 1'b1;
				tfcap[32] = tfcap[32] & (~ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_a) | &sv2v_cast_C1AAB(pmask));
				result_cap_o = ibex_cheriot_pkg_cheriot_encode_cap(tfcap);
				cheriot_rf_we_raw = 1'b1;
				cheriot_ex_valid_raw = 1'b1;
			end
			cheriot_operator_i[16]: begin
				result_data_o = rf_rdata_a;
				result_cap_o = ibex_cheriot_pkg_cheriot_mem_to_cap({1'b0, rf_rdata_b}, {1'b0, rf_rdata_a}, 3'h0);
				cheriot_rf_we_raw = 1'b1;
				cheriot_ex_valid_raw = 1'b1;
			end
			(((cheriot_operator_i[4] | cheriot_operator_i[5]) | cheriot_operator_i[6]) | cheriot_operator_i[21]) | cheriot_operator_i[22]: begin
				result_data_o = addr_result;
				clr_sealed = (cheriot_setaddr_sel_i == 3'h2 ? 1'b0 : ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_a));
				tfcap = setaddr1_outcap;
				tfcap[32] = tfcap[32] & ~clr_sealed;
				result_cap_o = ibex_cheriot_pkg_cheriot_encode_cap(tfcap);
				instr_fault = (csr_dbg_tclr_fault_i & (rf_fullcap_a[32] | (cheriot_setaddr_sel_i == 3'h2))) & ~result_cap_o[32];
				cheriot_wb_err_raw = instr_fault;
				cheriot_rf_we_raw = ~instr_fault;
				cheriot_ex_valid_raw = 1'b1;
			end
			((((cheriot_operator_i[7] | cheriot_operator_i[9]) | cheriot_operator_i[8]) | cheriot_operator_i[23]) | cheriot_operator_i[24]) | cheriot_operator_i[25]: begin
				tfcap = (cheriot_setbounds_sel_i == 3'h2 ? setbounds_rndn_outcap : setbounds_outcap);
				tfcap[32] = tfcap[32] & ~ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_a);
				if (cheriot_setbounds_sel_i == 3'h5) begin
					result_data_o = setbounds_rlen;
					result_cap_o = ibex_cheriot_pkg_NULL_CAP;
				end
				else if (cheriot_setbounds_sel_i == 3'h6) begin
					result_data_o = setbounds_maska;
					result_cap_o = ibex_cheriot_pkg_NULL_CAP;
				end
				else begin
					result_data_o = rf_rdata_a;
					result_cap_o = ibex_cheriot_pkg_cheriot_encode_cap(tfcap);
				end
				cheriot_ex_valid_raw = 1'b1;
				instr_fault = ((csr_dbg_tclr_fault_i & rf_fullcap_a[32]) & ~result_cap_o[32]) & ((((cheriot_setbounds_sel_i == 3'h1) || (cheriot_setbounds_sel_i == 3'h3)) || (cheriot_setbounds_sel_i == 3'h4)) || (cheriot_setbounds_sel_i == 3'h2));
				cheriot_rf_we_raw = ~instr_fault;
				cheriot_wb_err_raw = instr_fault;
			end
			cheriot_operator_i[14]: begin
				result_data_o = rf_rdata_a;
				result_cap_o = rf_rcap_a;
				result_cap_o[32] = 1'b0;
				cheriot_rf_we_raw = 1'b1;
				cheriot_ex_valid_raw = 1'b1;
			end
			cheriot_operator_i[10]: begin
				result_data_o = sv2v_cast_32(((rf_fullcap_a[32] == rf_fullcap_b[32]) && ~addr_bound_vio) && &(rf_fullcap_a[46-:12] | ~rf_fullcap_b[46-:12]));
				result_cap_o = ibex_cheriot_pkg_NULL_CAP;
				cheriot_rf_we_raw = 1'b1;
				cheriot_ex_valid_raw = 1'b1;
			end
			cheriot_operator_i[11]: begin
				result_data_o = sv2v_cast_32(ibex_cheriot_pkg_cheriot_caps_equal(rf_fullcap_a, rf_fullcap_b, rf_rdata_a, rf_rdata_b));
				result_cap_o = ibex_cheriot_pkg_NULL_CAP;
				cheriot_rf_we_raw = 1'b1;
				cheriot_ex_valid_raw = 1'b1;
			end
			cheriot_operator_i[13]: begin
				result_data_o = rf_rdata_a - rf_rdata_b;
				result_cap_o = ibex_cheriot_pkg_NULL_CAP;
				cheriot_rf_we_raw = 1'b1;
				cheriot_ex_valid_raw = 1'b1;
			end
			cheriot_operator_i[12]: begin
				result_data_o = rf_rdata_a;
				result_cap_o = rf_rcap_a;
				cheriot_rf_we_raw = 1'b1;
				cheriot_ex_valid_raw = 1'b1;
			end
			cheriot_operator_i[15]: begin
				lc_cglg = ~rf_fullcap_a[36];
				lc_csdlm = ~rf_fullcap_a[38];
				lc_ctag = ~rf_fullcap_a[41];
				result_data_o = 32'h00000000;
				result_cap_o = ibex_cheriot_pkg_NULL_CAP;
				cheriot_rf_we_raw = 1'b0;
				cheriot_ex_valid_raw = 1'b1;
				cheriot_ex_err_raw = 1'b0;
			end
			cheriot_operator_i[17]: begin
				result_data_o = 32'h00000000;
				result_cap_o = ibex_cheriot_pkg_NULL_CAP;
				cheriot_rf_we_raw = 1'b0;
				cheriot_ex_valid_raw = 1'b1;
				cheriot_ex_err_raw = 1'b0;
				csc_wcap = rf_rcap_b;
				csc_wcap[32] = rf_rcap_b[32] & ~perm_vio_slc;
			end
			cheriot_operator_i[18]: begin
				is_write = rf_raddr_a_i != 0;
				instr_fault = perm_vio | illegal_scr_addr;
				csr_access_o = ~instr_fault;
				csr_op_o = 5'd1;
				csr_op_en_raw = ~instr_fault && is_write;
				csr_addr_o = cheriot_cs2_dec_i;
				if (cheriot_cs2_dec_i == ibex_cheriot_pkg_CHERIOT_SCR_MTCC) begin
					scr_legalization = 1'b1;
					csr_wdata_o = {rf_rdata_a[31:2], 2'b00};
					trcap = ibex_cheriot_pkg_cheriot_encode_cap(setaddr1_outcap);
					if (((rf_rdata_a[1:0] != 2'b00) || ~rf_fullcap_a[43]) || (rf_fullcap_a[24-:3] != 0))
						trcap[32] = 1'b0;
					else
						trcap[32] = rf_fullcap_a[32];
					csr_wcap_o = trcap;
				end
				else if (cheriot_cs2_dec_i == ibex_cheriot_pkg_CHERIOT_SCR_MEPCC) begin
					scr_legalization = 1'b1;
					csr_wdata_o = {rf_rdata_a[31:1], 1'b0};
					trcap = ibex_cheriot_pkg_cheriot_encode_cap(setaddr1_outcap);
					if (((rf_rdata_a[0] != 1'b0) || ~rf_fullcap_a[43]) || (rf_fullcap_a[24-:3] != 0))
						trcap[32] = 1'b0;
					else
						trcap[32] = rf_fullcap_a[32];
					csr_wcap_o = trcap;
				end
				else begin
					scr_legalization = 1'b0;
					csr_wdata_o = rf_rdata_a;
					csr_wcap_o = rf_rcap_a;
				end
				result_data_o = csr_rdata_i;
				result_cap_o = csr_rcap_i;
				cheriot_rf_we_raw = ~instr_fault;
				cheriot_ex_valid_raw = 1'b1;
				cheriot_wb_err_raw = instr_fault;
			end
			cheriot_operator_i[19] | cheriot_operator_i[20]: begin
				branch_target_o = {addr_result[31:1], 1'b0};
				pcc_cap_o = ibex_cheriot_pkg_cheriot_unseal(rf_fullcap_a);
				result_data_o = pc_id_nxt;
				seal_type = (csr_mstatus_mie_i ? ibex_cheriot_pkg_OTYPE_SENTRY_IE_BKWD : ibex_cheriot_pkg_OTYPE_SENTRY_ID_BKWD);
				tfcap = (rf_waddr_i == 5'h01 ? ibex_cheriot_pkg_cheriot_seal(setaddr1_outcap, seal_type) : setaddr1_outcap);
				result_cap_o = ibex_cheriot_pkg_cheriot_encode_cap(tfcap);
				instr_fault = perm_vio;
				cheriot_rf_we_raw = ~instr_fault;
				branch_req_raw = ~instr_fault & cheriot_operator_i[19];
				branch_req_spec_raw = ~instr_fault;
				cheriot_wb_err_raw = instr_fault;
				cheriot_ex_err_raw = 1'b0;
				csr_set_mie_raw = (~instr_fault && cheriot_operator_i[19]) && ((rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_SENTRY_IE_FWD) || (rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_SENTRY_IE_BKWD));
				csr_clr_mie_raw = (~instr_fault && cheriot_operator_i[19]) && ((rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_SENTRY_ID_FWD) || (rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_SENTRY_ID_BKWD));
				cheriot_ex_valid_raw = 1'b1;
			end
			default:
				;
		endcase
	end
	assign is_load_cap = cheriot_operator_i[15];
	assign is_store_cap = cheriot_operator_i[17];
	assign is_cap = cheriot_operator_i[15] | cheriot_operator_i[17];
	generate
		if (WritebackStage) begin : gen_lsu_req_wb_stage
			wire unused_instr_first_cycle;
			assign unused_instr_first_cycle = instr_first_cycle_i;
			assign cheriot_lsu_req = is_cap & cheriot_exec_id_i;
		end
		else begin : gen_lsu_req_no_wb_stage
			assign cheriot_lsu_req = (is_cap & cheriot_exec_id_i) & instr_first_cycle_i;
		end
	endgenerate
	assign cheriot_lsu_we = is_store_cap;
	assign cheriot_lsu_addr = cs1_addr_plusimm + {29'h00000000, addr_incr_req_i, 2'b00};
	assign cheriot_lsu_is_cap = is_cap;
	assign cheriot_lsu_wdata = (is_store_cap ? rf_rdata_b : 32'h00000000);
	assign cheriot_lsu_wcap = (is_store_cap ? csc_wcap : ibex_cheriot_pkg_NULL_CAP);
	assign cs1_imm = (is_cap | cheriot_operator_i[19] ? {{20 {cheriot_imm12_i[11]}}, cheriot_imm12_i} : {32 {1'sb0}});
	assign cs1_addr_plusimm = rf_rdata_a + cs1_imm;
	assign pc_id_nxt = pc_id_i + (instr_is_compressed_i ? 32'd2 : 32'd4);
	always @(*) begin : shared_adder
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (cheriot_adder_a_sel_i)
			3'h1: tmp32a = {{20 {cheriot_imm12_i[11]}}, cheriot_imm12_i};
			3'h2: tmp32a = {{11 {cheriot_imm21_i[20]}}, cheriot_imm21_i};
			3'h3: tmp32a = {cheriot_imm20_i[19], cheriot_imm20_i, 11'h000};
			3'h4: tmp32a = rf_rdata_b;
			default: tmp32a = 32'h00000000;
		endcase
		(* full_case, parallel_case *)
		case (cheriot_adder_b_sel_i)
			2'h1: tmp32b = rf_rdata_a;
			2'h2: tmp32b = pc_id_i;
			default: tmp32b = 32'h00000000;
		endcase
		addr_result = tmp32a + tmp32b;
	end
	function automatic [111:0] ibex_cheriot_pkg_cheriot_set_address;
		input reg [111:0] in_cap;
		input reg [31:0] newptr;
		reg [111:0] out_cap;
		reg [4:0] exp5;
		reg [32:0] ptr_minus_base;
		reg [8:0] unused_ptr_minus_base;
		reg [23:0] high_delta;
		reg [23:0] repr_mask;
		reg [8:0] ptr_mantissa;
		begin
			out_cap = in_cap;
			exp5 = ibex_cheriot_pkg_cheriot_expand_exp(in_cap[21-:4]);
			repr_mask = {24 {1'b1}} << exp5;
			ptr_minus_base = {1'b0, newptr} - {1'b0, in_cap[78-:32]};
			unused_ptr_minus_base = ptr_minus_base[8:0];
			high_delta = ptr_minus_base[32:ibex_cheriot_pkg_CBOUND_W] & repr_mask;
			if (high_delta != 0)
				out_cap[32] = 1'b0;
			ptr_mantissa = sv2v_cast_1CF2E(newptr >> exp5);
			out_cap[34-:2] = ibex_cheriot_pkg_cheriot_compute_corrections(out_cap[17-:9], out_cap[8-:ibex_cheriot_pkg_CBOUND_W], ptr_mantissa);
			ibex_cheriot_pkg_cheriot_set_address = out_cap;
		end
	endfunction
	always @(*) begin : set_address_comb
		if (_sv2v_0)
			;
		if (cheriot_setaddr_sel_i == 3'h1) begin
			tfcap1 = pcc_cap_i;
			taddr1 = pc_id_nxt;
		end
		else if (cheriot_setaddr_sel_i == 3'h2) begin
			tfcap1 = pcc_cap_i;
			taddr1 = addr_result;
		end
		else if (cheriot_setaddr_sel_i == 3'h3) begin
			tfcap1 = rf_fullcap_a;
			taddr1 = addr_result;
		end
		else if ((cheriot_setaddr_sel_i == 3'h4) && scr_legalization) begin
			tfcap1 = rf_fullcap_a;
			taddr1 = csr_wdata_o;
		end
		else begin
			tfcap1 = ibex_cheriot_pkg_NULL_DECODED_CAP;
			taddr1 = 32'h00000000;
		end
		setaddr1_outcap = ibex_cheriot_pkg_cheriot_set_address(tfcap1, taddr1);
	end
	reg [55:0] bound_req;
	function automatic [5:0] ibex_cheriot_pkg_cheriot_thermometer_count;
		input reg [31:0] a32;
		reg [5:0] count;
		reg [15:0] b32;
		begin
			if (a32[31])
				count = 6'd32;
			else begin
				count[5] = 1'b0;
				count[4] = a32[15];
				b32[15:0] = (count[4] ? a32[31:16] : a32[15:0]);
				count[3] = b32[7];
				b32[7:0] = (count[3] ? b32[15:8] : b32[7:0]);
				count[2] = b32[3];
				b32[3:0] = (count[2] ? b32[7:4] : b32[3:0]);
				count[1] = b32[1];
				b32[1:0] = (count[1] ? b32[3:2] : b32[1:0]);
				count[0] = b32[0];
			end
			ibex_cheriot_pkg_cheriot_thermometer_count = count;
		end
	endfunction
	function automatic [5:0] ibex_cheriot_pkg_cheriot_count_trailing_zeros;
		input reg [31:0] din;
		reg [5:0] count;
		reg [31:0] a32;
		reg signed [31:0] i;
		begin
			a32 = {31'h00000000, din[0]};
			for (i = 1; i < 32; i = i + 1)
				a32[i] = a32[i - 1] | din[i];
			count = ibex_cheriot_pkg_cheriot_thermometer_count(~a32);
			ibex_cheriot_pkg_cheriot_count_trailing_zeros = count;
		end
	endfunction
	function automatic [5:0] ibex_cheriot_pkg_cheriot_msb_position;
		input reg [31:0] din;
		reg [5:0] count;
		reg [31:0] a32;
		reg signed [31:0] i;
		begin
			a32 = {din[31], 31'h00000000};
			for (i = 30; i >= 0; i = i - 1)
				a32[i] = a32[i + 1] | din[i];
			count = ibex_cheriot_pkg_cheriot_thermometer_count(a32);
			ibex_cheriot_pkg_cheriot_msb_position = count;
		end
	endfunction
	function automatic [5:0] sv2v_cast_6;
		input reg [5:0] inp;
		sv2v_cast_6 = inp;
	endfunction
	function automatic [4:0] sv2v_cast_7548C;
		input reg [4:0] inp;
		sv2v_cast_7548C = inp;
	endfunction
	function automatic [55:0] ibex_cheriot_pkg_cheriot_prep_bounds;
		input reg [111:0] in_cap;
		input reg [31:0] addr;
		input reg [31:0] length;
		reg [55:0] result;
		reg [5:0] size_result;
		reg [111:0] unused_in_cap;
		begin
			unused_in_cap = in_cap;
			result[55-:33] = {1'b0, addr} + {1'b0, length};
			result[6-:6] = ibex_cheriot_pkg_cheriot_count_trailing_zeros(addr);
			result[12-:6] = ibex_cheriot_pkg_cheriot_msb_position({9'h000, length[31:9]});
			size_result = result[12-:6];
			result[22-:5] = (size_result >= sv2v_cast_6(ibex_cheriot_pkg_MAXCEXP) ? sv2v_cast_7548C(ibex_cheriot_pkg_MAXEXP) : sv2v_cast_7548C(size_result));
			size_result = size_result + 6'd1;
			result[17-:5] = (size_result >= sv2v_cast_6(ibex_cheriot_pkg_MAXCEXP) ? sv2v_cast_7548C(ibex_cheriot_pkg_MAXEXP) : sv2v_cast_7548C(size_result));
			result[0] = ~((result[55-:33] > in_cap[111-:33]) || (addr < in_cap[78-:32]));
			ibex_cheriot_pkg_cheriot_prep_bounds = result;
		end
	endfunction
	function automatic [3:0] ibex_cheriot_pkg_cheriot_compress_exp;
		input reg [4:0] exp5;
		ibex_cheriot_pkg_cheriot_compress_exp = (exp5 == ibex_cheriot_pkg_MAXEXP ? ibex_cheriot_pkg_MAXCEXP : exp5[3:0]);
	endfunction
	function automatic [9:0] sv2v_cast_3DB00;
		input reg [9:0] inp;
		sv2v_cast_3DB00 = inp;
	endfunction
	function automatic [175:0] ibex_cheriot_pkg_cheriot_set_bounds_ex;
		input reg [111:0] in_cap;
		input reg [31:0] addr;
		input reg [55:0] bound_req;
		input reg req_exact;
		reg [175:0] result;
		reg [111:0] out_cap;
		reg [55:0] unused_bound_req;
		reg [4:0] exp1;
		reg [4:0] exp2;
		reg [4:0] exp_sel;
		reg [32:0] top33req;
		reg [ibex_cheriot_pkg_CBOUND_W:0] base1;
		reg [ibex_cheriot_pkg_CBOUND_W:0] base2;
		reg [ibex_cheriot_pkg_CBOUND_W:0] top1;
		reg [ibex_cheriot_pkg_CBOUND_W:0] top2;
		reg [ibex_cheriot_pkg_CBOUND_W:0] len1;
		reg [ibex_cheriot_pkg_CBOUND_W:0] len2;
		reg [32:0] mask1;
		reg [32:0] mask2;
		reg ovrflw;
		reg topoff1;
		reg topoff2;
		reg topoff;
		reg baseoff1;
		reg baseoff2;
		reg baseoff;
		reg tophi1;
		reg tophi2;
		reg tophi;
		reg in_bound;
		begin
			unused_bound_req = bound_req;
			out_cap = in_cap;
			top33req = bound_req[55-:33];
			exp1 = bound_req[22-:5];
			exp2 = bound_req[17-:5];
			in_bound = bound_req[0];
			mask1 = {33 {1'b1}} << exp1;
			base1 = sv2v_cast_3DB00(addr >> exp1);
			topoff1 = |(top33req & ~mask1);
			baseoff1 = |({1'b0, addr} & ~mask1);
			top1 = sv2v_cast_3DB00(top33req >> exp1) + sv2v_cast_3DB00(topoff1);
			len1 = top1 - base1;
			tophi1 = top1[8:0] >= base1[8:0];
			ovrflw = len1[9];
			mask2 = {33 {1'b1}} << exp2;
			base2 = sv2v_cast_3DB00(addr >> exp2);
			topoff2 = |(top33req & ~mask2);
			baseoff2 = |({1'b0, addr} & ~mask2);
			top2 = sv2v_cast_3DB00(top33req >> exp2) + sv2v_cast_3DB00(topoff2);
			len2 = top2 - base2;
			tophi2 = top2[8:0] >= base2[8:0];
			if (~ovrflw) begin
				exp_sel = exp1;
				out_cap[17-:9] = top1[8:0];
				out_cap[8-:ibex_cheriot_pkg_CBOUND_W] = base1[8:0];
				result[63-:32] = mask1[31:0];
				result[31-:32] = {22'h000000, len1} << exp1;
				topoff = topoff1;
				baseoff = baseoff1;
				tophi = tophi1;
			end
			else begin
				exp_sel = exp2;
				out_cap[17-:9] = top2[8:0];
				out_cap[8-:ibex_cheriot_pkg_CBOUND_W] = base2[8:0];
				result[63-:32] = mask2[31:0];
				result[31-:32] = {22'h000000, len2} << exp2;
				topoff = topoff2;
				baseoff = baseoff2;
				tophi = tophi2;
			end
			out_cap[21-:4] = ibex_cheriot_pkg_cheriot_compress_exp(exp_sel);
			out_cap[34-:2] = (tophi ? 2'b00 : 2'b10);
			if (req_exact & (topoff | baseoff))
				out_cap[32] = 1'b0;
			if (~in_bound)
				out_cap[32] = 1'b0;
			result[175-:112] = out_cap;
			ibex_cheriot_pkg_cheriot_set_bounds_ex = result;
		end
	endfunction
	function automatic [111:0] ibex_cheriot_pkg_cheriot_set_bounds_rounddown;
		input reg [111:0] in_cap;
		input reg [31:0] addr;
		input reg [55:0] bound_req;
		reg [111:0] out_cap;
		reg [55:0] unused_bound_req;
		reg [ibex_cheriot_pkg_EXP_W:0] explen;
		reg [ibex_cheriot_pkg_EXP_W:0] expb;
		reg [ibex_cheriot_pkg_EXP_W:0] exp_final;
		reg [32:0] top33req;
		reg in_bound;
		reg el_gt_eb;
		reg el_gt_14;
		reg eb_gt_14;
		reg tophi;
		begin
			unused_bound_req = bound_req;
			out_cap = in_cap;
			top33req = bound_req[55-:33];
			explen = bound_req[12-:6];
			expb = bound_req[6-:6];
			in_bound = bound_req[0];
			el_gt_eb = explen > expb;
			el_gt_14 = explen > 14;
			eb_gt_14 = expb > 14;
			exp_final = (el_gt_eb & !eb_gt_14 ? expb : (el_gt_14 ? 6'd14 : explen));
			out_cap[21-:4] = ibex_cheriot_pkg_cheriot_compress_exp(exp_final[4:0]);
			out_cap[8-:ibex_cheriot_pkg_CBOUND_W] = sv2v_cast_1CF2E(addr >> exp_final);
			out_cap[17-:9] = (el_gt_eb | el_gt_14 ? out_cap[8-:ibex_cheriot_pkg_CBOUND_W] - sv2v_cast_1CF2E(1'b1) : sv2v_cast_1CF2E(top33req >> exp_final));
			if (~in_bound)
				out_cap[32] = 1'b0;
			tophi = out_cap[17-:9] >= out_cap[8-:ibex_cheriot_pkg_CBOUND_W];
			out_cap[34-:2] = (tophi ? 2'b00 : 2'b10);
			ibex_cheriot_pkg_cheriot_set_bounds_rounddown = out_cap;
		end
	endfunction
	always @(*) begin : set_bounds_comb
		if (_sv2v_0)
			;
		if ((cheriot_setbounds_sel_i == 3'h5) || (cheriot_setbounds_sel_i == 3'h6)) begin
			newlen = rf_rdata_a;
			req_exact = 1'b0;
			tfcap3 = ibex_cheriot_pkg_NULL_DECODED_CAP;
			tmp_addr = 32'h00000000;
		end
		else if (cheriot_setbounds_sel_i == 3'h4) begin
			newlen = sv2v_cast_32(cheriot_imm12_i);
			req_exact = 1'b0;
			tfcap3 = rf_fullcap_a;
			tmp_addr = rf_rdata_a;
		end
		else if (cheriot_setbounds_sel_i != 3'h0) begin
			newlen = rf_rdata_b;
			req_exact = cheriot_setbounds_sel_i == 3'h3;
			tfcap3 = rf_fullcap_a;
			tmp_addr = rf_rdata_a;
		end
		else begin
			newlen = 32'h00000000;
			req_exact = 1'b0;
			tfcap3 = ibex_cheriot_pkg_NULL_DECODED_CAP;
			tmp_addr = 32'h00000000;
		end
		bound_req = ibex_cheriot_pkg_cheriot_prep_bounds(tfcap3, tmp_addr, newlen);
		setbounds_result = ibex_cheriot_pkg_cheriot_set_bounds_ex(tfcap3, tmp_addr, bound_req, req_exact);
		setbounds_outcap = setbounds_result[175-:112];
		setbounds_maska = setbounds_result[63-:32];
		setbounds_rlen = setbounds_result[31-:32];
		setbounds_rndn_outcap = ibex_cheriot_pkg_cheriot_set_bounds_rounddown(tfcap3, tmp_addr, bound_req);
	end
	wire [31:0] rv32_ls_chkaddr;
	assign rv32_ls_chkaddr = rv32_lsu_addr_i;
	localparam [2:0] ibex_cheriot_pkg_PVIO_LD = 3'h3;
	localparam [2:0] ibex_cheriot_pkg_PVIO_SD = 3'h4;
	localparam [2:0] ibex_cheriot_pkg_PVIO_SEAL = 3'h1;
	localparam [2:0] ibex_cheriot_pkg_PVIO_TAG = 3'h0;
	always @(*) begin : check_rv32
		if (_sv2v_0)
			;
		rv32_base_chkaddr = rv32_ls_chkaddr;
		if (rv32_lsu_type_i == 2'b00) begin
			rv32_top_offset = 32'h00000004;
			rv32_top_size_ok = |rf_fullcap_a[111:81];
		end
		else if (rv32_lsu_type_i == 2'b01) begin
			rv32_top_offset = 32'h00000002;
			rv32_top_size_ok = |rf_fullcap_a[111:80];
		end
		else begin
			rv32_top_offset = 32'h00000001;
			rv32_top_size_ok = |rf_fullcap_a[111:79];
		end
		rv32_top_chkaddr = {1'b0, rv32_base_chkaddr};
		rv32_top_bound = rf_fullcap_a[111-:33] - {1'b0, rv32_top_offset};
		rv32_base_bound = rf_fullcap_a[78-:32];
		rv32_top_vio = (rv32_top_chkaddr > rv32_top_bound) || ~rv32_top_size_ok;
		rv32_base_vio = rv32_base_chkaddr < rv32_base_bound;
		addr_bound_vio_rv32 = (rv32_top_vio | rv32_base_vio) & ~addr_incr_req_i;
		perm_vio_vec_rv32 = 1'sb0;
		perm_vio_vec_rv32[ibex_cheriot_pkg_PVIO_TAG] = ~rf_fullcap_a[32];
		perm_vio_vec_rv32[ibex_cheriot_pkg_PVIO_SEAL] = ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_a);
		perm_vio_vec_rv32[ibex_cheriot_pkg_PVIO_LD] = ~rv32_lsu_we_i && ~rf_fullcap_a[40];
		perm_vio_vec_rv32[ibex_cheriot_pkg_PVIO_SD] = rv32_lsu_we_i && ~rf_fullcap_a[37];
		perm_vio_rv32 = |perm_vio_vec_rv32;
	end
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	assign rv32_lsu_err = ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & ~debug_mode_i) & (addr_bound_vio_rv32 | perm_vio_rv32);
	wire [31:0] cheriot_ls_chkaddr;
	assign cheriot_ls_chkaddr = cs1_addr_plusimm;
	localparam [2:0] ibex_cheriot_pkg_OTYPE_SENTRY_II_FWD = 3'd1;
	localparam [2:0] ibex_cheriot_pkg_PVIO_ALIGN = 3'h7;
	localparam [2:0] ibex_cheriot_pkg_PVIO_ASR = 3'h6;
	localparam [2:0] ibex_cheriot_pkg_PVIO_EX = 3'h2;
	localparam [2:0] ibex_cheriot_pkg_PVIO_SC = 3'h5;
	always @(*) begin : check_cheriot
		if (_sv2v_0)
			;
		if (cheriot_operator_i[1])
			chk_base_chkaddr = rf_rdata_b;
		else if (cheriot_operator_i[2])
			chk_base_chkaddr = {28'h0000000, ibex_cheriot_pkg_cheriot_decode_otype(rf_fullcap_a[24-:3], rf_fullcap_a[43])};
		else if (cheriot_operator_i[10])
			chk_base_chkaddr = rf_fullcap_b[78-:32];
		else
			chk_base_chkaddr = cheriot_ls_chkaddr;
		if (cheriot_operator_i[10])
			chk_top_chkaddr = rf_fullcap_b[111-:33];
		else if (is_cap)
			chk_top_chkaddr = {1'b0, chk_base_chkaddr[31:3], 3'b000};
		else
			chk_top_chkaddr = {1'b0, chk_base_chkaddr};
		if (cheriot_operator_i[1] | cheriot_operator_i[2]) begin
			chk_top_bound = rf_fullcap_b[111-:33];
			chk_base_bound = rf_fullcap_b[78-:32];
		end
		else if (is_cap) begin
			chk_top_bound = {rf_fullcap_a[111:82], 3'b000};
			chk_base_bound = rf_fullcap_a[78-:32];
		end
		else begin
			chk_top_bound = rf_fullcap_a[111-:33];
			chk_base_bound = rf_fullcap_a[78-:32];
		end
		chk_top_vio = chk_top_chkaddr > chk_top_bound;
		chk_base_vio = chk_base_chkaddr < chk_base_bound;
		chk_top_equal = chk_top_chkaddr == chk_top_bound;
		if (debug_mode_i)
			addr_bound_vio = 1'b0;
		else if (is_cap)
			addr_bound_vio = (chk_top_vio | chk_base_vio) | chk_top_equal;
		else if (cheriot_operator_i[10])
			addr_bound_vio = chk_top_vio | chk_base_vio;
		else if (cheriot_operator_i[1] | cheriot_operator_i[2])
			addr_bound_vio = (chk_top_vio | chk_base_vio) | chk_top_equal;
		else
			addr_bound_vio = 1'b0;
		perm_vio_vec = 1'sb0;
		perm_vio = 0;
		perm_vio_slc = 0;
		chk_cs2_bad_type = 1'b0;
		illegal_scr_addr = 1'b0;
		chk_cs1_otype_0 = rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_UNSEALED;
		chk_cs1_otype_1 = rf_fullcap_a[43] & (rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_SENTRY_II_FWD);
		chk_cs1_otype_23 = rf_fullcap_a[43] & ((rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_SENTRY_ID_FWD) || (rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_SENTRY_IE_FWD));
		chk_cs1_otype_45 = rf_fullcap_a[43] & ((rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_SENTRY_ID_BKWD) || (rf_fullcap_a[24-:3] == ibex_cheriot_pkg_OTYPE_SENTRY_IE_BKWD));
		if (is_load_cap) begin
			perm_vio_vec[ibex_cheriot_pkg_PVIO_TAG] = ~rf_fullcap_a[32];
			perm_vio_vec[ibex_cheriot_pkg_PVIO_SEAL] = ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_a);
			perm_vio_vec[ibex_cheriot_pkg_PVIO_LD] = ~rf_fullcap_a[40];
			perm_vio_vec[ibex_cheriot_pkg_PVIO_ALIGN] = cheriot_ls_chkaddr[2:0] != 0;
		end
		else if (is_store_cap) begin
			perm_vio_vec[ibex_cheriot_pkg_PVIO_TAG] = ~rf_fullcap_a[32];
			perm_vio_vec[ibex_cheriot_pkg_PVIO_SEAL] = ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_a);
			perm_vio_vec[ibex_cheriot_pkg_PVIO_SD] = ~rf_fullcap_a[37];
			perm_vio_vec[ibex_cheriot_pkg_PVIO_SC] = ~rf_fullcap_a[41] && rf_fullcap_b[32];
			perm_vio_vec[ibex_cheriot_pkg_PVIO_ALIGN] = cheriot_ls_chkaddr[2:0] != 0;
			perm_vio_slc = (~rf_fullcap_a[39] && rf_fullcap_b[32]) && ~rf_fullcap_b[35];
		end
		else if (cheriot_operator_i[1]) begin
			chk_cs2_bad_type = (rf_fullcap_a[43] ? (rf_rdata_b[31:3] != 0) || (rf_rdata_b[2:0] == 0) : |rf_rdata_b[31:4] || (rf_rdata_b[3:0] <= 8));
			perm_vio_vec[ibex_cheriot_pkg_PVIO_TAG] = ~rf_fullcap_b[32];
			perm_vio_vec[ibex_cheriot_pkg_PVIO_SEAL] = ((ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_a) || ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_b)) || ~rf_fullcap_b[45]) || chk_cs2_bad_type;
		end
		else if (cheriot_operator_i[2]) begin
			perm_vio_vec[ibex_cheriot_pkg_PVIO_TAG] = ~rf_fullcap_b[32];
			perm_vio_vec[ibex_cheriot_pkg_PVIO_SEAL] = (~ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_a) || ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_b)) || ~rf_fullcap_b[44];
		end
		else if (cheriot_operator_i[19]) begin
			perm_vio_vec[ibex_cheriot_pkg_PVIO_TAG] = ~rf_fullcap_a[32];
			perm_vio_vec[ibex_cheriot_pkg_PVIO_SEAL] = (ibex_cheriot_pkg_cheriot_is_sealed(rf_fullcap_a) && (cheriot_imm12_i != 0)) || ~((((((rf_waddr_i == 0) && (rf_raddr_a_i == 5'h01)) && chk_cs1_otype_45) || (((rf_waddr_i == 0) && (rf_raddr_a_i != 5'h01)) && (chk_cs1_otype_0 || chk_cs1_otype_1))) || ((rf_waddr_i == 5'h01) && (chk_cs1_otype_0 | chk_cs1_otype_23))) || ((rf_waddr_i != 0) && (chk_cs1_otype_0 | chk_cs1_otype_1)));
			perm_vio_vec[ibex_cheriot_pkg_PVIO_EX] = ~rf_fullcap_a[43];
		end
		else if (cheriot_operator_i[18]) begin
			perm_vio_vec[ibex_cheriot_pkg_PVIO_ASR] = ~pcc_cap_i[42];
			illegal_scr_addr = ((csr_addr_o < 24) | (csr_addr_o == 27)) | (~debug_mode_i & (csr_addr_o < 28));
		end
		else
			perm_vio_vec = 1'sb0;
		perm_vio = |perm_vio_vec;
	end
	assign cheriot_lsu_err = ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & ~debug_mode_i) & ((addr_bound_vio | perm_vio) | (csr_dbg_tclr_fault_i & perm_vio_slc));
	reg ls_addr_misaligned_only;
	assign cheriot_ex_err_info_o = 12'h000;
	assign cheriot_wb_err_info_o = cheriot_wb_err_info_q;
	assign cheriot_wb_err_d = ((cheriot_wb_err_raw & cheriot_exec_id_i) & cheriot_ex_valid_raw) & (~debug_mode_i | illegal_scr_addr);
	wire addr_bound_vio_ext;
	wire [32:0] cheriot_top_chkaddr_ext;
	assign cheriot_top_chkaddr_ext = cheriot_ls_chkaddr + 33'd8;
	assign addr_bound_vio_ext = (is_cap ? addr_bound_vio | (cheriot_top_chkaddr_ext > rf_fullcap_a[111-:33]) : addr_bound_vio);
	function automatic [4:0] ibex_cheriot_pkg_cheriot_violation_cause;
		input reg bound_vio;
		input reg [7:0] perm_vio_vec;
		reg [4:0] vio_cause;
		reg unused_align_vio;
		begin
			unused_align_vio = perm_vio_vec[ibex_cheriot_pkg_PVIO_ALIGN];
			if (perm_vio_vec[ibex_cheriot_pkg_PVIO_TAG])
				vio_cause = 5'h02;
			else if (perm_vio_vec[ibex_cheriot_pkg_PVIO_SEAL])
				vio_cause = 5'h03;
			else if (perm_vio_vec[ibex_cheriot_pkg_PVIO_EX])
				vio_cause = 5'h11;
			else if (perm_vio_vec[ibex_cheriot_pkg_PVIO_LD])
				vio_cause = 5'h12;
			else if (perm_vio_vec[ibex_cheriot_pkg_PVIO_SD])
				vio_cause = 5'h13;
			else if (perm_vio_vec[ibex_cheriot_pkg_PVIO_SC])
				vio_cause = 5'h15;
			else if (perm_vio_vec[ibex_cheriot_pkg_PVIO_ASR])
				vio_cause = 5'h18;
			else if (bound_vio)
				vio_cause = 5'h01;
			else
				vio_cause = 5'h00;
			ibex_cheriot_pkg_cheriot_violation_cause = vio_cause;
		end
	endfunction
	always @(*) begin : err_cause_comb
		if (_sv2v_0)
			;
		cheriot_err_cause = ibex_cheriot_pkg_cheriot_violation_cause(addr_bound_vio_ext, perm_vio_vec);
		rv32_err_cause = ibex_cheriot_pkg_cheriot_violation_cause(addr_bound_vio_rv32, perm_vio_vec_rv32);
		ls_addr_misaligned_only = (perm_vio_vec[ibex_cheriot_pkg_PVIO_ALIGN] && (perm_vio_vec[6:0] == 0)) && ~addr_bound_vio_ext;
		if (((cheriot_operator_i[18] & cheriot_wb_err_raw) & illegal_scr_addr) & cheriot_exec_id_i)
			cheriot_wb_err_info_d = 16'h1000;
		else if ((cheriot_operator_i[18] & cheriot_wb_err_raw) & cheriot_exec_id_i)
			cheriot_wb_err_info_d = {6'h01, cheriot_cs2_dec_i, cheriot_err_cause};
		else if (cheriot_wb_err_raw & cheriot_exec_id_i)
			cheriot_wb_err_info_d = {6'h00, rf_raddr_a_i, cheriot_err_cause};
		else if (((is_load_cap | is_store_cap) & cheriot_lsu_err) & cheriot_exec_id_i)
			cheriot_wb_err_info_d = {4'h0, ls_addr_misaligned_only, 1'b0, rf_raddr_a_i, cheriot_err_cause};
		else if (rv32_lsu_req_i & rv32_lsu_err)
			cheriot_wb_err_info_d = {6'h00, rf_raddr_a_i, rv32_err_cause};
		else
			cheriot_wb_err_info_d = cheriot_wb_err_info_q;
	end
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			cheriot_wb_err_q <= 1'b0;
			cheriot_wb_err_info_q <= 1'sb0;
		end
		else begin
			cheriot_wb_err_q <= cheriot_wb_err_d;
			cheriot_wb_err_info_q <= cheriot_wb_err_info_d;
		end
	assign lsu_req_o = (instr_is_cheriot_i ? cheriot_lsu_req : rv32_lsu_req_i);
	assign cpu_lsu_cheriot_err = (instr_is_cheriot_i ? cheriot_lsu_err : rv32_lsu_err);
	assign cpu_lsu_addr = (instr_is_cheriot_i ? cheriot_lsu_addr : rv32_lsu_addr_i);
	assign cpu_lsu_we = (instr_is_cheriot_i ? cheriot_lsu_we : rv32_lsu_we_i);
	assign cpu_lsu_wdata = (instr_is_cheriot_i ? cheriot_lsu_wdata : rv32_lsu_wdata_i);
	assign cpu_lsu_is_cap = instr_is_cheriot_i & cheriot_lsu_is_cap;
	assign lsu_cheriot_err_o = cpu_lsu_cheriot_err;
	assign lsu_we_o = cpu_lsu_we;
	assign lsu_addr_o = cpu_lsu_addr;
	assign lsu_wdata_o = cpu_lsu_wdata;
	assign lsu_is_cap_o = cpu_lsu_is_cap;
	assign lsu_lc_clrperm_o = (instr_is_cheriot_i ? cheriot_lsu_lc_clrperm : {3 {1'sb0}});
	assign lsu_type_o = (~instr_is_cheriot_i ? rv32_lsu_type_i : 2'b00);
	assign lsu_wcap_o = (instr_is_cheriot_i ? cheriot_lsu_wcap : ibex_cheriot_pkg_NULL_CAP);
	assign lsu_sign_ext_o = (~instr_is_cheriot_i ? rv32_lsu_sign_ext_i : 1'b0);
	assign rv32_addr_incr_req_o = ((cheriot_enable_i != ibex_pkg_IbexMuBiOn) | instr_is_rv32lsu_i ? addr_incr_req_i : 1'b0);
	assign rv32_addr_last_o = addr_last_i;
	assign csr_mshwm_set_o = (((lsu_req_o & ~lsu_cheriot_err_o) & lsu_we_o) & (lsu_addr_o[31:4] >= csr_mshwmb_i[31:4])) & (lsu_addr_o[31:4] < csr_mshwm_i[31:4]);
	assign csr_mshwm_new_o = {lsu_addr_o[31:4], 4'h0};
	wire unused_dbg_status;
	wire unused_dbg_cs1_vec;
	wire unused_dbg_cs2_vec;
	wire unused_dbg_cd_vec;
	assign unused_dbg_status = |{instr_is_rv32lsu_i, rv32_lsu_req_i, rv32_lsu_we_i, rv32_lsu_err, cheriot_exec_id_i, cheriot_lsu_err, rf_fullcap_a[32], result_cap_o[32], addr_bound_vio, perm_vio, addr_bound_vio_rv32, perm_vio_rv32};
	assign unused_dbg_cs1_vec = |{rf_fullcap_a[34-:2], ibex_cheriot_pkg_cheriot_expand_exp(rf_fullcap_a[21-:4]), rf_fullcap_a[17-:9], rf_fullcap_a[8-:ibex_cheriot_pkg_CBOUND_W], rf_fullcap_a[24-:3], rf_fullcap_a[30-:6], rf_rdata_a};
	assign unused_dbg_cs2_vec = |{rf_fullcap_b[34-:2], ibex_cheriot_pkg_cheriot_expand_exp(rf_fullcap_b[21-:4]), rf_fullcap_b[17-:9], rf_fullcap_b[8-:ibex_cheriot_pkg_CBOUND_W], rf_fullcap_b[24-:3], rf_fullcap_b[30-:6], rf_rdata_b};
	assign unused_dbg_cd_vec = |{result_cap_o[34-:2], ibex_cheriot_pkg_cheriot_expand_exp(result_cap_o[21-:4]), result_cap_o[17-:9], result_cap_o[8-:ibex_cheriot_pkg_CBOUND_W], result_cap_o[24-:3], result_cap_o[30-:6], result_data_o};
	wire unused_cheriot_ex_signals;
	assign unused_cheriot_ex_signals = |{instr_valid_i, csr_mshwm_i[3:0], csr_mshwmb_i[3:0], cheriot_wb_err_q};
	initial _sv2v_0 = 0;
endmodule
module ibex_alu (
	operator_i,
	operand_a_i,
	operand_b_i,
	multdiv_operand_a_i,
	multdiv_operand_b_i,
	multdiv_sel_i,
	adder_result_o,
	adder_result_ext_o,
	result_o,
	comparison_result_o,
	is_equal_result_o
);
	reg _sv2v_0;
	parameter integer RV32B = 32'sd0;
	input wire [6:0] operator_i;
	input wire [31:0] operand_a_i;
	input wire [31:0] operand_b_i;
	input wire [32:0] multdiv_operand_a_i;
	input wire [32:0] multdiv_operand_b_i;
	input wire multdiv_sel_i;
	output wire [31:0] adder_result_o;
	output wire [33:0] adder_result_ext_o;
	output reg [31:0] result_o;
	output wire comparison_result_o;
	output wire is_equal_result_o;
	wire [31:0] operand_a_rev;
	wire [32:0] operand_b_neg;
	genvar _gv_k_35;
	generate
		for (_gv_k_35 = 0; _gv_k_35 < 32; _gv_k_35 = _gv_k_35 + 1) begin : gen_rev_operand_a
			localparam k = _gv_k_35;
			assign operand_a_rev[k] = operand_a_i[31 - k];
		end
	endgenerate
	reg adder_op_a_shift1;
	reg adder_op_a_shift2;
	reg adder_op_a_shift3;
	reg adder_op_b_negate;
	reg [32:0] adder_in_a;
	reg [32:0] adder_in_b;
	wire [31:0] adder_result;
	always @(*) begin
		if (_sv2v_0)
			;
		adder_op_a_shift1 = 1'b0;
		adder_op_a_shift2 = 1'b0;
		adder_op_a_shift3 = 1'b0;
		adder_op_b_negate = 1'b0;
		(* full_case, parallel_case *)
		case (operator_i)
			7'd1, 7'd27, 7'd28, 7'd25, 7'd26, 7'd23, 7'd24, 7'd40, 7'd41, 7'd29, 7'd30, 7'd31, 7'd32: adder_op_b_negate = 1'b1;
			7'd20:
				if (RV32B != 32'sd0)
					adder_op_a_shift1 = 1'b1;
			7'd21:
				if (RV32B != 32'sd0)
					adder_op_a_shift2 = 1'b1;
			7'd22:
				if (RV32B != 32'sd0)
					adder_op_a_shift3 = 1'b1;
			default:
				;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (1'b1)
			multdiv_sel_i: adder_in_a = multdiv_operand_a_i;
			adder_op_a_shift1: adder_in_a = {operand_a_i[30:0], 2'b01};
			adder_op_a_shift2: adder_in_a = {operand_a_i[29:0], 3'b001};
			adder_op_a_shift3: adder_in_a = {operand_a_i[28:0], 4'b0001};
			default: adder_in_a = {operand_a_i, 1'b1};
		endcase
	end
	assign operand_b_neg = {operand_b_i, 1'b0} ^ {33 {1'b1}};
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (1'b1)
			multdiv_sel_i: adder_in_b = multdiv_operand_b_i;
			adder_op_b_negate: adder_in_b = operand_b_neg;
			default: adder_in_b = {operand_b_i, 1'b0};
		endcase
	end
	assign adder_result_ext_o = $unsigned(adder_in_a) + $unsigned(adder_in_b);
	assign adder_result = adder_result_ext_o[32:1];
	assign adder_result_o = adder_result;
	wire is_equal;
	reg is_greater_equal;
	reg cmp_signed;
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (operator_i)
			7'd25, 7'd23, 7'd40, 7'd29, 7'd31: cmp_signed = 1'b1;
			default: cmp_signed = 1'b0;
		endcase
	end
	assign is_equal = adder_result == 32'b00000000000000000000000000000000;
	assign is_equal_result_o = is_equal;
	always @(*) begin
		if (_sv2v_0)
			;
		if ((operand_a_i[31] ^ operand_b_i[31]) == 1'b0)
			is_greater_equal = adder_result[31] == 1'b0;
		else
			is_greater_equal = operand_a_i[31] ^ cmp_signed;
	end
	reg cmp_result;
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (operator_i)
			7'd27: cmp_result = is_equal;
			7'd28: cmp_result = ~is_equal;
			7'd25, 7'd26, 7'd31, 7'd32: cmp_result = is_greater_equal;
			7'd23, 7'd24, 7'd29, 7'd30, 7'd40, 7'd41: cmp_result = ~is_greater_equal;
			default: cmp_result = is_equal;
		endcase
	end
	assign comparison_result_o = cmp_result;
	reg shift_left;
	wire shift_arith;
	wire shift_sbmode;
	wire shift_rot;
	wire [4:0] shift_amt;
	reg [31:0] shift_operand;
	reg [31:0] shift_fill;
	reg [63:0] shift_result_ext;
	reg [31:0] unused_shift_result_ext;
	reg [31:0] shift_result;
	reg [31:0] shift_result_rev;
	assign shift_amt = operand_b_i[4:0];
	assign shift_sbmode = (RV32B != 32'sd0 ? ((operator_i == 7'd42) | (operator_i == 7'd43)) | (operator_i == 7'd44) : 1'b0);
	assign shift_rot = (RV32B != 32'sd0 ? (operator_i == 7'd12) | (operator_i == 7'd11) : 1'b0);
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (operator_i)
			7'd10: shift_left = 1'b1;
			7'd12: shift_left = RV32B != 32'sd0;
			default: shift_left = 1'b0;
		endcase
		if (shift_sbmode)
			shift_left = 1'b1;
	end
	assign shift_arith = operator_i == 7'd8;
	always @(*) begin
		if (_sv2v_0)
			;
		if (shift_sbmode)
			shift_operand = 32'h80000000;
		else
			shift_operand = (shift_left ? operand_a_rev : operand_a_i);
		if (shift_rot)
			shift_fill = shift_operand;
		else
			shift_fill = {32 {shift_arith & shift_operand[31]}};
		shift_result_ext = {shift_fill, shift_operand} >> shift_amt;
		shift_result = shift_result_ext[31:0];
		unused_shift_result_ext = shift_result_ext[63:32];
		begin : sv2v_autoblock_1
			reg [31:0] i;
			for (i = 0; i < 32; i = i + 1)
				shift_result_rev[i] = shift_result[31 - i];
		end
		shift_result = (shift_left ? shift_result_rev : shift_result);
	end
	wire bwlogic_or;
	wire bwlogic_and;
	wire [31:0] bwlogic_operand_b;
	wire [31:0] bwlogic_or_result;
	wire [31:0] bwlogic_and_result;
	wire [31:0] bwlogic_xor_result;
	reg [31:0] bwlogic_result;
	reg bwlogic_op_b_negate;
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (operator_i)
			7'd5, 7'd6, 7'd7: bwlogic_op_b_negate = (RV32B != 32'sd0 ? 1'b1 : 1'b0);
			default: bwlogic_op_b_negate = 1'b0;
		endcase
	end
	assign bwlogic_operand_b = (bwlogic_op_b_negate ? operand_b_neg[32:1] : operand_b_i);
	assign bwlogic_or_result = operand_a_i | bwlogic_operand_b;
	assign bwlogic_and_result = operand_a_i & bwlogic_operand_b;
	assign bwlogic_xor_result = operand_a_i ^ bwlogic_operand_b;
	assign bwlogic_or = (operator_i == 7'd3) | (operator_i == 7'd6);
	assign bwlogic_and = (operator_i == 7'd4) | (operator_i == 7'd7);
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (1'b1)
			bwlogic_or: bwlogic_result = bwlogic_or_result;
			bwlogic_and: bwlogic_result = bwlogic_and_result;
			default: bwlogic_result = bwlogic_xor_result;
		endcase
	end
	wire [5:0] bitcnt_result;
	wire [31:0] minmax_result;
	reg [31:0] pack_result;
	wire [31:0] sext_result;
	reg [31:0] singlebit_result;
	reg [31:0] rev_result;
	reg [31:0] shuffle_result;
	wire [31:0] xperm_result;
	reg [31:0] clmul_result;
	generate
		if (RV32B != 32'sd0) begin : g_alu_rvb
			wire bitcnt_ctz;
			wire bitcnt_clz;
			wire bitcnt_cz;
			reg [31:0] bitcnt_bits;
			wire [31:0] bitcnt_mask_op;
			reg [31:0] bitcnt_bit_mask;
			reg [191:0] bitcnt_partial;
			assign bitcnt_ctz = operator_i == 7'd38;
			assign bitcnt_clz = operator_i == 7'd37;
			assign bitcnt_cz = bitcnt_ctz | bitcnt_clz;
			assign bitcnt_result = bitcnt_partial[0+:6];
			assign bitcnt_mask_op = (bitcnt_clz ? operand_a_rev : operand_a_i);
			always @(*) begin
				if (_sv2v_0)
					;
				bitcnt_bit_mask = bitcnt_mask_op;
				bitcnt_bit_mask = bitcnt_bit_mask | (bitcnt_bit_mask << 1);
				bitcnt_bit_mask = bitcnt_bit_mask | (bitcnt_bit_mask << 2);
				bitcnt_bit_mask = bitcnt_bit_mask | (bitcnt_bit_mask << 4);
				bitcnt_bit_mask = bitcnt_bit_mask | (bitcnt_bit_mask << 8);
				bitcnt_bit_mask = bitcnt_bit_mask | (bitcnt_bit_mask << 16);
				bitcnt_bit_mask = ~bitcnt_bit_mask;
			end
			always @(*) begin
				if (_sv2v_0)
					;
				if (bitcnt_cz)
					bitcnt_bits = bitcnt_bit_mask & ~bitcnt_mask_op;
				else
					bitcnt_bits = operand_a_i;
			end
			always @(*) begin
				if (_sv2v_0)
					;
				bitcnt_partial = {32 {6'b000000}};
				begin : sv2v_autoblock_2
					reg [31:0] i;
					for (i = 1; i < 32; i = i + 2)
						bitcnt_partial[(31 - i) * 6+:6] = {5'h00, bitcnt_bits[i]} + {5'h00, bitcnt_bits[i - 1]};
				end
				begin : sv2v_autoblock_3
					reg [31:0] i;
					for (i = 3; i < 32; i = i + 4)
						bitcnt_partial[(31 - i) * 6+:6] = bitcnt_partial[(33 - i) * 6+:6] + bitcnt_partial[(31 - i) * 6+:6];
				end
				begin : sv2v_autoblock_4
					reg [31:0] i;
					for (i = 7; i < 32; i = i + 8)
						bitcnt_partial[(31 - i) * 6+:6] = bitcnt_partial[(35 - i) * 6+:6] + bitcnt_partial[(31 - i) * 6+:6];
				end
				begin : sv2v_autoblock_5
					reg [31:0] i;
					for (i = 15; i < 32; i = i + 16)
						bitcnt_partial[(31 - i) * 6+:6] = bitcnt_partial[(39 - i) * 6+:6] + bitcnt_partial[(31 - i) * 6+:6];
				end
				bitcnt_partial[0+:6] = bitcnt_partial[96+:6] + bitcnt_partial[0+:6];
				bitcnt_partial[48+:6] = bitcnt_partial[96+:6] + bitcnt_partial[48+:6];
				begin : sv2v_autoblock_6
					reg [31:0] i;
					for (i = 11; i < 32; i = i + 8)
						bitcnt_partial[(31 - i) * 6+:6] = bitcnt_partial[(35 - i) * 6+:6] + bitcnt_partial[(31 - i) * 6+:6];
				end
				begin : sv2v_autoblock_7
					reg [31:0] i;
					for (i = 5; i < 32; i = i + 4)
						bitcnt_partial[(31 - i) * 6+:6] = bitcnt_partial[(33 - i) * 6+:6] + bitcnt_partial[(31 - i) * 6+:6];
				end
				bitcnt_partial[186+:6] = {5'h00, bitcnt_bits[0]};
				begin : sv2v_autoblock_8
					reg [31:0] i;
					for (i = 2; i < 32; i = i + 2)
						bitcnt_partial[(31 - i) * 6+:6] = bitcnt_partial[(32 - i) * 6+:6] + {5'h00, bitcnt_bits[i]};
				end
			end
			assign minmax_result = (cmp_result ? operand_a_i : operand_b_i);
			wire packh;
			assign packh = operator_i == 7'd34;
			always @(*) begin
				if (_sv2v_0)
					;
				if (packh)
					pack_result = {16'h0000, operand_b_i[7:0], operand_a_i[7:0]};
				else
					pack_result = {operand_b_i[15:0], operand_a_i[15:0]};
			end
			assign sext_result = (operator_i == 7'd35 ? {{24 {operand_a_i[7]}}, operand_a_i[7:0]} : {{16 {operand_a_i[15]}}, operand_a_i[15:0]});
			always @(*) begin
				if (_sv2v_0)
					;
				(* full_case, parallel_case *)
				case (operator_i)
					7'd42: singlebit_result = operand_a_i | shift_result;
					7'd43: singlebit_result = operand_a_i & ~shift_result;
					7'd44: singlebit_result = operand_a_i ^ shift_result;
					default: singlebit_result = {31'h00000000, shift_result[0]};
				endcase
			end
			wire [4:0] rev_shift_amt;
			wire orcb_op;
			assign orcb_op = operator_i == 7'd15;
			assign rev_shift_amt[2:0] = (RV32B == 32'sd2 ? shift_amt[2:0] : {3 {shift_amt[0]}});
			assign rev_shift_amt[4:3] = (RV32B == 32'sd2 ? shift_amt[4:3] : {2 {shift_amt[3]}});
			always @(*) begin
				if (_sv2v_0)
					;
				rev_result = operand_a_i;
				if (rev_shift_amt[0])
					rev_result = ((orcb_op ? rev_result : 32'h00000000) | ((rev_result & 32'h55555555) << 1)) | ((rev_result & 32'haaaaaaaa) >> 1);
				if (rev_shift_amt[1])
					rev_result = ((orcb_op ? rev_result : 32'h00000000) | ((rev_result & 32'h33333333) << 2)) | ((rev_result & 32'hcccccccc) >> 2);
				if (rev_shift_amt[2])
					rev_result = ((orcb_op ? rev_result : 32'h00000000) | ((rev_result & 32'h0f0f0f0f) << 4)) | ((rev_result & 32'hf0f0f0f0) >> 4);
				if (rev_shift_amt[3])
					rev_result = (((RV32B == 32'sd2) && orcb_op ? rev_result : 32'h00000000) | ((rev_result & 32'h00ff00ff) << 8)) | ((rev_result & 32'hff00ff00) >> 8);
				if (rev_shift_amt[4])
					rev_result = (((RV32B == 32'sd2) && orcb_op ? rev_result : 32'h00000000) | ((rev_result & 32'h0000ffff) << 16)) | ((rev_result & 32'hffff0000) >> 16);
			end
			if (RV32B == 32'sd2) begin : gen_alu_rvb_full
				localparam [127:0] SHUFFLE_MASK_L = 128'h00ff00000f000f003030303044444444;
				localparam [127:0] SHUFFLE_MASK_R = 128'h0000ff0000f000f00c0c0c0c22222222;
				localparam [127:0] FLIP_MASK_L = 128'h22001100004400004411000011000000;
				localparam [127:0] FLIP_MASK_R = 128'h00880044000022000000882200000088;
				wire [31:0] SHUFFLE_MASK_NOT [0:3];
				genvar _gv_i_8;
				for (_gv_i_8 = 0; _gv_i_8 < 4; _gv_i_8 = _gv_i_8 + 1) begin : gen_shuffle_mask_not
					localparam i = _gv_i_8;
					assign SHUFFLE_MASK_NOT[i] = ~(SHUFFLE_MASK_L[(3 - i) * 32+:32] | SHUFFLE_MASK_R[(3 - i) * 32+:32]);
				end
				wire shuffle_flip;
				assign shuffle_flip = operator_i == 7'd17;
				reg [3:0] shuffle_mode;
				always @(*) begin
					if (_sv2v_0)
						;
					shuffle_result = operand_a_i;
					if (shuffle_flip) begin
						shuffle_mode[3] = shift_amt[0];
						shuffle_mode[2] = shift_amt[1];
						shuffle_mode[1] = shift_amt[2];
						shuffle_mode[0] = shift_amt[3];
					end
					else
						shuffle_mode = shift_amt[3:0];
					if (shuffle_flip)
						shuffle_result = ((((((((shuffle_result & 32'h88224411) | ((shuffle_result << 6) & FLIP_MASK_L[96+:32])) | ((shuffle_result >> 6) & FLIP_MASK_R[96+:32])) | ((shuffle_result << 9) & FLIP_MASK_L[64+:32])) | ((shuffle_result >> 9) & FLIP_MASK_R[64+:32])) | ((shuffle_result << 15) & FLIP_MASK_L[32+:32])) | ((shuffle_result >> 15) & FLIP_MASK_R[32+:32])) | ((shuffle_result << 21) & FLIP_MASK_L[0+:32])) | ((shuffle_result >> 21) & FLIP_MASK_R[0+:32]);
					if (shuffle_mode[3])
						shuffle_result = (shuffle_result & SHUFFLE_MASK_NOT[0]) | (((shuffle_result << 8) & SHUFFLE_MASK_L[96+:32]) | ((shuffle_result >> 8) & SHUFFLE_MASK_R[96+:32]));
					if (shuffle_mode[2])
						shuffle_result = (shuffle_result & SHUFFLE_MASK_NOT[1]) | (((shuffle_result << 4) & SHUFFLE_MASK_L[64+:32]) | ((shuffle_result >> 4) & SHUFFLE_MASK_R[64+:32]));
					if (shuffle_mode[1])
						shuffle_result = (shuffle_result & SHUFFLE_MASK_NOT[2]) | (((shuffle_result << 2) & SHUFFLE_MASK_L[32+:32]) | ((shuffle_result >> 2) & SHUFFLE_MASK_R[32+:32]));
					if (shuffle_mode[0])
						shuffle_result = (shuffle_result & SHUFFLE_MASK_NOT[3]) | (((shuffle_result << 1) & SHUFFLE_MASK_L[0+:32]) | ((shuffle_result >> 1) & SHUFFLE_MASK_R[0+:32]));
					if (shuffle_flip)
						shuffle_result = ((((((((shuffle_result & 32'h88224411) | ((shuffle_result << 6) & FLIP_MASK_L[96+:32])) | ((shuffle_result >> 6) & FLIP_MASK_R[96+:32])) | ((shuffle_result << 9) & FLIP_MASK_L[64+:32])) | ((shuffle_result >> 9) & FLIP_MASK_R[64+:32])) | ((shuffle_result << 15) & FLIP_MASK_L[32+:32])) | ((shuffle_result >> 15) & FLIP_MASK_R[32+:32])) | ((shuffle_result << 21) & FLIP_MASK_L[0+:32])) | ((shuffle_result >> 21) & FLIP_MASK_R[0+:32]);
				end
				wire [23:0] sel_n;
				wire [7:0] vld_n;
				wire [7:0] sel_b;
				wire [3:0] vld_b;
				genvar _gv_i_9;
				for (_gv_i_9 = 0; _gv_i_9 < 8; _gv_i_9 = _gv_i_9 + 1) begin : gen_sel_vld_n
					localparam i = _gv_i_9;
					assign sel_n[i * 3+:3] = operand_b_i[i * 4+:3];
					assign vld_n[i] = ~|operand_b_i[(i * 4) + 3+:1];
				end
				genvar _gv_i_10;
				for (_gv_i_10 = 0; _gv_i_10 < 4; _gv_i_10 = _gv_i_10 + 1) begin : gen_sel_vld_b
					localparam i = _gv_i_10;
					assign sel_b[i * 2+:2] = operand_b_i[i * 8+:2];
					assign vld_b[i] = ~|operand_b_i[(i * 8) + 2+:6];
				end
				reg [23:0] sel;
				reg [7:0] vld;
				always @(*) begin
					if (_sv2v_0)
						;
					(* full_case, parallel_case *)
					case (operator_i)
						7'd18: begin
							sel = sel_n;
							vld = vld_n;
						end
						7'd19: begin : sv2v_autoblock_9
							reg signed [31:0] b;
							for (b = 0; b < 4; b = b + 1)
								begin
									sel[((b * 2) + 0) * 3+:3] = {sel_b[b * 2+:2], 1'b0};
									sel[((b * 2) + 1) * 3+:3] = {sel_b[b * 2+:2], 1'b1};
									vld[b * 2+:2] = {2 {vld_b[b]}};
								end
						end
						default: begin
							sel = sel_n;
							vld = 1'sb0;
						end
					endcase
				end
				wire [31:0] val_n;
				wire [31:0] xperm_n;
				assign val_n = operand_a_i;
				genvar _gv_i_11;
				for (_gv_i_11 = 0; _gv_i_11 < 8; _gv_i_11 = _gv_i_11 + 1) begin : gen_xperm_n
					localparam i = _gv_i_11;
					assign xperm_n[i * 4+:4] = (vld[i] ? val_n[sel[i * 3+:3] * 4+:4] : {4 {1'sb0}});
				end
				assign xperm_result = xperm_n;
				wire clmul_rmode;
				wire clmul_hmode;
				reg [31:0] clmul_op_a;
				reg [31:0] clmul_op_b;
				wire [31:0] operand_b_rev;
				wire [31:0] clmul_and_stage [0:31];
				wire [31:0] clmul_xor_stage1 [0:15];
				wire [31:0] clmul_xor_stage2 [0:7];
				wire [31:0] clmul_xor_stage3 [0:3];
				wire [31:0] clmul_xor_stage4 [0:1];
				wire [31:0] clmul_result_raw;
				wire [31:0] clmul_result_rev;
				genvar _gv_i_12;
				for (_gv_i_12 = 0; _gv_i_12 < 32; _gv_i_12 = _gv_i_12 + 1) begin : gen_rev_operand_b
					localparam i = _gv_i_12;
					assign operand_b_rev[i] = operand_b_i[31 - i];
				end
				assign clmul_rmode = operator_i == 7'd47;
				assign clmul_hmode = operator_i == 7'd48;
				always @(*) begin
					if (_sv2v_0)
						;
					clmul_op_a = (clmul_rmode | clmul_hmode ? operand_a_rev : operand_a_i);
					clmul_op_b = (clmul_rmode | clmul_hmode ? operand_b_rev : operand_b_i);
				end
				genvar _gv_i_13;
				for (_gv_i_13 = 0; _gv_i_13 < 32; _gv_i_13 = _gv_i_13 + 1) begin : gen_clmul_and_op
					localparam i = _gv_i_13;
					assign clmul_and_stage[i] = (clmul_op_b[i] ? clmul_op_a << i : {32 {1'sb0}});
				end
				genvar _gv_i_14;
				for (_gv_i_14 = 0; _gv_i_14 < 16; _gv_i_14 = _gv_i_14 + 1) begin : gen_clmul_xor_op_l1
					localparam i = _gv_i_14;
					assign clmul_xor_stage1[i] = clmul_and_stage[2 * i] ^ clmul_and_stage[(2 * i) + 1];
				end
				genvar _gv_i_15;
				for (_gv_i_15 = 0; _gv_i_15 < 8; _gv_i_15 = _gv_i_15 + 1) begin : gen_clmul_xor_op_l2
					localparam i = _gv_i_15;
					assign clmul_xor_stage2[i] = clmul_xor_stage1[2 * i] ^ clmul_xor_stage1[(2 * i) + 1];
				end
				genvar _gv_i_16;
				for (_gv_i_16 = 0; _gv_i_16 < 4; _gv_i_16 = _gv_i_16 + 1) begin : gen_clmul_xor_op_l3
					localparam i = _gv_i_16;
					assign clmul_xor_stage3[i] = clmul_xor_stage2[2 * i] ^ clmul_xor_stage2[(2 * i) + 1];
				end
				genvar _gv_i_17;
				for (_gv_i_17 = 0; _gv_i_17 < 2; _gv_i_17 = _gv_i_17 + 1) begin : gen_clmul_xor_op_l4
					localparam i = _gv_i_17;
					assign clmul_xor_stage4[i] = clmul_xor_stage3[2 * i] ^ clmul_xor_stage3[(2 * i) + 1];
				end
				assign clmul_result_raw = clmul_xor_stage4[0] ^ clmul_xor_stage4[1];
				genvar _gv_i_18;
				for (_gv_i_18 = 0; _gv_i_18 < 32; _gv_i_18 = _gv_i_18 + 1) begin : gen_rev_clmul_result
					localparam i = _gv_i_18;
					assign clmul_result_rev[i] = clmul_result_raw[31 - i];
				end
				always @(*) begin
					if (_sv2v_0)
						;
					(* full_case, parallel_case *)
					case (1'b1)
						clmul_rmode: clmul_result = clmul_result_rev;
						clmul_hmode: clmul_result = {1'b0, clmul_result_rev[31:1]};
						default: clmul_result = clmul_result_raw;
					endcase
				end
			end
			else begin : gen_alu_rvb_not_full
				wire [32:1] sv2v_tmp_4A308;
				assign sv2v_tmp_4A308 = 1'sb0;
				always @(*) shuffle_result = sv2v_tmp_4A308;
				assign xperm_result = 1'sb0;
				wire [32:1] sv2v_tmp_31DA6;
				assign sv2v_tmp_31DA6 = 1'sb0;
				always @(*) clmul_result = sv2v_tmp_31DA6;
			end
		end
		else begin : g_no_alu_rvb
			assign bitcnt_result = 1'sb0;
			assign minmax_result = 1'sb0;
			wire [32:1] sv2v_tmp_A0513;
			assign sv2v_tmp_A0513 = 1'sb0;
			always @(*) pack_result = sv2v_tmp_A0513;
			assign sext_result = 1'sb0;
			wire [32:1] sv2v_tmp_75CE4;
			assign sv2v_tmp_75CE4 = 1'sb0;
			always @(*) singlebit_result = sv2v_tmp_75CE4;
			wire [32:1] sv2v_tmp_FA09A;
			assign sv2v_tmp_FA09A = 1'sb0;
			always @(*) rev_result = sv2v_tmp_FA09A;
			wire [32:1] sv2v_tmp_4A308;
			assign sv2v_tmp_4A308 = 1'sb0;
			always @(*) shuffle_result = sv2v_tmp_4A308;
			assign xperm_result = 1'sb0;
			wire [32:1] sv2v_tmp_31DA6;
			assign sv2v_tmp_31DA6 = 1'sb0;
			always @(*) clmul_result = sv2v_tmp_31DA6;
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		result_o = 1'sb0;
		(* full_case, parallel_case *)
		case (operator_i)
			7'd2, 7'd5, 7'd3, 7'd6, 7'd4, 7'd7: result_o = bwlogic_result;
			7'd0, 7'd1, 7'd20, 7'd21, 7'd22: result_o = adder_result;
			7'd10, 7'd9, 7'd8, 7'd12, 7'd11: result_o = shift_result;
			7'd16, 7'd17: result_o = shuffle_result;
			7'd18, 7'd19: result_o = xperm_result;
			7'd27, 7'd28, 7'd25, 7'd26, 7'd23, 7'd24, 7'd40, 7'd41: result_o = {31'h00000000, cmp_result};
			7'd29, 7'd31, 7'd30, 7'd32: result_o = minmax_result;
			7'd37, 7'd38, 7'd39: result_o = {26'h0000000, bitcnt_result};
			7'd33, 7'd34: result_o = pack_result;
			7'd35, 7'd36: result_o = sext_result;
			7'd42, 7'd43, 7'd44, 7'd45: result_o = singlebit_result;
			7'd13, 7'd14, 7'd15: result_o = rev_result;
			7'd46, 7'd47, 7'd48: result_o = clmul_result;
			default:
				;
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
module ibex_branch_predict (
	clk_i,
	rst_ni,
	fetch_rdata_i,
	fetch_pc_i,
	fetch_valid_i,
	predict_branch_taken_o,
	predict_branch_pc_o
);
	reg _sv2v_0;
	input wire clk_i;
	input wire rst_ni;
	input wire [31:0] fetch_rdata_i;
	input wire [31:0] fetch_pc_i;
	input wire fetch_valid_i;
	output wire predict_branch_taken_o;
	output wire [31:0] predict_branch_pc_o;
	wire [31:0] imm_j_type;
	wire [31:0] imm_b_type;
	wire [31:0] imm_cj_type;
	wire [31:0] imm_cb_type;
	reg [31:0] branch_imm;
	wire [31:0] instr;
	wire instr_j;
	wire instr_b;
	wire instr_cj;
	wire instr_cb;
	wire instr_b_taken;
	assign instr = fetch_rdata_i;
	assign imm_j_type = {{12 {instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
	assign imm_b_type = {{19 {instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
	assign imm_cj_type = {{20 {instr[12]}}, instr[12], instr[8], instr[10:9], instr[6], instr[7], instr[2], instr[11], instr[5:3], 1'b0};
	assign imm_cb_type = {{23 {instr[12]}}, instr[12], instr[6:5], instr[2], instr[11:10], instr[4:3], 1'b0};
	assign instr_b = instr[6:0] == 7'h63;
	assign instr_j = instr[6:0] == 7'h6f;
	assign instr_cb = (instr[1:0] == 2'b01) & ((instr[15:13] == 3'b110) | (instr[15:13] == 3'b111));
	assign instr_cj = (instr[1:0] == 2'b01) & ((instr[15:13] == 3'b101) | (instr[15:13] == 3'b001));
	always @(*) begin
		if (_sv2v_0)
			;
		branch_imm = imm_b_type;
		(* full_case, parallel_case *)
		case (1'b1)
			instr_j: branch_imm = imm_j_type;
			instr_b: branch_imm = imm_b_type;
			instr_cj: branch_imm = imm_cj_type;
			instr_cb: branch_imm = imm_cb_type;
			default:
				;
		endcase
	end
	assign instr_b_taken = (instr_b & imm_b_type[31]) | (instr_cb & imm_cb_type[31]);
	assign predict_branch_taken_o = fetch_valid_i & ((instr_j | instr_cj) | instr_b_taken);
	assign predict_branch_pc_o = fetch_pc_i + branch_imm;
	initial _sv2v_0 = 0;
endmodule
module ibex_compressed_decoder (
	clk_i,
	rst_ni,
	valid_i,
	id_in_ready_i,
	instr_i,
	cheriot_enable_i,
	instr_o,
	is_compressed_o,
	gets_expanded_o,
	flush_expanded_i,
	illegal_instr_o
);
	reg _sv2v_0;
	parameter integer RV32ZC = 32'sd3;
	parameter [0:0] ResetAll = 1'b0;
	parameter integer BaseIsa = 32'sd1;
	input wire clk_i;
	input wire rst_ni;
	input wire valid_i;
	input wire id_in_ready_i;
	input wire [31:0] instr_i;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	output reg [31:0] instr_o;
	output wire is_compressed_o;
	output wire [1:0] gets_expanded_o;
	input wire flush_expanded_i;
	output reg illegal_instr_o;
	generate
		if (!((RV32ZC == 32'sd3) || (RV32ZC == 32'sd2))) begin : gen_unused_valid
			wire unused_valid;
			wire unused_id_in_ready;
			assign unused_valid = valid_i;
			assign unused_id_in_ready = id_in_ready_i;
		end
	endgenerate
	function automatic [6:0] cm_stack_adj_base;
		input reg [3:0] rlist;
		(* full_case, parallel_case *)
		case (rlist)
			4'd4, 4'd5, 4'd6, 4'd7: cm_stack_adj_base = 7'd16;
			4'd8, 4'd9, 4'd10, 4'd11: cm_stack_adj_base = 7'd32;
			4'd12, 4'd13, 4'd14: cm_stack_adj_base = 7'd48;
			4'd15: cm_stack_adj_base = 7'd64;
			default: cm_stack_adj_base = 7'd0;
		endcase
	endfunction
	function automatic [6:0] cm_stack_adj;
		input reg [3:0] rlist;
		input reg [1:0] spimm;
		cm_stack_adj = cm_stack_adj_base(rlist) + (spimm * 16);
	endfunction
	function automatic [4:0] cm_stack_adj_word;
		input reg [3:0] rlist;
		input reg [1:0] spimm;
		reg [6:0] tmp;
		reg [1:0] unused_tmp;
		begin
			tmp = cm_stack_adj(rlist, spimm);
			unused_tmp = tmp[1:0];
			cm_stack_adj_word = tmp[6:2];
		end
	endfunction
	function automatic [4:0] cm_rlist_top_reg;
		input reg [4:0] rlist;
		(* full_case, parallel_case *)
		case (rlist)
			5'd16, 5'd15, 5'd14, 5'd13, 5'd12, 5'd11, 5'd10, 5'd9, 5'd8, 5'd7: cm_rlist_top_reg = 5'd11 + rlist;
			5'd6, 5'd5: cm_rlist_top_reg = 5'd3 + rlist;
			5'd4: cm_rlist_top_reg = 5'd1;
			default: cm_rlist_top_reg = 5'd0;
		endcase
	endfunction
	function automatic [31:0] cm_push_store_reg;
		input reg [4:0] rlist;
		input reg [4:0] sp_offset;
		reg [11:0] neg_offset;
		reg signed [11:0] neg_offset_signed;
		reg [31:0] instr;
		begin
			neg_offset_signed = -$signed({5'b00000, sp_offset, 2'b00});
			neg_offset = $unsigned(neg_offset_signed);
			instr[6:0] = 7'h23;
			instr[11:7] = neg_offset[4:0];
			instr[14:12] = 3'b010;
			instr[19:15] = 5'd2;
			instr[24:20] = cm_rlist_top_reg(rlist);
			instr[31:25] = neg_offset[11:5];
			cm_push_store_reg = instr;
		end
	endfunction
	function automatic [31:0] cm_pop_load_reg;
		input reg [4:0] rlist;
		input reg [4:0] sp_offset;
		reg [31:0] instr;
		begin
			instr[6:0] = 7'h03;
			instr[11:7] = cm_rlist_top_reg(rlist);
			instr[14:12] = 3'b010;
			instr[19:15] = 5'd2;
			instr[31:20] = {5'b00000, sp_offset, 2'b00};
			cm_pop_load_reg = instr;
		end
	endfunction
	function automatic [31:0] cm_sp_addi;
		input reg [3:0] rlist;
		input reg [1:0] spimm;
		input reg decr;
		reg [11:0] imm;
		reg signed [11:0] imm_signed;
		reg [31:0] instr;
		begin
			decr = 1'b0;
			imm[11:7] = 1'sb0;
			imm[6:0] = cm_stack_adj(rlist, spimm);
			imm_signed = (decr ? -$signed(imm) : $signed(imm));
			instr[6:0] = 7'h13;
			instr[11:7] = 5'd2;
			instr[14:12] = 3'b000;
			instr[19:15] = 5'd2;
			instr[31:20] = $unsigned(imm_signed);
			cm_sp_addi = instr;
		end
	endfunction
	function automatic [31:0] cm_mv_reg;
		input reg [4:0] src;
		input reg [4:0] dst;
		reg [31:0] instr;
		begin
			instr[6:0] = 7'h13;
			instr[11:7] = dst;
			instr[14:12] = 3'b000;
			instr[19:15] = src;
			instr[31:20] = 12'd0;
			cm_mv_reg = instr;
		end
	endfunction
	function automatic [31:0] cm_zero_a0;
		input reg _sv2v_unused;
		cm_zero_a0 = cm_mv_reg(5'd0, 5'd10);
	endfunction
	function automatic [31:0] cm_ret_ra;
		input reg _sv2v_unused;
		reg [31:0] instr;
		begin
			instr[6:0] = 7'h67;
			instr[11:7] = 5'd0;
			instr[14:12] = 3'b000;
			instr[19:15] = 5'd1;
			instr[31:20] = 12'd0;
			cm_ret_ra = instr;
		end
	endfunction
	function automatic [31:0] cm_mvsa01;
		input reg a01;
		input reg [2:0] rs;
		reg [4:0] src;
		reg [4:0] dst;
		begin
			src = 5'd10 + {4'd0, a01};
			dst = {rs[2:1] > 2'd0, rs[2:1] == 2'd0, rs[2:0]};
			cm_mvsa01 = cm_mv_reg(src, dst);
		end
	endfunction
	function automatic [31:0] cm_mva01s;
		input reg [2:0] rs;
		input reg a01;
		reg [4:0] src;
		reg [4:0] dst;
		begin
			src = {rs[2:1] > 2'd0, rs[2:1] == 2'd0, rs[2:0]};
			dst = 5'd10 + {4'd0, a01};
			cm_mva01s = cm_mv_reg(src, dst);
		end
	endfunction
	function automatic [4:0] cm_rlist_init;
		input reg [3:0] instr_rlist;
		reg [4:0] rlist;
		begin
			rlist = {1'b0, instr_rlist};
			if (rlist == 5'd15)
				rlist = 5'd16;
			cm_rlist_init = rlist;
		end
	endfunction
	reg [4:0] cm_rlist_d;
	reg [4:0] cm_rlist_q;
	reg [4:0] cm_sp_offset_d;
	reg [4:0] cm_sp_offset_q;
	reg [2:0] cm_state_d;
	reg [2:0] cm_state_q;
	reg [1:0] gets_expanded;
	generate
		if ((RV32ZC == 32'sd3) || (RV32ZC == 32'sd2)) begin : gen_gets_expanded
			assign gets_expanded_o = (valid_i ? gets_expanded : 2'd0);
		end
		else begin : gen_gets_expanded
			assign gets_expanded_o = gets_expanded;
		end
	endgenerate
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	always @(*) begin
		if (_sv2v_0)
			;
		instr_o = instr_i;
		illegal_instr_o = 1'b0;
		gets_expanded = 2'd0;
		cm_rlist_d = cm_rlist_q;
		cm_sp_offset_d = cm_sp_offset_q;
		cm_state_d = cm_state_q;
		(* full_case, parallel_case *)
		case (instr_i[1:0])
			2'b00:
				(* full_case, parallel_case *)
				case (instr_i[15:13])
					3'b000: begin
						if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
							instr_o = {2'b00, instr_i[10:7], instr_i[12:11], instr_i[5], instr_i[6], 12'h045, instr_i[4:2], 7'h5b};
						else
							instr_o = {2'b00, instr_i[10:7], instr_i[12:11], instr_i[5], instr_i[6], 12'h041, instr_i[4:2], 7'h13};
						if (instr_i[12:5] == 8'b00000000)
							illegal_instr_o = 1'b1;
					end
					3'b010: instr_o = {5'b00000, instr_i[5], instr_i[12:10], instr_i[6], 4'b0001, instr_i[9:7], 5'b01001, instr_i[4:2], 7'h03};
					3'b011:
						if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
							instr_o = {4'b0000, instr_i[6:5], instr_i[12:10], 5'b00001, instr_i[9:7], 5'b01101, instr_i[4:2], 7'h03};
						else begin
							instr_o = instr_i;
							illegal_instr_o = 1'b1;
						end
					3'b110: instr_o = {5'b00000, instr_i[5], instr_i[12], 2'b01, instr_i[4:2], 2'b01, instr_i[9:7], 3'b010, instr_i[11:10], instr_i[6], 9'h023};
					3'b100:
						if ((RV32ZC == 32'sd3) || (RV32ZC == 32'sd1))
							(* full_case, parallel_case *)
							case (instr_i[12:10])
								3'b000: instr_o = {10'b0000000000, instr_i[5], instr_i[6], 2'b01, instr_i[9:7], 5'b10001, instr_i[4:2], 7'h03};
								3'b001:
									(* full_case, parallel_case *)
									case (instr_i[6])
										1'b0: instr_o = {10'b0000000000, instr_i[5], 3'b001, instr_i[9:7], 5'b10101, instr_i[4:2], 7'h03};
										1'b1: instr_o = {10'b0000000000, instr_i[5], 3'b001, instr_i[9:7], 5'b00101, instr_i[4:2], 7'h03};
										default: illegal_instr_o = 1'b1;
									endcase
								3'b010: instr_o = {9'b000000001, instr_i[4:2], 2'b01, instr_i[9:7], 6'b000000, instr_i[5], instr_i[6], 7'h23};
								3'b011:
									(* full_case, parallel_case *)
									case (instr_i[6])
										1'b0: instr_o = {9'b000000001, instr_i[4:2], 2'b01, instr_i[9:7], 6'b001000, instr_i[5], 8'h23};
										1'b1: illegal_instr_o = 1'b1;
										default: illegal_instr_o = 1'b1;
									endcase
								default: illegal_instr_o = 1'b1;
							endcase
						else
							illegal_instr_o = 1'b1;
					3'b111:
						if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
							instr_o = {4'b0000, instr_i[6:5], instr_i[12], 2'b01, instr_i[4:2], 2'b01, instr_i[9:7], 3'b011, instr_i[11:10], 10'h023};
						else begin
							instr_o = instr_i;
							illegal_instr_o = 1'b1;
						end
					3'b001, 3'b101: illegal_instr_o = 1'b1;
					default: illegal_instr_o = 1'b1;
				endcase
			2'b01:
				(* full_case, parallel_case *)
				case (instr_i[15:13])
					3'b000:
						if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
							instr_o = {{6 {instr_i[12]}}, instr_i[12], instr_i[6:2], instr_i[11:7], 3'b000, ({instr_i[12], instr_i[6:2]} == 6'h00 ? 5'h00 : instr_i[11:7]), 7'h13};
						else
							instr_o = {{6 {instr_i[12]}}, instr_i[12], instr_i[6:2], instr_i[11:7], 3'b000, instr_i[11:7], 7'h13};
					3'b001, 3'b101: instr_o = {instr_i[12], instr_i[8], instr_i[10:9], instr_i[6], instr_i[7], instr_i[2], instr_i[11], instr_i[5:3], {9 {instr_i[12]}}, 4'b0000, ~instr_i[15], 7'h6f};
					3'b010: instr_o = {{6 {instr_i[12]}}, instr_i[12], instr_i[6:2], 8'b00000000, instr_i[11:7], 7'h13};
					3'b011: begin
						instr_o = {{15 {instr_i[12]}}, instr_i[6:2], instr_i[11:7], 7'h37};
						if (((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) && (instr_i[11:7] == 5'h02))
							instr_o = {{3 {instr_i[12]}}, instr_i[4:3], instr_i[5], instr_i[2], instr_i[6], 24'h01115b};
						else if (instr_i[11:7] == 5'h02)
							instr_o = {{3 {instr_i[12]}}, instr_i[4:3], instr_i[5], instr_i[2], instr_i[6], 24'h010113};
						if ({instr_i[12], instr_i[6:2]} == 6'b000000)
							illegal_instr_o = 1'b1;
					end
					3'b100:
						(* full_case, parallel_case *)
						case (instr_i[11:10])
							2'b00, 2'b01: begin
								if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
									instr_o = {1'b0, instr_i[10], 5'b00000, instr_i[6:2], 2'b01, instr_i[9:7], 3'b101, (instr_i[6:2] == 5'b00000 ? 5'b00000 : {2'b01, instr_i[9:7]}), 7'h13};
								else
									instr_o = {1'b0, instr_i[10], 5'b00000, instr_i[6:2], 2'b01, instr_i[9:7], 5'b10101, instr_i[9:7], 7'h13};
								if (instr_i[12] == 1'b1)
									illegal_instr_o = 1'b1;
							end
							2'b10: instr_o = {{6 {instr_i[12]}}, instr_i[12], instr_i[6:2], 2'b01, instr_i[9:7], 5'b11101, instr_i[9:7], 7'h13};
							2'b11:
								(* full_case, parallel_case *)
								case ({instr_i[12], instr_i[6:5]})
									3'b000: instr_o = {9'b010000001, instr_i[4:2], 2'b01, instr_i[9:7], 5'b00001, instr_i[9:7], 7'h33};
									3'b001: instr_o = {9'b000000001, instr_i[4:2], 2'b01, instr_i[9:7], 5'b10001, instr_i[9:7], 7'h33};
									3'b010: instr_o = {9'b000000001, instr_i[4:2], 2'b01, instr_i[9:7], 5'b11001, instr_i[9:7], 7'h33};
									3'b011: instr_o = {9'b000000001, instr_i[4:2], 2'b01, instr_i[9:7], 5'b11101, instr_i[9:7], 7'h33};
									3'b100, 3'b101: illegal_instr_o = 1'b1;
									3'b110:
										if ((RV32ZC == 32'sd3) || (RV32ZC == 32'sd1))
											instr_o = {9'b000000101, instr_i[4:2], 2'b01, instr_i[9:7], 5'b00001, instr_i[9:7], 7'h33};
										else
											illegal_instr_o = 1'b1;
									3'b111:
										if ((RV32ZC == 32'sd3) || (RV32ZC == 32'sd1))
											(* full_case, parallel_case *)
											case ({instr_i[4:2]})
												3'b000: instr_o = {14'h03fd, instr_i[9:7], 5'b11101, instr_i[9:7], 7'h13};
												3'b001: instr_o = {14'b01100000010001, instr_i[9:7], 5'b00101, instr_i[9:7], 7'h13};
												3'b010: instr_o = {14'b00001000000001, instr_i[9:7], 5'b10001, instr_i[9:7], 7'h33};
												3'b011: instr_o = {14'b01100000010101, instr_i[9:7], 5'b00101, instr_i[9:7], 7'h13};
												3'b100: illegal_instr_o = 1'b1;
												3'b101: instr_o = {14'h3ffd, instr_i[9:7], 5'b10001, instr_i[9:7], 7'h13};
												default: illegal_instr_o = 1'b1;
											endcase
										else
											illegal_instr_o = 1'b1;
									default: illegal_instr_o = 1'b1;
								endcase
							default: illegal_instr_o = 1'b1;
						endcase
					3'b110, 3'b111: instr_o = {{4 {instr_i[12]}}, instr_i[6:5], instr_i[2], 7'b0000001, instr_i[9:7], 2'b00, instr_i[13], instr_i[11:10], instr_i[4:3], instr_i[12], 7'h63};
					default: illegal_instr_o = 1'b1;
				endcase
			2'b10:
				(* full_case, parallel_case *)
				case (instr_i[15:13])
					3'b000: begin
						if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
							instr_o = {7'b0000000, instr_i[6:2], instr_i[11:7], 3'b001, (instr_i[6:2] == 5'b00000 ? 5'b00000 : instr_i[11:7]), 7'h13};
						else
							instr_o = {7'b0000000, instr_i[6:2], instr_i[11:7], 3'b001, instr_i[11:7], 7'h13};
						if (instr_i[12] == 1'b1)
							illegal_instr_o = 1'b1;
					end
					3'b010: begin
						instr_o = {4'b0000, instr_i[3:2], instr_i[12], instr_i[6:4], 10'h012, instr_i[11:7], 7'h03};
						if (instr_i[11:7] == 5'b00000)
							illegal_instr_o = 1'b1;
					end
					3'b011:
						if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) begin
							instr_o = {3'b000, instr_i[4:2], instr_i[12], instr_i[6:5], 11'h013, instr_i[11:7], 7'h03};
							if (instr_i[11:7] == 5'b00000)
								illegal_instr_o = 1'b1;
						end
						else begin
							instr_o = instr_i;
							illegal_instr_o = 1'b1;
						end
					3'b100:
						if (instr_i[12] == 1'b0) begin
							if (instr_i[6:2] != 5'b00000)
								instr_o = {7'b0000000, instr_i[6:2], 8'b00000000, instr_i[11:7], 7'h33};
							else begin
								instr_o = {12'b000000000000, instr_i[11:7], 15'h0067};
								if (instr_i[11:7] == 5'b00000)
									illegal_instr_o = 1'b1;
							end
						end
						else if (instr_i[6:2] != 5'b00000)
							instr_o = {7'b0000000, instr_i[6:2], instr_i[11:7], 3'b000, instr_i[11:7], 7'h33};
						else if (instr_i[11:7] == 5'b00000)
							instr_o = 32'h00100073;
						else
							instr_o = {12'b000000000000, instr_i[11:7], 15'h00e7};
					3'b101:
						if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
							illegal_instr_o = 1'b1;
						else if ((RV32ZC == 32'sd3) || (RV32ZC == 32'sd2))
							(* full_case, parallel_case *)
							casez (instr_i[12:8])
								5'b11000: begin
									gets_expanded = 2'd1;
									(* full_case, parallel_case *)
									case (cm_state_q)
										3'd0: begin
											cm_rlist_d = cm_rlist_init(instr_i[7:4]);
											instr_o = cm_push_store_reg(cm_rlist_d, 5'd1);
											if (cm_rlist_d <= 5'd3) begin
												illegal_instr_o = 1'b1;
												gets_expanded = 2'd0;
											end
											else if (cm_rlist_d == 5'd4) begin
												if (valid_i && id_in_ready_i)
													cm_state_d = 3'd2;
											end
											else begin
												cm_rlist_d = cm_rlist_d - 5'd1;
												cm_sp_offset_d = 5'd2;
												if (valid_i && id_in_ready_i)
													cm_state_d = 3'd1;
											end
										end
										3'd1: begin
											instr_o = cm_push_store_reg(cm_rlist_q, cm_sp_offset_q);
											if (id_in_ready_i) begin
												cm_rlist_d = cm_rlist_q - 5'd1;
												cm_sp_offset_d = cm_sp_offset_q + 5'd1;
												if (cm_rlist_q == 5'd4)
													cm_state_d = 3'd2;
											end
										end
										3'd2: begin
											instr_o = cm_sp_addi(instr_i[7:4], instr_i[3:2], 1'b1);
											if (id_in_ready_i) begin
												gets_expanded = 2'd3;
												cm_state_d = 3'd0;
											end
										end
										default: cm_state_d = 3'd0;
									endcase
								end
								5'b11010, 5'b11100, 5'b11110: begin
									gets_expanded = 2'd1;
									(* full_case, parallel_case *)
									case (cm_state_q)
										3'd0: begin
											cm_rlist_d = cm_rlist_init(instr_i[7:4]);
											cm_sp_offset_d = cm_stack_adj_word(instr_i[7:4], instr_i[3:2]) - 5'd1;
											instr_o = cm_pop_load_reg(cm_rlist_d, cm_sp_offset_d);
											if (cm_rlist_d <= 5'd3) begin
												illegal_instr_o = 1'b1;
												gets_expanded = 2'd0;
											end
											else if (cm_rlist_d == 5'd4) begin
												if (valid_i && id_in_ready_i)
													cm_state_d = 3'd4;
											end
											else begin
												cm_rlist_d = cm_rlist_d - 5'd1;
												cm_sp_offset_d = cm_sp_offset_d - 5'd1;
												if (valid_i && id_in_ready_i)
													cm_state_d = 3'd3;
											end
										end
										3'd3: begin
											instr_o = cm_pop_load_reg(cm_rlist_q, cm_sp_offset_q);
											if (id_in_ready_i) begin
												cm_rlist_d = cm_rlist_q - 5'd1;
												cm_sp_offset_d = cm_sp_offset_q - 5'd1;
												if (cm_rlist_q == 5'd4)
													cm_state_d = 3'd4;
											end
										end
										3'd4: begin
											instr_o = cm_sp_addi(instr_i[7:4], instr_i[3:2], 1'b0);
											gets_expanded = 2'd2;
											if (id_in_ready_i)
												(* full_case, parallel_case *)
												case (instr_i[12:8])
													5'b11100: cm_state_d = 3'd5;
													5'b11110: cm_state_d = 3'd6;
													default: begin
														gets_expanded = 2'd3;
														cm_state_d = 3'd0;
													end
												endcase
										end
										3'd5: begin
											instr_o = cm_zero_a0(0);
											gets_expanded = 2'd2;
											if (id_in_ready_i)
												cm_state_d = 3'd6;
										end
										3'd6: begin
											instr_o = cm_ret_ra(0);
											if (id_in_ready_i) begin
												gets_expanded = 2'd3;
												cm_state_d = 3'd0;
											end
										end
										default: cm_state_d = 3'd0;
									endcase
								end
								5'b011zz:
									(* full_case, parallel_case *)
									case (instr_i[6:5])
										2'b01: begin
											gets_expanded = 2'd1;
											(* full_case, parallel_case *)
											case (cm_state_q)
												3'd0: begin
													instr_o = cm_mvsa01(1'b0, instr_i[9:7]);
													if (instr_i[9:7] == instr_i[4:2]) begin
														illegal_instr_o = 1'b1;
														gets_expanded = 2'd0;
													end
													else begin
														gets_expanded = 2'd2;
														if (valid_i && id_in_ready_i)
															cm_state_d = 3'd7;
													end
												end
												3'd7: begin
													instr_o = cm_mvsa01(1'b1, instr_i[4:2]);
													if (id_in_ready_i) begin
														gets_expanded = 2'd3;
														cm_state_d = 3'd0;
													end
												end
												default: cm_state_d = 3'd0;
											endcase
										end
										2'b11: begin
											gets_expanded = 2'd1;
											(* full_case, parallel_case *)
											case (cm_state_q)
												3'd0: begin
													instr_o = cm_mva01s(instr_i[9:7], 1'b0);
													gets_expanded = 2'd2;
													if (valid_i && id_in_ready_i)
														cm_state_d = 3'd7;
												end
												3'd7: begin
													instr_o = cm_mva01s(instr_i[4:2], 1'b1);
													if (id_in_ready_i) begin
														gets_expanded = 2'd3;
														cm_state_d = 3'd0;
													end
												end
												default: cm_state_d = 3'd0;
											endcase
										end
										default: illegal_instr_o = 1'b1;
									endcase
								default: illegal_instr_o = 1'b1;
							endcase
						else
							illegal_instr_o = 1'b1;
					3'b110: instr_o = {4'b0000, instr_i[8:7], instr_i[12], instr_i[6:2], 8'h12, instr_i[11:9], 9'h023};
					3'b111:
						if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
							instr_o = {3'b000, instr_i[9:7], instr_i[12], instr_i[6:2], 8'h13, instr_i[11:10], 10'h023};
						else begin
							instr_o = instr_i;
							illegal_instr_o = 1'b1;
						end
					3'b001: illegal_instr_o = 1'b1;
					default: illegal_instr_o = 1'b1;
				endcase
			2'b11:
				;
			default: illegal_instr_o = 1'b1;
		endcase
	end
	assign is_compressed_o = instr_i[1:0] != 2'b11;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			cm_state_q <= 3'd0;
		else
			cm_state_q <= (flush_expanded_i ? 3'd0 : cm_state_d);
	generate
		if (ResetAll) begin : g_cm_meta_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					cm_rlist_q <= 1'sb0;
					cm_sp_offset_q <= 1'sb0;
				end
				else begin
					cm_rlist_q <= cm_rlist_d;
					cm_sp_offset_q <= cm_sp_offset_d;
				end
		end
		else begin : g_cm_meta_nr
			always @(posedge clk_i) begin
				cm_rlist_q <= cm_rlist_d;
				cm_sp_offset_q <= cm_sp_offset_d;
			end
		end
		if (BaseIsa != 32'sd1) begin : gen_no_cheriot_cdec
			wire unused_cheriot_enable;
			assign unused_cheriot_enable = ^cheriot_enable_i;
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
module ibex_controller (
	clk_i,
	rst_ni,
	cheriot_enable_i,
	ctrl_busy_o,
	illegal_insn_i,
	ecall_insn_i,
	mret_insn_i,
	dret_insn_i,
	wfi_insn_i,
	ebrk_insn_i,
	csr_pipe_flush_i,
	csr_access_i,
	csr_cheriot_always_ok_i,
	instr_valid_i,
	dummy_instr_id_i,
	instr_i,
	instr_compressed_i,
	instr_is_compressed_i,
	instr_gets_expanded_i,
	instr_bp_taken_i,
	instr_fetch_err_i,
	instr_fetch_err_plus2_i,
	instr_fetch_cheriot_acc_vio_i,
	instr_fetch_cheriot_bound_vio_i,
	pc_id_i,
	instr_valid_clear_o,
	id_in_ready_o,
	controller_run_o,
	instr_exec_i,
	instr_req_o,
	pc_set_o,
	pc_mux_o,
	nt_branch_mispredict_o,
	exc_pc_mux_o,
	exc_cause_o,
	lsu_addr_last_i,
	load_err_i,
	store_err_i,
	mem_resp_intg_err_i,
	lsu_err_is_cheriot_i,
	wb_exception_o,
	id_exception_o,
	id_exception_nc_o,
	branch_set_i,
	branch_not_set_i,
	jump_set_i,
	csr_mstatus_mie_i,
	irq_pending_i,
	irqs_i,
	irq_nm_ext_i,
	nmi_mode_o,
	debug_req_i,
	debug_cause_o,
	debug_csr_save_o,
	debug_mode_o,
	debug_mode_entering_o,
	debug_single_step_i,
	debug_ebreakm_i,
	debug_ebreaku_i,
	trigger_match_i,
	csr_save_if_o,
	csr_save_id_o,
	csr_save_wb_o,
	csr_restore_mret_id_o,
	csr_restore_dret_id_o,
	csr_save_cause_o,
	csr_mepcc_clrtag_o,
	csr_mtval_o,
	priv_mode_i,
	csr_pcc_perm_sr_i,
	stall_id_i,
	stall_wb_i,
	flush_id_o,
	ready_wb_i,
	perf_jump_o,
	perf_tbranch_o,
	instr_is_cheriot_i,
	cheriot_ex_valid_i,
	cheriot_ex_err_i,
	cheriot_wb_err_i,
	cheriot_ex_err_info_i,
	cheriot_wb_err_info_i,
	cheriot_branch_req_i,
	cheriot_branch_target_i
);
	reg _sv2v_0;
	parameter integer BaseIsa = 32'sd0;
	parameter [0:0] WritebackStage = 1'b0;
	parameter [0:0] BranchPredictor = 1'b0;
	parameter [0:0] MemECC = 1'b0;
	input wire clk_i;
	input wire rst_ni;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	output reg ctrl_busy_o;
	input wire illegal_insn_i;
	input wire ecall_insn_i;
	input wire mret_insn_i;
	input wire dret_insn_i;
	input wire wfi_insn_i;
	input wire ebrk_insn_i;
	input wire csr_pipe_flush_i;
	input wire csr_access_i;
	input wire csr_cheriot_always_ok_i;
	input wire instr_valid_i;
	input wire dummy_instr_id_i;
	input wire [31:0] instr_i;
	input wire [15:0] instr_compressed_i;
	input wire instr_is_compressed_i;
	input wire [1:0] instr_gets_expanded_i;
	input wire instr_bp_taken_i;
	input wire instr_fetch_err_i;
	input wire instr_fetch_err_plus2_i;
	input wire instr_fetch_cheriot_acc_vio_i;
	input wire instr_fetch_cheriot_bound_vio_i;
	input wire [31:0] pc_id_i;
	output wire instr_valid_clear_o;
	output wire id_in_ready_o;
	output reg controller_run_o;
	input wire instr_exec_i;
	output reg instr_req_o;
	output reg pc_set_o;
	output reg [2:0] pc_mux_o;
	output reg nt_branch_mispredict_o;
	output reg [1:0] exc_pc_mux_o;
	output reg [6:0] exc_cause_o;
	input wire [31:0] lsu_addr_last_i;
	input wire load_err_i;
	input wire store_err_i;
	input wire mem_resp_intg_err_i;
	input wire lsu_err_is_cheriot_i;
	output wire wb_exception_o;
	output wire id_exception_o;
	output wire id_exception_nc_o;
	input wire branch_set_i;
	input wire branch_not_set_i;
	input wire jump_set_i;
	input wire csr_mstatus_mie_i;
	input wire irq_pending_i;
	input wire [17:0] irqs_i;
	input wire irq_nm_ext_i;
	output wire nmi_mode_o;
	input wire debug_req_i;
	output wire [2:0] debug_cause_o;
	output reg debug_csr_save_o;
	output wire debug_mode_o;
	output reg debug_mode_entering_o;
	input wire debug_single_step_i;
	input wire debug_ebreakm_i;
	input wire debug_ebreaku_i;
	input wire trigger_match_i;
	output reg csr_save_if_o;
	output reg csr_save_id_o;
	output reg csr_save_wb_o;
	output reg csr_restore_mret_id_o;
	output reg csr_restore_dret_id_o;
	output reg csr_save_cause_o;
	output reg csr_mepcc_clrtag_o;
	output reg [31:0] csr_mtval_o;
	input wire [1:0] priv_mode_i;
	input wire csr_pcc_perm_sr_i;
	input wire stall_id_i;
	input wire stall_wb_i;
	output wire flush_id_o;
	input wire ready_wb_i;
	output reg perf_jump_o;
	output reg perf_tbranch_o;
	input wire instr_is_cheriot_i;
	input wire cheriot_ex_valid_i;
	input wire cheriot_ex_err_i;
	input wire cheriot_wb_err_i;
	input wire [11:0] cheriot_ex_err_info_i;
	input wire [15:0] cheriot_wb_err_info_i;
	input wire cheriot_branch_req_i;
	input wire [31:0] cheriot_branch_target_i;
	reg [3:0] ctrl_fsm_cs;
	reg [3:0] ctrl_fsm_ns;
	reg nmi_mode_q;
	reg nmi_mode_d;
	reg debug_mode_q;
	reg debug_mode_d;
	wire [2:0] debug_cause_d;
	reg [2:0] debug_cause_q;
	reg load_err_q;
	wire load_err_d;
	reg store_err_q;
	wire store_err_d;
	reg lsu_err_is_cheriot_q;
	reg exc_req_q;
	wire exc_req_d;
	wire exc_req_nc;
	wire exc_req_wb;
	reg illegal_insn_q;
	wire illegal_insn_d;
	reg cheriot_ex_err_q;
	wire cheriot_ex_err_d;
	reg cheriot_wb_err_q;
	reg cheriot_asr_err_q;
	wire cheriot_asr_err_d;
	reg instr_fetch_err_prio;
	reg illegal_insn_prio;
	reg ecall_insn_prio;
	reg ebrk_insn_prio;
	reg store_err_prio;
	reg load_err_prio;
	reg cheriot_ex_err_prio;
	reg cheriot_wb_err_prio;
	reg cheriot_asr_err_prio;
	wire stall;
	reg halt_if;
	reg retain_id;
	reg flush_id;
	wire exc_req_lsu;
	wire special_req;
	wire special_req_pc_change;
	wire special_req_flush_only;
	wire do_single_step_d;
	reg do_single_step_q;
	wire enter_debug_mode_prio_d;
	reg enter_debug_mode_prio_q;
	wire enter_debug_mode;
	wire ebreak_into_debug;
	wire irq_enabled;
	wire handle_irq;
	wire id_wb_pending;
	wire irq_nm;
	wire irq_nm_int;
	wire [31:0] irq_nm_int_mtval;
	wire [4:0] irq_nm_int_cause;
	reg [3:0] mfip_id;
	wire unused_irq_timer;
	wire ecall_insn;
	wire mret_insn;
	wire dret_insn;
	wire wfi_insn;
	wire ebrk_insn;
	wire csr_pipe_flush;
	wire instr_fetch_err;
	wire cheriot_ex_err;
	wire mret_cheriot_asr_err;
	wire csr_cheriot_asr_err;
	assign load_err_d = load_err_i;
	assign store_err_d = store_err_i;
	assign ecall_insn = ecall_insn_i & instr_valid_i;
	assign mret_insn = mret_insn_i & instr_valid_i;
	assign dret_insn = dret_insn_i & instr_valid_i;
	assign wfi_insn = wfi_insn_i & instr_valid_i;
	assign ebrk_insn = ebrk_insn_i & instr_valid_i;
	assign csr_pipe_flush = csr_pipe_flush_i & instr_valid_i;
	assign instr_fetch_err = instr_fetch_err_i & instr_valid_i;
	assign cheriot_ex_err = (cheriot_ex_err_i & instr_is_cheriot_i) & instr_valid_i;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	generate
		if (BaseIsa == 32'sd1) begin : g_cheriot_asr_err
			assign mret_cheriot_asr_err = ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & ~csr_pcc_perm_sr_i) & mret_insn;
			assign csr_cheriot_asr_err = (((((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & ~csr_pcc_perm_sr_i) & instr_valid_i) & csr_access_i) & ~illegal_insn_i) & ~csr_cheriot_always_ok_i;
		end
		else begin : g_no_cheriot_asr_err
			assign mret_cheriot_asr_err = 1'b0;
			assign csr_cheriot_asr_err = 1'b0;
			wire unused_cheriot_asr_inputs;
			assign unused_cheriot_asr_inputs = ^{csr_access_i, csr_cheriot_always_ok_i, csr_pcc_perm_sr_i, instr_fetch_cheriot_acc_vio_i, instr_fetch_cheriot_bound_vio_i};
		end
	endgenerate
	assign illegal_insn_d = illegal_insn_i & (ctrl_fsm_cs != 4'd6);
	assign cheriot_ex_err_d = ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_ex_err) & (ctrl_fsm_cs != 4'd6);
	assign cheriot_asr_err_d = (~illegal_insn_i & csr_cheriot_asr_err) | mret_cheriot_asr_err;
	assign exc_req_d = (((((ecall_insn | ebrk_insn) | illegal_insn_d) | instr_fetch_err) | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_ex_err)) | cheriot_asr_err_d) & (ctrl_fsm_cs != 4'd6);
	assign exc_req_nc = ((((ecall_insn | ebrk_insn) | illegal_insn_d) | instr_fetch_err) | cheriot_asr_err_d) & (ctrl_fsm_cs != 4'd6);
	assign exc_req_lsu = store_err_i | load_err_i;
	assign exc_req_wb = exc_req_lsu | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_wb_err_i);
	assign id_exception_o = exc_req_d;
	assign id_exception_nc_o = exc_req_nc;
	assign special_req_flush_only = wfi_insn | csr_pipe_flush;
	assign special_req_pc_change = ((mret_insn | dret_insn) | exc_req_d) | exc_req_wb;
	assign special_req = special_req_pc_change | special_req_flush_only;
	assign id_wb_pending = instr_valid_i | ~ready_wb_i;
	generate
		if (WritebackStage) begin : g_wb_exceptions
			always @(*) begin
				if (_sv2v_0)
					;
				instr_fetch_err_prio = 0;
				illegal_insn_prio = 0;
				ecall_insn_prio = 0;
				ebrk_insn_prio = 0;
				store_err_prio = 0;
				load_err_prio = 0;
				cheriot_ex_err_prio = 1'b0;
				cheriot_wb_err_prio = 1'b0;
				cheriot_asr_err_prio = 1'b0;
				if (store_err_q)
					store_err_prio = 1'b1;
				else if (load_err_q)
					load_err_prio = 1'b1;
				else if ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_wb_err_q)
					cheriot_wb_err_prio = 1'b1;
				else if (instr_fetch_err)
					instr_fetch_err_prio = 1'b1;
				else if (illegal_insn_q)
					illegal_insn_prio = 1'b1;
				else if (ecall_insn)
					ecall_insn_prio = 1'b1;
				else if (ebrk_insn)
					ebrk_insn_prio = 1'b1;
				else if ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_ex_err_q)
					cheriot_ex_err_prio = 1'b1;
				else if (cheriot_asr_err_q)
					cheriot_asr_err_prio = 1'b1;
			end
			assign wb_exception_o = (((load_err_q | store_err_q) | load_err_i) | store_err_i) | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_wb_err_i);
		end
		else begin : g_no_wb_exceptions
			always @(*) begin
				if (_sv2v_0)
					;
				instr_fetch_err_prio = 0;
				illegal_insn_prio = 0;
				ecall_insn_prio = 0;
				ebrk_insn_prio = 0;
				store_err_prio = 0;
				load_err_prio = 0;
				cheriot_wb_err_prio = 1'b0;
				cheriot_ex_err_prio = 1'b0;
				cheriot_asr_err_prio = 1'b0;
				if (instr_fetch_err)
					instr_fetch_err_prio = 1'b1;
				else if (illegal_insn_q)
					illegal_insn_prio = 1'b1;
				else if (ecall_insn)
					ecall_insn_prio = 1'b1;
				else if (ebrk_insn)
					ebrk_insn_prio = 1'b1;
				else if ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_ex_err_q)
					cheriot_ex_err_prio = 1'b1;
				else if (store_err_q)
					store_err_prio = 1'b1;
				else if (load_err_q)
					load_err_prio = 1'b1;
				else if ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_wb_err_q)
					cheriot_wb_err_prio = 1'b1;
				else if (cheriot_asr_err_q)
					cheriot_asr_err_prio = 1'b1;
			end
			assign wb_exception_o = 1'b0;
		end
		if (MemECC) begin : g_intg_irq_int
			reg mem_resp_intg_err_irq_pending_q;
			wire mem_resp_intg_err_irq_pending_d;
			reg [31:0] mem_resp_intg_err_addr_q;
			reg [31:0] mem_resp_intg_err_addr_d;
			reg mem_resp_intg_err_irq_set;
			reg mem_resp_intg_err_irq_clear;
			wire entering_nmi;
			assign entering_nmi = nmi_mode_d & ~nmi_mode_q;
			always @(*) begin
				if (_sv2v_0)
					;
				mem_resp_intg_err_addr_d = mem_resp_intg_err_addr_q;
				mem_resp_intg_err_irq_set = 1'b0;
				mem_resp_intg_err_irq_clear = 1'b0;
				if (mem_resp_intg_err_irq_pending_q) begin
					if (entering_nmi & !irq_nm_ext_i)
						mem_resp_intg_err_irq_clear = 1'b1;
				end
				else if (mem_resp_intg_err_i) begin
					mem_resp_intg_err_addr_d = lsu_addr_last_i;
					mem_resp_intg_err_irq_set = 1'b1;
				end
			end
			assign mem_resp_intg_err_irq_pending_d = (mem_resp_intg_err_irq_pending_q & ~mem_resp_intg_err_irq_clear) | mem_resp_intg_err_irq_set;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					mem_resp_intg_err_irq_pending_q <= 1'b0;
					mem_resp_intg_err_addr_q <= 1'sb0;
				end
				else begin
					mem_resp_intg_err_irq_pending_q <= mem_resp_intg_err_irq_pending_d;
					mem_resp_intg_err_addr_q <= mem_resp_intg_err_addr_d;
				end
			assign irq_nm_int = mem_resp_intg_err_irq_pending_q;
			assign irq_nm_int_cause = 5'b00000;
			assign irq_nm_int_mtval = mem_resp_intg_err_addr_q;
		end
		else begin : g_no_intg_irq_int
			wire unused_mem_resp_intg_err_i;
			assign unused_mem_resp_intg_err_i = mem_resp_intg_err_i;
			assign irq_nm_int = 1'b0;
			assign irq_nm_int_cause = 5'd0;
			assign irq_nm_int_mtval = 1'sb0;
		end
	endgenerate
	assign do_single_step_d = (instr_valid_i & ~dummy_instr_id_i ? ~debug_mode_q & debug_single_step_i : do_single_step_q);
	assign enter_debug_mode_prio_d = ((debug_req_i | do_single_step_d) & ~debug_mode_q) & !(|{instr_gets_expanded_i == 2'd1, instr_gets_expanded_i == 2'd2});
	assign enter_debug_mode = enter_debug_mode_prio_d | ((trigger_match_i & ~debug_mode_q) & !(|{instr_gets_expanded_i == 2'd1, instr_gets_expanded_i == 2'd2}));
	assign ebreak_into_debug = (priv_mode_i == 2'b11 ? debug_ebreakm_i : (priv_mode_i == 2'b00 ? debug_ebreaku_i : 1'b0));
	assign irq_nm = irq_nm_ext_i | irq_nm_int;
	assign irq_enabled = csr_mstatus_mie_i | (priv_mode_i == 2'b00);
	assign handle_irq = (((~debug_mode_q & ~debug_single_step_i) & ~nmi_mode_q) & (irq_nm | (irq_pending_i & irq_enabled))) & (instr_gets_expanded_i != 2'd2);
	always @(*) begin : gen_mfip_id
		if (_sv2v_0)
			;
		mfip_id = 4'd0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 14; i >= 0; i = i - 1)
				if (irqs_i[0 + i])
					mfip_id = i[3:0];
		end
	end
	assign unused_irq_timer = irqs_i[16];
	assign debug_cause_d = (ebrk_insn_prio & ebreak_into_debug ? 3'h1 : (debug_req_i ? 3'h3 : (do_single_step_d ? 3'h4 : (trigger_match_i & (ctrl_fsm_cs != 4'd6) ? 3'h2 : 3'h0))));
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			debug_cause_q <= 3'h0;
		else
			debug_cause_q <= debug_cause_d;
	assign debug_cause_o = debug_cause_q;
	localparam [6:0] ibex_pkg_ExcCauseBreakpoint = 7'h03;
	localparam [6:0] ibex_pkg_ExcCauseCheriFault = 7'h1c;
	localparam [6:0] ibex_pkg_ExcCauseEcallMMode = 7'h0b;
	localparam [6:0] ibex_pkg_ExcCauseEcallUMode = 7'h08;
	localparam [6:0] ibex_pkg_ExcCauseIllegalInsn = 7'h02;
	localparam [6:0] ibex_pkg_ExcCauseInsnAddrMisa = 7'h00;
	localparam [6:0] ibex_pkg_ExcCauseInstrAccessFault = 7'h01;
	localparam [6:0] ibex_pkg_ExcCauseIrqExternalM = 7'h2b;
	localparam [6:0] ibex_pkg_ExcCauseIrqNm = 7'h3f;
	localparam [6:0] ibex_pkg_ExcCauseIrqSoftwareM = 7'h23;
	localparam [6:0] ibex_pkg_ExcCauseIrqTimerM = 7'h27;
	localparam [6:0] ibex_pkg_ExcCauseLoadAccessFault = 7'h05;
	localparam [6:0] ibex_pkg_ExcCauseLoadAddrMisaligned = 7'h04;
	localparam [6:0] ibex_pkg_ExcCauseStoreAccessFault = 7'h07;
	localparam [6:0] ibex_pkg_ExcCauseStoreAddrMisaligned = 7'h06;
	function automatic [4:0] sv2v_cast_5;
		input reg [4:0] inp;
		sv2v_cast_5 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		instr_req_o = 1'b1;
		csr_save_if_o = 1'b0;
		csr_save_id_o = 1'b0;
		csr_save_wb_o = 1'b0;
		csr_restore_mret_id_o = 1'b0;
		csr_restore_dret_id_o = 1'b0;
		csr_save_cause_o = 1'b0;
		csr_mepcc_clrtag_o = 1'b0;
		csr_mtval_o = 1'sb0;
		pc_mux_o = 3'd0;
		pc_set_o = 1'b0;
		nt_branch_mispredict_o = 1'b0;
		exc_pc_mux_o = 2'd1;
		exc_cause_o = ibex_pkg_ExcCauseInsnAddrMisa;
		ctrl_fsm_ns = ctrl_fsm_cs;
		ctrl_busy_o = 1'b1;
		halt_if = 1'b0;
		retain_id = 1'b0;
		flush_id = 1'b0;
		debug_csr_save_o = 1'b0;
		debug_mode_d = debug_mode_q;
		debug_mode_entering_o = 1'b0;
		nmi_mode_d = nmi_mode_q;
		perf_tbranch_o = 1'b0;
		perf_jump_o = 1'b0;
		controller_run_o = 1'b0;
		(* full_case, parallel_case *)
		case (ctrl_fsm_cs)
			4'd0: begin
				instr_req_o = 1'b0;
				pc_mux_o = 3'd0;
				pc_set_o = 1'b1;
				ctrl_fsm_ns = 4'd1;
			end
			4'd1: begin
				instr_req_o = 1'b1;
				pc_mux_o = 3'd0;
				pc_set_o = 1'b1;
				ctrl_fsm_ns = 4'd4;
			end
			4'd2: begin
				ctrl_busy_o = 1'b0;
				instr_req_o = 1'b0;
				halt_if = 1'b1;
				flush_id = 1'b1;
				ctrl_fsm_ns = 4'd3;
			end
			4'd3: begin
				instr_req_o = 1'b0;
				halt_if = 1'b1;
				flush_id = 1'b1;
				if ((((irq_nm || irq_pending_i) || debug_req_i) || debug_mode_q) || debug_single_step_i)
					ctrl_fsm_ns = 4'd4;
				else
					ctrl_busy_o = 1'b0;
			end
			4'd4: begin
				if (id_in_ready_o)
					ctrl_fsm_ns = 4'd5;
				if (handle_irq) begin
					ctrl_fsm_ns = 4'd7;
					halt_if = 1'b1;
				end
				if (enter_debug_mode) begin
					ctrl_fsm_ns = 4'd8;
					halt_if = 1'b1;
				end
			end
			4'd5: begin
				controller_run_o = 1'b1;
				pc_mux_o = 3'd1;
				if (special_req) begin
					retain_id = 1'b1;
					if (ready_wb_i | wb_exception_o)
						ctrl_fsm_ns = 4'd6;
				end
				if ((branch_set_i || jump_set_i) || ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_branch_req_i)) begin
					pc_set_o = (BranchPredictor ? ~instr_bp_taken_i : 1'b1);
					perf_tbranch_o = branch_set_i;
					perf_jump_o = jump_set_i;
				end
				if (BranchPredictor) begin
					if (instr_bp_taken_i & branch_not_set_i)
						nt_branch_mispredict_o = 1'b1;
				end
				if ((enter_debug_mode || handle_irq) && (stall || id_wb_pending))
					halt_if = 1'b1;
				if ((!stall && !special_req) && !id_wb_pending) begin
					if (enter_debug_mode) begin
						ctrl_fsm_ns = 4'd8;
						halt_if = 1'b1;
					end
					else if (handle_irq) begin
						ctrl_fsm_ns = 4'd7;
						halt_if = 1'b1;
					end
				end
			end
			4'd7: begin
				pc_mux_o = 3'd2;
				exc_pc_mux_o = 2'd1;
				if (handle_irq) begin
					pc_set_o = 1'b1;
					csr_save_if_o = 1'b1;
					csr_save_cause_o = 1'b1;
					if (irq_nm && !nmi_mode_q) begin
						exc_cause_o = (irq_nm_ext_i ? ibex_pkg_ExcCauseIrqNm : {2'b10, irq_nm_int_cause});
						if (irq_nm_int & !irq_nm_ext_i)
							csr_mtval_o = irq_nm_int_mtval;
						nmi_mode_d = 1'b1;
					end
					else if (irqs_i[14-:15] != 15'b000000000000000)
						exc_cause_o = {2'b01, sv2v_cast_5({1'b1, mfip_id})};
					else if (irqs_i[15])
						exc_cause_o = ibex_pkg_ExcCauseIrqExternalM;
					else if (irqs_i[17])
						exc_cause_o = ibex_pkg_ExcCauseIrqSoftwareM;
					else
						exc_cause_o = ibex_pkg_ExcCauseIrqTimerM;
				end
				ctrl_fsm_ns = 4'd5;
			end
			4'd8: begin
				pc_mux_o = 3'd2;
				exc_pc_mux_o = 2'd2;
				flush_id = 1'b1;
				pc_set_o = 1'b1;
				csr_save_if_o = 1'b1;
				debug_csr_save_o = 1'b1;
				csr_save_cause_o = 1'b1;
				debug_mode_d = 1'b1;
				debug_mode_entering_o = 1'b1;
				ctrl_fsm_ns = 4'd5;
			end
			4'd9: begin
				flush_id = 1'b1;
				pc_mux_o = 3'd2;
				pc_set_o = 1'b1;
				exc_pc_mux_o = 2'd2;
				if (ebreak_into_debug && !debug_mode_q) begin
					csr_save_cause_o = 1'b1;
					csr_save_id_o = 1'b1;
					debug_csr_save_o = 1'b1;
				end
				debug_mode_d = 1'b1;
				debug_mode_entering_o = 1'b1;
				ctrl_fsm_ns = 4'd5;
			end
			4'd6: begin
				halt_if = 1'b1;
				flush_id = 1'b1;
				ctrl_fsm_ns = 4'd5;
				if (((exc_req_q || store_err_q) || load_err_q) || ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_wb_err_q)) begin
					pc_set_o = 1'b1;
					pc_mux_o = 3'd2;
					exc_pc_mux_o = (debug_mode_q ? 2'd3 : 2'd0);
					if (WritebackStage) begin : g_writeback_mepc_save
						csr_save_id_o = ~((store_err_q | load_err_q) | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_wb_err_q));
						csr_save_wb_o = (store_err_q | load_err_q) | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_wb_err_q);
					end
					else begin : g_no_writeback_mepc_save
						csr_save_id_o = 1'b0;
					end
					csr_save_cause_o = 1'b1;
					(* full_case, parallel_case *)
					case (1'b1)
						instr_fetch_err_prio:
							if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & instr_fetch_cheriot_acc_vio_i) begin
								exc_cause_o = ibex_pkg_ExcCauseCheriFault;
								csr_mtval_o = 32'h00000402;
							end
							else if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & instr_fetch_cheriot_bound_vio_i) begin
								exc_cause_o = ibex_pkg_ExcCauseCheriFault;
								csr_mtval_o = 32'h00000401;
								csr_mepcc_clrtag_o = 1'b1;
							end
							else begin
								exc_cause_o = ibex_pkg_ExcCauseInstrAccessFault;
								csr_mtval_o = (instr_fetch_err_plus2_i ? pc_id_i + 32'd2 : pc_id_i);
							end
						illegal_insn_prio: begin
							exc_cause_o = ibex_pkg_ExcCauseIllegalInsn;
							csr_mtval_o = ((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn) ? 32'h00000000 : (instr_is_compressed_i ? {16'b0000000000000000, instr_compressed_i} : instr_i));
						end
						ecall_insn_prio: exc_cause_o = (priv_mode_i == 2'b11 ? ibex_pkg_ExcCauseEcallMMode : ibex_pkg_ExcCauseEcallUMode);
						ebrk_insn_prio:
							if (debug_mode_q | ebreak_into_debug) begin
								pc_set_o = 1'b0;
								csr_save_id_o = 1'b0;
								csr_save_cause_o = 1'b0;
								ctrl_fsm_ns = 4'd9;
								flush_id = 1'b0;
							end
							else begin
								exc_cause_o = ibex_pkg_ExcCauseBreakpoint;
								if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
									csr_mtval_o = pc_id_i;
							end
						store_err_prio:
							if ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & lsu_err_is_cheriot_q) begin
								if (cheriot_wb_err_info_i[11]) begin
									exc_cause_o = ibex_pkg_ExcCauseStoreAddrMisaligned;
									csr_mtval_o = lsu_addr_last_i;
								end
								else begin
									exc_cause_o = ibex_pkg_ExcCauseCheriFault;
									csr_mtval_o = {21'h000000, cheriot_wb_err_info_i[10:0]};
								end
							end
							else begin
								exc_cause_o = ibex_pkg_ExcCauseStoreAccessFault;
								csr_mtval_o = lsu_addr_last_i;
							end
						load_err_prio:
							if ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & lsu_err_is_cheriot_q) begin
								if (cheriot_wb_err_info_i[11]) begin
									exc_cause_o = ibex_pkg_ExcCauseLoadAddrMisaligned;
									csr_mtval_o = lsu_addr_last_i;
								end
								else begin
									exc_cause_o = ibex_pkg_ExcCauseCheriFault;
									csr_mtval_o = {21'h000000, cheriot_wb_err_info_i[10:0]};
								end
							end
							else begin
								exc_cause_o = ibex_pkg_ExcCauseLoadAccessFault;
								csr_mtval_o = lsu_addr_last_i;
							end
						cheriot_ex_err_prio:
							if (cheriot_enable_i == ibex_pkg_IbexMuBiOn) begin
								exc_cause_o = ibex_pkg_ExcCauseCheriFault;
								csr_mtval_o = {21'h000000, cheriot_ex_err_info_i[10:0]};
							end
						cheriot_wb_err_prio:
							if (cheriot_enable_i == ibex_pkg_IbexMuBiOn) begin
								if (cheriot_wb_err_info_i[12]) begin
									exc_cause_o = ibex_pkg_ExcCauseIllegalInsn;
									csr_mtval_o = {21'h000000, cheriot_wb_err_info_i[10:0]};
								end
								else begin
									exc_cause_o = ibex_pkg_ExcCauseCheriFault;
									csr_mtval_o = {21'h000000, cheriot_wb_err_info_i[10:0]};
								end
							end
						cheriot_asr_err_prio: begin
							exc_cause_o = ibex_pkg_ExcCauseCheriFault;
							csr_mtval_o = 32'h00000418;
						end
						default:
							;
					endcase
				end
				else if (mret_insn) begin
					pc_mux_o = 3'd3;
					pc_set_o = 1'b1;
					csr_restore_mret_id_o = 1'b1;
					if (nmi_mode_q)
						nmi_mode_d = 1'b0;
				end
				else if (dret_insn) begin
					pc_mux_o = 3'd4;
					pc_set_o = 1'b1;
					debug_mode_d = 1'b0;
					csr_restore_dret_id_o = 1'b1;
				end
				else if (wfi_insn)
					ctrl_fsm_ns = 4'd2;
				if (enter_debug_mode_prio_q && !(ebrk_insn_prio && ebreak_into_debug))
					ctrl_fsm_ns = 4'd8;
			end
			default: begin
				instr_req_o = 1'b0;
				ctrl_fsm_ns = 4'd0;
			end
		endcase
		if (~instr_exec_i)
			halt_if = 1'b1;
	end
	assign flush_id_o = flush_id;
	assign debug_mode_o = debug_mode_q;
	assign nmi_mode_o = nmi_mode_q;
	assign stall = stall_id_i | stall_wb_i;
	assign id_in_ready_o = (~stall & ~halt_if) & ~retain_id;
	assign instr_valid_clear_o = ~(stall | retain_id) | flush_id;
	always @(posedge clk_i or negedge rst_ni) begin : update_regs
		if (!rst_ni) begin
			ctrl_fsm_cs <= 4'd0;
			nmi_mode_q <= 1'b0;
			do_single_step_q <= 1'b0;
			debug_mode_q <= 1'b0;
			enter_debug_mode_prio_q <= 1'b0;
			load_err_q <= 1'b0;
			store_err_q <= 1'b0;
			exc_req_q <= 1'b0;
			illegal_insn_q <= 1'b0;
		end
		else begin
			ctrl_fsm_cs <= ctrl_fsm_ns;
			nmi_mode_q <= nmi_mode_d;
			do_single_step_q <= do_single_step_d;
			debug_mode_q <= debug_mode_d;
			enter_debug_mode_prio_q <= enter_debug_mode_prio_d;
			load_err_q <= load_err_d;
			store_err_q <= store_err_d;
			exc_req_q <= exc_req_d;
			illegal_insn_q <= illegal_insn_d;
		end
	end
	generate
		if (BaseIsa == 32'sd1) begin : gen_update_regs_cheriot
			always @(posedge clk_i or negedge rst_ni) begin : update_regs_cheriot
				if (!rst_ni) begin
					lsu_err_is_cheriot_q <= 1'b0;
					cheriot_ex_err_q <= 1'b0;
					cheriot_wb_err_q <= 1'b0;
					cheriot_asr_err_q <= 1'b0;
				end
				else begin
					lsu_err_is_cheriot_q <= lsu_err_is_cheriot_i;
					cheriot_ex_err_q <= cheriot_ex_err_d;
					cheriot_wb_err_q <= cheriot_wb_err_i;
					cheriot_asr_err_q <= cheriot_asr_err_d;
				end
			end
		end
		else begin : gen_cheriot_tieoff
			wire unused_cheriot;
			assign unused_cheriot = |{lsu_err_is_cheriot_i, cheriot_ex_err_d, cheriot_wb_err_i, cheriot_asr_err_d};
			wire [1:1] sv2v_tmp_3C51D;
			assign sv2v_tmp_3C51D = 1'b0;
			always @(*) lsu_err_is_cheriot_q = sv2v_tmp_3C51D;
			wire [1:1] sv2v_tmp_60D83;
			assign sv2v_tmp_60D83 = 1'b0;
			always @(*) cheriot_ex_err_q = sv2v_tmp_60D83;
			wire [1:1] sv2v_tmp_7670B;
			assign sv2v_tmp_7670B = 1'b0;
			always @(*) cheriot_wb_err_q = sv2v_tmp_7670B;
			wire [1:1] sv2v_tmp_2DFC1;
			assign sv2v_tmp_2DFC1 = 1'b0;
			always @(*) cheriot_asr_err_q = sv2v_tmp_2DFC1;
		end
	endgenerate
	wire unused_cheriot_ctrl_inputs;
	assign unused_cheriot_ctrl_inputs = ^{cheriot_ex_valid_i, cheriot_ex_err_info_i[11], cheriot_wb_err_info_i[15:13], cheriot_branch_target_i};
	initial _sv2v_0 = 0;
endmodule
module ibex_cs_registers (
	clk_i,
	rst_ni,
	cheriot_enable_i,
	hart_id_i,
	priv_mode_id_o,
	priv_mode_lsu_o,
	csr_mstatus_tw_o,
	csr_mtvec_o,
	csr_mtvec_init_i,
	boot_addr_i,
	csr_access_i,
	csr_addr_i,
	csr_wdata_i,
	csr_op_i,
	csr_op_en_i,
	csr_rdata_o,
	cheriot_csr_access_i,
	cheriot_csr_addr_i,
	cheriot_csr_wdata_i,
	cheriot_csr_wcap_i,
	cheriot_csr_op_i,
	cheriot_csr_op_en_i,
	cheriot_csr_set_mie_i,
	cheriot_csr_clr_mie_i,
	cheriot_csr_rdata_o,
	cheriot_csr_rcap_o,
	csr_mshwm_o,
	csr_mshwmb_o,
	csr_mshwm_set_i,
	csr_mshwm_new_i,
	irq_software_i,
	irq_timer_i,
	irq_external_i,
	irq_fast_i,
	nmi_mode_i,
	irq_pending_o,
	irqs_o,
	csr_mstatus_mie_o,
	csr_mepc_o,
	csr_mtval_o,
	csr_pmp_cfg_o,
	csr_pmp_addr_o,
	csr_pmp_mseccfg_o,
	debug_mode_i,
	debug_mode_entering_i,
	debug_cause_i,
	debug_csr_save_i,
	csr_depc_o,
	debug_single_step_o,
	debug_ebreakm_o,
	debug_ebreaku_o,
	trigger_match_o,
	pc_if_i,
	pc_id_i,
	pc_wb_i,
	data_ind_timing_o,
	dummy_instr_en_o,
	dummy_instr_mask_o,
	dummy_instr_seed_en_o,
	dummy_instr_seed_o,
	icache_enable_o,
	csr_shadow_err_o,
	ic_scr_key_valid_i,
	mcounteren_writable_i,
	csr_save_if_i,
	csr_save_id_i,
	csr_save_wb_i,
	csr_restore_mret_i,
	csr_restore_dret_i,
	csr_save_cause_i,
	csr_mepcc_clrtag_i,
	csr_mcause_i,
	csr_mtval_i,
	illegal_csr_insn_o,
	double_fault_seen_o,
	instr_ret_i,
	instr_ret_compressed_i,
	instr_ret_spec_i,
	instr_ret_compressed_spec_i,
	iside_wait_i,
	jump_i,
	branch_i,
	branch_taken_i,
	mem_load_i,
	mem_store_i,
	dside_wait_i,
	mul_wait_i,
	div_wait_i,
	cheriot_branch_req_i,
	cheriot_branch_target_i,
	pcc_cap_i,
	pcc_cap_o,
	csr_dbg_tclr_fault_o,
	cheriot_fatal_err_o
);
	reg _sv2v_0;
	parameter integer BaseIsa = 32'sd0;
	parameter [0:0] DbgTriggerEn = 0;
	parameter [31:0] DbgHwBreakNum = 1;
	parameter [0:0] DataIndTiming = 1'b0;
	parameter [0:0] DummyInstructions = 1'b0;
	parameter [0:0] ShadowCSR = 1'b0;
	parameter [0:0] ICache = 1'b0;
	parameter [31:0] MHPMCounterNum = 10;
	parameter [31:0] MHPMCounterWidth = 40;
	parameter [0:0] PMPEnable = 0;
	parameter [31:0] PMPGranularity = 0;
	parameter [31:0] PMPNumRegions = 4;
	localparam [31:0] ibex_pkg_PMP_MAX_REGIONS = 16;
	localparam [95:0] ibex_pkg_PmpCfgRst = 96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	parameter [95:0] PMPRstCfg = ibex_pkg_PmpCfgRst;
	localparam [31:0] ibex_pkg_PMP_ADDR_MSB = 33;
	localparam [543:0] ibex_pkg_PmpAddrRst = 544'h0;
	parameter [543:0] PMPRstAddr = ibex_pkg_PmpAddrRst;
	localparam [2:0] ibex_pkg_PmpMseccfgRst = 3'b000;
	parameter [2:0] PMPRstMsecCfg = ibex_pkg_PmpMseccfgRst;
	parameter [0:0] RV32E = 0;
	parameter integer RV32M = 32'sd2;
	parameter integer RV32B = 32'sd0;
	parameter [31:0] CsrMvendorId = 32'b00000000000000000000000000000000;
	parameter [31:0] CsrMimpId = 32'b00000000000000000000000000000000;
	input wire clk_i;
	input wire rst_ni;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	input wire [31:0] hart_id_i;
	output wire [1:0] priv_mode_id_o;
	output wire [1:0] priv_mode_lsu_o;
	output wire csr_mstatus_tw_o;
	output wire [31:0] csr_mtvec_o;
	input wire csr_mtvec_init_i;
	input wire [31:0] boot_addr_i;
	input wire csr_access_i;
	input wire [11:0] csr_addr_i;
	input wire [31:0] csr_wdata_i;
	input wire [1:0] csr_op_i;
	input wire csr_op_en_i;
	output wire [31:0] csr_rdata_o;
	input wire cheriot_csr_access_i;
	input wire [4:0] cheriot_csr_addr_i;
	input wire [31:0] cheriot_csr_wdata_i;
	localparam [31:0] ibex_cheriot_pkg_CBOUND_W = 9;
	localparam [31:0] ibex_cheriot_pkg_CEXP_W = 4;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_W = 6;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_W = 3;
	input wire [34:0] cheriot_csr_wcap_i;
	input wire [4:0] cheriot_csr_op_i;
	input wire cheriot_csr_op_en_i;
	input wire cheriot_csr_set_mie_i;
	input wire cheriot_csr_clr_mie_i;
	output reg [31:0] cheriot_csr_rdata_o;
	output reg [34:0] cheriot_csr_rcap_o;
	output wire [31:0] csr_mshwm_o;
	output wire [31:0] csr_mshwmb_o;
	input wire csr_mshwm_set_i;
	input wire [31:0] csr_mshwm_new_i;
	input wire irq_software_i;
	input wire irq_timer_i;
	input wire irq_external_i;
	input wire [14:0] irq_fast_i;
	input wire nmi_mode_i;
	output wire irq_pending_o;
	output wire [17:0] irqs_o;
	output wire csr_mstatus_mie_o;
	output wire [31:0] csr_mepc_o;
	output wire [31:0] csr_mtval_o;
	output wire [(PMPNumRegions * 6) - 1:0] csr_pmp_cfg_o;
	output wire [(PMPNumRegions * 34) - 1:0] csr_pmp_addr_o;
	output wire [2:0] csr_pmp_mseccfg_o;
	input wire debug_mode_i;
	input wire debug_mode_entering_i;
	input wire [2:0] debug_cause_i;
	input wire debug_csr_save_i;
	output wire [31:0] csr_depc_o;
	output wire debug_single_step_o;
	output wire debug_ebreakm_o;
	output wire debug_ebreaku_o;
	output wire trigger_match_o;
	input wire [31:0] pc_if_i;
	input wire [31:0] pc_id_i;
	input wire [31:0] pc_wb_i;
	output wire data_ind_timing_o;
	output wire dummy_instr_en_o;
	output wire [2:0] dummy_instr_mask_o;
	output wire dummy_instr_seed_en_o;
	output wire [31:0] dummy_instr_seed_o;
	output wire icache_enable_o;
	output wire csr_shadow_err_o;
	input wire ic_scr_key_valid_i;
	input wire [3:0] mcounteren_writable_i;
	input wire csr_save_if_i;
	input wire csr_save_id_i;
	input wire csr_save_wb_i;
	input wire csr_restore_mret_i;
	input wire csr_restore_dret_i;
	input wire csr_save_cause_i;
	input wire csr_mepcc_clrtag_i;
	input wire [6:0] csr_mcause_i;
	input wire [31:0] csr_mtval_i;
	output wire illegal_csr_insn_o;
	output reg double_fault_seen_o;
	input wire instr_ret_i;
	input wire instr_ret_compressed_i;
	input wire instr_ret_spec_i;
	input wire instr_ret_compressed_spec_i;
	input wire iside_wait_i;
	input wire jump_i;
	input wire branch_i;
	input wire branch_taken_i;
	input wire mem_load_i;
	input wire mem_store_i;
	input wire dside_wait_i;
	input wire mul_wait_i;
	input wire div_wait_i;
	input wire cheriot_branch_req_i;
	input wire [31:0] cheriot_branch_target_i;
	localparam [31:0] ibex_cheriot_pkg_ADDR_W = 32;
	input wire [111:0] pcc_cap_i;
	output wire [111:0] pcc_cap_o;
	output wire csr_dbg_tclr_fault_o;
	output wire cheriot_fatal_err_o;
	function automatic is_mml_m_exec_cfg;
		input reg [5:0] pmp_cfg;
		reg unused_cfg;
		reg value;
		begin
			unused_cfg = ^{pmp_cfg[4-:2]};
			value = 1'b0;
			if (pmp_cfg[5])
				(* full_case, parallel_case *)
				case ({pmp_cfg[0], pmp_cfg[1], pmp_cfg[2]})
					3'b001, 3'b010, 3'b011, 3'b101: value = 1'b1;
					default: value = 1'b0;
				endcase
			is_mml_m_exec_cfg = value;
		end
	endfunction
	localparam [31:0] RV32BEnabled = (RV32B != 32'sd0 ? 1 : 0);
	localparam [31:0] RV32MEnabled = (RV32M == 32'sd0 ? 0 : 1);
	function automatic [31:0] sv2v_cast_32;
		input reg [31:0] inp;
		sv2v_cast_32 = inp;
	endfunction
	localparam [31:0] MisaXBit = sv2v_cast_32(BaseIsa == 32'sd1);
	localparam [31:0] PMPAddrWidth = (PMPGranularity > 0 ? ibex_pkg_PMP_ADDR_MSB - PMPGranularity : 32);
	localparam [31:0] MHPMCOUNTER_BASE = 3;
	localparam [1:0] ibex_pkg_CSR_MISA_MXL = 2'd1;
	localparam [31:0] MISA_VALUE = (((((((((((0 | (RV32BEnabled << 1)) | 4) | 0) | (sv2v_cast_32(RV32E) << 4)) | 0) | (sv2v_cast_32(!RV32E) << 8)) | (RV32MEnabled << 12)) | 0) | 0) | 1048576) | (MisaXBit << 23)) | (sv2v_cast_32(ibex_pkg_CSR_MISA_MXL) << 30);
	reg [31:0] exception_pc;
	reg [1:0] priv_lvl_q;
	reg [1:0] priv_lvl_d;
	wire [5:0] mstatus_q;
	reg [5:0] mstatus_d;
	wire mstatus_err;
	reg mstatus_en;
	wire [17:0] mie_q;
	wire [17:0] mie_d;
	reg mie_en;
	wire [31:0] mscratch_q;
	reg mscratch_en;
	wire [31:0] mepc_q;
	reg [31:0] mepc_d;
	reg mepc_en;
	wire [6:0] mcause_q;
	reg [6:0] mcause_d;
	reg [34:0] mepc_cap;
	reg mcause_en;
	wire [31:0] mtval_q;
	reg [31:0] mtval_d;
	reg mtval_en;
	wire [31:0] mtvec_q;
	reg [31:0] mtvec_d;
	reg [34:0] mtvec_cap;
	wire mtvec_err;
	reg mtvec_en;
	wire [17:0] mip;
	wire [31:0] dcsr_q;
	reg [31:0] dcsr_d;
	reg dcsr_en;
	wire [31:0] depc_q;
	reg [31:0] depc_d;
	reg depc_en;
	reg [34:0] depc_cap;
	wire [31:0] dscratch0_q;
	wire [31:0] dscratch1_q;
	reg dscratch0_en;
	reg dscratch1_en;
	reg [34:0] dscratch0_cap;
	reg [34:0] dscratch1_cap;
	wire [31:0] mshwm_q;
	wire [31:0] mshwm_d;
	wire [31:0] mshwmb_q;
	reg mshwm_en;
	reg mshwmb_en;
	wire [31:0] cdbg_ctrl_q;
	reg cdbg_ctrl_en;
	reg [111:0] pcc_cap_q;
	reg [111:0] pcc_cap_d;
	wire [2:0] mstack_q;
	reg [2:0] mstack_d;
	reg mstack_en;
	wire [31:0] mstack_epc_q;
	reg [31:0] mstack_epc_d;
	wire [6:0] mstack_cause_q;
	reg [6:0] mstack_cause_d;
	reg [31:0] pmp_addr_rdata [0:15];
	localparam [31:0] ibex_pkg_PMP_CFG_W = 8;
	wire [7:0] pmp_cfg_rdata [0:15];
	wire pmp_csr_err;
	wire [2:0] pmp_mseccfg;
	wire [31:0] mcountinhibit;
	reg [(MHPMCounterNum + MHPMCOUNTER_BASE) - 1:0] mcountinhibit_d;
	reg [(MHPMCounterNum + MHPMCOUNTER_BASE) - 1:0] mcountinhibit_q;
	reg mcountinhibit_we;
	wire [31:0] mcounteren;
	reg [(MHPMCounterNum + MHPMCOUNTER_BASE) - 1:0] mcounteren_d;
	wire [(MHPMCounterNum + MHPMCOUNTER_BASE) - 1:0] mcounteren_q;
	reg mcounteren_we;
	wire [63:0] mhpmcounter [0:31];
	reg [31:0] mhpmcounter_we;
	reg [31:0] mhpmcounterh_we;
	reg [31:0] mhpmcounter_incr;
	reg [31:0] mhpmevent [0:31];
	wire [4:0] mhpmcounter_idx;
	wire unused_mhpmcounter_we_1;
	wire unused_mhpmcounterh_we_1;
	wire unused_mhpmcounter_incr_1;
	wire [63:0] minstret_next;
	wire [63:0] minstret_raw;
	wire [31:0] tselect_rdata;
	wire [31:0] tmatch_control_rdata;
	wire [31:0] tmatch_value_rdata;
	wire [7:0] cpuctrlsts_part_q;
	reg [7:0] cpuctrlsts_part_d;
	wire [7:0] cpuctrlsts_part_wdata_raw;
	wire [7:0] cpuctrlsts_part_wdata;
	reg cpuctrlsts_part_we;
	wire cpuctrlsts_part_err;
	wire cpuctrlsts_ic_scr_key_valid_q;
	wire cpuctrlsts_ic_scr_key_err;
	reg [31:0] csr_wdata_int;
	reg [31:0] csr_rdata_int;
	wire csr_we_int;
	wire csr_wr;
	reg dbg_csr;
	reg illegal_csr;
	wire illegal_csr_priv;
	wire illegal_csr_dbg;
	wire illegal_csr_write;
	wire [7:0] unused_boot_addr;
	wire [2:0] unused_csr_addr;
	wire mepc_en_combi;
	wire mepc_en_cheriot;
	wire [31:0] mepc_d_combi;
	wire mtvec_en_combi;
	wire mtvec_en_cheriot;
	wire [31:0] mtvec_d_combi;
	wire depc_en_combi;
	wire depc_en_cheriot;
	wire [31:0] depc_d_combi;
	wire dscratch0_en_combi;
	wire dscratch0_en_cheriot;
	wire [31:0] dscratch0_d_combi;
	wire dscratch1_en_combi;
	wire dscratch1_en_cheriot;
	wire [31:0] dscratch1_d_combi;
	assign unused_boot_addr = boot_addr_i[7:0];
	wire [31:0] misa_value_masked;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	assign misa_value_masked = {MISA_VALUE[31:24], (BaseIsa == 32'sd1 ? cheriot_enable_i == ibex_pkg_IbexMuBiOn : MISA_VALUE[23]), MISA_VALUE[22:9], (BaseIsa == 32'sd1 ? cheriot_enable_i != ibex_pkg_IbexMuBiOn : MISA_VALUE[8]), MISA_VALUE[7:5], (BaseIsa == 32'sd1 ? cheriot_enable_i == ibex_pkg_IbexMuBiOn : MISA_VALUE[4]), MISA_VALUE[3:0]};
	wire [11:0] csr_addr;
	assign csr_addr = csr_addr_i;
	assign unused_csr_addr = csr_addr[7:5];
	assign mhpmcounter_idx = csr_addr[4:0];
	assign illegal_csr_dbg = dbg_csr & ~debug_mode_i;
	assign illegal_csr_priv = csr_addr[9:8] > priv_lvl_q;
	assign illegal_csr_write = (csr_addr[11:10] == 2'b11) && csr_wr;
	assign illegal_csr_insn_o = csr_access_i & (((illegal_csr | illegal_csr_write) | illegal_csr_priv) | illegal_csr_dbg);
	assign mip[17] = irq_software_i;
	assign mip[16] = irq_timer_i;
	assign mip[15] = irq_external_i;
	assign mip[14-:15] = irq_fast_i;
	localparam [31:0] ibex_pkg_CSR_MARCHID_CHERIOT_VALUE = 32'h00000ce1;
	localparam [31:0] ibex_pkg_CSR_MARCHID_VALUE = 32'h00000016;
	localparam [31:0] ibex_pkg_CSR_MCONFIGPTR_VALUE = 32'b00000000000000000000000000000000;
	localparam [31:0] ibex_pkg_CSR_MEIX_BIT = 11;
	localparam [31:0] ibex_pkg_CSR_MFIX_BIT_HIGH = 30;
	localparam [31:0] ibex_pkg_CSR_MFIX_BIT_LOW = 16;
	localparam [31:0] ibex_pkg_CSR_MSECCFG_MML_BIT = 0;
	localparam [31:0] ibex_pkg_CSR_MSECCFG_MMWP_BIT = 1;
	localparam [31:0] ibex_pkg_CSR_MSECCFG_RLB_BIT = 2;
	localparam [31:0] ibex_pkg_CSR_MSIX_BIT = 3;
	localparam [31:0] ibex_pkg_CSR_MSTATUS_MIE_BIT = 3;
	localparam [31:0] ibex_pkg_CSR_MSTATUS_MPIE_BIT = 7;
	localparam [31:0] ibex_pkg_CSR_MSTATUS_MPP_BIT_HIGH = 12;
	localparam [31:0] ibex_pkg_CSR_MSTATUS_MPP_BIT_LOW = 11;
	localparam [31:0] ibex_pkg_CSR_MSTATUS_MPRV_BIT = 17;
	localparam [31:0] ibex_pkg_CSR_MSTATUS_TW_BIT = 21;
	localparam [31:0] ibex_pkg_CSR_MTIX_BIT = 7;
	always @(*) begin
		if (_sv2v_0)
			;
		csr_rdata_int = 1'sb0;
		illegal_csr = 1'b0;
		dbg_csr = 1'b0;
		(* full_case, parallel_case *)
		case (csr_addr_i)
			12'hf11: csr_rdata_int = CsrMvendorId;
			12'hf12: csr_rdata_int = ((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn) ? ibex_pkg_CSR_MARCHID_CHERIOT_VALUE : ibex_pkg_CSR_MARCHID_VALUE);
			12'hf13: csr_rdata_int = CsrMimpId;
			12'hf14: csr_rdata_int = hart_id_i;
			12'hf15: csr_rdata_int = ibex_pkg_CSR_MCONFIGPTR_VALUE;
			12'h300: begin
				csr_rdata_int = 1'sb0;
				csr_rdata_int[ibex_pkg_CSR_MSTATUS_MIE_BIT] = mstatus_q[5];
				csr_rdata_int[ibex_pkg_CSR_MSTATUS_MPIE_BIT] = mstatus_q[4];
				csr_rdata_int[ibex_pkg_CSR_MSTATUS_MPP_BIT_HIGH:ibex_pkg_CSR_MSTATUS_MPP_BIT_LOW] = mstatus_q[3-:2];
				csr_rdata_int[ibex_pkg_CSR_MSTATUS_MPRV_BIT] = mstatus_q[1];
				csr_rdata_int[ibex_pkg_CSR_MSTATUS_TW_BIT] = mstatus_q[0];
			end
			12'h310: csr_rdata_int = 1'sb0;
			12'h30a, 12'h31a: csr_rdata_int = 1'sb0;
			12'h301: csr_rdata_int = misa_value_masked;
			12'h304: begin
				csr_rdata_int = 1'sb0;
				csr_rdata_int[ibex_pkg_CSR_MSIX_BIT] = mie_q[17];
				csr_rdata_int[ibex_pkg_CSR_MTIX_BIT] = mie_q[16];
				csr_rdata_int[ibex_pkg_CSR_MEIX_BIT] = mie_q[15];
				csr_rdata_int[ibex_pkg_CSR_MFIX_BIT_HIGH:ibex_pkg_CSR_MFIX_BIT_LOW] = mie_q[14-:15];
			end
			12'h306: csr_rdata_int = mcounteren;
			12'h340: csr_rdata_int = mscratch_q;
			12'h305:
				if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
					illegal_csr = 1'b1;
				else
					csr_rdata_int = mtvec_q;
			12'h341:
				if ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))
					illegal_csr = 1'b1;
				else
					csr_rdata_int = mepc_q;
			12'h342: csr_rdata_int = {mcause_q[5] | mcause_q[6], (mcause_q[6] ? {26 {1'b1}} : 26'b00000000000000000000000000), mcause_q[4:0]};
			12'h343: csr_rdata_int = mtval_q;
			12'h344: begin
				csr_rdata_int = 1'sb0;
				csr_rdata_int[ibex_pkg_CSR_MSIX_BIT] = mip[17];
				csr_rdata_int[ibex_pkg_CSR_MTIX_BIT] = mip[16];
				csr_rdata_int[ibex_pkg_CSR_MEIX_BIT] = mip[15];
				csr_rdata_int[ibex_pkg_CSR_MFIX_BIT_HIGH:ibex_pkg_CSR_MFIX_BIT_LOW] = mip[14-:15];
			end
			12'h747:
				if (PMPEnable && !((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))) begin
					csr_rdata_int = 1'sb0;
					csr_rdata_int[ibex_pkg_CSR_MSECCFG_MML_BIT] = pmp_mseccfg[0];
					csr_rdata_int[ibex_pkg_CSR_MSECCFG_MMWP_BIT] = pmp_mseccfg[1];
					csr_rdata_int[ibex_pkg_CSR_MSECCFG_RLB_BIT] = pmp_mseccfg[2];
				end
				else
					illegal_csr = 1'b1;
			12'h757:
				if (PMPEnable && !((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn)))
					csr_rdata_int = 1'sb0;
				else
					illegal_csr = 1'b1;
			12'h3a0: csr_rdata_int = {pmp_cfg_rdata[3], pmp_cfg_rdata[2], pmp_cfg_rdata[1], pmp_cfg_rdata[0]};
			12'h3a1: csr_rdata_int = {pmp_cfg_rdata[7], pmp_cfg_rdata[6], pmp_cfg_rdata[5], pmp_cfg_rdata[4]};
			12'h3a2: csr_rdata_int = {pmp_cfg_rdata[11], pmp_cfg_rdata[10], pmp_cfg_rdata[9], pmp_cfg_rdata[8]};
			12'h3a3: csr_rdata_int = {pmp_cfg_rdata[15], pmp_cfg_rdata[14], pmp_cfg_rdata[13], pmp_cfg_rdata[12]};
			12'h3b0: csr_rdata_int = pmp_addr_rdata[0];
			12'h3b1: csr_rdata_int = pmp_addr_rdata[1];
			12'h3b2: csr_rdata_int = pmp_addr_rdata[2];
			12'h3b3: csr_rdata_int = pmp_addr_rdata[3];
			12'h3b4: csr_rdata_int = pmp_addr_rdata[4];
			12'h3b5: csr_rdata_int = pmp_addr_rdata[5];
			12'h3b6: csr_rdata_int = pmp_addr_rdata[6];
			12'h3b7: csr_rdata_int = pmp_addr_rdata[7];
			12'h3b8: csr_rdata_int = pmp_addr_rdata[8];
			12'h3b9: csr_rdata_int = pmp_addr_rdata[9];
			12'h3ba: csr_rdata_int = pmp_addr_rdata[10];
			12'h3bb: csr_rdata_int = pmp_addr_rdata[11];
			12'h3bc: csr_rdata_int = pmp_addr_rdata[12];
			12'h3bd: csr_rdata_int = pmp_addr_rdata[13];
			12'h3be: csr_rdata_int = pmp_addr_rdata[14];
			12'h3bf: csr_rdata_int = pmp_addr_rdata[15];
			12'h7b0: begin
				csr_rdata_int = dcsr_q;
				dbg_csr = 1'b1;
			end
			12'h7b1: begin
				csr_rdata_int = depc_q;
				dbg_csr = 1'b1;
			end
			12'h7b2: begin
				csr_rdata_int = dscratch0_q;
				dbg_csr = 1'b1;
			end
			12'h7b3: begin
				csr_rdata_int = dscratch1_q;
				dbg_csr = 1'b1;
			end
			12'h320: csr_rdata_int = mcountinhibit;
			12'h323, 12'h324, 12'h325, 12'h326, 12'h327, 12'h328, 12'h329, 12'h32a, 12'h32b, 12'h32c, 12'h32d, 12'h32e, 12'h32f, 12'h330, 12'h331, 12'h332, 12'h333, 12'h334, 12'h335, 12'h336, 12'h337, 12'h338, 12'h339, 12'h33a, 12'h33b, 12'h33c, 12'h33d, 12'h33e, 12'h33f: csr_rdata_int = mhpmevent[mhpmcounter_idx];
			12'hb00, 12'hb02, 12'hb03, 12'hb04, 12'hb05, 12'hb06, 12'hb07, 12'hb08, 12'hb09, 12'hb0a, 12'hb0b, 12'hb0c, 12'hb0d, 12'hb0e, 12'hb0f, 12'hb10, 12'hb11, 12'hb12, 12'hb13, 12'hb14, 12'hb15, 12'hb16, 12'hb17, 12'hb18, 12'hb19, 12'hb1a, 12'hb1b, 12'hb1c, 12'hb1d, 12'hb1e, 12'hb1f: csr_rdata_int = mhpmcounter[mhpmcounter_idx][31:0];
			12'hb80, 12'hb82, 12'hb83, 12'hb84, 12'hb85, 12'hb86, 12'hb87, 12'hb88, 12'hb89, 12'hb8a, 12'hb8b, 12'hb8c, 12'hb8d, 12'hb8e, 12'hb8f, 12'hb90, 12'hb91, 12'hb92, 12'hb93, 12'hb94, 12'hb95, 12'hb96, 12'hb97, 12'hb98, 12'hb99, 12'hb9a, 12'hb9b, 12'hb9c, 12'hb9d, 12'hb9e, 12'hb9f: csr_rdata_int = mhpmcounter[mhpmcounter_idx][63:32];
			12'hc00, 12'hc02, 12'hc03, 12'hc04, 12'hc05, 12'hc06, 12'hc07, 12'hc08, 12'hc09, 12'hc0a, 12'hc0b, 12'hc0c, 12'hc0d, 12'hc0e, 12'hc0f, 12'hc10, 12'hc11, 12'hc12, 12'hc13, 12'hc14, 12'hc15, 12'hc16, 12'hc17, 12'hc18, 12'hc19, 12'hc1a, 12'hc1b, 12'hc1c, 12'hc1d, 12'hc1e, 12'hc1f: begin
				csr_rdata_int = mhpmcounter[mhpmcounter_idx][31:0];
				illegal_csr = (priv_lvl_q == 2'b00) && !mcounteren[mhpmcounter_idx];
			end
			12'hc80, 12'hc82, 12'hc83, 12'hc84, 12'hc85, 12'hc86, 12'hc87, 12'hc88, 12'hc89, 12'hc8a, 12'hc8b, 12'hc8c, 12'hc8d, 12'hc8e, 12'hc8f, 12'hc90, 12'hc91, 12'hc92, 12'hc93, 12'hc94, 12'hc95, 12'hc96, 12'hc97, 12'hc98, 12'hc99, 12'hc9a, 12'hc9b, 12'hc9c, 12'hc9d, 12'hc9e, 12'hc9f: begin
				csr_rdata_int = mhpmcounter[mhpmcounter_idx][63:32];
				illegal_csr = (priv_lvl_q == 2'b00) && !mcounteren[mhpmcounter_idx];
			end
			12'h7a0: begin
				csr_rdata_int = tselect_rdata;
				illegal_csr = ~DbgTriggerEn;
			end
			12'h7a1: begin
				csr_rdata_int = tmatch_control_rdata;
				illegal_csr = ~DbgTriggerEn;
			end
			12'h7a2: begin
				csr_rdata_int = tmatch_value_rdata;
				illegal_csr = ~DbgTriggerEn;
			end
			12'h7a3: begin
				csr_rdata_int = 1'sb0;
				illegal_csr = ~DbgTriggerEn;
			end
			12'h7a8: begin
				csr_rdata_int = 1'sb0;
				illegal_csr = ~DbgTriggerEn;
			end
			12'h5a8: begin
				csr_rdata_int = 1'sb0;
				illegal_csr = ~DbgTriggerEn;
			end
			12'h7aa: begin
				csr_rdata_int = 1'sb0;
				illegal_csr = ~DbgTriggerEn;
			end
			12'h7c0: csr_rdata_int = {{23 {1'b0}}, cpuctrlsts_ic_scr_key_valid_q, cpuctrlsts_part_q};
			12'h7c1: csr_rdata_int = 1'sb0;
			12'hbc1:
				if (cheriot_enable_i == ibex_pkg_IbexMuBiOn)
					csr_rdata_int = mshwm_q;
				else
					illegal_csr = 1'b1;
			12'hbc2:
				if (cheriot_enable_i == ibex_pkg_IbexMuBiOn)
					csr_rdata_int = mshwmb_q;
				else
					illegal_csr = 1'b1;
			12'hbc4:
				if (cheriot_enable_i == ibex_pkg_IbexMuBiOn)
					csr_rdata_int = cdbg_ctrl_q;
				else
					illegal_csr = 1'b1;
			default: illegal_csr = 1'b1;
		endcase
		if (!PMPEnable || ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))) begin
			if (|{csr_addr == 12'h3a0, csr_addr == 12'h3a1, csr_addr == 12'h3a2, csr_addr == 12'h3a3, csr_addr == 12'h3b0, csr_addr == 12'h3b1, csr_addr == 12'h3b2, csr_addr == 12'h3b3, csr_addr == 12'h3b4, csr_addr == 12'h3b5, csr_addr == 12'h3b6, csr_addr == 12'h3b7, csr_addr == 12'h3b8, csr_addr == 12'h3b9, csr_addr == 12'h3ba, csr_addr == 12'h3bb, csr_addr == 12'h3bc, csr_addr == 12'h3bd, csr_addr == 12'h3be, csr_addr == 12'h3bf})
				illegal_csr = 1'b1;
		end
	end
	function automatic [1:0] sv2v_cast_2;
		input reg [1:0] inp;
		sv2v_cast_2 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		exception_pc = pc_id_i;
		priv_lvl_d = priv_lvl_q;
		mstatus_en = 1'b0;
		mstatus_d = mstatus_q;
		mie_en = 1'b0;
		mscratch_en = 1'b0;
		mepc_en = 1'b0;
		mepc_d = {csr_wdata_int[31:1], 1'b0};
		mcause_en = 1'b0;
		mcause_d = {csr_wdata_int[31:30] == 2'b11, csr_wdata_int[31:30] == 2'b10, csr_wdata_int[4:0]};
		mtval_en = 1'b0;
		mtval_d = csr_wdata_int;
		mtvec_en = csr_mtvec_init_i;
		mtvec_d = (csr_mtvec_init_i ? {boot_addr_i[31:8], 7'b0000000, ~((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn))} : {csr_wdata_int[31:8], 7'b0000000, ~((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn))});
		dcsr_en = 1'b0;
		dcsr_d = dcsr_q;
		depc_d = {csr_wdata_int[31:1], 1'b0};
		depc_en = 1'b0;
		dscratch0_en = 1'b0;
		dscratch1_en = 1'b0;
		mstack_en = 1'b0;
		mstack_d[2] = mstatus_q[4];
		mstack_d[1-:2] = mstatus_q[3-:2];
		mstack_epc_d = mepc_q;
		mstack_cause_d = mcause_q;
		mcountinhibit_we = 1'b0;
		mcounteren_we = 1'b0;
		mhpmcounter_we = 1'sb0;
		mhpmcounterh_we = 1'sb0;
		cpuctrlsts_part_we = 1'b0;
		cpuctrlsts_part_d = cpuctrlsts_part_q;
		mshwm_en = 1'b0;
		mshwmb_en = 1'b0;
		cdbg_ctrl_en = 1'b0;
		double_fault_seen_o = 1'b0;
		if (csr_we_int)
			(* full_case, parallel_case *)
			case (csr_addr_i)
				12'h300: begin
					mstatus_en = 1'b1;
					mstatus_d = {csr_wdata_int[ibex_pkg_CSR_MSTATUS_MIE_BIT], csr_wdata_int[ibex_pkg_CSR_MSTATUS_MPIE_BIT], sv2v_cast_2(csr_wdata_int[ibex_pkg_CSR_MSTATUS_MPP_BIT_HIGH:ibex_pkg_CSR_MSTATUS_MPP_BIT_LOW]), csr_wdata_int[ibex_pkg_CSR_MSTATUS_MPRV_BIT], csr_wdata_int[ibex_pkg_CSR_MSTATUS_TW_BIT]};
					if ((mstatus_d[3-:2] != 2'b11) && (mstatus_d[3-:2] != 2'b00))
						mstatus_d[3-:2] = 2'b00;
				end
				12'h304: mie_en = 1'b1;
				12'h340: mscratch_en = 1'b1;
				12'h341: mepc_en = ~(BaseIsa == 32'sd1) | (cheriot_enable_i != ibex_pkg_IbexMuBiOn);
				12'h342: mcause_en = 1'b1;
				12'h343: mtval_en = 1'b1;
				12'h305: mtvec_en = ~(BaseIsa == 32'sd1) | (cheriot_enable_i != ibex_pkg_IbexMuBiOn);
				12'h7b0: begin
					dcsr_d = csr_wdata_int;
					dcsr_d[31-:4] = 4'd4;
					if ((dcsr_d[1-:2] != 2'b11) && (dcsr_d[1-:2] != 2'b00))
						dcsr_d[1-:2] = 2'b00;
					dcsr_d[8-:3] = dcsr_q[8-:3];
					dcsr_d[11] = 1'b0;
					dcsr_d[3] = 1'b0;
					dcsr_d[4] = 1'b0;
					dcsr_d[10] = 1'b0;
					dcsr_d[9] = 1'b0;
					dcsr_d[5] = 1'b0;
					dcsr_d[14] = 1'b0;
					dcsr_d[27-:12] = 12'h000;
					dcsr_en = 1'b1;
				end
				12'h7b1: depc_en = 1'b1;
				12'h7b2: dscratch0_en = 1'b1;
				12'h7b3: dscratch1_en = 1'b1;
				12'h306: mcounteren_we = mcounteren_writable_i == ibex_pkg_IbexMuBiOn;
				12'h320: mcountinhibit_we = 1'b1;
				12'hb00, 12'hb02, 12'hb03, 12'hb04, 12'hb05, 12'hb06, 12'hb07, 12'hb08, 12'hb09, 12'hb0a, 12'hb0b, 12'hb0c, 12'hb0d, 12'hb0e, 12'hb0f, 12'hb10, 12'hb11, 12'hb12, 12'hb13, 12'hb14, 12'hb15, 12'hb16, 12'hb17, 12'hb18, 12'hb19, 12'hb1a, 12'hb1b, 12'hb1c, 12'hb1d, 12'hb1e, 12'hb1f: mhpmcounter_we[mhpmcounter_idx] = 1'b1;
				12'hb80, 12'hb82, 12'hb83, 12'hb84, 12'hb85, 12'hb86, 12'hb87, 12'hb88, 12'hb89, 12'hb8a, 12'hb8b, 12'hb8c, 12'hb8d, 12'hb8e, 12'hb8f, 12'hb90, 12'hb91, 12'hb92, 12'hb93, 12'hb94, 12'hb95, 12'hb96, 12'hb97, 12'hb98, 12'hb99, 12'hb9a, 12'hb9b, 12'hb9c, 12'hb9d, 12'hb9e, 12'hb9f: mhpmcounterh_we[mhpmcounter_idx] = 1'b1;
				12'h7c0: begin
					cpuctrlsts_part_d = cpuctrlsts_part_wdata;
					cpuctrlsts_part_we = 1'b1;
				end
				12'hbc1: mshwm_en = (BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn);
				12'hbc2: mshwmb_en = (BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn);
				12'hbc4: cdbg_ctrl_en = (BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn);
				default:
					;
			endcase
		(* full_case, parallel_case *)
		case (1'b1)
			csr_save_cause_i: begin
				(* full_case, parallel_case *)
				case (1'b1)
					csr_save_if_i: exception_pc = pc_if_i;
					csr_save_id_i: exception_pc = pc_id_i;
					csr_save_wb_i: exception_pc = pc_wb_i;
					default:
						;
				endcase
				priv_lvl_d = 2'b11;
				if (debug_csr_save_i) begin
					dcsr_d[1-:2] = priv_lvl_q;
					dcsr_d[8-:3] = debug_cause_i;
					dcsr_en = 1'b1;
					depc_d = exception_pc;
					depc_en = 1'b1;
				end
				else if (!debug_mode_i) begin
					mtval_en = 1'b1;
					mtval_d = csr_mtval_i;
					mstatus_en = 1'b1;
					mstatus_d[5] = 1'b0;
					mstatus_d[4] = mstatus_q[5];
					mstatus_d[3-:2] = priv_lvl_q;
					mepc_en = 1'b1;
					mepc_d = exception_pc;
					mcause_en = 1'b1;
					mcause_d = csr_mcause_i;
					mstack_en = 1'b1;
					if (!(mcause_d[5] || mcause_d[6])) begin
						cpuctrlsts_part_we = 1'b1;
						cpuctrlsts_part_d[6] = 1'b1;
						if (cpuctrlsts_part_q[6]) begin
							double_fault_seen_o = 1'b1;
							cpuctrlsts_part_d[7] = 1'b1;
						end
					end
				end
			end
			csr_restore_dret_i: priv_lvl_d = dcsr_q[1-:2];
			csr_restore_mret_i: begin
				priv_lvl_d = mstatus_q[3-:2];
				mstatus_en = 1'b1;
				mstatus_d[5] = mstatus_q[4];
				if (mstatus_q[3-:2] != 2'b11)
					mstatus_d[1] = 1'b0;
				cpuctrlsts_part_we = 1'b1;
				cpuctrlsts_part_d[6] = 1'b0;
				if (nmi_mode_i) begin
					mstatus_d[4] = mstack_q[2];
					mstatus_d[3-:2] = mstack_q[1-:2];
					mepc_en = 1'b1;
					mepc_d = mstack_epc_q;
					mcause_en = 1'b1;
					mcause_d = mstack_cause_q;
				end
				else begin
					mstatus_d[4] = 1'b1;
					mstatus_d[3-:2] = 2'b00;
				end
			end
			default:
				;
		endcase
	end
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			priv_lvl_q <= 2'b11;
		else
			priv_lvl_q <= priv_lvl_d;
	assign priv_mode_id_o = priv_lvl_q;
	assign priv_mode_lsu_o = (mstatus_q[1] ? mstatus_q[3-:2] : priv_lvl_q);
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (csr_op_i)
			2'd1: csr_wdata_int = csr_wdata_i;
			2'd2: csr_wdata_int = csr_wdata_i | csr_rdata_o;
			2'd3: csr_wdata_int = ~csr_wdata_i & csr_rdata_o;
			2'd0: csr_wdata_int = csr_wdata_i;
			default: csr_wdata_int = csr_wdata_i;
		endcase
	end
	assign csr_wr = |{csr_op_i == 2'd1, csr_op_i == 2'd2, csr_op_i == 2'd3};
	assign csr_we_int = ((csr_wr & csr_op_en_i) & (((~(BaseIsa == 32'sd1) | (cheriot_enable_i != ibex_pkg_IbexMuBiOn)) | debug_mode_i) | pcc_cap_q[42])) & ~illegal_csr_insn_o;
	assign csr_rdata_o = csr_rdata_int;
	assign csr_mepc_o = mepc_q;
	assign csr_depc_o = depc_q;
	assign csr_mtvec_o = mtvec_q;
	assign csr_mtval_o = mtval_q;
	assign csr_mshwm_o = mshwm_q;
	assign csr_mshwmb_o = mshwmb_q;
	assign csr_mstatus_mie_o = mstatus_q[5];
	assign csr_mstatus_tw_o = mstatus_q[0];
	assign debug_single_step_o = dcsr_q[2];
	assign debug_ebreakm_o = dcsr_q[15];
	assign debug_ebreaku_o = dcsr_q[12];
	assign irqs_o = mip & mie_q;
	assign irq_pending_o = |irqs_o;
	localparam [5:0] MSTATUS_RST_VAL = 6'b010000;
	wire mstatus_en_combi;
	reg [5:0] mstatus_d_combi;
	assign mstatus_en_combi = mstatus_en | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & (cheriot_csr_clr_mie_i | cheriot_csr_set_mie_i));
	always @(*) begin
		if (_sv2v_0)
			;
		mstatus_d_combi = mstatus_d;
		mstatus_d_combi[5] = (mstatus_d[5] & ~((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_csr_clr_mie_i)) | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_csr_set_mie_i);
	end
	ibex_csr #(
		.Width(6),
		.ShadowCopy(ShadowCSR),
		.ResetValue({MSTATUS_RST_VAL})
	) u_mstatus_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i({mstatus_d_combi}),
		.wr_en_i(mstatus_en_combi),
		.rd_data_o(mstatus_q),
		.rd_error_o(mstatus_err)
	);
	assign mepc_en_combi = mepc_en | mepc_en_cheriot;
	assign mepc_d_combi = ({32 {mepc_en}} & mepc_d) | ({32 {mepc_en_cheriot}} & cheriot_csr_wdata_i);
	ibex_csr #(
		.Width(32),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_mepc_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(mepc_d_combi),
		.wr_en_i(mepc_en_combi),
		.rd_data_o(mepc_q),
		.rd_error_o()
	);
	assign mie_d[17] = csr_wdata_int[ibex_pkg_CSR_MSIX_BIT];
	assign mie_d[16] = csr_wdata_int[ibex_pkg_CSR_MTIX_BIT];
	assign mie_d[15] = csr_wdata_int[ibex_pkg_CSR_MEIX_BIT];
	assign mie_d[14-:15] = csr_wdata_int[ibex_pkg_CSR_MFIX_BIT_HIGH:ibex_pkg_CSR_MFIX_BIT_LOW];
	ibex_csr #(
		.Width(18),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_mie_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i({mie_d}),
		.wr_en_i(mie_en),
		.rd_data_o(mie_q),
		.rd_error_o()
	);
	ibex_csr #(
		.Width(32),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_mscratch_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(csr_wdata_int),
		.wr_en_i(mscratch_en),
		.rd_data_o(mscratch_q),
		.rd_error_o()
	);
	ibex_csr #(
		.Width(7),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_mcause_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i({mcause_d}),
		.wr_en_i(mcause_en),
		.rd_data_o(mcause_q),
		.rd_error_o()
	);
	ibex_csr #(
		.Width(32),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_mtval_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(mtval_d),
		.wr_en_i(mtval_en),
		.rd_data_o(mtval_q),
		.rd_error_o()
	);
	assign mtvec_en_combi = mtvec_en | mtvec_en_cheriot;
	assign mtvec_d_combi = ({32 {mtvec_en}} & mtvec_d) | ({32 {mtvec_en_cheriot}} & {cheriot_csr_wdata_i[31:2], 2'b00});
	ibex_csr #(
		.Width(32),
		.ShadowCopy(ShadowCSR),
		.ResetValue(32'd1)
	) u_mtvec_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(mtvec_d_combi),
		.wr_en_i(mtvec_en_combi),
		.rd_data_o(mtvec_q),
		.rd_error_o(mtvec_err)
	);
	localparam [31:0] DCSR_RESET_VAL = 32'h40000003;
	ibex_csr #(
		.Width(32),
		.ShadowCopy(1'b0),
		.ResetValue({DCSR_RESET_VAL})
	) u_dcsr_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i({dcsr_d}),
		.wr_en_i(dcsr_en),
		.rd_data_o(dcsr_q),
		.rd_error_o()
	);
	assign depc_en_combi = depc_en | depc_en_cheriot;
	assign depc_d_combi = ({32 {depc_en}} & depc_d) | ({32 {depc_en_cheriot}} & cheriot_csr_wdata_i);
	ibex_csr #(
		.Width(32),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_depc_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(depc_d_combi),
		.wr_en_i(depc_en_combi),
		.rd_data_o(depc_q),
		.rd_error_o()
	);
	assign dscratch0_en_combi = dscratch0_en | dscratch0_en_cheriot;
	assign dscratch0_d_combi = ({32 {dscratch0_en}} & csr_wdata_int) | ({32 {dscratch0_en_cheriot}} & cheriot_csr_wdata_i);
	ibex_csr #(
		.Width(32),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_dscratch0_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(dscratch0_d_combi),
		.wr_en_i(dscratch0_en_combi),
		.rd_data_o(dscratch0_q),
		.rd_error_o()
	);
	assign dscratch1_en_combi = dscratch1_en | dscratch1_en_cheriot;
	assign dscratch1_d_combi = ({32 {dscratch1_en}} & csr_wdata_int) | ({32 {dscratch1_en_cheriot}} & cheriot_csr_wdata_i);
	ibex_csr #(
		.Width(32),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_dscratch1_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(dscratch1_d_combi),
		.wr_en_i(dscratch1_en_combi),
		.rd_data_o(dscratch1_q),
		.rd_error_o()
	);
	localparam [2:0] MSTACK_RESET_VAL = 3'b100;
	ibex_csr #(
		.Width(3),
		.ShadowCopy(1'b0),
		.ResetValue({MSTACK_RESET_VAL})
	) u_mstack_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i({mstack_d}),
		.wr_en_i(mstack_en),
		.rd_data_o(mstack_q),
		.rd_error_o()
	);
	ibex_csr #(
		.Width(32),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_mstack_epc_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(mstack_epc_d),
		.wr_en_i(mstack_en),
		.rd_data_o(mstack_epc_q),
		.rd_error_o()
	);
	ibex_csr #(
		.Width(7),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_mstack_cause_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(mstack_cause_d),
		.wr_en_i(mstack_en),
		.rd_data_o(mstack_cause_q),
		.rd_error_o()
	);
	wire mshwm_en_combi;
	assign mshwm_en_combi = mshwm_en | csr_mshwm_set_i;
	assign mshwm_d = (csr_mshwm_set_i ? csr_mshwm_new_i : {csr_wdata_int[31:4], 4'h0});
	generate
		if (BaseIsa == 32'sd1) begin : g_mshwm
			ibex_csr #(
				.Width(32),
				.ShadowCopy(ShadowCSR),
				.ResetValue(1'sb0)
			) u_mshwm_csr(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.wr_data_i(mshwm_d),
				.wr_en_i(mshwm_en_combi),
				.rd_data_o(mshwm_q),
				.rd_error_o()
			);
			ibex_csr #(
				.Width(32),
				.ShadowCopy(ShadowCSR),
				.ResetValue(1'sb0)
			) u_mshwmb_csr(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.wr_data_i({csr_wdata_int[31:4], 4'h0}),
				.wr_en_i(mshwmb_en),
				.rd_data_o(mshwmb_q),
				.rd_error_o()
			);
			ibex_csr #(
				.Width(32),
				.ShadowCopy(ShadowCSR),
				.ResetValue(1'sb0)
			) u_cdbg_ctrl_csr(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.wr_data_i({31'h00000000, csr_wdata_int[0]}),
				.wr_en_i(cdbg_ctrl_en),
				.rd_data_o(cdbg_ctrl_q),
				.rd_error_o()
			);
			assign csr_dbg_tclr_fault_o = cdbg_ctrl_q[0];
		end
		else begin : g_mshwm_tieoff
			assign mshwm_q = 1'sb0;
			assign mshwmb_q = 1'sb0;
			assign cdbg_ctrl_q = 1'sb0;
			assign csr_dbg_tclr_fault_o = 1'b0;
			wire unused_mshwm_sigs;
			assign unused_mshwm_sigs = ^{mshwm_d, mshwmb_en, cdbg_ctrl_en, mshwm_en_combi};
		end
	endgenerate
	localparam [11:0] ibex_pkg_CSR_OFF_PMP_ADDR = 12'h3b0;
	localparam [11:0] ibex_pkg_CSR_OFF_PMP_CFG = 12'h3a0;
	generate
		if (PMPEnable) begin : g_pmp_registers
			wire [2:0] pmp_mseccfg_q;
			wire [2:0] pmp_mseccfg_d;
			wire pmp_mseccfg_we;
			wire pmp_mseccfg_err;
			wire [5:0] pmp_cfg [0:PMPNumRegions - 1];
			wire [PMPNumRegions - 1:0] pmp_cfg_locked;
			wire [PMPNumRegions - 1:0] pmp_cfg_wr_suppress;
			reg [5:0] pmp_cfg_wdata [0:PMPNumRegions - 1];
			wire [PMPAddrWidth - 1:0] pmp_addr [0:PMPNumRegions - 1];
			wire [PMPNumRegions - 1:0] pmp_cfg_we;
			wire [PMPNumRegions - 1:0] pmp_cfg_err;
			wire [PMPNumRegions - 1:0] pmp_addr_we;
			wire [PMPNumRegions - 1:0] pmp_addr_err;
			wire any_pmp_entry_locked;
			genvar _gv_i_19;
			for (_gv_i_19 = 0; _gv_i_19 < ibex_pkg_PMP_MAX_REGIONS; _gv_i_19 = _gv_i_19 + 1) begin : g_exp_rd_data
				localparam i = _gv_i_19;
				if (i < PMPNumRegions) begin : g_implemented_regions
					assign pmp_cfg_rdata[i] = {pmp_cfg[i][5], 2'b00, pmp_cfg[i][4-:2], pmp_cfg[i][2], pmp_cfg[i][1], pmp_cfg[i][0]};
					if (PMPGranularity == 0) begin : g_pmp_g0
						wire [32:1] sv2v_tmp_2683A;
						assign sv2v_tmp_2683A = pmp_addr[i];
						always @(*) pmp_addr_rdata[i] = sv2v_tmp_2683A;
					end
					else if (PMPGranularity == 1) begin : g_pmp_g1
						always @(*) begin
							if (_sv2v_0)
								;
							pmp_addr_rdata[i] = pmp_addr[i];
							if ((pmp_cfg[i][4-:2] == 2'b00) || (pmp_cfg[i][4-:2] == 2'b01))
								pmp_addr_rdata[i][PMPGranularity - 1:0] = 1'sb0;
						end
					end
					else begin : g_pmp_g2
						always @(*) begin
							if (_sv2v_0)
								;
							pmp_addr_rdata[i] = {pmp_addr[i], {PMPGranularity - 1 {1'b1}}};
							if ((pmp_cfg[i][4-:2] == 2'b00) || (pmp_cfg[i][4-:2] == 2'b01))
								pmp_addr_rdata[i][PMPGranularity - 1:0] = 1'sb0;
						end
					end
				end
				else begin : g_other_regions
					assign pmp_cfg_rdata[i] = 1'sb0;
					wire [32:1] sv2v_tmp_D50E5;
					assign sv2v_tmp_D50E5 = 1'sb0;
					always @(*) pmp_addr_rdata[i] = sv2v_tmp_D50E5;
				end
			end
			genvar _gv_i_20;
			for (_gv_i_20 = 0; _gv_i_20 < PMPNumRegions; _gv_i_20 = _gv_i_20 + 1) begin : g_pmp_csrs
				localparam i = _gv_i_20;
				assign pmp_cfg_we[i] = ((csr_we_int & ~pmp_cfg_locked[i]) & ~pmp_cfg_wr_suppress[i]) & (csr_addr == (ibex_pkg_CSR_OFF_PMP_CFG + (i[11:0] >> 2)));
				wire [1:1] sv2v_tmp_8F287;
				assign sv2v_tmp_8F287 = csr_wdata_int[((i % 4) * ibex_pkg_PMP_CFG_W) + 7];
				always @(*) pmp_cfg_wdata[i][5] = sv2v_tmp_8F287;
				always @(*) begin
					if (_sv2v_0)
						;
					(* full_case, parallel_case *)
					case (csr_wdata_int[((i % 4) * ibex_pkg_PMP_CFG_W) + 3+:2])
						2'b00: pmp_cfg_wdata[i][4-:2] = 2'b00;
						2'b01: pmp_cfg_wdata[i][4-:2] = 2'b01;
						2'b10: pmp_cfg_wdata[i][4-:2] = (PMPGranularity == 0 ? 2'b10 : 2'b00);
						2'b11: pmp_cfg_wdata[i][4-:2] = 2'b11;
						default: pmp_cfg_wdata[i][4-:2] = 2'b00;
					endcase
				end
				wire [1:1] sv2v_tmp_45785;
				assign sv2v_tmp_45785 = csr_wdata_int[((i % 4) * ibex_pkg_PMP_CFG_W) + 2];
				always @(*) pmp_cfg_wdata[i][2] = sv2v_tmp_45785;
				wire [1:1] sv2v_tmp_BB30C;
				assign sv2v_tmp_BB30C = (pmp_mseccfg_q[0] ? csr_wdata_int[((i % 4) * ibex_pkg_PMP_CFG_W) + 1] : &csr_wdata_int[(i % 4) * ibex_pkg_PMP_CFG_W+:2]);
				always @(*) pmp_cfg_wdata[i][1] = sv2v_tmp_BB30C;
				wire [1:1] sv2v_tmp_F1349;
				assign sv2v_tmp_F1349 = csr_wdata_int[(i % 4) * ibex_pkg_PMP_CFG_W];
				always @(*) pmp_cfg_wdata[i][0] = sv2v_tmp_F1349;
				ibex_csr #(
					.Width(6),
					.ShadowCopy(ShadowCSR),
					.ResetValue(PMPRstCfg[(15 - i) * 6+:6])
				) u_pmp_cfg_csr(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.wr_data_i({pmp_cfg_wdata[i]}),
					.wr_en_i(pmp_cfg_we[i]),
					.rd_data_o(pmp_cfg[i]),
					.rd_error_o(pmp_cfg_err[i])
				);
				assign pmp_cfg_locked[i] = pmp_cfg[i][5] & ~pmp_mseccfg_q[2];
				assign pmp_cfg_wr_suppress[i] = (pmp_mseccfg_q[0] & ~pmp_mseccfg_q[2]) & is_mml_m_exec_cfg(pmp_cfg_wdata[i]);
				if (i < (PMPNumRegions - 1)) begin : g_lower
					assign pmp_addr_we[i] = ((csr_we_int & ~pmp_cfg_locked[i]) & (~pmp_cfg_locked[i + 1] | (pmp_cfg[i + 1][4-:2] != 2'b01))) & (csr_addr == (ibex_pkg_CSR_OFF_PMP_ADDR + i[11:0]));
				end
				else begin : g_upper
					assign pmp_addr_we[i] = (csr_we_int & ~pmp_cfg_locked[i]) & (csr_addr == (ibex_pkg_CSR_OFF_PMP_ADDR + i[11:0]));
				end
				ibex_csr #(
					.Width(PMPAddrWidth),
					.ShadowCopy(ShadowCSR),
					.ResetValue(PMPRstAddr[((15 - i) * 34) + ibex_pkg_PMP_ADDR_MSB-:PMPAddrWidth])
				) u_pmp_addr_csr(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.wr_data_i(csr_wdata_int[31-:PMPAddrWidth]),
					.wr_en_i(pmp_addr_we[i]),
					.rd_data_o(pmp_addr[i]),
					.rd_error_o(pmp_addr_err[i])
				);
				assign csr_pmp_cfg_o[((PMPNumRegions - 1) - i) * 6+:6] = pmp_cfg[i];
				assign csr_pmp_addr_o[0 + (((PMPNumRegions - 1) - i) * 34)+:34] = {pmp_addr_rdata[i], 2'b00};
			end
			assign pmp_mseccfg_we = csr_we_int & (csr_addr == 12'h747);
			assign pmp_mseccfg_d[0] = (pmp_mseccfg_q[0] ? 1'b1 : csr_wdata_int[ibex_pkg_CSR_MSECCFG_MML_BIT]);
			assign pmp_mseccfg_d[1] = (pmp_mseccfg_q[1] ? 1'b1 : csr_wdata_int[ibex_pkg_CSR_MSECCFG_MMWP_BIT]);
			assign any_pmp_entry_locked = |pmp_cfg_locked;
			assign pmp_mseccfg_d[2] = (any_pmp_entry_locked ? 1'b0 : csr_wdata_int[ibex_pkg_CSR_MSECCFG_RLB_BIT]);
			ibex_csr #(
				.Width(3),
				.ShadowCopy(ShadowCSR),
				.ResetValue(PMPRstMsecCfg)
			) u_pmp_mseccfg(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.wr_data_i(pmp_mseccfg_d),
				.wr_en_i(pmp_mseccfg_we),
				.rd_data_o(pmp_mseccfg_q),
				.rd_error_o(pmp_mseccfg_err)
			);
			assign pmp_csr_err = (|pmp_cfg_err | (|pmp_addr_err)) | pmp_mseccfg_err;
			assign pmp_mseccfg = pmp_mseccfg_q;
		end
		else begin : g_no_pmp_tieoffs
			genvar _gv_i_21;
			for (_gv_i_21 = 0; _gv_i_21 < ibex_pkg_PMP_MAX_REGIONS; _gv_i_21 = _gv_i_21 + 1) begin : g_rdata
				localparam i = _gv_i_21;
				wire [32:1] sv2v_tmp_D50E5;
				assign sv2v_tmp_D50E5 = 1'sb0;
				always @(*) pmp_addr_rdata[i] = sv2v_tmp_D50E5;
				assign pmp_cfg_rdata[i] = 1'sb0;
			end
			genvar _gv_i_22;
			for (_gv_i_22 = 0; _gv_i_22 < PMPNumRegions; _gv_i_22 = _gv_i_22 + 1) begin : g_outputs
				localparam i = _gv_i_22;
				assign csr_pmp_cfg_o[((PMPNumRegions - 1) - i) * 6+:6] = 6'b000000;
				assign csr_pmp_addr_o[0 + (((PMPNumRegions - 1) - i) * 34)+:34] = 1'sb0;
			end
			assign pmp_csr_err = 1'b0;
			assign pmp_mseccfg = 1'sb0;
		end
	endgenerate
	assign csr_pmp_mseccfg_o = pmp_mseccfg;
	always @(*) begin : mcountinhibit_update
		if (_sv2v_0)
			;
		if (mcountinhibit_we == 1'b1) begin
			mcountinhibit_d = csr_wdata_int[(MHPMCounterNum + MHPMCOUNTER_BASE) - 1:0];
			mcountinhibit_d[1] = 1'b0;
		end
		else
			mcountinhibit_d = mcountinhibit_q;
	end
	always @(*) begin : mcounteren_update
		if (_sv2v_0)
			;
		if (mcounteren_we == 1'b1) begin
			mcounteren_d = csr_wdata_int[(MHPMCounterNum + MHPMCOUNTER_BASE) - 1:0];
			mcounteren_d[1] = 1'b0;
		end
		else
			mcounteren_d = mcounteren_q;
	end
	always @(*) begin : gen_mhpmcounter_incr
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg [31:0] i;
			for (i = 0; i < 32; i = i + 1)
				begin : gen_mhpmcounter_incr_inactive
					mhpmcounter_incr[i] = 1'b0;
				end
		end
		mhpmcounter_incr[0] = 1'b1;
		mhpmcounter_incr[1] = 1'b0;
		mhpmcounter_incr[2] = instr_ret_i;
		mhpmcounter_incr[3] = dside_wait_i;
		mhpmcounter_incr[4] = iside_wait_i;
		mhpmcounter_incr[5] = mem_load_i;
		mhpmcounter_incr[6] = mem_store_i;
		mhpmcounter_incr[7] = jump_i;
		mhpmcounter_incr[8] = branch_i;
		mhpmcounter_incr[9] = branch_taken_i;
		mhpmcounter_incr[10] = instr_ret_compressed_i;
		mhpmcounter_incr[11] = mul_wait_i;
		mhpmcounter_incr[12] = div_wait_i;
	end
	always @(*) begin : gen_mhpmevent
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 0; i < 32; i = i + 1)
				begin : gen_mhpmevent_active
					mhpmevent[i] = 1'sb0;
					if (i >= MHPMCOUNTER_BASE)
						mhpmevent[i][i - MHPMCOUNTER_BASE] = 1'b1;
				end
		end
		mhpmevent[1] = 1'sb0;
		begin : sv2v_autoblock_3
			reg [31:0] i;
			for (i = MHPMCOUNTER_BASE + MHPMCounterNum; i < 32; i = i + 1)
				begin : gen_mhpmevent_inactive
					mhpmevent[i] = 1'sb0;
				end
		end
	end
	ibex_counter #(.CounterWidth(64)) mcycle_counter_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.counter_inc_i(mhpmcounter_incr[0] & ~mcountinhibit[0]),
		.counterh_we_i(mhpmcounterh_we[0]),
		.counter_we_i(mhpmcounter_we[0]),
		.counter_val_i(csr_wdata_int),
		.counter_val_o(mhpmcounter[0]),
		.counter_val_upd_o()
	);
	ibex_counter #(
		.CounterWidth(64),
		.ProvideValUpd(1)
	) minstret_counter_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.counter_inc_i(mhpmcounter_incr[2] & ~mcountinhibit[2]),
		.counterh_we_i(mhpmcounterh_we[2]),
		.counter_we_i(mhpmcounter_we[2]),
		.counter_val_i(csr_wdata_int),
		.counter_val_o(minstret_raw),
		.counter_val_upd_o(minstret_next)
	);
	assign mhpmcounter[2] = (instr_ret_spec_i & ~mcountinhibit[2] ? minstret_next : minstret_raw);
	assign mhpmcounter[1] = 1'sb0;
	assign unused_mhpmcounter_we_1 = mhpmcounter_we[1];
	assign unused_mhpmcounterh_we_1 = mhpmcounterh_we[1];
	assign unused_mhpmcounter_incr_1 = mhpmcounter_incr[1];
	genvar _gv_i_23;
	generate
		for (_gv_i_23 = 0; _gv_i_23 < 29; _gv_i_23 = _gv_i_23 + 1) begin : gen_cntrs
			localparam i = _gv_i_23;
			localparam signed [31:0] Cnt = i + MHPMCOUNTER_BASE;
			if (i < MHPMCounterNum) begin : gen_imp
				wire [63:0] mhpmcounter_raw;
				wire [63:0] mhpmcounter_next;
				ibex_counter #(
					.CounterWidth(MHPMCounterWidth),
					.ProvideValUpd(Cnt == 10)
				) mcounters_variable_i(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.counter_inc_i(mhpmcounter_incr[Cnt] & ~mcountinhibit[Cnt]),
					.counterh_we_i(mhpmcounterh_we[Cnt]),
					.counter_we_i(mhpmcounter_we[Cnt]),
					.counter_val_i(csr_wdata_int),
					.counter_val_o(mhpmcounter_raw),
					.counter_val_upd_o(mhpmcounter_next)
				);
				if (Cnt == 10) begin : gen_compressed_instr_cnt
					assign mhpmcounter[Cnt] = (instr_ret_compressed_spec_i & ~mcountinhibit[Cnt] ? mhpmcounter_next : mhpmcounter_raw);
				end
				else begin : gen_other_cnts
					wire [63:0] unused_mhpmcounter_next;
					assign mhpmcounter[Cnt] = mhpmcounter_raw;
					assign unused_mhpmcounter_next = mhpmcounter_next;
				end
			end
			else begin : gen_unimp
				assign mhpmcounter[Cnt] = 1'sb0;
				if (Cnt == 10) begin : gen_no_compressed_instr_cnt
					wire unused_instr_ret_compressed_spec_i;
					assign unused_instr_ret_compressed_spec_i = instr_ret_compressed_spec_i;
				end
			end
		end
		if (MHPMCounterNum < 29) begin : g_mcountinhibit_reduced
			wire [(29 - MHPMCounterNum) - 1:0] unused_mhphcounter_we;
			wire [(29 - MHPMCounterNum) - 1:0] unused_mhphcounterh_we;
			wire [(29 - MHPMCounterNum) - 1:0] unused_mhphcounter_incr;
			assign mcountinhibit = {{29 - MHPMCounterNum {1'b0}}, mcountinhibit_q};
			assign unused_mhphcounter_we = mhpmcounter_we[31:MHPMCounterNum + MHPMCOUNTER_BASE];
			assign unused_mhphcounterh_we = mhpmcounterh_we[31:MHPMCounterNum + MHPMCOUNTER_BASE];
			assign unused_mhphcounter_incr = mhpmcounter_incr[31:MHPMCounterNum + MHPMCOUNTER_BASE];
		end
		else begin : g_mcountinhibit_full
			assign mcountinhibit = mcountinhibit_q;
		end
	endgenerate
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			mcountinhibit_q <= 1'sb0;
		else
			mcountinhibit_q <= mcountinhibit_d;
	generate
		if (MHPMCounterNum < 29) begin : g_mcounteren_reduced
			assign mcounteren = {{29 - MHPMCounterNum {1'b0}}, mcounteren_q};
		end
		else begin : g_mcounteren_full
			assign mcounteren = mcounteren_q;
		end
	endgenerate
	ibex_csr #(
		.Width(MHPMCounterNum + MHPMCOUNTER_BASE),
		.ShadowCopy(1'b0),
		.ResetValue(1'sb0)
	) u_mcounteren_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i(mcounteren_d),
		.wr_en_i(mcounteren_we),
		.rd_data_o(mcounteren_q),
		.rd_error_o()
	);
	generate
		if (DbgTriggerEn) begin : gen_trigger_regs
			localparam [31:0] DbgHwNumLen = (DbgHwBreakNum > 1 ? $clog2(DbgHwBreakNum) : 1);
			localparam [31:0] MaxTselect = DbgHwBreakNum - 1;
			wire [DbgHwNumLen - 1:0] tselect_d;
			wire [DbgHwNumLen - 1:0] tselect_q;
			wire tmatch_control_d;
			wire [DbgHwBreakNum - 1:0] tmatch_control_q;
			wire [31:0] tmatch_value_d;
			wire [31:0] tmatch_value_q [0:DbgHwBreakNum - 1];
			wire selected_tmatch_control;
			wire [31:0] selected_tmatch_value;
			wire tselect_we;
			wire [DbgHwBreakNum - 1:0] tmatch_control_we;
			wire [DbgHwBreakNum - 1:0] tmatch_value_we;
			wire [DbgHwBreakNum - 1:0] trigger_match;
			assign tselect_we = csr_we_int & (csr_addr_i == 12'h7a0);
			genvar _gv_i_24;
			for (_gv_i_24 = 0; _gv_i_24 < DbgHwBreakNum; _gv_i_24 = _gv_i_24 + 1) begin : g_dbg_tmatch_we
				localparam i = _gv_i_24;
				assign tmatch_control_we[i] = (((i[DbgHwNumLen - 1:0] == tselect_q) & csr_we_int) & debug_mode_i) & (csr_addr_i == 12'h7a1);
				assign tmatch_value_we[i] = (((i[DbgHwNumLen - 1:0] == tselect_q) & csr_we_int) & debug_mode_i) & (csr_addr_i == 12'h7a2);
			end
			assign tselect_d = (csr_wdata_int < DbgHwBreakNum ? csr_wdata_int[DbgHwNumLen - 1:0] : MaxTselect[DbgHwNumLen - 1:0]);
			assign tmatch_control_d = csr_wdata_int[2];
			assign tmatch_value_d = csr_wdata_int[31:0];
			ibex_csr #(
				.Width(DbgHwNumLen),
				.ShadowCopy(1'b0),
				.ResetValue(1'sb0)
			) u_tselect_csr(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.wr_data_i(tselect_d),
				.wr_en_i(tselect_we),
				.rd_data_o(tselect_q),
				.rd_error_o()
			);
			genvar _gv_i_25;
			for (_gv_i_25 = 0; _gv_i_25 < DbgHwBreakNum; _gv_i_25 = _gv_i_25 + 1) begin : g_dbg_tmatch_reg
				localparam i = _gv_i_25;
				ibex_csr #(
					.Width(1),
					.ShadowCopy(1'b0),
					.ResetValue(1'sb0)
				) u_tmatch_control_csr(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.wr_data_i(tmatch_control_d),
					.wr_en_i(tmatch_control_we[i]),
					.rd_data_o(tmatch_control_q[i]),
					.rd_error_o()
				);
				ibex_csr #(
					.Width(32),
					.ShadowCopy(1'b0),
					.ResetValue(1'sb0)
				) u_tmatch_value_csr(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.wr_data_i(tmatch_value_d),
					.wr_en_i(tmatch_value_we[i]),
					.rd_data_o(tmatch_value_q[i]),
					.rd_error_o()
				);
			end
			localparam [31:0] TSelectRdataPadlen = (DbgHwNumLen >= 32 ? 0 : 32 - DbgHwNumLen);
			assign tselect_rdata = {{TSelectRdataPadlen {1'b0}}, tselect_q};
			if (DbgHwBreakNum > 1) begin : g_dbg_tmatch_multiple_select
				assign selected_tmatch_control = tmatch_control_q[tselect_q];
				assign selected_tmatch_value = tmatch_value_q[tselect_q];
			end
			else begin : g_dbg_tmatch_single_select
				assign selected_tmatch_control = tmatch_control_q[0];
				assign selected_tmatch_value = tmatch_value_q[0];
			end
			assign tmatch_control_rdata = {29'h05000209, selected_tmatch_control, 2'b00};
			assign tmatch_value_rdata = selected_tmatch_value;
			genvar _gv_i_26;
			for (_gv_i_26 = 0; _gv_i_26 < DbgHwBreakNum; _gv_i_26 = _gv_i_26 + 1) begin : g_dbg_trigger_match
				localparam i = _gv_i_26;
				assign trigger_match[i] = tmatch_control_q[i] & (pc_if_i[31:0] == tmatch_value_q[i]);
			end
			assign trigger_match_o = |trigger_match;
		end
		else begin : gen_no_trigger_regs
			assign tselect_rdata = 'b0;
			assign tmatch_control_rdata = 'b0;
			assign tmatch_value_rdata = 'b0;
			assign trigger_match_o = 'b0;
		end
	endgenerate
	assign cpuctrlsts_part_wdata_raw = csr_wdata_int[7:0];
	generate
		if (DataIndTiming) begin : gen_dit
			assign cpuctrlsts_part_wdata[1] = cpuctrlsts_part_wdata_raw[1];
		end
		else begin : gen_no_dit
			wire unused_dit;
			assign unused_dit = cpuctrlsts_part_wdata_raw[1];
			assign cpuctrlsts_part_wdata[1] = 1'b0;
		end
	endgenerate
	assign data_ind_timing_o = cpuctrlsts_part_q[1];
	generate
		if (DummyInstructions) begin : gen_dummy
			assign cpuctrlsts_part_wdata[2] = cpuctrlsts_part_wdata_raw[2];
			assign cpuctrlsts_part_wdata[5-:3] = cpuctrlsts_part_wdata_raw[5-:3];
			assign dummy_instr_seed_en_o = csr_we_int && (csr_addr == 12'h7c1);
			assign dummy_instr_seed_o = csr_wdata_int;
		end
		else begin : gen_no_dummy
			wire unused_dummy_en;
			wire [2:0] unused_dummy_mask;
			assign unused_dummy_en = cpuctrlsts_part_wdata_raw[2];
			assign unused_dummy_mask = cpuctrlsts_part_wdata_raw[5-:3];
			assign cpuctrlsts_part_wdata[2] = 1'b0;
			assign cpuctrlsts_part_wdata[5-:3] = 3'b000;
			assign dummy_instr_seed_en_o = 1'b0;
			assign dummy_instr_seed_o = 1'sb0;
		end
	endgenerate
	assign dummy_instr_en_o = cpuctrlsts_part_q[2];
	assign dummy_instr_mask_o = cpuctrlsts_part_q[5-:3];
	generate
		if (ICache) begin : gen_icache_enable
			assign cpuctrlsts_part_wdata[0] = cpuctrlsts_part_wdata_raw[0];
			ibex_csr #(
				.Width(1),
				.ShadowCopy(ShadowCSR),
				.ResetValue(1'b0)
			) u_cpuctrlsts_ic_scr_key_valid_q_csr(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.wr_data_i(ic_scr_key_valid_i),
				.wr_en_i(1'b1),
				.rd_data_o(cpuctrlsts_ic_scr_key_valid_q),
				.rd_error_o(cpuctrlsts_ic_scr_key_err)
			);
		end
		else begin : gen_no_icache
			wire unused_icen;
			assign unused_icen = cpuctrlsts_part_wdata_raw[0];
			assign cpuctrlsts_part_wdata[0] = 1'b0;
			wire unused_ic_scr_key_valid;
			assign unused_ic_scr_key_valid = ic_scr_key_valid_i;
			assign cpuctrlsts_ic_scr_key_valid_q = 1'b0;
			assign cpuctrlsts_ic_scr_key_err = 1'b0;
		end
	endgenerate
	assign cpuctrlsts_part_wdata[7] = cpuctrlsts_part_wdata_raw[7];
	assign cpuctrlsts_part_wdata[6] = cpuctrlsts_part_wdata_raw[6];
	assign icache_enable_o = cpuctrlsts_part_q[0] & ~(debug_mode_i | debug_mode_entering_i);
	ibex_csr #(
		.Width(8),
		.ShadowCopy(ShadowCSR),
		.ResetValue(1'sb0)
	) u_cpuctrlsts_part_csr(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.wr_data_i({cpuctrlsts_part_d}),
		.wr_en_i(cpuctrlsts_part_we),
		.rd_data_o(cpuctrlsts_part_q),
		.rd_error_o(cpuctrlsts_part_err)
	);
	assign csr_shadow_err_o = (((mstatus_err | mtvec_err) | pmp_csr_err) | cpuctrlsts_part_err) | cpuctrlsts_ic_scr_key_err;
	localparam [4:0] ibex_cheriot_pkg_CHERIOT_SCR_DEPCC = 5'h18;
	localparam [4:0] ibex_cheriot_pkg_CHERIOT_SCR_DSCRATCHC0 = 5'h19;
	localparam [4:0] ibex_cheriot_pkg_CHERIOT_SCR_DSCRATCHC1 = 5'h1a;
	localparam [4:0] ibex_cheriot_pkg_CHERIOT_SCR_MEPCC = 5'h1f;
	localparam [4:0] ibex_cheriot_pkg_CHERIOT_SCR_MSCRATCHC = 5'h1e;
	localparam [4:0] ibex_cheriot_pkg_CHERIOT_SCR_MTCC = 5'h1c;
	localparam [4:0] ibex_cheriot_pkg_CHERIOT_SCR_MTDC = 5'h1d;
	function automatic [5:0] sv2v_cast_9ED85;
		input reg [5:0] inp;
		sv2v_cast_9ED85 = inp;
	endfunction
	function automatic [2:0] sv2v_cast_0A8E9;
		input reg [2:0] inp;
		sv2v_cast_0A8E9 = inp;
	endfunction
	function automatic [3:0] sv2v_cast_B6B73;
		input reg [3:0] inp;
		sv2v_cast_B6B73 = inp;
	endfunction
	function automatic [8:0] sv2v_cast_EDEAE;
		input reg [8:0] inp;
		sv2v_cast_EDEAE = inp;
	endfunction
	localparam [34:0] ibex_cheriot_pkg_NULL_CAP = {4'b0000, sv2v_cast_9ED85(1'sb0), sv2v_cast_0A8E9(1'sb0), sv2v_cast_B6B73(1'sb0), sv2v_cast_EDEAE(1'sb0), sv2v_cast_EDEAE(1'sb0)};
	localparam [111:0] ibex_cheriot_pkg_NULL_DECODED_CAP = 112'b0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	localparam [5:0] ibex_cheriot_pkg_CPERMS_TM = 6'b111111;
	localparam [3:0] ibex_cheriot_pkg_MAXCEXP = 4'd15;
	localparam [2:0] ibex_cheriot_pkg_OTYPE_UNSEALED = 3'd0;
	function automatic [5:0] sv2v_cast_A63C5;
		input reg [5:0] inp;
		sv2v_cast_A63C5 = inp;
	endfunction
	function automatic [2:0] sv2v_cast_E4109;
		input reg [2:0] inp;
		sv2v_cast_E4109 = inp;
	endfunction
	function automatic [3:0] sv2v_cast_DE3BF;
		input reg [3:0] inp;
		sv2v_cast_DE3BF = inp;
	endfunction
	function automatic [8:0] sv2v_cast_1CF2E;
		input reg [8:0] inp;
		sv2v_cast_1CF2E = inp;
	endfunction
	localparam [34:0] ibex_cheriot_pkg_ROOT_CAP_TM = {4'b0010, sv2v_cast_A63C5(ibex_cheriot_pkg_CPERMS_TM), sv2v_cast_E4109(ibex_cheriot_pkg_OTYPE_UNSEALED), sv2v_cast_DE3BF(ibex_cheriot_pkg_MAXCEXP), sv2v_cast_1CF2E(9'h100), sv2v_cast_EDEAE(1'sb0)};
	localparam [5:0] ibex_cheriot_pkg_CPERMS_TS = 6'b100111;
	localparam [34:0] ibex_cheriot_pkg_ROOT_CAP_TS = {4'b0010, sv2v_cast_A63C5(ibex_cheriot_pkg_CPERMS_TS), sv2v_cast_E4109(ibex_cheriot_pkg_OTYPE_UNSEALED), sv2v_cast_DE3BF(ibex_cheriot_pkg_MAXCEXP), sv2v_cast_1CF2E(9'h100), sv2v_cast_EDEAE(1'sb0)};
	localparam [5:0] ibex_cheriot_pkg_CPERMS_TX = 6'b101111;
	function automatic [5:0] sv2v_cast_6;
		input reg [5:0] inp;
		sv2v_cast_6 = inp;
	endfunction
	function automatic [2:0] sv2v_cast_3;
		input reg [2:0] inp;
		sv2v_cast_3 = inp;
	endfunction
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	localparam [111:0] ibex_cheriot_pkg_ROOT_DECODED_CAP_TX = {81'h100000000000000001eb2, sv2v_cast_6(ibex_cheriot_pkg_CPERMS_TX), sv2v_cast_3(ibex_cheriot_pkg_OTYPE_UNSEALED), sv2v_cast_4(ibex_cheriot_pkg_MAXCEXP), 18'h20000};
	function automatic [34:0] sv2v_cast_F2778;
		input reg [34:0] inp;
		sv2v_cast_F2778 = inp;
	endfunction
	localparam [34:0] ibex_cheriot_pkg_ROOT_CAP_TX = sv2v_cast_F2778(ibex_cheriot_pkg_ROOT_DECODED_CAP_TX);
	localparam [31:0] ibex_cheriot_pkg_EXP_W = 5;
	function automatic [32:0] ibex_cheriot_pkg_cheriot_expand_bound33;
		input reg [8:0] mant;
		input reg [1:0] cor;
		input reg [4:0] exp5;
		input reg [31:0] addr;
		reg [32:0] cor_val;
		reg [32:0] mask;
		reg [32:0] bound;
		reg [32:0] mant_ext;
		begin
			if (cor[1])
				cor_val = {33 {1'b1}};
			else
				cor_val = {32'h00000000, cor[0]};
			cor_val = (cor_val << exp5) << ibex_cheriot_pkg_CBOUND_W;
			mask = (33'h1ffffffff << exp5) << ibex_cheriot_pkg_CBOUND_W;
			bound = ({1'b0, addr} & mask) + cor_val;
			mant_ext = {24'h000000, mant};
			bound = bound | (mant_ext << exp5);
			ibex_cheriot_pkg_cheriot_expand_bound33 = bound;
		end
	endfunction
	localparam [4:0] ibex_cheriot_pkg_MAXEXP = 5'd24;
	function automatic [4:0] ibex_cheriot_pkg_cheriot_expand_exp;
		input reg [3:0] cexp;
		ibex_cheriot_pkg_cheriot_expand_exp = (cexp == ibex_cheriot_pkg_MAXCEXP ? ibex_cheriot_pkg_MAXEXP : {1'b0, cexp});
	endfunction
	localparam [11:0] ibex_cheriot_pkg_PERM_EXE_IMSK = 12'h160;
	localparam [11:0] ibex_cheriot_pkg_PERM_MDO_IMSK = 12'h000;
	localparam [11:0] ibex_cheriot_pkg_PERM_MRO_IMSK = 12'h060;
	localparam [11:0] ibex_cheriot_pkg_PERM_MRW_IMSK = 12'h064;
	localparam [11:0] ibex_cheriot_pkg_PERM_MWO_IMSK = 12'h044;
	localparam [11:0] ibex_cheriot_pkg_PERM_SEA_IMSK = 12'h000;
	function automatic [11:0] ibex_cheriot_pkg_cheriot_expand_perms;
		input reg [5:0] cperms;
		reg [11:0] perms;
		begin
			perms = 1'sb0;
			if (cperms[4:3] == 2'b11) begin
				perms = ibex_cheriot_pkg_PERM_MRW_IMSK;
				perms[1] = cperms[0];
				perms[3] = cperms[1];
				perms[4] = cperms[2];
			end
			else if (cperms[4:2] == 3'b101) begin
				perms = ibex_cheriot_pkg_PERM_MRO_IMSK;
				perms[1] = cperms[0];
				perms[3] = cperms[1];
			end
			else if (cperms[4:0] == 5'b10000)
				perms = ibex_cheriot_pkg_PERM_MWO_IMSK;
			else if (cperms[4:2] == 3'b100) begin
				perms = ibex_cheriot_pkg_PERM_MDO_IMSK;
				perms[2] = cperms[0];
				perms[5] = cperms[1];
			end
			else if (cperms[4:3] == 2'b01) begin
				perms = ibex_cheriot_pkg_PERM_EXE_IMSK;
				perms[1] = cperms[0];
				perms[3] = cperms[1];
				perms[7] = cperms[2];
			end
			else if (cperms[4:3] == 2'b00) begin
				perms = ibex_cheriot_pkg_PERM_SEA_IMSK;
				perms[9] = cperms[0];
				perms[10] = cperms[1];
				perms[11] = cperms[2];
			end
			perms[0] = cperms[5];
			ibex_cheriot_pkg_cheriot_expand_perms = perms;
		end
	endfunction
	function automatic [1:0] ibex_cheriot_pkg_cheriot_get_base_correction;
		input reg [1:0] cap_cor;
		reg unused_top_cor_bit;
		begin
			unused_top_cor_bit = cap_cor[1];
			ibex_cheriot_pkg_cheriot_get_base_correction = {2 {cap_cor[0]}};
		end
	endfunction
	function automatic [1:0] ibex_cheriot_pkg_cheriot_get_top_correction;
		input reg [1:0] cap_cor;
		ibex_cheriot_pkg_cheriot_get_top_correction = {cap_cor[1] & cap_cor[0], cap_cor[1]};
	endfunction
	function automatic [111:0] ibex_cheriot_pkg_cheriot_decode_cap;
		input reg [34:0] cap;
		input reg [31:0] addr;
		reg [111:0] d;
		reg [4:0] exp5;
		begin
			exp5 = ibex_cheriot_pkg_cheriot_expand_exp(cap[21-:4]);
			d[34-:2] = cap[34-:2];
			d[32] = cap[32];
			d[31] = cap[31];
			d[30-:6] = cap[30-:6];
			d[24-:3] = cap[24-:3];
			d[21-:4] = cap[21-:4];
			d[17-:9] = cap[17-:9];
			d[8-:ibex_cheriot_pkg_CBOUND_W] = cap[8-:ibex_cheriot_pkg_CBOUND_W];
			d[46-:12] = ibex_cheriot_pkg_cheriot_expand_perms(cap[30-:6]);
			d[111-:33] = ibex_cheriot_pkg_cheriot_expand_bound33(cap[17-:9], ibex_cheriot_pkg_cheriot_get_top_correction(cap[34-:2]), exp5, addr);
			d[78-:32] = sv2v_cast_32(ibex_cheriot_pkg_cheriot_expand_bound33(cap[8-:ibex_cheriot_pkg_CBOUND_W], ibex_cheriot_pkg_cheriot_get_base_correction(cap[34-:2]), exp5, addr));
			ibex_cheriot_pkg_cheriot_decode_cap = d;
		end
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_encode_cap;
		input reg [111:0] d;
		reg [111:0] unused_d;
		begin
			unused_d = d;
			ibex_cheriot_pkg_cheriot_encode_cap = sv2v_cast_F2778(d);
		end
	endfunction
	function automatic [1:0] ibex_cheriot_pkg_cheriot_compute_corrections;
		input reg [8:0] top;
		input reg [8:0] base;
		input reg [8:0] addr;
		reg top_hi;
		reg addr_hi;
		begin
			top_hi = top < base;
			addr_hi = addr < base;
			ibex_cheriot_pkg_cheriot_compute_corrections = {top_hi ^ addr_hi, addr_hi};
		end
	endfunction
	function automatic [111:0] ibex_cheriot_pkg_cheriot_set_address;
		input reg [111:0] in_cap;
		input reg [31:0] newptr;
		reg [111:0] out_cap;
		reg [4:0] exp5;
		reg [32:0] ptr_minus_base;
		reg [8:0] unused_ptr_minus_base;
		reg [23:0] high_delta;
		reg [23:0] repr_mask;
		reg [8:0] ptr_mantissa;
		begin
			out_cap = in_cap;
			exp5 = ibex_cheriot_pkg_cheriot_expand_exp(in_cap[21-:4]);
			repr_mask = {24 {1'b1}} << exp5;
			ptr_minus_base = {1'b0, newptr} - {1'b0, in_cap[78-:32]};
			unused_ptr_minus_base = ptr_minus_base[8:0];
			high_delta = ptr_minus_base[32:ibex_cheriot_pkg_CBOUND_W] & repr_mask;
			if (high_delta != 0)
				out_cap[32] = 1'b0;
			ptr_mantissa = sv2v_cast_1CF2E(newptr >> exp5);
			out_cap[34-:2] = ibex_cheriot_pkg_cheriot_compute_corrections(out_cap[17-:9], out_cap[8-:ibex_cheriot_pkg_CBOUND_W], ptr_mantissa);
			ibex_cheriot_pkg_cheriot_set_address = out_cap;
		end
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_pcc_to_mepc;
		input reg [111:0] pcc;
		input reg [31:0] address;
		input reg clrtag;
		reg [34:0] cap;
		reg [111:0] new_dcap;
		begin
			new_dcap = ibex_cheriot_pkg_cheriot_set_address(pcc, address);
			cap = ibex_cheriot_pkg_cheriot_encode_cap(new_dcap);
			if (clrtag)
				cap[32] = 1'b0;
			ibex_cheriot_pkg_cheriot_pcc_to_mepc = cap;
		end
	endfunction
	generate
		if (BaseIsa == 32'sd1) begin : gen_scr
			wire [34:0] pcc_exc_cap;
			reg [34:0] mtdc_cap;
			reg [31:0] mtdc_data;
			reg [34:0] mscratchc_cap;
			reg [31:0] mscratchc_data;
			reg [34:0] mstack_epc_cap_q;
			wire mtdc_en_cheriot;
			wire mscratchc_en_cheriot;
			always @(*) begin
				if (_sv2v_0)
					;
				(* full_case, parallel_case *)
				case (cheriot_csr_addr_i)
					ibex_cheriot_pkg_CHERIOT_SCR_DEPCC: begin
						cheriot_csr_rdata_o = (debug_mode_i ? depc_q : {32 {1'sb0}});
						cheriot_csr_rcap_o = (debug_mode_i ? depc_cap : ibex_cheriot_pkg_NULL_CAP);
					end
					ibex_cheriot_pkg_CHERIOT_SCR_DSCRATCHC0: begin
						cheriot_csr_rdata_o = (debug_mode_i ? dscratch0_q : {32 {1'sb0}});
						cheriot_csr_rcap_o = (debug_mode_i ? dscratch0_cap : ibex_cheriot_pkg_NULL_CAP);
					end
					ibex_cheriot_pkg_CHERIOT_SCR_DSCRATCHC1: begin
						cheriot_csr_rdata_o = (debug_mode_i ? dscratch1_q : {32 {1'sb0}});
						cheriot_csr_rcap_o = (debug_mode_i ? dscratch1_cap : ibex_cheriot_pkg_NULL_CAP);
					end
					ibex_cheriot_pkg_CHERIOT_SCR_MTCC: begin
						cheriot_csr_rdata_o = mtvec_q;
						cheriot_csr_rcap_o = mtvec_cap;
					end
					ibex_cheriot_pkg_CHERIOT_SCR_MTDC: begin
						cheriot_csr_rdata_o = mtdc_data;
						cheriot_csr_rcap_o = mtdc_cap;
					end
					ibex_cheriot_pkg_CHERIOT_SCR_MSCRATCHC: begin
						cheriot_csr_rdata_o = mscratchc_data;
						cheriot_csr_rcap_o = mscratchc_cap;
					end
					ibex_cheriot_pkg_CHERIOT_SCR_MEPCC: begin
						cheriot_csr_rdata_o = mepc_q;
						cheriot_csr_rcap_o = mepc_cap;
					end
					default: begin
						cheriot_csr_rdata_o = 32'h00000000;
						cheriot_csr_rcap_o = ibex_cheriot_pkg_NULL_CAP;
					end
				endcase
			end
			assign pcc_cap_o = pcc_cap_q;
			assign pcc_exc_cap = ibex_cheriot_pkg_cheriot_pcc_to_mepc(pcc_cap_q, exception_pc, csr_mepcc_clrtag_i);
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					pcc_cap_q <= ibex_cheriot_pkg_ROOT_DECODED_CAP_TX;
				else if (cheriot_enable_i == ibex_pkg_IbexMuBiOn)
					pcc_cap_q <= pcc_cap_d;
			reg [111:0] tf_cap;
			reg [34:0] tr_cap;
			reg [31:0] tr_addr;
			always @(*) begin
				if (_sv2v_0)
					;
				if (csr_save_cause_i) begin
					tr_cap = mtvec_cap;
					tr_addr = mtvec_q;
				end
				else if (csr_restore_mret_i) begin
					tr_cap = mepc_cap;
					tr_addr = mepc_q;
				end
				else if (csr_restore_dret_i & debug_mode_i) begin
					tr_cap = depc_cap;
					tr_addr = depc_q;
				end
				else begin
					tr_cap = ibex_cheriot_pkg_NULL_CAP;
					tr_addr = 32'h00000000;
				end
				tf_cap = ibex_cheriot_pkg_cheriot_decode_cap(tr_cap, tr_addr);
				if ((csr_save_cause_i | csr_restore_mret_i) | (csr_restore_dret_i & debug_mode_i))
					pcc_cap_d = tf_cap;
				else if (cheriot_branch_req_i)
					pcc_cap_d = pcc_cap_i;
				else
					pcc_cap_d = pcc_cap_q;
			end
			assign mtvec_en_cheriot = (cheriot_csr_op_en_i && (cheriot_csr_addr_i == ibex_cheriot_pkg_CHERIOT_SCR_MTCC)) && (cheriot_csr_op_i == 5'd1);
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					mtvec_cap <= ibex_cheriot_pkg_ROOT_CAP_TX;
				else if (mtvec_en_cheriot)
					mtvec_cap <= cheriot_csr_wcap_i;
			assign mepc_en_cheriot = (cheriot_csr_op_en_i && (cheriot_csr_addr_i == ibex_cheriot_pkg_CHERIOT_SCR_MEPCC)) && (cheriot_csr_op_i == 5'd1);
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					mstack_epc_cap_q <= ibex_cheriot_pkg_NULL_CAP;
				else if (mstack_en)
					mstack_epc_cap_q <= mepc_cap;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					mepc_cap <= ibex_cheriot_pkg_ROOT_CAP_TX;
				else if ((((cheriot_enable_i == ibex_pkg_IbexMuBiOn) && csr_save_cause_i) && ~debug_csr_save_i) && ~debug_mode_i)
					mepc_cap <= pcc_exc_cap;
				else if (((cheriot_enable_i == ibex_pkg_IbexMuBiOn) && csr_restore_mret_i) && nmi_mode_i)
					mepc_cap <= mstack_epc_cap_q;
				else if (mepc_en_cheriot)
					mepc_cap <= cheriot_csr_wcap_i;
			assign mtdc_en_cheriot = (cheriot_csr_op_en_i && (cheriot_csr_addr_i == ibex_cheriot_pkg_CHERIOT_SCR_MTDC)) && (cheriot_csr_op_i == 5'd1);
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					mtdc_cap <= ibex_cheriot_pkg_ROOT_CAP_TM;
					mtdc_data <= 32'h00000000;
				end
				else if (mtdc_en_cheriot) begin
					mtdc_cap <= cheriot_csr_wcap_i;
					mtdc_data <= cheriot_csr_wdata_i;
				end
			assign mscratchc_en_cheriot = (cheriot_csr_op_en_i && (cheriot_csr_addr_i == ibex_cheriot_pkg_CHERIOT_SCR_MSCRATCHC)) && (cheriot_csr_op_i == 5'd1);
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					mscratchc_cap <= ibex_cheriot_pkg_ROOT_CAP_TS;
					mscratchc_data <= 32'h00000000;
				end
				else if (mscratchc_en_cheriot) begin
					mscratchc_cap <= cheriot_csr_wcap_i;
					mscratchc_data <= cheriot_csr_wdata_i;
				end
			assign depc_en_cheriot = ((debug_mode_i & cheriot_csr_op_en_i) && (cheriot_csr_addr_i == ibex_cheriot_pkg_CHERIOT_SCR_DEPCC)) && (cheriot_csr_op_i == 5'd1);
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					depc_cap <= ibex_cheriot_pkg_NULL_CAP;
				else if ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) && (csr_save_cause_i & debug_csr_save_i))
					depc_cap <= pcc_exc_cap;
				else if (depc_en_cheriot)
					depc_cap <= cheriot_csr_wcap_i;
			assign dscratch0_en_cheriot = ((debug_mode_i & cheriot_csr_op_en_i) && (cheriot_csr_addr_i == ibex_cheriot_pkg_CHERIOT_SCR_DSCRATCHC0)) && (cheriot_csr_op_i == 5'd1);
			assign dscratch1_en_cheriot = ((debug_mode_i & cheriot_csr_op_en_i) && (cheriot_csr_addr_i == ibex_cheriot_pkg_CHERIOT_SCR_DSCRATCHC1)) && (cheriot_csr_op_i == 5'd1);
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					dscratch0_cap <= ibex_cheriot_pkg_NULL_CAP;
					dscratch1_cap <= ibex_cheriot_pkg_NULL_CAP;
				end
				else if (dscratch0_en_cheriot)
					dscratch0_cap <= cheriot_csr_wcap_i;
				else if (dscratch1_en_cheriot)
					dscratch1_cap <= cheriot_csr_wcap_i;
			reg cheriot_fatal_err_q;
			assign cheriot_fatal_err_o = cheriot_fatal_err_q;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					cheriot_fatal_err_q <= 1'b0;
				else if (((cheriot_enable_i == ibex_pkg_IbexMuBiOn) && csr_save_cause_i) && ~mtvec_cap[32])
					cheriot_fatal_err_q <= 1'b1;
		end
		else begin : gen_no_scr
			wire [32:1] sv2v_tmp_4680A;
			assign sv2v_tmp_4680A = 32'h00000000;
			always @(*) cheriot_csr_rdata_o = sv2v_tmp_4680A;
			wire [35:1] sv2v_tmp_0D477;
			assign sv2v_tmp_0D477 = ibex_cheriot_pkg_NULL_CAP;
			always @(*) cheriot_csr_rcap_o = sv2v_tmp_0D477;
			assign pcc_cap_o = ibex_cheriot_pkg_NULL_DECODED_CAP;
			wire [112:1] sv2v_tmp_20C5C;
			assign sv2v_tmp_20C5C = ibex_cheriot_pkg_NULL_DECODED_CAP;
			always @(*) pcc_cap_q = sv2v_tmp_20C5C;
			wire [112:1] sv2v_tmp_68429;
			assign sv2v_tmp_68429 = ibex_cheriot_pkg_NULL_DECODED_CAP;
			always @(*) pcc_cap_d = sv2v_tmp_68429;
			wire [35:1] sv2v_tmp_7F107;
			assign sv2v_tmp_7F107 = ibex_cheriot_pkg_NULL_CAP;
			always @(*) mepc_cap = sv2v_tmp_7F107;
			wire [35:1] sv2v_tmp_71F64;
			assign sv2v_tmp_71F64 = ibex_cheriot_pkg_NULL_CAP;
			always @(*) mtvec_cap = sv2v_tmp_71F64;
			wire [35:1] sv2v_tmp_CA7BE;
			assign sv2v_tmp_CA7BE = ibex_cheriot_pkg_NULL_CAP;
			always @(*) depc_cap = sv2v_tmp_CA7BE;
			wire [35:1] sv2v_tmp_44A49;
			assign sv2v_tmp_44A49 = ibex_cheriot_pkg_NULL_CAP;
			always @(*) dscratch0_cap = sv2v_tmp_44A49;
			wire [35:1] sv2v_tmp_E3208;
			assign sv2v_tmp_E3208 = ibex_cheriot_pkg_NULL_CAP;
			always @(*) dscratch1_cap = sv2v_tmp_E3208;
			assign mtvec_en_cheriot = 1'b0;
			assign mepc_en_cheriot = 1'b0;
			assign depc_en_cheriot = 1'b0;
			assign dscratch0_en_cheriot = 1'b0;
			assign dscratch1_en_cheriot = 1'b0;
			assign cheriot_fatal_err_o = 1'b0;
			wire unused_cheriot_scr_sigs;
			assign unused_cheriot_scr_sigs = ((((((((((((^cheriot_csr_addr_i | ^cheriot_csr_op_i) | cheriot_csr_op_en_i) | ^cheriot_csr_wcap_i) | csr_mepcc_clrtag_i) | cheriot_branch_req_i) | ^pcc_cap_i) | ^mepc_cap) | ^mtvec_cap) | ^depc_cap) | ^dscratch0_cap) | ^dscratch1_cap) | ^pcc_cap_d) | ^pcc_cap_q;
		end
	endgenerate
	wire unused_cheriot_csr_inputs;
	assign unused_cheriot_csr_inputs = ^{cheriot_csr_access_i, cheriot_branch_target_i};
	initial _sv2v_0 = 0;
endmodule
module ibex_csr (
	clk_i,
	rst_ni,
	wr_data_i,
	wr_en_i,
	rd_data_o,
	rd_error_o
);
	parameter [31:0] Width = 32;
	parameter [0:0] ShadowCopy = 1'b0;
	parameter [Width - 1:0] ResetValue = 1'sb0;
	input wire clk_i;
	input wire rst_ni;
	input wire [Width - 1:0] wr_data_i;
	input wire wr_en_i;
	output wire [Width - 1:0] rd_data_o;
	output wire rd_error_o;
	reg [Width - 1:0] rdata_q;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			rdata_q <= ResetValue;
		else if (wr_en_i)
			rdata_q <= wr_data_i;
	assign rd_data_o = rdata_q;
	generate
		if (ShadowCopy) begin : gen_shadow
			reg [Width - 1:0] shadow_q;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					shadow_q <= ~ResetValue;
				else if (wr_en_i)
					shadow_q <= ~wr_data_i;
			assign rd_error_o = rdata_q != ~shadow_q;
		end
		else begin : gen_no_shadow
			assign rd_error_o = 1'b0;
		end
	endgenerate
endmodule
module ibex_counter (
	clk_i,
	rst_ni,
	counter_inc_i,
	counterh_we_i,
	counter_we_i,
	counter_val_i,
	counter_val_o,
	counter_val_upd_o
);
	reg _sv2v_0;
	parameter signed [31:0] CounterWidth = 32;
	parameter [0:0] ProvideValUpd = 0;
	input wire clk_i;
	input wire rst_ni;
	input wire counter_inc_i;
	input wire counterh_we_i;
	input wire counter_we_i;
	input wire [31:0] counter_val_i;
	output wire [63:0] counter_val_o;
	output wire [63:0] counter_val_upd_o;
	wire [63:0] counter;
	wire [CounterWidth - 1:0] counter_upd;
	reg [63:0] counter_load;
	reg we;
	reg [CounterWidth - 1:0] counter_d;
	assign counter_upd = counter[CounterWidth - 1:0] + {{CounterWidth - 1 {1'b0}}, 1'b1};
	always @(*) begin
		if (_sv2v_0)
			;
		we = counter_we_i | counterh_we_i;
		counter_load[63:32] = counter[63:32];
		counter_load[31:0] = counter_val_i;
		if (counterh_we_i) begin
			counter_load[63:32] = counter_val_i;
			counter_load[31:0] = counter[31:0];
		end
		if (we)
			counter_d = counter_load[CounterWidth - 1:0];
		else if (counter_inc_i)
			counter_d = counter_upd[CounterWidth - 1:0];
		else
			counter_d = counter[CounterWidth - 1:0];
	end
	localparam signed [31:0] UseDsp = "no";
	reg [CounterWidth - 1:0] counter_q;
	generate
		if (UseDsp == "yes") begin : g_cnt_dsp
			always @(posedge clk_i)
				if (!rst_ni)
					counter_q <= 1'sb0;
				else
					counter_q <= counter_d;
		end
		else begin : g_cnt_no_dsp
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					counter_q <= 1'sb0;
				else
					counter_q <= counter_d;
		end
		if (CounterWidth < 64) begin : g_counter_narrow
			wire [63:CounterWidth] unused_counter_load;
			assign counter[CounterWidth - 1:0] = counter_q;
			assign counter[63:CounterWidth] = 1'sb0;
			if (ProvideValUpd) begin : g_counter_val_upd_o
				assign counter_val_upd_o[CounterWidth - 1:0] = counter_upd;
			end
			else begin : g_no_counter_val_upd_o
				assign counter_val_upd_o[CounterWidth - 1:0] = 1'sb0;
			end
			assign counter_val_upd_o[63:CounterWidth] = 1'sb0;
			assign unused_counter_load = counter_load[63:CounterWidth];
		end
		else begin : g_counter_full
			assign counter = counter_q;
			if (ProvideValUpd) begin : g_counter_val_upd_o
				assign counter_val_upd_o = counter_upd;
			end
			else begin : g_no_counter_val_upd_o
				assign counter_val_upd_o = 1'sb0;
			end
		end
	endgenerate
	assign counter_val_o = counter;
	initial _sv2v_0 = 0;
endmodule
module ibex_decoder (
	cheriot_enable_i,
	illegal_insn_o,
	ebrk_insn_o,
	mret_insn_o,
	dret_insn_o,
	ecall_insn_o,
	wfi_insn_o,
	jump_set_o,
	branch_taken_i,
	icache_inval_o,
	instr_first_cycle_i,
	instr_rdata_i,
	instr_rdata_alu_i,
	illegal_c_insn_i,
	imm_a_mux_sel_o,
	imm_b_mux_sel_o,
	bt_a_mux_sel_o,
	bt_b_mux_sel_o,
	imm_i_type_o,
	imm_s_type_o,
	imm_b_type_o,
	imm_u_type_o,
	imm_j_type_o,
	zimm_rs1_type_o,
	rf_wdata_sel_o,
	rf_we_o,
	rf_we_or_load_o,
	rf_raddr_a_o,
	rf_raddr_b_o,
	rf_waddr_o,
	rf_ren_a_o,
	rf_ren_b_o,
	alu_operator_o,
	alu_op_a_mux_sel_o,
	alu_op_b_mux_sel_o,
	mult_en_o,
	div_en_o,
	mult_sel_o,
	div_sel_o,
	multdiv_operator_o,
	multdiv_signed_mode_o,
	csr_access_o,
	csr_op_o,
	csr_addr_o,
	csr_cheriot_always_ok_o,
	data_req_o,
	cheriot_data_req_o,
	data_we_o,
	data_type_o,
	data_sign_extension_o,
	jump_in_dec_o,
	branch_in_dec_o,
	instr_is_cheriot_o,
	instr_is_legal_cheriot_o,
	cheriot_imm12_o,
	cheriot_imm20_o,
	cheriot_imm21_o,
	cheriot_operator_o,
	cheriot_cs2_dec_o,
	cheriot_cap_field_sel_o,
	cheriot_adder_a_sel_o,
	cheriot_adder_b_sel_o,
	cheriot_setaddr_sel_o,
	cheriot_setbounds_sel_o
);
	reg _sv2v_0;
	parameter [0:0] RV32E = 0;
	parameter integer RV32M = 32'sd2;
	parameter integer RV32B = 32'sd0;
	parameter [0:0] BranchTargetALU = 0;
	parameter integer BaseIsa = 32'sd1;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	output wire illegal_insn_o;
	output reg ebrk_insn_o;
	output reg mret_insn_o;
	output reg dret_insn_o;
	output reg ecall_insn_o;
	output reg wfi_insn_o;
	output reg jump_set_o;
	input wire branch_taken_i;
	output reg icache_inval_o;
	input wire instr_first_cycle_i;
	input wire [31:0] instr_rdata_i;
	input wire [31:0] instr_rdata_alu_i;
	input wire illegal_c_insn_i;
	output reg imm_a_mux_sel_o;
	output reg [2:0] imm_b_mux_sel_o;
	output reg [1:0] bt_a_mux_sel_o;
	output reg [2:0] bt_b_mux_sel_o;
	output wire [31:0] imm_i_type_o;
	output wire [31:0] imm_s_type_o;
	output wire [31:0] imm_b_type_o;
	output wire [31:0] imm_u_type_o;
	output wire [31:0] imm_j_type_o;
	output wire [31:0] zimm_rs1_type_o;
	output reg rf_wdata_sel_o;
	output wire rf_we_o;
	output wire rf_we_or_load_o;
	output wire [4:0] rf_raddr_a_o;
	output wire [4:0] rf_raddr_b_o;
	output wire [4:0] rf_waddr_o;
	output reg rf_ren_a_o;
	output reg rf_ren_b_o;
	output reg [6:0] alu_operator_o;
	output reg [1:0] alu_op_a_mux_sel_o;
	output reg alu_op_b_mux_sel_o;
	output wire mult_en_o;
	output wire div_en_o;
	output reg mult_sel_o;
	output reg div_sel_o;
	output reg [1:0] multdiv_operator_o;
	output reg [1:0] multdiv_signed_mode_o;
	output reg csr_access_o;
	output reg [1:0] csr_op_o;
	output wire [11:0] csr_addr_o;
	output reg csr_cheriot_always_ok_o;
	output reg data_req_o;
	output reg cheriot_data_req_o;
	output reg data_we_o;
	output reg [1:0] data_type_o;
	output reg data_sign_extension_o;
	output reg jump_in_dec_o;
	output reg branch_in_dec_o;
	output reg instr_is_cheriot_o;
	output wire instr_is_legal_cheriot_o;
	output wire [11:0] cheriot_imm12_o;
	output wire [19:0] cheriot_imm20_o;
	output wire [20:0] cheriot_imm21_o;
	output reg [25:0] cheriot_operator_o;
	output wire [4:0] cheriot_cs2_dec_o;
	output reg [2:0] cheriot_cap_field_sel_o;
	output reg [2:0] cheriot_adder_a_sel_o;
	output reg [1:0] cheriot_adder_b_sel_o;
	output reg [2:0] cheriot_setaddr_sel_o;
	output reg [2:0] cheriot_setbounds_sel_o;
	localparam [0:0] CheriLimit16Regs = BaseIsa == 32'sd1;
	reg illegal_insn;
	wire illegal_reg_16;
	reg csr_illegal;
	reg rf_we;
	wire [31:0] instr;
	wire [31:0] instr_alu;
	wire [9:0] unused_instr_alu;
	wire [4:0] instr_rs1;
	wire [4:0] instr_rs2;
	wire [4:0] instr_rd;
	reg [1:0] csr_op;
	reg [6:0] opcode;
	reg [6:0] opcode_alu;
	wire instr_is_legal_cheriot;
	assign instr = instr_rdata_i;
	assign instr_alu = instr_rdata_alu_i;
	assign imm_i_type_o = {{20 {instr[31]}}, instr[31:20]};
	assign imm_s_type_o = {{20 {instr[31]}}, instr[31:25], instr[11:7]};
	assign imm_b_type_o = {{19 {instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
	assign imm_u_type_o = {instr[31:12], 12'b000000000000};
	assign imm_j_type_o = {{12 {instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
	assign csr_addr_o = instr[31:20];
	assign zimm_rs1_type_o = {27'b000000000000000000000000000, instr_rs1};
	assign instr_rs1 = instr[19:15];
	assign instr_rs2 = instr[24:20];
	wire [4:0] raddr_a;
	wire [4:0] raddr_b;
	assign raddr_a = (cheriot_operator_o[22] ? 5'h03 : instr_rs1);
	assign raddr_b = instr_rs2;
	assign instr_rd = instr[11:7];
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	generate
		if (CheriLimit16Regs) begin : gen_16_regs
			assign rf_raddr_a_o = (cheriot_enable_i == ibex_pkg_IbexMuBiOn ? {1'b0, raddr_a[3:0]} : raddr_a);
			assign rf_raddr_b_o = (cheriot_enable_i == ibex_pkg_IbexMuBiOn ? {1'b0, raddr_b[3:0]} : raddr_b);
			assign rf_waddr_o = (cheriot_enable_i == ibex_pkg_IbexMuBiOn ? {1'b0, instr_rd[3:0]} : instr_rd);
		end
		else begin : gen_regs
			assign rf_raddr_a_o = raddr_a;
			assign rf_raddr_b_o = raddr_b;
			assign rf_waddr_o = instr_rd;
		end
	endgenerate
	wire rf_we_or_load;
	assign rf_we_or_load = rf_we | (opcode == 7'h03);
	assign rf_we_or_load_o = rf_we_or_load;
	generate
		if (RV32E || CheriLimit16Regs) begin : gen_16reg_check_active
			assign illegal_reg_16 = (RV32E || (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) && (((raddr_a[4] && rf_ren_a_o) || (raddr_b[4] && rf_ren_b_o)) || (instr_rd[4] && rf_we_or_load));
		end
		else begin : gen_16reg_check_inactive
			assign illegal_reg_16 = 1'b0;
		end
	endgenerate
	always @(*) begin : csr_operand_check
		if (_sv2v_0)
			;
		csr_op_o = csr_op;
		if (((csr_op == 2'd2) || (csr_op == 2'd3)) && (instr_rs1 == {5 {1'sb0}}))
			csr_op_o = 2'd0;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		jump_in_dec_o = 1'b0;
		jump_set_o = 1'b0;
		branch_in_dec_o = 1'b0;
		icache_inval_o = 1'b0;
		multdiv_operator_o = 2'd0;
		multdiv_signed_mode_o = 2'b00;
		rf_wdata_sel_o = 1'd0;
		rf_we = 1'b0;
		rf_ren_a_o = 1'b0;
		rf_ren_b_o = 1'b0;
		csr_access_o = 1'b0;
		csr_illegal = 1'b0;
		csr_op = 2'd0;
		csr_cheriot_always_ok_o = 1'b0;
		data_we_o = 1'b0;
		data_type_o = 2'b00;
		data_sign_extension_o = 1'b0;
		data_req_o = 1'b0;
		cheriot_data_req_o = 1'b0;
		illegal_insn = 1'b0;
		ebrk_insn_o = 1'b0;
		mret_insn_o = 1'b0;
		dret_insn_o = 1'b0;
		ecall_insn_o = 1'b0;
		wfi_insn_o = 1'b0;
		cheriot_operator_o = 1'sb0;
		instr_is_cheriot_o = 1'b0;
		cheriot_cap_field_sel_o = 3'h0;
		cheriot_adder_a_sel_o = 3'h0;
		cheriot_adder_b_sel_o = 2'h0;
		cheriot_setaddr_sel_o = 3'h0;
		cheriot_setbounds_sel_o = 3'h0;
		opcode = instr[6:0];
		(* full_case, parallel_case *)
		case (opcode)
			7'h6f:
				if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & ~illegal_c_insn_i) begin
					cheriot_operator_o[20] = 1'b1;
					instr_is_cheriot_o = 1'b1;
					illegal_insn = 1'b0;
					rf_we = 1'b1;
					cheriot_adder_a_sel_o = 3'h2;
					cheriot_adder_b_sel_o = 2'h2;
					cheriot_setaddr_sel_o = 3'h1;
				end
				else begin
					jump_in_dec_o = 1'b1;
					if (instr_first_cycle_i) begin
						rf_we = BranchTargetALU;
						jump_set_o = 1'b1;
					end
					else
						rf_we = 1'b1;
				end
			7'h67:
				if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & ~illegal_c_insn_i) begin
					if (instr[14:12] == 3'b000)
						cheriot_operator_o[19] = 1'b1;
					instr_is_cheriot_o = 1'b1;
					rf_ren_a_o = 1'b1;
					rf_we = 1'b1;
					cheriot_adder_a_sel_o = 3'h1;
					cheriot_adder_b_sel_o = 2'h1;
					cheriot_setaddr_sel_o = 3'h1;
					if (instr[14:12] != 3'b000)
						illegal_insn = 1'b1;
				end
				else begin
					jump_in_dec_o = 1'b1;
					if (instr_first_cycle_i) begin
						rf_we = BranchTargetALU;
						jump_set_o = 1'b1;
					end
					else
						rf_we = 1'b1;
					if (instr[14:12] != 3'b000)
						illegal_insn = 1'b1;
					rf_ren_a_o = 1'b1;
				end
			7'h63: begin
				branch_in_dec_o = 1'b1;
				(* full_case, parallel_case *)
				case (instr[14:12])
					3'b000, 3'b001, 3'b100, 3'b101, 3'b110, 3'b111: illegal_insn = 1'b0;
					default: illegal_insn = 1'b1;
				endcase
				rf_ren_a_o = 1'b1;
				rf_ren_b_o = 1'b1;
			end
			7'h23: begin
				rf_ren_a_o = 1'b1;
				rf_ren_b_o = 1'b1;
				data_req_o = 1'b1;
				data_we_o = 1'b1;
				if (instr[14])
					illegal_insn = 1'b1;
				else if (instr[13:12] == 2'b11) begin
					if ((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) begin
						cheriot_operator_o[17] = ~illegal_c_insn_i;
						instr_is_cheriot_o = ~illegal_c_insn_i;
						cheriot_data_req_o = ~illegal_c_insn_i;
						data_req_o = 1'b0;
						illegal_insn = 1'b0;
					end
					else begin
						cheriot_data_req_o = 1'b0;
						illegal_insn = 1'b1;
					end
				end
				(* full_case, parallel_case *)
				case (instr[13:12])
					2'b00: data_type_o = 2'b10;
					2'b01: data_type_o = 2'b01;
					2'b10: data_type_o = 2'b00;
					default: data_type_o = 2'b00;
				endcase
			end
			7'h03: begin
				rf_ren_a_o = 1'b1;
				data_req_o = 1'b1;
				data_type_o = 2'b00;
				data_sign_extension_o = ~instr[14];
				(* full_case, parallel_case *)
				case (instr[13:12])
					2'b00: data_type_o = 2'b10;
					2'b01: data_type_o = 2'b01;
					2'b10: begin
						data_type_o = 2'b00;
						if (instr[14])
							illegal_insn = 1'b1;
					end
					2'b11:
						if ((((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) && ~instr[14]) && ~illegal_c_insn_i) begin
							cheriot_operator_o[15] = 1'b1;
							instr_is_cheriot_o = 1'b1;
							cheriot_data_req_o = 1'b1;
							data_req_o = 1'b0;
							illegal_insn = 1'b0;
						end
						else begin
							cheriot_data_req_o = 1'b0;
							illegal_insn = 1'b1;
						end
					default: illegal_insn = 1'b1;
				endcase
			end
			7'h37: rf_we = 1'b1;
			7'h17:
				if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & ~illegal_c_insn_i) begin
					cheriot_operator_o[21] = 1'b1;
					instr_is_cheriot_o = 1'b1;
					illegal_insn = 1'b0;
					rf_we = 1'b1;
					cheriot_adder_a_sel_o = 3'h3;
					cheriot_adder_b_sel_o = 2'h2;
					cheriot_setaddr_sel_o = 3'h2;
				end
				else
					rf_we = 1'b1;
			7'h13: begin
				rf_ren_a_o = 1'b1;
				rf_we = 1'b1;
				(* full_case, parallel_case *)
				case (instr[14:12])
					3'b000, 3'b010, 3'b011, 3'b100, 3'b110, 3'b111: illegal_insn = 1'b0;
					3'b001:
						(* full_case, parallel_case *)
						case (instr[31:27])
							5'b00000: illegal_insn = (instr[26:25] == 2'b00 ? 1'b0 : 1'b1);
							5'b01001, 5'b00101, 5'b01101: illegal_insn = (RV32B != 32'sd0 ? instr[26:25] != 2'b00 : 1'b1);
							5'b00001:
								if (instr[26:20] == 7'b0001111)
									illegal_insn = (RV32B == 32'sd2 ? 1'b0 : 1'b1);
								else
									illegal_insn = 1'b1;
							5'b01100:
								(* full_case, parallel_case *)
								case (instr[26:20])
									7'b0000000, 7'b0000001, 7'b0000010, 7'b0000100, 7'b0000101: illegal_insn = (RV32B != 32'sd0 ? 1'b0 : 1'b1);
									default: illegal_insn = 1'b1;
								endcase
							default: illegal_insn = 1'b1;
						endcase
					3'b101:
						if (instr[26])
							illegal_insn = 1'b1;
						else
							(* full_case, parallel_case *)
							case (instr[31:27])
								5'b00000, 5'b01000: illegal_insn = (instr[26:25] == 2'b00 ? 1'b0 : 1'b1);
								5'b01100, 5'b01001: illegal_insn = (RV32B != 32'sd0 ? instr[26:25] != 2'b00 : 1'b1);
								5'b01101:
									if (instr[25:20] == 6'b011000)
										illegal_insn = (RV32B != 32'sd0 ? 1'b0 : 1'b1);
									else if (instr[25:20] == 6'b000111)
										illegal_insn = (RV32B == 32'sd2 ? 1'b0 : 1'b1);
									else
										illegal_insn = 1'b1;
								5'b00101: illegal_insn = ((instr[25:20] == 6'b000111) && (RV32B != 32'sd0) ? 1'b0 : 1'b1);
								5'b00001: illegal_insn = ((instr[26:20] == 7'b0001111) && (RV32B == 32'sd2) ? 1'b0 : 1'b1);
								default: illegal_insn = 1'b1;
							endcase
					default: illegal_insn = 1'b1;
				endcase
			end
			7'h33: begin
				rf_ren_a_o = 1'b1;
				rf_ren_b_o = 1'b1;
				rf_we = 1'b1;
				(* full_case, parallel_case *)
				case ({instr[31:25], instr[14:12]})
					10'b0000000000, 10'b0100000000, 10'b0000000010, 10'b0000000011, 10'b0000000100, 10'b0000000110, 10'b0000000111, 10'b0000000001, 10'b0000000101, 10'b0100000101: illegal_insn = 1'b0;
					10'b0010000010, 10'b0010000100, 10'b0010000110, 10'b0100000111, 10'b0100000110, 10'b0100000100, 10'b0110000001, 10'b0110000101, 10'b0000101100, 10'b0000101110, 10'b0000101101, 10'b0000101111, 10'b0100100001, 10'b0010100001, 10'b0110100001, 10'b0100100101: illegal_insn = (RV32B != 32'sd0 ? 1'b0 : 1'b1);
					10'b0000100100:
						if (instr[24:20] == 5'b00000)
							illegal_insn = (RV32B != 32'sd0 ? 1'b0 : 1'b1);
						else
							illegal_insn = (RV32B == 32'sd2 ? 1'b0 : 1'b1);
					10'b0000100111: illegal_insn = (RV32B == 32'sd2 ? 1'b0 : 1'b1);
					10'b0010100010, 10'b0010100100, 10'b0000101001, 10'b0000101010, 10'b0000101011: illegal_insn = (RV32B == 32'sd2 ? 1'b0 : 1'b1);
					10'b0000001000: begin
						multdiv_operator_o = 2'd0;
						multdiv_signed_mode_o = 2'b00;
						illegal_insn = (RV32M == 32'sd0 ? 1'b1 : 1'b0);
					end
					10'b0000001001: begin
						multdiv_operator_o = 2'd1;
						multdiv_signed_mode_o = 2'b11;
						illegal_insn = (RV32M == 32'sd0 ? 1'b1 : 1'b0);
					end
					10'b0000001010: begin
						multdiv_operator_o = 2'd1;
						multdiv_signed_mode_o = 2'b01;
						illegal_insn = (RV32M == 32'sd0 ? 1'b1 : 1'b0);
					end
					10'b0000001011: begin
						multdiv_operator_o = 2'd1;
						multdiv_signed_mode_o = 2'b00;
						illegal_insn = (RV32M == 32'sd0 ? 1'b1 : 1'b0);
					end
					10'b0000001100: begin
						multdiv_operator_o = 2'd2;
						multdiv_signed_mode_o = 2'b11;
						illegal_insn = (RV32M == 32'sd0 ? 1'b1 : 1'b0);
					end
					10'b0000001101: begin
						multdiv_operator_o = 2'd2;
						multdiv_signed_mode_o = 2'b00;
						illegal_insn = (RV32M == 32'sd0 ? 1'b1 : 1'b0);
					end
					10'b0000001110: begin
						multdiv_operator_o = 2'd3;
						multdiv_signed_mode_o = 2'b11;
						illegal_insn = (RV32M == 32'sd0 ? 1'b1 : 1'b0);
					end
					10'b0000001111: begin
						multdiv_operator_o = 2'd3;
						multdiv_signed_mode_o = 2'b00;
						illegal_insn = (RV32M == 32'sd0 ? 1'b1 : 1'b0);
					end
					default: illegal_insn = 1'b1;
				endcase
			end
			7'h0f:
				(* full_case, parallel_case *)
				case (instr[14:12])
					3'b000: rf_we = 1'b0;
					3'b001: begin
						jump_in_dec_o = 1'b1;
						rf_we = 1'b0;
						if (instr_first_cycle_i) begin
							jump_set_o = 1'b1;
							icache_inval_o = 1'b1;
						end
					end
					default: illegal_insn = 1'b1;
				endcase
			7'h73:
				if (instr[14:12] == 3'b000) begin
					(* full_case, parallel_case *)
					case (instr[31:20])
						12'h000: ecall_insn_o = 1'b1;
						12'h001: ebrk_insn_o = 1'b1;
						12'h302: mret_insn_o = 1'b1;
						12'h7b2: dret_insn_o = 1'b1;
						12'h105: wfi_insn_o = 1'b1;
						default: illegal_insn = 1'b1;
					endcase
					if ((instr_rs1 != 5'b00000) || (instr_rd != 5'b00000))
						illegal_insn = 1'b1;
				end
				else begin
					csr_access_o = 1'b1;
					rf_wdata_sel_o = 1'd1;
					rf_we = 1'b1;
					if (~instr[14])
						rf_ren_a_o = 1'b1;
					(* full_case, parallel_case *)
					case (instr[13:12])
						2'b01: csr_op = 2'd1;
						2'b10: csr_op = 2'd2;
						2'b11: csr_op = 2'd3;
						default: csr_illegal = 1'b1;
					endcase
					csr_cheriot_always_ok_o = ((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & ((instr[31:28] == 4'hc) && ((instr[27] == 1'b0) || (instr[26:25] == 2'b00)));
					illegal_insn = csr_illegal;
				end
			7'h5b:
				if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & ~illegal_c_insn_i) begin
					instr_is_cheriot_o = 1'b1;
					rf_ren_a_o = 1'b1;
					rf_we = 1'b1;
					if (instr[14:12] == 3'b000) begin
						if (instr[31:25] == 7'h7f)
							(* full_case, parallel_case *)
							case (instr[24:20])
								5'h00: begin
									cheriot_operator_o[0] = 1'b1;
									cheriot_cap_field_sel_o = 3'h0;
								end
								5'h01: begin
									cheriot_operator_o[0] = 1'b1;
									cheriot_cap_field_sel_o = 3'h1;
								end
								5'h02: begin
									cheriot_operator_o[0] = 1'b1;
									cheriot_cap_field_sel_o = 3'h2;
								end
								5'h03: begin
									cheriot_operator_o[0] = 1'b1;
									cheriot_cap_field_sel_o = 3'h3;
								end
								5'h04: begin
									cheriot_operator_o[0] = 1'b1;
									cheriot_cap_field_sel_o = 3'h4;
								end
								5'h08: begin
									cheriot_operator_o[23] = 1'b1;
									cheriot_setbounds_sel_o = 3'h5;
								end
								5'h09: begin
									cheriot_operator_o[24] = 1'b1;
									cheriot_setbounds_sel_o = 3'h6;
								end
								5'h0a: cheriot_operator_o[12] = 1'b1;
								5'h0b: cheriot_operator_o[14] = 1'b1;
								5'h0f: begin
									cheriot_operator_o[0] = 1'b1;
									cheriot_cap_field_sel_o = 3'h5;
								end
								5'h17: begin
									cheriot_operator_o[0] = 1'b1;
									cheriot_cap_field_sel_o = 3'h6;
								end
								5'h18: begin
									cheriot_operator_o[0] = 1'b1;
									cheriot_cap_field_sel_o = 3'h7;
								end
								default: illegal_insn = 1'b1;
							endcase
						else if (instr[31:25] == 7'h01) begin
							cheriot_operator_o[18] = 1'b1;
							cheriot_setaddr_sel_o = 3'h4;
						end
						else begin
							rf_ren_b_o = 1'b1;
							(* full_case, parallel_case *)
							case (instr[31:25])
								7'h08: begin
									cheriot_operator_o[7] = 1'b1;
									cheriot_setbounds_sel_o = 3'h1;
								end
								7'h09: begin
									cheriot_operator_o[8] = 1'b1;
									cheriot_setbounds_sel_o = 3'h3;
								end
								7'h0a: begin
									cheriot_operator_o[25] = 1'b1;
									cheriot_setbounds_sel_o = 3'h2;
								end
								7'h0b: cheriot_operator_o[1] = 1'b1;
								7'h0c: cheriot_operator_o[2] = 1'b1;
								7'h0d: cheriot_operator_o[3] = 1'b1;
								7'h10: begin
									cheriot_operator_o[4] = 1'b1;
									cheriot_adder_a_sel_o = 3'h4;
									cheriot_setaddr_sel_o = 3'h3;
								end
								7'h11: begin
									cheriot_operator_o[5] = 1'b1;
									cheriot_adder_a_sel_o = 3'h4;
									cheriot_adder_b_sel_o = 2'h1;
									cheriot_setaddr_sel_o = 3'h3;
								end
								7'h14: cheriot_operator_o[13] = 1'b1;
								7'h16: cheriot_operator_o[16] = 1'b1;
								7'h20: cheriot_operator_o[10] = 1'b1;
								7'h21: cheriot_operator_o[11] = 1'b1;
								default: illegal_insn = 1'b1;
							endcase
						end
					end
					else if (instr[14:12] == 3'b001) begin
						cheriot_operator_o[6] = 1'b1;
						cheriot_adder_a_sel_o = 3'h1;
						cheriot_adder_b_sel_o = 2'h1;
						cheriot_setaddr_sel_o = 3'h3;
					end
					else if (instr[14:12] == 3'b010) begin
						cheriot_operator_o[9] = 1'b1;
						cheriot_setbounds_sel_o = 3'h4;
					end
					else
						illegal_insn = 1'b1;
				end
				else
					illegal_insn = 1'b1;
			7'h7b:
				if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & ~illegal_c_insn_i) begin
					cheriot_operator_o[22] = 1'b1;
					instr_is_cheriot_o = 1'b1;
					rf_ren_a_o = 1'b1;
					rf_we = 1'b1;
					illegal_insn = 1'b0;
					cheriot_adder_a_sel_o = 3'h3;
					cheriot_adder_b_sel_o = 2'h1;
					cheriot_setaddr_sel_o = 3'h3;
				end
				else
					illegal_insn = 1'b1;
			default: illegal_insn = 1'b1;
		endcase
		if (illegal_c_insn_i)
			illegal_insn = 1'b1;
		if (illegal_insn) begin
			rf_we = 1'b0;
			data_req_o = 1'b0;
			data_we_o = 1'b0;
			jump_in_dec_o = 1'b0;
			jump_set_o = 1'b0;
			branch_in_dec_o = 1'b0;
			csr_access_o = 1'b0;
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		alu_operator_o = 7'd41;
		alu_op_a_mux_sel_o = 2'd3;
		alu_op_b_mux_sel_o = 1'd1;
		imm_a_mux_sel_o = 1'd1;
		imm_b_mux_sel_o = 3'd0;
		bt_a_mux_sel_o = 2'd2;
		bt_b_mux_sel_o = 3'd0;
		opcode_alu = instr_alu[6:0];
		mult_sel_o = 1'b0;
		div_sel_o = 1'b0;
		(* full_case, parallel_case *)
		case (opcode_alu)
			7'h6f: begin
				if (BranchTargetALU) begin
					bt_a_mux_sel_o = 2'd2;
					bt_b_mux_sel_o = 3'd4;
				end
				if (instr_first_cycle_i && !BranchTargetALU) begin
					alu_op_a_mux_sel_o = 2'd2;
					alu_op_b_mux_sel_o = 1'd1;
					imm_b_mux_sel_o = 3'd4;
					alu_operator_o = 7'd0;
				end
				else begin
					alu_op_a_mux_sel_o = 2'd2;
					alu_op_b_mux_sel_o = 1'd1;
					imm_b_mux_sel_o = 3'd5;
					alu_operator_o = 7'd0;
				end
			end
			7'h67: begin
				if (BranchTargetALU) begin
					bt_a_mux_sel_o = 2'd0;
					bt_b_mux_sel_o = 3'd0;
				end
				if (instr_first_cycle_i && !BranchTargetALU) begin
					alu_op_a_mux_sel_o = 2'd0;
					alu_op_b_mux_sel_o = 1'd1;
					imm_b_mux_sel_o = 3'd0;
					alu_operator_o = 7'd0;
				end
				else begin
					alu_op_a_mux_sel_o = 2'd2;
					alu_op_b_mux_sel_o = 1'd1;
					imm_b_mux_sel_o = 3'd5;
					alu_operator_o = 7'd0;
				end
			end
			7'h63: begin
				(* full_case, parallel_case *)
				case (instr_alu[14:12])
					3'b000: alu_operator_o = 7'd27;
					3'b001: alu_operator_o = 7'd28;
					3'b100: alu_operator_o = 7'd23;
					3'b101: alu_operator_o = 7'd25;
					3'b110: alu_operator_o = 7'd24;
					3'b111: alu_operator_o = 7'd26;
					default:
						;
				endcase
				if (BranchTargetALU) begin
					bt_a_mux_sel_o = 2'd2;
					bt_b_mux_sel_o = (branch_taken_i ? 3'd2 : 3'd5);
				end
				if (instr_first_cycle_i) begin
					alu_op_a_mux_sel_o = 2'd0;
					alu_op_b_mux_sel_o = 1'd0;
				end
				else if (!BranchTargetALU) begin
					alu_op_a_mux_sel_o = 2'd2;
					alu_op_b_mux_sel_o = 1'd1;
					imm_b_mux_sel_o = (branch_taken_i ? 3'd2 : 3'd5);
					alu_operator_o = 7'd0;
				end
			end
			7'h23: begin
				alu_op_a_mux_sel_o = 2'd0;
				alu_op_b_mux_sel_o = 1'd0;
				alu_operator_o = 7'd0;
				if (!instr_alu[14]) begin
					imm_b_mux_sel_o = 3'd1;
					alu_op_b_mux_sel_o = 1'd1;
				end
			end
			7'h03: begin
				alu_op_a_mux_sel_o = 2'd0;
				alu_operator_o = 7'd0;
				alu_op_b_mux_sel_o = 1'd1;
				imm_b_mux_sel_o = 3'd0;
			end
			7'h37: begin
				alu_op_a_mux_sel_o = 2'd3;
				alu_op_b_mux_sel_o = 1'd1;
				imm_a_mux_sel_o = 1'd1;
				imm_b_mux_sel_o = 3'd3;
				alu_operator_o = 7'd0;
			end
			7'h17: begin
				alu_op_a_mux_sel_o = 2'd2;
				alu_op_b_mux_sel_o = 1'd1;
				imm_b_mux_sel_o = 3'd3;
				alu_operator_o = 7'd0;
			end
			7'h13: begin
				alu_op_a_mux_sel_o = 2'd0;
				alu_op_b_mux_sel_o = 1'd1;
				imm_b_mux_sel_o = 3'd0;
				(* full_case, parallel_case *)
				case (instr_alu[14:12])
					3'b000: alu_operator_o = 7'd0;
					3'b010: alu_operator_o = 7'd40;
					3'b011: alu_operator_o = 7'd41;
					3'b100: alu_operator_o = 7'd2;
					3'b110: alu_operator_o = 7'd3;
					3'b111: alu_operator_o = 7'd4;
					3'b001:
						if (RV32B != 32'sd0)
							(* full_case, parallel_case *)
							case (instr_alu[31:27])
								5'b00000: alu_operator_o = 7'd10;
								5'b01001: alu_operator_o = 7'd43;
								5'b00101: alu_operator_o = 7'd42;
								5'b01101: alu_operator_o = 7'd44;
								5'b00001:
									if (instr_alu[26:20] == 7'b0001111)
										alu_operator_o = 7'd16;
								5'b01100:
									(* full_case, parallel_case *)
									case (instr_alu[26:20])
										7'b0000000: alu_operator_o = 7'd37;
										7'b0000001: alu_operator_o = 7'd38;
										7'b0000010: alu_operator_o = 7'd39;
										7'b0000100: alu_operator_o = 7'd35;
										7'b0000101: alu_operator_o = 7'd36;
										default:
											;
									endcase
								default:
									;
							endcase
						else
							alu_operator_o = 7'd10;
					3'b101:
						if (RV32B != 32'sd0)
							(* full_case, parallel_case *)
							case (instr_alu[31:27])
								5'b00000: alu_operator_o = 7'd9;
								5'b01000: alu_operator_o = 7'd8;
								5'b01001: alu_operator_o = 7'd45;
								5'b01100: alu_operator_o = 7'd11;
								5'b01101:
									if (instr_alu[24:20] == 5'b11000)
										alu_operator_o = 7'd13;
									else if ((instr_alu[24:20] == 5'b00111) && (RV32B == 32'sd2))
										alu_operator_o = 7'd14;
								5'b00101:
									if (instr_alu[24:20] == 5'b00111)
										alu_operator_o = 7'd15;
								5'b00001:
									if (RV32B == 32'sd2) begin
										if (instr_alu[26:20] == 7'b0001111)
											alu_operator_o = 7'd17;
									end
								default:
									;
							endcase
						else if (instr_alu[31:27] == 5'b00000)
							alu_operator_o = 7'd9;
						else if (instr_alu[31:27] == 5'b01000)
							alu_operator_o = 7'd8;
					default:
						;
				endcase
			end
			7'h33: begin
				alu_op_a_mux_sel_o = 2'd0;
				alu_op_b_mux_sel_o = 1'd0;
				(* full_case, parallel_case *)
				case ({instr_alu[31:25], instr_alu[14:12]})
					10'b0000000000: alu_operator_o = 7'd0;
					10'b0100000000: alu_operator_o = 7'd1;
					10'b0000000010: alu_operator_o = 7'd40;
					10'b0000000011: alu_operator_o = 7'd41;
					10'b0000000100: alu_operator_o = 7'd2;
					10'b0000000110: alu_operator_o = 7'd3;
					10'b0000000111: alu_operator_o = 7'd4;
					10'b0000000001: alu_operator_o = 7'd10;
					10'b0000000101: alu_operator_o = 7'd9;
					10'b0100000101: alu_operator_o = 7'd8;
					10'b0110000001:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd12;
					10'b0110000101:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd11;
					10'b0000101100:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd29;
					10'b0000101110:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd31;
					10'b0000101101:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd30;
					10'b0000101111:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd32;
					10'b0000100100:
						if (instr_alu[24:20] == 5'b00000) begin
							if (RV32B != 32'sd0)
								alu_operator_o = 7'd33;
						end
						else if (RV32B == 32'sd2)
							alu_operator_o = 7'd33;
					10'b0000100111:
						if (RV32B == 32'sd2)
							alu_operator_o = 7'd34;
					10'b0100000100:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd5;
					10'b0100000110:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd6;
					10'b0100000111:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd7;
					10'b0010000010:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd20;
					10'b0010000100:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd21;
					10'b0010000110:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd22;
					10'b0100100001:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd43;
					10'b0010100001:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd42;
					10'b0110100001:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd44;
					10'b0100100101:
						if (RV32B != 32'sd0)
							alu_operator_o = 7'd45;
					10'b0010100010:
						if (RV32B == 32'sd2)
							alu_operator_o = 7'd18;
					10'b0010100100:
						if (RV32B == 32'sd2)
							alu_operator_o = 7'd19;
					10'b0000101001:
						if (RV32B == 32'sd2)
							alu_operator_o = 7'd46;
					10'b0000101010:
						if (RV32B == 32'sd2)
							alu_operator_o = 7'd47;
					10'b0000101011:
						if (RV32B == 32'sd2)
							alu_operator_o = 7'd48;
					10'b0000001000: begin
						alu_operator_o = 7'd0;
						mult_sel_o = (RV32M == 32'sd0 ? 1'b0 : 1'b1);
					end
					10'b0000001001: begin
						alu_operator_o = 7'd0;
						mult_sel_o = (RV32M == 32'sd0 ? 1'b0 : 1'b1);
					end
					10'b0000001010: begin
						alu_operator_o = 7'd0;
						mult_sel_o = (RV32M == 32'sd0 ? 1'b0 : 1'b1);
					end
					10'b0000001011: begin
						alu_operator_o = 7'd0;
						mult_sel_o = (RV32M == 32'sd0 ? 1'b0 : 1'b1);
					end
					10'b0000001100: begin
						alu_operator_o = 7'd0;
						div_sel_o = (RV32M == 32'sd0 ? 1'b0 : 1'b1);
					end
					10'b0000001101: begin
						alu_operator_o = 7'd0;
						div_sel_o = (RV32M == 32'sd0 ? 1'b0 : 1'b1);
					end
					10'b0000001110: begin
						alu_operator_o = 7'd0;
						div_sel_o = (RV32M == 32'sd0 ? 1'b0 : 1'b1);
					end
					10'b0000001111: begin
						alu_operator_o = 7'd0;
						div_sel_o = (RV32M == 32'sd0 ? 1'b0 : 1'b1);
					end
					default:
						;
				endcase
			end
			7'h0f:
				(* full_case, parallel_case *)
				case (instr_alu[14:12])
					3'b000: begin
						alu_operator_o = 7'd0;
						alu_op_a_mux_sel_o = 2'd0;
						alu_op_b_mux_sel_o = 1'd1;
					end
					3'b001:
						if (BranchTargetALU) begin
							bt_a_mux_sel_o = 2'd2;
							bt_b_mux_sel_o = 3'd5;
						end
						else begin
							alu_op_a_mux_sel_o = 2'd2;
							alu_op_b_mux_sel_o = 1'd1;
							imm_b_mux_sel_o = 3'd5;
							alu_operator_o = 7'd0;
						end
					default:
						;
				endcase
			7'h73:
				if (instr_alu[14:12] == 3'b000) begin
					alu_op_a_mux_sel_o = 2'd0;
					alu_op_b_mux_sel_o = 1'd1;
				end
				else begin
					imm_a_mux_sel_o = 1'd0;
					if (instr_alu[14])
						alu_op_a_mux_sel_o = 2'd3;
					else
						alu_op_a_mux_sel_o = 2'd0;
				end
			default:
				;
		endcase
	end
	assign mult_en_o = (illegal_insn_o ? 1'b0 : mult_sel_o);
	assign div_en_o = (illegal_insn_o ? 1'b0 : div_sel_o);
	assign illegal_insn_o = illegal_insn | illegal_reg_16;
	assign rf_we_o = rf_we & ~illegal_reg_16;
	assign unused_instr_alu = {instr_alu[19:15], instr_alu[11:7]};
	assign instr_is_legal_cheriot = |cheriot_operator_o;
	assign instr_is_legal_cheriot_o = instr_is_legal_cheriot & ~illegal_reg_16;
	assign cheriot_cs2_dec_o = (cheriot_operator_o[18] ? instr[24:20] : 5'h00);
	assign cheriot_imm12_o = (((cheriot_operator_o[19] | cheriot_operator_o[9]) | cheriot_operator_o[6]) | cheriot_operator_o[15] ? {instr[31:25], instr[24:20]} : (cheriot_operator_o[17] ? {instr[31:25], instr[11:7]} : 12'h000));
	assign cheriot_imm20_o = (cheriot_operator_o[21] | cheriot_operator_o[22] ? instr[31:12] : 20'h00000);
	assign cheriot_imm21_o = (cheriot_operator_o[20] ? {instr[31], instr[19:12], instr[20], instr[30:21], 1'b0} : 21'h000000);
	generate
		if (BaseIsa != 32'sd1) begin : gen_no_cheriot_decoder
			wire unused_cheriot_enable;
			assign unused_cheriot_enable = ^cheriot_enable_i;
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
module ibex_ex_block (
	clk_i,
	rst_ni,
	alu_operator_i,
	alu_operand_a_i,
	alu_operand_b_i,
	bt_a_operand_i,
	bt_b_operand_i,
	multdiv_operator_i,
	mult_en_i,
	div_en_i,
	mult_sel_i,
	div_sel_i,
	multdiv_signed_mode_i,
	multdiv_operand_a_i,
	multdiv_operand_b_i,
	multdiv_ready_id_i,
	data_ind_timing_i,
	imd_val_we_o,
	imd_val_d_o,
	imd_val_q_i,
	alu_adder_result_ex_o,
	result_ex_o,
	branch_target_o,
	branch_decision_o,
	ex_valid_o
);
	parameter integer RV32M = 32'sd2;
	parameter integer RV32B = 32'sd0;
	parameter [0:0] BranchTargetALU = 0;
	input wire clk_i;
	input wire rst_ni;
	input wire [6:0] alu_operator_i;
	input wire [31:0] alu_operand_a_i;
	input wire [31:0] alu_operand_b_i;
	input wire [31:0] bt_a_operand_i;
	input wire [31:0] bt_b_operand_i;
	input wire [1:0] multdiv_operator_i;
	input wire mult_en_i;
	input wire div_en_i;
	input wire mult_sel_i;
	input wire div_sel_i;
	input wire [1:0] multdiv_signed_mode_i;
	input wire [31:0] multdiv_operand_a_i;
	input wire [31:0] multdiv_operand_b_i;
	input wire multdiv_ready_id_i;
	input wire data_ind_timing_i;
	output wire [1:0] imd_val_we_o;
	output wire [67:0] imd_val_d_o;
	input wire [67:0] imd_val_q_i;
	output wire [31:0] alu_adder_result_ex_o;
	output wire [31:0] result_ex_o;
	output wire [31:0] branch_target_o;
	output wire branch_decision_o;
	output wire ex_valid_o;
	wire [31:0] alu_result;
	wire [31:0] multdiv_result;
	wire [32:0] multdiv_alu_operand_b;
	wire [32:0] multdiv_alu_operand_a;
	wire [33:0] alu_adder_result_ext;
	wire alu_cmp_result;
	wire alu_is_equal_result;
	wire multdiv_valid;
	wire multdiv_sel;
	wire [67:0] multdiv_imd_val_d;
	wire [1:0] multdiv_imd_val_we;
	generate
		if (RV32M != 32'sd0) begin : gen_multdiv_m
			assign multdiv_sel = mult_sel_i | div_sel_i;
		end
		else begin : gen_multdiv_no_m
			assign multdiv_sel = 1'b0;
		end
	endgenerate
	assign imd_val_d_o[34+:34] = (multdiv_sel ? multdiv_imd_val_d[34+:34] : 34'd0);
	assign imd_val_d_o[0+:34] = (multdiv_sel ? multdiv_imd_val_d[0+:34] : 34'd0);
	assign imd_val_we_o = (multdiv_sel ? multdiv_imd_val_we : 2'b00);
	assign result_ex_o = (multdiv_sel ? multdiv_result : alu_result);
	assign branch_decision_o = alu_cmp_result;
	generate
		if (BranchTargetALU) begin : g_branch_target_alu
			wire [32:0] bt_alu_result;
			wire unused_bt_carry;
			assign bt_alu_result = bt_a_operand_i + bt_b_operand_i;
			assign unused_bt_carry = bt_alu_result[32];
			assign branch_target_o = bt_alu_result[31:0];
		end
		else begin : g_no_branch_target_alu
			wire [31:0] unused_bt_a_operand;
			wire [31:0] unused_bt_b_operand;
			assign unused_bt_a_operand = bt_a_operand_i;
			assign unused_bt_b_operand = bt_b_operand_i;
			assign branch_target_o = alu_adder_result_ex_o;
		end
	endgenerate
	ibex_alu #(.RV32B(RV32B)) alu_i(
		.operator_i(alu_operator_i),
		.operand_a_i(alu_operand_a_i),
		.operand_b_i(alu_operand_b_i),
		.multdiv_operand_a_i(multdiv_alu_operand_a),
		.multdiv_operand_b_i(multdiv_alu_operand_b),
		.multdiv_sel_i(multdiv_sel),
		.adder_result_o(alu_adder_result_ex_o),
		.adder_result_ext_o(alu_adder_result_ext),
		.result_o(alu_result),
		.comparison_result_o(alu_cmp_result),
		.is_equal_result_o(alu_is_equal_result)
	);
	generate
		if (RV32M == 32'sd1) begin : gen_multdiv_slow
			ibex_multdiv_slow multdiv_i(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.mult_en_i(mult_en_i),
				.div_en_i(div_en_i),
				.mult_sel_i(mult_sel_i),
				.div_sel_i(div_sel_i),
				.operator_i(multdiv_operator_i),
				.signed_mode_i(multdiv_signed_mode_i),
				.op_a_i(multdiv_operand_a_i),
				.op_b_i(multdiv_operand_b_i),
				.alu_adder_ext_i(alu_adder_result_ext),
				.alu_adder_i(alu_adder_result_ex_o),
				.equal_to_zero_i(alu_is_equal_result),
				.data_ind_timing_i(data_ind_timing_i),
				.valid_o(multdiv_valid),
				.alu_operand_a_o(multdiv_alu_operand_a),
				.alu_operand_b_o(multdiv_alu_operand_b),
				.imd_val_q_i(imd_val_q_i),
				.imd_val_d_o(multdiv_imd_val_d),
				.imd_val_we_o(multdiv_imd_val_we),
				.multdiv_ready_id_i(multdiv_ready_id_i),
				.multdiv_result_o(multdiv_result)
			);
		end
		else if ((RV32M == 32'sd2) || (RV32M == 32'sd3)) begin : gen_multdiv_fast
			ibex_multdiv_fast #(.RV32M(RV32M)) multdiv_i(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.mult_en_i(mult_en_i),
				.div_en_i(div_en_i),
				.mult_sel_i(mult_sel_i),
				.div_sel_i(div_sel_i),
				.operator_i(multdiv_operator_i),
				.signed_mode_i(multdiv_signed_mode_i),
				.op_a_i(multdiv_operand_a_i),
				.op_b_i(multdiv_operand_b_i),
				.alu_operand_a_o(multdiv_alu_operand_a),
				.alu_operand_b_o(multdiv_alu_operand_b),
				.alu_adder_ext_i(alu_adder_result_ext),
				.alu_adder_i(alu_adder_result_ex_o),
				.equal_to_zero_i(alu_is_equal_result),
				.data_ind_timing_i(data_ind_timing_i),
				.imd_val_q_i(imd_val_q_i),
				.imd_val_d_o(multdiv_imd_val_d),
				.imd_val_we_o(multdiv_imd_val_we),
				.multdiv_ready_id_i(multdiv_ready_id_i),
				.valid_o(multdiv_valid),
				.multdiv_result_o(multdiv_result)
			);
		end
	endgenerate
	assign ex_valid_o = (multdiv_sel ? multdiv_valid : 1'b1);
endmodule
module ibex_fetch_fifo (
	clk_i,
	rst_ni,
	clear_i,
	busy_o,
	in_valid_i,
	in_addr_i,
	in_rdata_i,
	in_err_i,
	cheriot_force_uc_i,
	out_valid_o,
	out_ready_i,
	out_addr_o,
	out_rdata_o,
	out_err_o,
	out_err_plus2_o
);
	reg _sv2v_0;
	parameter [31:0] NUM_REQS = 2;
	parameter [0:0] ResetAll = 1'b0;
	input wire clk_i;
	input wire rst_ni;
	input wire clear_i;
	output wire [NUM_REQS - 1:0] busy_o;
	input wire in_valid_i;
	input wire [31:0] in_addr_i;
	input wire [31:0] in_rdata_i;
	input wire in_err_i;
	input wire cheriot_force_uc_i;
	output reg out_valid_o;
	input wire out_ready_i;
	output wire [31:0] out_addr_o;
	output reg [31:0] out_rdata_o;
	output reg out_err_o;
	output reg out_err_plus2_o;
	localparam [31:0] DEPTH = NUM_REQS + 1;
	wire [(DEPTH * 32) - 1:0] rdata_d;
	reg [(DEPTH * 32) - 1:0] rdata_q;
	wire [DEPTH - 1:0] err_d;
	reg [DEPTH - 1:0] err_q;
	wire [DEPTH - 1:0] valid_d;
	reg [DEPTH - 1:0] valid_q;
	wire [DEPTH - 1:0] lowest_free_entry;
	wire [DEPTH - 1:0] valid_pushed;
	wire [DEPTH - 1:0] valid_popped;
	wire [DEPTH - 1:0] entry_en;
	wire pop_fifo;
	wire [31:0] rdata;
	wire [31:0] rdata_unaligned;
	wire err;
	wire err_unaligned;
	wire err_plus2;
	wire valid;
	wire valid_unaligned;
	wire aligned_is_compressed;
	wire unaligned_is_compressed;
	wire addr_incr_two;
	wire [31:1] instr_addr_next;
	wire [31:1] instr_addr_d;
	reg [31:1] instr_addr_q;
	wire instr_addr_en;
	wire unused_addr_in;
	assign rdata = (valid_q[0] ? rdata_q[0+:32] : in_rdata_i);
	assign err = (valid_q[0] ? err_q[0] : in_err_i);
	assign valid = valid_q[0] | in_valid_i;
	assign rdata_unaligned = (valid_q[1] ? {rdata_q[47-:16], rdata[31:16]} : {in_rdata_i[15:0], rdata[31:16]});
	assign err_unaligned = (valid_q[1] ? (err_q[1] & ~unaligned_is_compressed) | err_q[0] : (valid_q[0] & err_q[0]) | (in_err_i & (~valid_q[0] | ~unaligned_is_compressed)));
	assign err_plus2 = (valid_q[1] ? err_q[1] & ~err_q[0] : (in_err_i & valid_q[0]) & ~err_q[0]);
	assign valid_unaligned = (valid_q[1] ? 1'b1 : valid_q[0] & in_valid_i);
	assign unaligned_is_compressed = cheriot_force_uc_i | ((rdata[17:16] != 2'b11) & ~err);
	assign aligned_is_compressed = (rdata[1:0] != 2'b11) & ~err;
	always @(*) begin
		if (_sv2v_0)
			;
		if (out_addr_o[1]) begin
			out_rdata_o = rdata_unaligned;
			out_err_o = err_unaligned;
			out_err_plus2_o = err_plus2;
			if (unaligned_is_compressed)
				out_valid_o = valid;
			else
				out_valid_o = valid_unaligned;
		end
		else begin
			out_rdata_o = rdata;
			out_err_o = err;
			out_err_plus2_o = 1'b0;
			out_valid_o = valid;
		end
	end
	assign instr_addr_en = clear_i | (out_ready_i & out_valid_o);
	assign addr_incr_two = (instr_addr_q[1] ? unaligned_is_compressed : aligned_is_compressed);
	assign instr_addr_next = instr_addr_q[31:1] + {29'd0, ~addr_incr_two, addr_incr_two};
	assign instr_addr_d = (clear_i ? in_addr_i[31:1] : instr_addr_next);
	generate
		if (ResetAll) begin : g_instr_addr_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					instr_addr_q <= 1'sb0;
				else if (instr_addr_en)
					instr_addr_q <= instr_addr_d;
		end
		else begin : g_instr_addr_nr
			always @(posedge clk_i)
				if (instr_addr_en)
					instr_addr_q <= instr_addr_d;
		end
	endgenerate
	assign out_addr_o = {instr_addr_q, 1'b0};
	assign unused_addr_in = in_addr_i[0];
	assign busy_o = valid_q[DEPTH - 1:DEPTH - NUM_REQS];
	assign pop_fifo = (out_ready_i & out_valid_o) & (~aligned_is_compressed | out_addr_o[1]);
	genvar _gv_i_27;
	generate
		for (_gv_i_27 = 0; _gv_i_27 < (DEPTH - 1); _gv_i_27 = _gv_i_27 + 1) begin : g_fifo_next
			localparam i = _gv_i_27;
			if (i == 0) begin : g_ent0
				assign lowest_free_entry[i] = ~valid_q[i];
			end
			else begin : g_ent_others
				assign lowest_free_entry[i] = ~valid_q[i] & valid_q[i - 1];
			end
			assign valid_pushed[i] = (in_valid_i & lowest_free_entry[i]) | valid_q[i];
			assign valid_popped[i] = (pop_fifo ? valid_pushed[i + 1] : valid_pushed[i]);
			assign valid_d[i] = valid_popped[i] & ~clear_i;
			assign entry_en[i] = (valid_pushed[i + 1] & pop_fifo) | ((in_valid_i & lowest_free_entry[i]) & ~pop_fifo);
			assign rdata_d[i * 32+:32] = (valid_q[i + 1] ? rdata_q[(i + 1) * 32+:32] : in_rdata_i);
			assign err_d[i] = (valid_q[i + 1] ? err_q[i + 1] : in_err_i);
		end
	endgenerate
	assign lowest_free_entry[DEPTH - 1] = ~valid_q[DEPTH - 1] & valid_q[DEPTH - 2];
	assign valid_pushed[DEPTH - 1] = valid_q[DEPTH - 1] | (in_valid_i & lowest_free_entry[DEPTH - 1]);
	assign valid_popped[DEPTH - 1] = (pop_fifo ? 1'b0 : valid_pushed[DEPTH - 1]);
	assign valid_d[DEPTH - 1] = valid_popped[DEPTH - 1] & ~clear_i;
	assign entry_en[DEPTH - 1] = in_valid_i & lowest_free_entry[DEPTH - 1];
	assign rdata_d[(DEPTH - 1) * 32+:32] = in_rdata_i;
	assign err_d[DEPTH - 1] = in_err_i;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			valid_q <= 1'sb0;
		else
			valid_q <= valid_d;
	genvar _gv_i_28;
	generate
		for (_gv_i_28 = 0; _gv_i_28 < DEPTH; _gv_i_28 = _gv_i_28 + 1) begin : g_fifo_regs
			localparam i = _gv_i_28;
			if (ResetAll) begin : g_rdata_ra
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni) begin
						rdata_q[i * 32+:32] <= 1'sb0;
						err_q[i] <= 1'sb0;
					end
					else if (entry_en[i]) begin
						rdata_q[i * 32+:32] <= rdata_d[i * 32+:32];
						err_q[i] <= err_d[i];
					end
			end
			else begin : g_rdata_nr
				always @(posedge clk_i)
					if (entry_en[i]) begin
						rdata_q[i * 32+:32] <= rdata_d[i * 32+:32];
						err_q[i] <= err_d[i];
					end
			end
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
module ibex_id_stage (
	clk_i,
	rst_ni,
	cheriot_enable_i,
	ctrl_busy_o,
	illegal_insn_o,
	instr_valid_i,
	dummy_instr_id_i,
	instr_rdata_i,
	instr_rdata_alu_i,
	instr_rdata_c_i,
	instr_is_compressed_i,
	instr_gets_expanded_i,
	instr_bp_taken_i,
	instr_req_o,
	instr_first_cycle_id_o,
	instr_valid_clear_o,
	id_in_ready_o,
	instr_exec_i,
	icache_inval_o,
	branch_decision_i,
	pc_set_o,
	pc_mux_o,
	nt_branch_mispredict_o,
	nt_branch_addr_o,
	exc_pc_mux_o,
	exc_cause_o,
	illegal_c_insn_i,
	instr_fetch_err_i,
	instr_fetch_err_plus2_i,
	instr_fetch_cheriot_acc_vio_i,
	instr_fetch_cheriot_bound_vio_i,
	pc_id_i,
	ex_valid_i,
	lsu_resp_valid_i,
	alu_operator_ex_o,
	alu_operand_a_ex_o,
	alu_operand_b_ex_o,
	imd_val_we_ex_i,
	imd_val_d_ex_i,
	imd_val_q_ex_o,
	bt_a_operand_o,
	bt_b_operand_o,
	mult_en_ex_o,
	div_en_ex_o,
	mult_sel_ex_o,
	div_sel_ex_o,
	multdiv_operator_ex_o,
	multdiv_signed_mode_ex_o,
	multdiv_operand_a_ex_o,
	multdiv_operand_b_ex_o,
	multdiv_ready_id_o,
	csr_access_o,
	csr_op_o,
	csr_addr_o,
	csr_op_en_o,
	csr_save_if_o,
	csr_save_id_o,
	csr_save_wb_o,
	csr_restore_mret_id_o,
	csr_restore_dret_id_o,
	csr_save_cause_o,
	csr_mepcc_clrtag_o,
	csr_mtval_o,
	priv_mode_i,
	csr_mstatus_tw_i,
	illegal_csr_insn_i,
	data_ind_timing_i,
	csr_pcc_perm_sr_i,
	lsu_req_o,
	lsu_we_o,
	lsu_type_o,
	lsu_sign_ext_o,
	lsu_wdata_o,
	lsu_req_done_i,
	lsu_addr_incr_req_i,
	lsu_addr_last_i,
	csr_mstatus_mie_i,
	irq_pending_i,
	irqs_i,
	irq_nm_i,
	nmi_mode_o,
	lsu_load_err_i,
	lsu_load_resp_intg_err_i,
	lsu_store_err_i,
	lsu_store_resp_intg_err_i,
	lsu_err_is_cheriot_i,
	expecting_load_resp_o,
	expecting_store_resp_o,
	debug_mode_o,
	debug_mode_entering_o,
	debug_cause_o,
	debug_csr_save_o,
	debug_req_i,
	debug_single_step_i,
	debug_ebreakm_i,
	debug_ebreaku_i,
	trigger_match_i,
	result_ex_i,
	csr_rdata_i,
	rf_raddr_a_o,
	rf_rdata_a_i,
	rf_raddr_b_o,
	rf_rdata_b_i,
	rf_ren_a_o,
	rf_ren_b_o,
	rf_waddr_id_o,
	rf_wdata_id_o,
	rf_we_id_o,
	rf_rd_a_wb_match_o,
	rf_rd_b_wb_match_o,
	rf_waddr_wb_i,
	rf_wdata_fwd_wb_i,
	rf_write_wb_i,
	en_wb_o,
	instr_type_wb_o,
	instr_perf_count_id_o,
	ready_wb_i,
	outstanding_load_wb_i,
	outstanding_store_wb_i,
	perf_jump_o,
	perf_branch_o,
	perf_tbranch_o,
	perf_dside_wait_o,
	perf_mul_wait_o,
	perf_div_wait_o,
	instr_id_done_o,
	cheriot_exec_id_o,
	instr_is_cheriot_id_o,
	instr_is_rv32lsu_id_o,
	cheriot_imm12_o,
	cheriot_imm20_o,
	cheriot_imm21_o,
	cheriot_operator_o,
	cheriot_cs2_dec_o,
	cheriot_cap_field_sel_o,
	cheriot_adder_a_sel_o,
	cheriot_adder_b_sel_o,
	cheriot_setaddr_sel_o,
	cheriot_setbounds_sel_o,
	cheriot_load_o,
	cheriot_store_o,
	cheriot_ex_valid_i,
	cheriot_ex_err_i,
	cheriot_ex_err_info_i,
	cheriot_wb_err_i,
	cheriot_wb_err_info_i,
	cheriot_branch_req_i,
	cheriot_branch_target_i
);
	reg _sv2v_0;
	parameter [0:0] RV32E = 0;
	parameter integer RV32M = 32'sd2;
	parameter integer RV32B = 32'sd0;
	parameter [0:0] DataIndTiming = 1'b0;
	parameter [0:0] BranchTargetALU = 0;
	parameter [0:0] WritebackStage = 0;
	parameter [0:0] BranchPredictor = 0;
	parameter [0:0] MemECC = 1'b0;
	parameter integer BaseIsa = 32'sd1;
	input wire clk_i;
	input wire rst_ni;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	output wire ctrl_busy_o;
	output wire illegal_insn_o;
	input wire instr_valid_i;
	input wire dummy_instr_id_i;
	input wire [31:0] instr_rdata_i;
	input wire [31:0] instr_rdata_alu_i;
	input wire [15:0] instr_rdata_c_i;
	input wire instr_is_compressed_i;
	input wire [1:0] instr_gets_expanded_i;
	input wire instr_bp_taken_i;
	output wire instr_req_o;
	output wire instr_first_cycle_id_o;
	output wire instr_valid_clear_o;
	output wire id_in_ready_o;
	input wire instr_exec_i;
	output wire icache_inval_o;
	input wire branch_decision_i;
	output wire pc_set_o;
	output wire [2:0] pc_mux_o;
	output wire nt_branch_mispredict_o;
	output wire [31:0] nt_branch_addr_o;
	output wire [1:0] exc_pc_mux_o;
	output wire [6:0] exc_cause_o;
	input wire illegal_c_insn_i;
	input wire instr_fetch_err_i;
	input wire instr_fetch_err_plus2_i;
	input wire instr_fetch_cheriot_acc_vio_i;
	input wire instr_fetch_cheriot_bound_vio_i;
	input wire [31:0] pc_id_i;
	input wire ex_valid_i;
	input wire lsu_resp_valid_i;
	output wire [6:0] alu_operator_ex_o;
	output wire [31:0] alu_operand_a_ex_o;
	output wire [31:0] alu_operand_b_ex_o;
	input wire [1:0] imd_val_we_ex_i;
	input wire [67:0] imd_val_d_ex_i;
	output wire [67:0] imd_val_q_ex_o;
	output reg [31:0] bt_a_operand_o;
	output reg [31:0] bt_b_operand_o;
	output wire mult_en_ex_o;
	output wire div_en_ex_o;
	output wire mult_sel_ex_o;
	output wire div_sel_ex_o;
	output wire [1:0] multdiv_operator_ex_o;
	output wire [1:0] multdiv_signed_mode_ex_o;
	output wire [31:0] multdiv_operand_a_ex_o;
	output wire [31:0] multdiv_operand_b_ex_o;
	output wire multdiv_ready_id_o;
	output wire csr_access_o;
	output wire [1:0] csr_op_o;
	output wire [11:0] csr_addr_o;
	output wire csr_op_en_o;
	output wire csr_save_if_o;
	output wire csr_save_id_o;
	output wire csr_save_wb_o;
	output wire csr_restore_mret_id_o;
	output wire csr_restore_dret_id_o;
	output wire csr_save_cause_o;
	output wire csr_mepcc_clrtag_o;
	output wire [31:0] csr_mtval_o;
	input wire [1:0] priv_mode_i;
	input wire csr_mstatus_tw_i;
	input wire illegal_csr_insn_i;
	input wire data_ind_timing_i;
	input wire csr_pcc_perm_sr_i;
	output wire lsu_req_o;
	output wire lsu_we_o;
	output wire [1:0] lsu_type_o;
	output wire lsu_sign_ext_o;
	output wire [31:0] lsu_wdata_o;
	input wire lsu_req_done_i;
	input wire lsu_addr_incr_req_i;
	input wire [31:0] lsu_addr_last_i;
	input wire csr_mstatus_mie_i;
	input wire irq_pending_i;
	input wire [17:0] irqs_i;
	input wire irq_nm_i;
	output wire nmi_mode_o;
	input wire lsu_load_err_i;
	input wire lsu_load_resp_intg_err_i;
	input wire lsu_store_err_i;
	input wire lsu_store_resp_intg_err_i;
	input wire lsu_err_is_cheriot_i;
	output wire expecting_load_resp_o;
	output wire expecting_store_resp_o;
	output wire debug_mode_o;
	output wire debug_mode_entering_o;
	output wire [2:0] debug_cause_o;
	output wire debug_csr_save_o;
	input wire debug_req_i;
	input wire debug_single_step_i;
	input wire debug_ebreakm_i;
	input wire debug_ebreaku_i;
	input wire trigger_match_i;
	input wire [31:0] result_ex_i;
	input wire [31:0] csr_rdata_i;
	output wire [4:0] rf_raddr_a_o;
	input wire [31:0] rf_rdata_a_i;
	output wire [4:0] rf_raddr_b_o;
	input wire [31:0] rf_rdata_b_i;
	output wire rf_ren_a_o;
	output wire rf_ren_b_o;
	output wire [4:0] rf_waddr_id_o;
	output reg [31:0] rf_wdata_id_o;
	output wire rf_we_id_o;
	output wire rf_rd_a_wb_match_o;
	output wire rf_rd_b_wb_match_o;
	input wire [4:0] rf_waddr_wb_i;
	input wire [31:0] rf_wdata_fwd_wb_i;
	input wire rf_write_wb_i;
	output wire en_wb_o;
	output wire [1:0] instr_type_wb_o;
	output wire instr_perf_count_id_o;
	input wire ready_wb_i;
	input wire outstanding_load_wb_i;
	input wire outstanding_store_wb_i;
	output wire perf_jump_o;
	output reg perf_branch_o;
	output wire perf_tbranch_o;
	output wire perf_dside_wait_o;
	output wire perf_mul_wait_o;
	output wire perf_div_wait_o;
	output wire instr_id_done_o;
	output wire cheriot_exec_id_o;
	output wire instr_is_cheriot_id_o;
	output wire instr_is_rv32lsu_id_o;
	output wire [11:0] cheriot_imm12_o;
	output wire [19:0] cheriot_imm20_o;
	output wire [20:0] cheriot_imm21_o;
	output wire [25:0] cheriot_operator_o;
	output wire [4:0] cheriot_cs2_dec_o;
	output wire [2:0] cheriot_cap_field_sel_o;
	output wire [2:0] cheriot_adder_a_sel_o;
	output wire [1:0] cheriot_adder_b_sel_o;
	output wire [2:0] cheriot_setaddr_sel_o;
	output wire [2:0] cheriot_setbounds_sel_o;
	output wire cheriot_load_o;
	output wire cheriot_store_o;
	input wire cheriot_ex_valid_i;
	input wire cheriot_ex_err_i;
	input wire [11:0] cheriot_ex_err_info_i;
	input wire cheriot_wb_err_i;
	input wire [15:0] cheriot_wb_err_info_i;
	input wire cheriot_branch_req_i;
	input wire [31:0] cheriot_branch_target_i;
	wire illegal_insn_dec;
	wire illegal_dret_insn;
	wire illegal_umode_insn;
	wire ebrk_insn;
	wire mret_insn_dec;
	wire dret_insn_dec;
	wire ecall_insn_dec;
	wire wfi_insn_dec;
	wire wb_exception;
	wire unused_id_exception;
	wire id_exception_nc;
	wire branch_in_dec;
	wire branch_set;
	wire branch_set_raw;
	reg branch_set_raw_d;
	reg branch_jump_set_done_q;
	wire branch_jump_set_done_d;
	reg branch_not_set;
	wire branch_taken;
	wire jump_in_dec;
	wire jump_set_dec;
	wire jump_set;
	reg jump_set_raw;
	wire instr_first_cycle;
	wire instr_executing_spec;
	wire instr_executing;
	wire instr_done;
	wire controller_run;
	wire stall_ld_hz;
	wire stall_mem;
	reg stall_multdiv;
	reg stall_branch;
	reg stall_jump;
	wire stall_id;
	wire stall_wb;
	wire flush_id;
	wire multicycle_done;
	wire mem_resp_intg_err;
	wire [31:0] imm_i_type;
	wire [31:0] imm_s_type;
	wire [31:0] imm_b_type;
	wire [31:0] imm_u_type;
	wire [31:0] imm_j_type;
	wire [31:0] zimm_rs1_type;
	wire [31:0] imm_a;
	reg [31:0] imm_b;
	wire rf_wdata_sel;
	wire rf_we_dec;
	reg rf_we_raw;
	wire rf_ren_a;
	wire rf_ren_b;
	wire rf_ren_a_dec;
	wire rf_ren_b_dec;
	wire rf_we_or_load;
	assign rf_ren_a = ((instr_valid_i & ~instr_fetch_err_i) & ~illegal_insn_o) & rf_ren_a_dec;
	assign rf_ren_b = ((instr_valid_i & ~instr_fetch_err_i) & ~illegal_insn_o) & rf_ren_b_dec;
	assign rf_ren_a_o = rf_ren_a;
	assign rf_ren_b_o = rf_ren_b;
	wire [31:0] rf_rdata_a_fwd;
	wire [31:0] rf_rdata_b_fwd;
	wire cheriot_lsu_req_dec;
	wire ex_valid_all;
	wire [6:0] alu_operator;
	wire [1:0] alu_op_a_mux_sel;
	wire [1:0] alu_op_a_mux_sel_dec;
	wire alu_op_b_mux_sel;
	wire alu_op_b_mux_sel_dec;
	reg [67:0] imd_val_q;
	wire [1:0] bt_a_mux_sel;
	wire [2:0] bt_b_mux_sel;
	wire imm_a_mux_sel;
	wire [2:0] imm_b_mux_sel;
	wire [2:0] imm_b_mux_sel_dec;
	wire mult_en_id;
	wire mult_en_dec;
	wire div_en_id;
	wire div_en_dec;
	wire multdiv_en_dec;
	wire [1:0] multdiv_operator;
	wire [1:0] multdiv_signed_mode;
	wire lsu_we;
	wire [1:0] lsu_type;
	wire lsu_sign_ext;
	wire lsu_req;
	wire lsu_req_dec;
	wire data_req_allowed;
	wire no_flush_csr_addr;
	wire csr_pipe_flush;
	wire csr_cheriot_always_ok;
	reg [31:0] alu_operand_a;
	wire [31:0] alu_operand_b;
	wire instr_is_legal_cheriot;
	assign alu_op_a_mux_sel = (lsu_addr_incr_req_i ? 2'd1 : alu_op_a_mux_sel_dec);
	assign alu_op_b_mux_sel = (lsu_addr_incr_req_i ? 1'd1 : alu_op_b_mux_sel_dec);
	assign imm_b_mux_sel = (lsu_addr_incr_req_i ? 3'd6 : imm_b_mux_sel_dec);
	assign imm_a = (imm_a_mux_sel == 1'd0 ? zimm_rs1_type : {32 {1'sb0}});
	always @(*) begin : alu_operand_a_mux
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (alu_op_a_mux_sel)
			2'd0: alu_operand_a = rf_rdata_a_fwd;
			2'd1: alu_operand_a = lsu_addr_last_i;
			2'd2: alu_operand_a = pc_id_i;
			2'd3: alu_operand_a = imm_a;
			default: alu_operand_a = pc_id_i;
		endcase
	end
	generate
		if (BranchTargetALU) begin : g_btalu_muxes
			always @(*) begin : bt_operand_a_mux
				if (_sv2v_0)
					;
				(* full_case, parallel_case *)
				case (bt_a_mux_sel)
					2'd0: bt_a_operand_o = rf_rdata_a_fwd;
					2'd2: bt_a_operand_o = pc_id_i;
					default: bt_a_operand_o = pc_id_i;
				endcase
			end
			always @(*) begin : bt_immediate_b_mux
				if (_sv2v_0)
					;
				(* full_case, parallel_case *)
				case (bt_b_mux_sel)
					3'd0: bt_b_operand_o = imm_i_type;
					3'd2: bt_b_operand_o = imm_b_type;
					3'd4: bt_b_operand_o = imm_j_type;
					3'd5: bt_b_operand_o = (instr_is_compressed_i ? 32'h00000002 : 32'h00000004);
					default: bt_b_operand_o = (instr_is_compressed_i ? 32'h00000002 : 32'h00000004);
				endcase
			end
			always @(*) begin : immediate_b_mux
				if (_sv2v_0)
					;
				(* full_case, parallel_case *)
				case (imm_b_mux_sel)
					3'd0: imm_b = imm_i_type;
					3'd1: imm_b = imm_s_type;
					3'd3: imm_b = imm_u_type;
					3'd5: imm_b = (instr_is_compressed_i ? 32'h00000002 : 32'h00000004);
					3'd6: imm_b = 32'h00000004;
					default: imm_b = 32'h00000004;
				endcase
			end
		end
		else begin : g_nobtalu
			wire [1:0] unused_a_mux_sel;
			wire [2:0] unused_b_mux_sel;
			assign unused_a_mux_sel = bt_a_mux_sel;
			assign unused_b_mux_sel = bt_b_mux_sel;
			wire [32:1] sv2v_tmp_1FCCD;
			assign sv2v_tmp_1FCCD = 1'sb0;
			always @(*) bt_a_operand_o = sv2v_tmp_1FCCD;
			wire [32:1] sv2v_tmp_B876E;
			assign sv2v_tmp_B876E = 1'sb0;
			always @(*) bt_b_operand_o = sv2v_tmp_B876E;
			always @(*) begin : immediate_b_mux
				if (_sv2v_0)
					;
				(* full_case, parallel_case *)
				case (imm_b_mux_sel)
					3'd0: imm_b = imm_i_type;
					3'd1: imm_b = imm_s_type;
					3'd2: imm_b = imm_b_type;
					3'd3: imm_b = imm_u_type;
					3'd4: imm_b = imm_j_type;
					3'd5: imm_b = (instr_is_compressed_i ? 32'h00000002 : 32'h00000004);
					3'd6: imm_b = 32'h00000004;
					default: imm_b = 32'h00000004;
				endcase
			end
		end
	endgenerate
	assign alu_operand_b = (alu_op_b_mux_sel == 1'd1 ? imm_b : rf_rdata_b_fwd);
	genvar _gv_i_29;
	generate
		for (_gv_i_29 = 0; _gv_i_29 < 2; _gv_i_29 = _gv_i_29 + 1) begin : gen_intermediate_val_reg
			localparam i = _gv_i_29;
			always @(posedge clk_i or negedge rst_ni) begin : intermediate_val_reg
				if (!rst_ni)
					imd_val_q[(1 - i) * 34+:34] <= 1'sb0;
				else if (imd_val_we_ex_i[i])
					imd_val_q[(1 - i) * 34+:34] <= imd_val_d_ex_i[(1 - i) * 34+:34];
			end
		end
	endgenerate
	assign imd_val_q_ex_o = imd_val_q;
	assign rf_we_id_o = (rf_we_raw & instr_executing) & ~illegal_csr_insn_i;
	always @(*) begin : rf_wdata_id_mux
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (rf_wdata_sel)
			1'd0: rf_wdata_id_o = result_ex_i;
			1'd1: rf_wdata_id_o = csr_rdata_i;
			default: rf_wdata_id_o = result_ex_i;
		endcase
	end
	ibex_decoder #(
		.RV32E(RV32E),
		.RV32M(RV32M),
		.RV32B(RV32B),
		.BranchTargetALU(BranchTargetALU),
		.BaseIsa(BaseIsa)
	) decoder_i(
		.cheriot_enable_i(cheriot_enable_i),
		.illegal_insn_o(illegal_insn_dec),
		.ebrk_insn_o(ebrk_insn),
		.mret_insn_o(mret_insn_dec),
		.dret_insn_o(dret_insn_dec),
		.ecall_insn_o(ecall_insn_dec),
		.wfi_insn_o(wfi_insn_dec),
		.jump_set_o(jump_set_dec),
		.branch_taken_i(branch_taken),
		.icache_inval_o(icache_inval_o),
		.instr_first_cycle_i(instr_first_cycle),
		.instr_rdata_i(instr_rdata_i),
		.instr_rdata_alu_i(instr_rdata_alu_i),
		.illegal_c_insn_i(illegal_c_insn_i),
		.imm_a_mux_sel_o(imm_a_mux_sel),
		.imm_b_mux_sel_o(imm_b_mux_sel_dec),
		.bt_a_mux_sel_o(bt_a_mux_sel),
		.bt_b_mux_sel_o(bt_b_mux_sel),
		.imm_i_type_o(imm_i_type),
		.imm_s_type_o(imm_s_type),
		.imm_b_type_o(imm_b_type),
		.imm_u_type_o(imm_u_type),
		.imm_j_type_o(imm_j_type),
		.zimm_rs1_type_o(zimm_rs1_type),
		.rf_wdata_sel_o(rf_wdata_sel),
		.rf_we_o(rf_we_dec),
		.rf_we_or_load_o(rf_we_or_load),
		.rf_raddr_a_o(rf_raddr_a_o),
		.rf_raddr_b_o(rf_raddr_b_o),
		.rf_waddr_o(rf_waddr_id_o),
		.rf_ren_a_o(rf_ren_a_dec),
		.rf_ren_b_o(rf_ren_b_dec),
		.alu_operator_o(alu_operator),
		.alu_op_a_mux_sel_o(alu_op_a_mux_sel_dec),
		.alu_op_b_mux_sel_o(alu_op_b_mux_sel_dec),
		.mult_en_o(mult_en_dec),
		.div_en_o(div_en_dec),
		.mult_sel_o(mult_sel_ex_o),
		.div_sel_o(div_sel_ex_o),
		.multdiv_operator_o(multdiv_operator),
		.multdiv_signed_mode_o(multdiv_signed_mode),
		.csr_access_o(csr_access_o),
		.csr_op_o(csr_op_o),
		.csr_addr_o(csr_addr_o),
		.csr_cheriot_always_ok_o(csr_cheriot_always_ok),
		.data_req_o(lsu_req_dec),
		.cheriot_data_req_o(cheriot_lsu_req_dec),
		.data_we_o(lsu_we),
		.data_type_o(lsu_type),
		.data_sign_extension_o(lsu_sign_ext),
		.jump_in_dec_o(jump_in_dec),
		.branch_in_dec_o(branch_in_dec),
		.instr_is_cheriot_o(instr_is_cheriot_id_o),
		.instr_is_legal_cheriot_o(instr_is_legal_cheriot),
		.cheriot_imm12_o(cheriot_imm12_o),
		.cheriot_imm20_o(cheriot_imm20_o),
		.cheriot_imm21_o(cheriot_imm21_o),
		.cheriot_operator_o(cheriot_operator_o),
		.cheriot_cs2_dec_o(cheriot_cs2_dec_o),
		.cheriot_cap_field_sel_o(cheriot_cap_field_sel_o),
		.cheriot_adder_a_sel_o(cheriot_adder_a_sel_o),
		.cheriot_adder_b_sel_o(cheriot_adder_b_sel_o),
		.cheriot_setaddr_sel_o(cheriot_setaddr_sel_o),
		.cheriot_setbounds_sel_o(cheriot_setbounds_sel_o)
	);
	assign instr_is_rv32lsu_id_o = lsu_req_dec;
	assign ex_valid_all = (instr_is_cheriot_id_o ? cheriot_ex_valid_i : ex_valid_i);
	assign cheriot_load_o = cheriot_operator_o[15];
	assign cheriot_store_o = cheriot_operator_o[17];
	assign no_flush_csr_addr = |{csr_addr_o == 12'h340, csr_addr_o == 12'h341};
	assign csr_pipe_flush = ((csr_op_en_o == 1) && |{csr_op_o == 2'd1, csr_op_o == 2'd2, csr_op_o == 2'd3}) && !no_flush_csr_addr;
	assign illegal_dret_insn = dret_insn_dec & ~debug_mode_o;
	assign illegal_umode_insn = (priv_mode_i != 2'b11) & (mret_insn_dec | (csr_mstatus_tw_i & wfi_insn_dec));
	assign illegal_insn_o = instr_valid_i & (((illegal_insn_dec | illegal_csr_insn_i) | illegal_dret_insn) | illegal_umode_insn);
	assign mem_resp_intg_err = lsu_load_resp_intg_err_i | lsu_store_resp_intg_err_i;
	ibex_controller #(
		.BaseIsa(BaseIsa),
		.WritebackStage(WritebackStage),
		.BranchPredictor(BranchPredictor),
		.MemECC(MemECC)
	) controller_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.cheriot_enable_i(cheriot_enable_i),
		.ctrl_busy_o(ctrl_busy_o),
		.illegal_insn_i(illegal_insn_o),
		.ecall_insn_i(ecall_insn_dec),
		.mret_insn_i(mret_insn_dec),
		.dret_insn_i(dret_insn_dec),
		.wfi_insn_i(wfi_insn_dec),
		.ebrk_insn_i(ebrk_insn),
		.csr_pipe_flush_i(csr_pipe_flush),
		.csr_access_i(csr_access_o),
		.csr_cheriot_always_ok_i(csr_cheriot_always_ok),
		.instr_valid_i(instr_valid_i),
		.dummy_instr_id_i(dummy_instr_id_i),
		.instr_i(instr_rdata_i),
		.instr_compressed_i(instr_rdata_c_i),
		.instr_is_compressed_i(instr_is_compressed_i),
		.instr_gets_expanded_i(instr_gets_expanded_i),
		.instr_bp_taken_i(instr_bp_taken_i),
		.instr_fetch_err_i(instr_fetch_err_i),
		.instr_fetch_err_plus2_i(instr_fetch_err_plus2_i),
		.instr_fetch_cheriot_acc_vio_i(instr_fetch_cheriot_acc_vio_i),
		.instr_fetch_cheriot_bound_vio_i(instr_fetch_cheriot_bound_vio_i),
		.pc_id_i(pc_id_i),
		.instr_valid_clear_o(instr_valid_clear_o),
		.id_in_ready_o(id_in_ready_o),
		.controller_run_o(controller_run),
		.instr_exec_i(instr_exec_i),
		.instr_req_o(instr_req_o),
		.pc_set_o(pc_set_o),
		.pc_mux_o(pc_mux_o),
		.nt_branch_mispredict_o(nt_branch_mispredict_o),
		.exc_pc_mux_o(exc_pc_mux_o),
		.exc_cause_o(exc_cause_o),
		.lsu_addr_last_i(lsu_addr_last_i),
		.load_err_i(lsu_load_err_i),
		.lsu_err_is_cheriot_i(lsu_err_is_cheriot_i),
		.mem_resp_intg_err_i(mem_resp_intg_err),
		.store_err_i(lsu_store_err_i),
		.wb_exception_o(wb_exception),
		.id_exception_o(unused_id_exception),
		.id_exception_nc_o(id_exception_nc),
		.branch_set_i(branch_set),
		.branch_not_set_i(branch_not_set),
		.jump_set_i(jump_set),
		.csr_mstatus_mie_i(csr_mstatus_mie_i),
		.irq_pending_i(irq_pending_i),
		.irqs_i(irqs_i),
		.irq_nm_ext_i(irq_nm_i),
		.nmi_mode_o(nmi_mode_o),
		.csr_save_if_o(csr_save_if_o),
		.csr_save_id_o(csr_save_id_o),
		.csr_save_wb_o(csr_save_wb_o),
		.csr_restore_mret_id_o(csr_restore_mret_id_o),
		.csr_restore_dret_id_o(csr_restore_dret_id_o),
		.csr_save_cause_o(csr_save_cause_o),
		.csr_mepcc_clrtag_o(csr_mepcc_clrtag_o),
		.csr_mtval_o(csr_mtval_o),
		.priv_mode_i(priv_mode_i),
		.csr_pcc_perm_sr_i(csr_pcc_perm_sr_i),
		.debug_mode_o(debug_mode_o),
		.debug_mode_entering_o(debug_mode_entering_o),
		.debug_cause_o(debug_cause_o),
		.debug_csr_save_o(debug_csr_save_o),
		.debug_req_i(debug_req_i),
		.debug_single_step_i(debug_single_step_i),
		.debug_ebreakm_i(debug_ebreakm_i),
		.debug_ebreaku_i(debug_ebreaku_i),
		.trigger_match_i(trigger_match_i),
		.stall_id_i(stall_id),
		.stall_wb_i(stall_wb),
		.flush_id_o(flush_id),
		.ready_wb_i(ready_wb_i),
		.perf_jump_o(perf_jump_o),
		.perf_tbranch_o(perf_tbranch_o),
		.instr_is_cheriot_i(instr_is_cheriot_id_o),
		.cheriot_ex_valid_i(cheriot_ex_valid_i),
		.cheriot_ex_err_i(cheriot_ex_err_i),
		.cheriot_ex_err_info_i(cheriot_ex_err_info_i),
		.cheriot_wb_err_i(cheriot_wb_err_i),
		.cheriot_wb_err_info_i(cheriot_wb_err_info_i),
		.cheriot_branch_req_i(cheriot_branch_req_i),
		.cheriot_branch_target_i(cheriot_branch_target_i)
	);
	assign multdiv_en_dec = mult_en_dec | div_en_dec;
	assign lsu_req = (instr_executing ? data_req_allowed & lsu_req_dec : 1'b0);
	assign mult_en_id = (instr_executing ? mult_en_dec : 1'b0);
	assign div_en_id = (instr_executing ? div_en_dec : 1'b0);
	assign lsu_req_o = lsu_req;
	assign lsu_we_o = lsu_we;
	assign lsu_type_o = lsu_type;
	assign lsu_sign_ext_o = lsu_sign_ext;
	assign lsu_wdata_o = rf_rdata_b_fwd;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	assign csr_op_en_o = (csr_access_o & instr_executing) & ((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn) ? instr_first_cycle : instr_id_done_o);
	assign alu_operator_ex_o = alu_operator;
	assign alu_operand_a_ex_o = alu_operand_a;
	assign alu_operand_b_ex_o = alu_operand_b;
	assign mult_en_ex_o = mult_en_id;
	assign div_en_ex_o = div_en_id;
	assign multdiv_operator_ex_o = multdiv_operator;
	assign multdiv_signed_mode_ex_o = multdiv_signed_mode;
	assign multdiv_operand_a_ex_o = rf_rdata_a_fwd;
	assign multdiv_operand_b_ex_o = rf_rdata_b_fwd;
	generate
		if (BranchTargetALU && !DataIndTiming) begin : g_branch_set_direct
			assign branch_set_raw = branch_set_raw_d;
		end
		else begin : g_branch_set_flop
			reg branch_set_raw_q;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					branch_set_raw_q <= 1'b0;
				else
					branch_set_raw_q <= branch_set_raw_d;
			assign branch_set_raw = (BranchTargetALU && !data_ind_timing_i ? branch_set_raw_d : branch_set_raw_q);
		end
	endgenerate
	assign branch_jump_set_done_d = ((branch_set_raw | jump_set_raw) | branch_jump_set_done_q) & ~instr_valid_clear_o;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			branch_jump_set_done_q <= 1'b0;
		else
			branch_jump_set_done_q <= branch_jump_set_done_d;
	assign jump_set = jump_set_raw & ~branch_jump_set_done_q;
	assign branch_set = branch_set_raw & ~branch_jump_set_done_q;
	generate
		if (DataIndTiming) begin : g_sec_branch_taken
			reg branch_taken_q;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					branch_taken_q <= 1'b0;
				else
					branch_taken_q <= branch_decision_i;
			assign branch_taken = ~data_ind_timing_i | branch_taken_q;
		end
		else begin : g_nosec_branch_taken
			assign branch_taken = 1'b1;
		end
		if (BranchPredictor) begin : g_calc_nt_addr
			assign nt_branch_addr_o = pc_id_i + (instr_is_compressed_i ? 32'd2 : 32'd4);
		end
		else begin : g_n_calc_nt_addr
			assign nt_branch_addr_o = 32'd0;
		end
	endgenerate
	reg id_fsm_q;
	reg id_fsm_d;
	always @(posedge clk_i or negedge rst_ni) begin : id_pipeline_reg
		if (!rst_ni)
			id_fsm_q <= 1'd0;
		else if (instr_executing)
			id_fsm_q <= id_fsm_d;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		id_fsm_d = id_fsm_q;
		rf_we_raw = rf_we_dec;
		stall_multdiv = 1'b0;
		stall_jump = 1'b0;
		stall_branch = 1'b0;
		branch_set_raw_d = 1'b0;
		branch_not_set = 1'b0;
		jump_set_raw = 1'b0;
		perf_branch_o = 1'b0;
		if (instr_executing_spec)
			(* full_case, parallel_case *)
			case (id_fsm_q)
				1'd0:
					(* full_case, parallel_case *)
					case (1'b1)
						lsu_req_dec:
							if (!WritebackStage)
								id_fsm_d = 1'd1;
							else if (~lsu_req_done_i)
								id_fsm_d = 1'd1;
						cheriot_lsu_req_dec:
							if (cheriot_enable_i == ibex_pkg_IbexMuBiOn) begin
								if (!WritebackStage)
									id_fsm_d = 1'd1;
								else if (~lsu_req_done_i)
									id_fsm_d = 1'd1;
							end
						multdiv_en_dec:
							if (~ex_valid_i) begin
								id_fsm_d = 1'd1;
								rf_we_raw = 1'b0;
								stall_multdiv = 1'b1;
							end
						branch_in_dec: begin
							id_fsm_d = (data_ind_timing_i || (!BranchTargetALU && branch_decision_i) ? 1'd1 : 1'd0);
							stall_branch = (~BranchTargetALU & branch_decision_i) | data_ind_timing_i;
							branch_set_raw_d = branch_decision_i | data_ind_timing_i;
							if (BranchPredictor)
								branch_not_set = ~branch_decision_i;
							perf_branch_o = 1'b1;
						end
						jump_in_dec: begin
							id_fsm_d = (BranchTargetALU ? 1'd0 : 1'd1);
							stall_jump = ~BranchTargetALU;
							jump_set_raw = jump_set_dec;
						end
						default: id_fsm_d = 1'd0;
					endcase
				1'd1: begin
					if (multdiv_en_dec)
						rf_we_raw = rf_we_dec & ex_valid_i;
					if (multicycle_done & ready_wb_i)
						id_fsm_d = 1'd0;
					else begin
						stall_multdiv = multdiv_en_dec;
						stall_branch = branch_in_dec;
						stall_jump = jump_in_dec;
					end
				end
				default: id_fsm_d = 1'd0;
			endcase
	end
	assign multdiv_ready_id_o = ready_wb_i;
	assign stall_id = (((stall_ld_hz | stall_mem) | stall_multdiv) | stall_jump) | stall_branch;
	assign instr_done = (~stall_id & ~flush_id) & instr_executing;
	assign instr_first_cycle = instr_valid_i & (id_fsm_q == 1'd0);
	assign instr_first_cycle_id_o = instr_first_cycle;
	generate
		if (WritebackStage) begin : gen_stall_mem
			wire rf_rd_a_wb_match;
			wire rf_rd_b_wb_match;
			wire rf_rd_a_hz;
			wire rf_rd_b_hz;
			wire outstanding_memory_access;
			wire instr_kill;
			assign multicycle_done = (lsu_req_dec | cheriot_lsu_req_dec ? ~stall_mem : ex_valid_all);
			assign outstanding_memory_access = (outstanding_load_wb_i | outstanding_store_wb_i) & ~lsu_resp_valid_i;
			assign data_req_allowed = ~outstanding_memory_access;
			assign instr_kill = ((instr_fetch_err_i | wb_exception) | id_exception_nc) | ~controller_run;
			assign instr_executing_spec = ((instr_valid_i & ~instr_fetch_err_i) & controller_run) & ~stall_ld_hz;
			assign instr_executing = ((instr_valid_i & ~instr_kill) & ~stall_ld_hz) & ~outstanding_memory_access;
			assign cheriot_exec_id_o = (((((((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & instr_valid_i) & ~instr_fetch_err_i) & instr_is_legal_cheriot) & controller_run) & ~wb_exception) & ~stall_ld_hz) & ~outstanding_memory_access;
			assign stall_mem = instr_valid_i & (outstanding_memory_access | ((lsu_req_dec | cheriot_lsu_req_dec) & ~lsu_req_done_i));
			assign rf_rd_a_wb_match = (rf_waddr_wb_i == rf_raddr_a_o) & |rf_raddr_a_o;
			assign rf_rd_b_wb_match = (rf_waddr_wb_i == rf_raddr_b_o) & |rf_raddr_b_o;
			assign rf_rd_a_wb_match_o = rf_rd_a_wb_match;
			assign rf_rd_b_wb_match_o = rf_rd_b_wb_match;
			assign rf_rd_a_hz = rf_rd_a_wb_match & rf_ren_a;
			assign rf_rd_b_hz = rf_rd_b_wb_match & rf_ren_b;
			assign rf_rdata_a_fwd = (rf_rd_a_wb_match & rf_write_wb_i ? rf_wdata_fwd_wb_i : rf_rdata_a_i);
			assign rf_rdata_b_fwd = (rf_rd_b_wb_match & rf_write_wb_i ? rf_wdata_fwd_wb_i : rf_rdata_b_i);
			assign stall_ld_hz = outstanding_load_wb_i & (rf_rd_a_hz | rf_rd_b_hz);
			wire unused_rf_we_or_load_valid;
			assign unused_rf_we_or_load_valid = ((rf_we_or_load & instr_valid_i) & ~instr_fetch_err_i) & ~illegal_insn_o;
			assign instr_type_wb_o = (~lsu_req_dec ? 2'd2 : (lsu_we ? 2'd1 : 2'd0));
			assign instr_id_done_o = en_wb_o & ready_wb_i;
			assign stall_wb = en_wb_o & ~ready_wb_i;
			assign perf_dside_wait_o = (instr_valid_i & ~instr_kill) & (outstanding_memory_access | stall_ld_hz);
			assign expecting_load_resp_o = 1'b0;
			assign expecting_store_resp_o = 1'b0;
		end
		else begin : gen_no_stall_mem
			assign multicycle_done = (cheriot_lsu_req_dec | lsu_req_dec ? lsu_resp_valid_i : ex_valid_all);
			assign data_req_allowed = instr_first_cycle;
			assign stall_mem = instr_valid_i & ((lsu_req_dec | cheriot_lsu_req_dec) & (~lsu_resp_valid_i | instr_first_cycle));
			assign stall_ld_hz = 1'b0;
			assign instr_executing_spec = (instr_valid_i & ~instr_fetch_err_i) & controller_run;
			assign instr_executing = instr_executing_spec;
			assign cheriot_exec_id_o = (cheriot_enable_i == ibex_pkg_IbexMuBiOn) & instr_executing;
			assign rf_rdata_a_fwd = rf_rdata_a_i;
			assign rf_rdata_b_fwd = rf_rdata_b_i;
			assign rf_rd_a_wb_match_o = 1'b0;
			assign rf_rd_b_wb_match_o = 1'b0;
			assign expecting_load_resp_o = ((instr_valid_i & lsu_req_dec) & ~instr_first_cycle) & ~lsu_we;
			assign expecting_store_resp_o = ((instr_valid_i & lsu_req_dec) & ~instr_first_cycle) & lsu_we;
			wire unused_data_req_done_ex;
			wire [4:0] unused_rf_waddr_wb;
			wire unused_rf_write_wb;
			wire unused_outstanding_load_wb;
			wire unused_outstanding_store_wb;
			wire unused_wb_exception;
			wire [31:0] unused_rf_wdata_fwd_wb;
			assign unused_data_req_done_ex = lsu_req_done_i;
			assign unused_rf_waddr_wb = rf_waddr_wb_i;
			assign unused_rf_write_wb = rf_write_wb_i;
			assign unused_outstanding_load_wb = outstanding_load_wb_i;
			assign unused_outstanding_store_wb = outstanding_store_wb_i;
			assign unused_wb_exception = wb_exception;
			assign unused_rf_wdata_fwd_wb = rf_wdata_fwd_wb_i;
			wire unused_cheriot_wb_signals;
			assign unused_cheriot_wb_signals = ^{id_exception_nc, rf_we_or_load, instr_is_legal_cheriot};
			assign instr_type_wb_o = 2'd2;
			assign stall_wb = 1'b0;
			assign perf_dside_wait_o = (instr_executing & lsu_req_dec) & ~lsu_resp_valid_i;
			assign instr_id_done_o = instr_done;
		end
	endgenerate
	wire minstret_write;
	assign minstret_write = (csr_access_o & |{csr_op_o == 2'd1, csr_op_o == 2'd2, csr_op_o == 2'd3}) & |{csr_addr_o == 12'hb02, csr_addr_o == 12'hb82};
	assign instr_perf_count_id_o = (((((~ebrk_insn & ~ecall_insn_dec) & ~illegal_insn_dec) & ~illegal_csr_insn_i) & ~instr_fetch_err_i) & ~minstret_write) & !(|{instr_gets_expanded_i == 2'd1, instr_gets_expanded_i == 2'd2});
	assign en_wb_o = instr_done;
	assign perf_mul_wait_o = stall_multdiv & mult_en_dec;
	assign perf_div_wait_o = stall_multdiv & div_en_dec;
	initial _sv2v_0 = 0;
endmodule
module ibex_if_stage (
	clk_i,
	rst_ni,
	cheriot_enable_i,
	boot_addr_i,
	req_i,
	debug_mode_i,
	instr_req_o,
	instr_addr_o,
	instr_gnt_i,
	instr_rvalid_i,
	instr_rdata_i,
	instr_bus_err_i,
	instr_intg_err_o,
	ic_tag_req_o,
	ic_tag_write_o,
	ic_tag_addr_o,
	ic_tag_wdata_o,
	ic_tag_rdata_i,
	ic_data_req_o,
	ic_data_write_o,
	ic_data_addr_o,
	ic_data_wdata_o,
	ic_data_rdata_i,
	ic_scr_key_valid_i,
	ic_scr_key_req_o,
	instr_valid_id_o,
	instr_new_id_o,
	instr_rdata_id_o,
	instr_rdata_alu_id_o,
	instr_rdata_c_id_o,
	instr_is_compressed_id_o,
	instr_gets_expanded_id_o,
	instr_expanded_id_o,
	instr_bp_taken_o,
	instr_fetch_err_o,
	instr_fetch_err_plus2_o,
	illegal_c_insn_id_o,
	instr_fetch_cheriot_acc_vio_o,
	instr_fetch_cheriot_bound_vio_o,
	dummy_instr_id_o,
	pc_if_o,
	pc_id_o,
	pmp_err_if_i,
	pmp_err_if_plus2_i,
	instr_valid_clear_i,
	pc_set_i,
	pc_mux_i,
	nt_branch_mispredict_i,
	nt_branch_addr_i,
	exc_pc_mux_i,
	exc_cause,
	dummy_instr_en_i,
	dummy_instr_mask_i,
	dummy_instr_seed_en_i,
	dummy_instr_seed_i,
	icache_enable_i,
	icache_inval_i,
	icache_ecc_error_o,
	branch_target_ex_i,
	csr_mepc_i,
	csr_depc_i,
	csr_mtvec_i,
	csr_mtvec_init_o,
	id_in_ready_i,
	pc_mismatch_alert_o,
	if_busy_o,
	pcc_cap_i
);
	reg _sv2v_0;
	parameter integer BaseIsa = 32'sd0;
	parameter [31:0] DmHaltAddr = 32'h1a110800;
	parameter [31:0] DmExceptionAddr = 32'h1a110808;
	parameter [0:0] DummyInstructions = 1'b0;
	parameter [0:0] ICache = 1'b0;
	parameter integer RV32ZC = 32'sd3;
	parameter [0:0] ICacheECC = 1'b0;
	parameter [0:0] ICacheTweakInfection = 1'b0;
	localparam [31:0] ibex_pkg_BUS_SIZE = 32;
	parameter [31:0] BusSizeECC = ibex_pkg_BUS_SIZE;
	localparam [31:0] ibex_pkg_ADDR_W = 32;
	localparam [31:0] ibex_pkg_IC_LINE_SIZE = 64;
	localparam [31:0] ibex_pkg_IC_LINE_BYTES = 8;
	localparam [31:0] ibex_pkg_IC_NUM_WAYS = 2;
	localparam [31:0] ibex_pkg_IC_SIZE_BYTES = 4096;
	localparam [31:0] ibex_pkg_IC_NUM_LINES = (ibex_pkg_IC_SIZE_BYTES / ibex_pkg_IC_NUM_WAYS) / ibex_pkg_IC_LINE_BYTES;
	localparam [31:0] ibex_pkg_IC_INDEX_W = $clog2(ibex_pkg_IC_NUM_LINES);
	localparam [31:0] ibex_pkg_IC_LINE_W = 3;
	localparam [31:0] ibex_pkg_IC_TAG_SIZE = ((ibex_pkg_ADDR_W - ibex_pkg_IC_INDEX_W) - ibex_pkg_IC_LINE_W) + 1;
	parameter [31:0] TagSizeECC = ibex_pkg_IC_TAG_SIZE;
	parameter [31:0] LineSizeECC = ibex_pkg_IC_LINE_SIZE;
	parameter [0:0] PCIncrCheck = 1'b0;
	parameter [0:0] ResetAll = 1'b0;
	localparam signed [31:0] ibex_pkg_LfsrWidth = 32;
	localparam [31:0] ibex_pkg_RndCnstLfsrSeedDefault = 32'hac533bf4;
	parameter [31:0] RndCnstLfsrSeed = ibex_pkg_RndCnstLfsrSeedDefault;
	localparam [159:0] ibex_pkg_RndCnstLfsrPermDefault = 160'h1e35ecba467fd1b12e958152c04fa43878a8daed;
	parameter [159:0] RndCnstLfsrPerm = ibex_pkg_RndCnstLfsrPermDefault;
	parameter [0:0] BranchPredictor = 1'b0;
	parameter [0:0] MemECC = 1'b0;
	parameter [31:0] MemDataWidth = (MemECC ? 39 : 32);
	parameter [0:0] RV32E = 1'b0;
	input wire clk_i;
	input wire rst_ni;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	input wire [31:0] boot_addr_i;
	input wire req_i;
	input wire debug_mode_i;
	output wire instr_req_o;
	output wire [31:0] instr_addr_o;
	input wire instr_gnt_i;
	input wire instr_rvalid_i;
	input wire [MemDataWidth - 1:0] instr_rdata_i;
	input wire instr_bus_err_i;
	output wire instr_intg_err_o;
	output wire [1:0] ic_tag_req_o;
	output wire ic_tag_write_o;
	output wire [ibex_pkg_IC_INDEX_W - 1:0] ic_tag_addr_o;
	output wire [TagSizeECC - 1:0] ic_tag_wdata_o;
	input wire [(ibex_pkg_IC_NUM_WAYS * TagSizeECC) - 1:0] ic_tag_rdata_i;
	output wire [1:0] ic_data_req_o;
	output wire ic_data_write_o;
	output wire [ibex_pkg_IC_INDEX_W - 1:0] ic_data_addr_o;
	output wire [LineSizeECC - 1:0] ic_data_wdata_o;
	input wire [(ibex_pkg_IC_NUM_WAYS * LineSizeECC) - 1:0] ic_data_rdata_i;
	input wire ic_scr_key_valid_i;
	output wire ic_scr_key_req_o;
	output wire instr_valid_id_o;
	output wire instr_new_id_o;
	output reg [31:0] instr_rdata_id_o;
	output reg [31:0] instr_rdata_alu_id_o;
	output reg [15:0] instr_rdata_c_id_o;
	output reg instr_is_compressed_id_o;
	output reg [1:0] instr_gets_expanded_id_o;
	output reg [15:0] instr_expanded_id_o;
	output wire instr_bp_taken_o;
	output reg instr_fetch_err_o;
	output reg instr_fetch_err_plus2_o;
	output reg illegal_c_insn_id_o;
	output reg instr_fetch_cheriot_acc_vio_o;
	output reg instr_fetch_cheriot_bound_vio_o;
	output reg dummy_instr_id_o;
	output wire [31:0] pc_if_o;
	output reg [31:0] pc_id_o;
	input wire pmp_err_if_i;
	input wire pmp_err_if_plus2_i;
	input wire instr_valid_clear_i;
	input wire pc_set_i;
	input wire [2:0] pc_mux_i;
	input wire nt_branch_mispredict_i;
	input wire [31:0] nt_branch_addr_i;
	input wire [1:0] exc_pc_mux_i;
	input wire [6:0] exc_cause;
	input wire dummy_instr_en_i;
	input wire [2:0] dummy_instr_mask_i;
	input wire dummy_instr_seed_en_i;
	input wire [31:0] dummy_instr_seed_i;
	input wire icache_enable_i;
	input wire icache_inval_i;
	output wire icache_ecc_error_o;
	input wire [31:0] branch_target_ex_i;
	input wire [31:0] csr_mepc_i;
	input wire [31:0] csr_depc_i;
	input wire [31:0] csr_mtvec_i;
	output wire csr_mtvec_init_o;
	input wire id_in_ready_i;
	output wire pc_mismatch_alert_o;
	output wire if_busy_o;
	localparam [31:0] ibex_cheriot_pkg_ADDR_W = 32;
	localparam [31:0] ibex_cheriot_pkg_CBOUND_W = 9;
	localparam [31:0] ibex_cheriot_pkg_CEXP_W = 4;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_W = 6;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_W = 3;
	input wire [111:0] pcc_cap_i;
	wire instr_valid_id_d;
	reg instr_valid_id_q;
	wire instr_new_id_d;
	reg instr_new_id_q;
	wire instr_err;
	wire instr_intg_err;
	wire prefetch_busy;
	wire branch_req;
	reg [31:0] fetch_addr_n;
	wire unused_fetch_addr_n0;
	wire prefetch_branch;
	wire [31:0] prefetch_addr;
	wire fetch_valid_raw;
	wire fetch_valid;
	wire fetch_ready;
	wire [31:0] fetch_rdata;
	wire [31:0] fetch_addr;
	wire fetch_err;
	wire fetch_err_plus2;
	wire [31:0] instr_decompressed;
	wire illegal_c_insn;
	wire instr_is_compressed;
	wire [1:0] instr_gets_expanded;
	wire if_instr_valid;
	wire [31:0] if_instr_rdata;
	wire [31:0] if_instr_addr;
	wire if_instr_bus_err;
	wire if_instr_pmp_err;
	wire if_instr_err;
	wire if_instr_err_plus2;
	reg [31:0] exc_pc;
	wire if_id_pipe_reg_we;
	wire stall_dummy_instr;
	wire [31:0] instr_out;
	wire instr_is_compressed_out;
	wire [1:0] instr_gets_expanded_out;
	wire illegal_c_instr_out;
	wire instr_err_out;
	wire predict_branch_taken;
	wire [31:0] predict_branch_pc;
	reg [4:0] irq_vec;
	wire [2:0] pc_mux_internal;
	wire [7:0] unused_boot_addr;
	wire [7:0] unused_csr_mtvec;
	wire unused_exc_cause;
	wire cheriot_acc_vio;
	wire cheriot_bound_vio;
	wire cheriot_force_uc;
	wire [111:0] unused_pcc_cap;
	wire unused_cheriot_force_uc;
	assign unused_boot_addr = boot_addr_i[7:0];
	assign unused_csr_mtvec = csr_mtvec_i[7:0];
	assign unused_exc_cause = |{exc_cause[5], exc_cause[6]};
	assign unused_pcc_cap = pcc_cap_i;
	assign unused_cheriot_force_uc = cheriot_force_uc;
	generate
		if (BaseIsa != 32'sd1) begin : gen_no_cheriot_if
			wire unused_cheriot_if_sigs;
			assign unused_cheriot_if_sigs = ^cheriot_enable_i | debug_mode_i;
		end
	endgenerate
	localparam [6:0] ibex_pkg_ExcCauseIrqNm = 7'h3f;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	always @(*) begin : exc_pc_mux
		if (_sv2v_0)
			;
		irq_vec = exc_cause[4-:5];
		if (exc_cause[6])
			irq_vec = ibex_pkg_ExcCauseIrqNm[4-:5];
		(* full_case, parallel_case *)
		case (exc_pc_mux_i)
			2'd0: exc_pc = ((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn) ? {csr_mtvec_i[31:2], 2'b00} : {csr_mtvec_i[31:8], 8'h00});
			2'd1: exc_pc = ((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn) ? {csr_mtvec_i[31:2], 2'b00} : {csr_mtvec_i[31:8], 1'b0, irq_vec, 2'b00});
			2'd2: exc_pc = DmHaltAddr;
			2'd3: exc_pc = DmExceptionAddr;
			default: exc_pc = {csr_mtvec_i[31:8], 8'h00};
		endcase
	end
	assign pc_mux_internal = ((BranchPredictor && predict_branch_taken) && !pc_set_i ? 3'd5 : pc_mux_i);
	always @(*) begin : fetch_addr_mux
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (pc_mux_internal)
			3'd0: fetch_addr_n = {boot_addr_i[31:8], 8'h80};
			3'd1: fetch_addr_n = branch_target_ex_i;
			3'd2: fetch_addr_n = exc_pc;
			3'd3: fetch_addr_n = csr_mepc_i;
			3'd4: fetch_addr_n = csr_depc_i;
			3'd5: fetch_addr_n = (BranchPredictor ? predict_branch_pc : {boot_addr_i[31:8], 8'h80});
			default: fetch_addr_n = {boot_addr_i[31:8], 8'h80};
		endcase
	end
	assign csr_mtvec_init_o = (pc_mux_i == 3'd0) & pc_set_i;
	generate
		if (MemECC) begin : g_mem_ecc
			wire [1:0] ecc_err;
			wire [MemDataWidth - 1:0] instr_rdata_buf;
			prim_buf #(.Width(MemDataWidth)) u_prim_buf_instr_rdata(
				.in_i(instr_rdata_i),
				.out_o(instr_rdata_buf)
			);
			prim_secded_inv_39_32_dec u_instr_intg_dec(
				.data_i(instr_rdata_buf),
				.data_o(),
				.syndrome_o(),
				.err_o(ecc_err)
			);
			assign instr_intg_err = |ecc_err;
		end
		else begin : g_no_mem_ecc
			assign instr_intg_err = 1'b0;
		end
	endgenerate
	assign instr_err = instr_intg_err | instr_bus_err_i;
	assign instr_intg_err_o = instr_intg_err & instr_rvalid_i;
	assign prefetch_branch = branch_req | nt_branch_mispredict_i;
	assign prefetch_addr = (branch_req ? {fetch_addr_n[31:1], 1'b0} : nt_branch_addr_i);
	assign fetch_valid = fetch_valid_raw & ~nt_branch_mispredict_i;
	generate
		if (ICache) begin : gen_icache
			ibex_icache #(
				.ICacheECC(ICacheECC),
				.ResetAll(ResetAll),
				.BusSizeECC(BusSizeECC),
				.TagSizeECC(TagSizeECC),
				.LineSizeECC(LineSizeECC),
				.TweakInfection(ICacheTweakInfection)
			) icache_i(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.req_i(req_i),
				.branch_i(prefetch_branch),
				.addr_i(prefetch_addr),
				.ready_i(fetch_ready),
				.valid_o(fetch_valid_raw),
				.rdata_o(fetch_rdata),
				.addr_o(fetch_addr),
				.err_o(fetch_err),
				.err_plus2_o(fetch_err_plus2),
				.instr_req_o(instr_req_o),
				.instr_addr_o(instr_addr_o),
				.instr_gnt_i(instr_gnt_i),
				.instr_rvalid_i(instr_rvalid_i),
				.instr_rdata_i(instr_rdata_i[31:0]),
				.instr_err_i(instr_err),
				.ic_tag_req_o(ic_tag_req_o),
				.ic_tag_write_o(ic_tag_write_o),
				.ic_tag_addr_o(ic_tag_addr_o),
				.ic_tag_wdata_o(ic_tag_wdata_o),
				.ic_tag_rdata_i(ic_tag_rdata_i),
				.ic_data_req_o(ic_data_req_o),
				.ic_data_write_o(ic_data_write_o),
				.ic_data_addr_o(ic_data_addr_o),
				.ic_data_wdata_o(ic_data_wdata_o),
				.ic_data_rdata_i(ic_data_rdata_i),
				.ic_scr_key_valid_i(ic_scr_key_valid_i),
				.ic_scr_key_req_o(ic_scr_key_req_o),
				.icache_enable_i(icache_enable_i),
				.icache_inval_i(icache_inval_i),
				.busy_o(prefetch_busy),
				.ecc_error_o(icache_ecc_error_o)
			);
		end
		else begin : gen_prefetch_buffer
			ibex_prefetch_buffer #(.ResetAll(ResetAll)) prefetch_buffer_i(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.req_i(req_i),
				.branch_i(prefetch_branch),
				.addr_i(prefetch_addr),
				.ready_i(fetch_ready),
				.valid_o(fetch_valid_raw),
				.rdata_o(fetch_rdata),
				.addr_o(fetch_addr),
				.err_o(fetch_err),
				.err_plus2_o(fetch_err_plus2),
				.cheriot_force_uc_i(cheriot_force_uc),
				.instr_req_o(instr_req_o),
				.instr_addr_o(instr_addr_o),
				.instr_gnt_i(instr_gnt_i),
				.instr_rvalid_i(instr_rvalid_i),
				.instr_rdata_i(instr_rdata_i[31:0]),
				.instr_err_i(instr_err),
				.busy_o(prefetch_busy)
			);
			wire unused_icen;
			wire unused_icinv;
			wire unused_scr_key_valid;
			wire [(ibex_pkg_IC_NUM_WAYS * TagSizeECC) - 1:0] unused_tag_ram_input;
			wire [(ibex_pkg_IC_NUM_WAYS * LineSizeECC) - 1:0] unused_data_ram_input;
			assign unused_icen = icache_enable_i;
			assign unused_icinv = icache_inval_i;
			assign unused_tag_ram_input = ic_tag_rdata_i;
			assign unused_data_ram_input = ic_data_rdata_i;
			assign unused_scr_key_valid = ic_scr_key_valid_i;
			assign ic_tag_req_o = 'b0;
			assign ic_tag_write_o = 'b0;
			assign ic_tag_addr_o = 'b0;
			assign ic_tag_wdata_o = 'b0;
			assign ic_data_req_o = 'b0;
			assign ic_data_write_o = 'b0;
			assign ic_data_addr_o = 'b0;
			assign ic_data_wdata_o = 'b0;
			assign ic_scr_key_req_o = 'b0;
			assign icache_ecc_error_o = 'b0;
		end
	endgenerate
	assign unused_fetch_addr_n0 = fetch_addr_n[0];
	assign branch_req = pc_set_i | predict_branch_taken;
	assign pc_if_o = if_instr_addr;
	assign if_busy_o = prefetch_busy;
	assign if_instr_pmp_err = pmp_err_if_i | ((if_instr_addr[1] & ~instr_is_compressed) & pmp_err_if_plus2_i);
	assign if_instr_err = ((if_instr_bus_err | if_instr_pmp_err) | cheriot_acc_vio) | cheriot_bound_vio;
	assign if_instr_err_plus2 = (((if_instr_addr[1] & ~instr_is_compressed) & pmp_err_if_plus2_i) | fetch_err_plus2) & ~pmp_err_if_i;
	wire [33:0] instr_hdrm;
	wire hdrm_ge4;
	wire hdrm_ge2;
	wire hdrm_ok;
	wire base_ok;
	wire allow_all;
	assign allow_all = (pcc_cap_i[78-:32] == 0) & (pcc_cap_i[111-:33] == 33'h100000000);
	assign instr_hdrm = {1'b0, pcc_cap_i[111-:33]} - {2'b00, if_instr_addr};
	assign hdrm_ge4 = |instr_hdrm[32:2] & ~instr_hdrm[33];
	assign hdrm_ge2 = |instr_hdrm[32:1] & ~instr_hdrm[33];
	wire unused_hdrm_lsb;
	assign unused_hdrm_lsb = instr_hdrm[0];
	assign hdrm_ok = allow_all || (instr_is_compressed ? hdrm_ge2 : hdrm_ge4);
	assign base_ok = ~(if_instr_addr < pcc_cap_i[78-:32]);
	assign cheriot_bound_vio = (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & ~debug_mode_i) & (~base_ok || ~hdrm_ok);
	assign cheriot_force_uc = (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & ~allow_all) & (~base_ok | ~hdrm_ge4);
	assign cheriot_acc_vio = (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & ~debug_mode_i) & ((~pcc_cap_i[43] || ~pcc_cap_i[32]) || (pcc_cap_i[24-:3] != 0));
	wire flush_expanded;
	assign flush_expanded = pc_set_i & (pc_mux_i == 3'd2);
	ibex_compressed_decoder #(
		.RV32ZC(RV32ZC),
		.ResetAll(ResetAll),
		.BaseIsa(BaseIsa)
	) compressed_decoder_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.valid_i(fetch_valid & ~fetch_err),
		.id_in_ready_i(id_in_ready_i & ~pc_set_i),
		.instr_i(if_instr_rdata),
		.cheriot_enable_i(cheriot_enable_i),
		.instr_o(instr_decompressed),
		.is_compressed_o(instr_is_compressed),
		.gets_expanded_o(instr_gets_expanded),
		.flush_expanded_i(flush_expanded),
		.illegal_instr_o(illegal_c_insn)
	);
	generate
		if (DummyInstructions) begin : gen_dummy_instr
			wire insert_dummy_instr;
			wire dummy_instr_hold;
			wire [31:0] dummy_instr_data;
			assign dummy_instr_hold = instr_gets_expanded != 2'd0;
			ibex_dummy_instr #(
				.RndCnstLfsrSeed(RndCnstLfsrSeed),
				.RndCnstLfsrPerm(RndCnstLfsrPerm)
			) dummy_instr_i(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.dummy_instr_en_i(dummy_instr_en_i),
				.dummy_instr_mask_i(dummy_instr_mask_i),
				.dummy_instr_seed_en_i(dummy_instr_seed_en_i),
				.dummy_instr_seed_i(dummy_instr_seed_i),
				.dummy_instr_16regs_i(RV32E || ((BaseIsa == 32'sd1) && (cheriot_enable_i == ibex_pkg_IbexMuBiOn))),
				.fetch_valid_i(fetch_valid),
				.id_in_ready_i(id_in_ready_i),
				.insert_hold_i(dummy_instr_hold),
				.insert_dummy_instr_o(insert_dummy_instr),
				.dummy_instr_data_o(dummy_instr_data)
			);
			assign instr_out = (insert_dummy_instr ? dummy_instr_data : instr_decompressed);
			assign instr_is_compressed_out = (insert_dummy_instr ? 1'b0 : instr_is_compressed);
			assign instr_gets_expanded_out = (insert_dummy_instr ? 2'd0 : instr_gets_expanded);
			assign illegal_c_instr_out = (insert_dummy_instr ? 1'b0 : illegal_c_insn);
			assign instr_err_out = (insert_dummy_instr ? 1'b0 : if_instr_err);
			assign stall_dummy_instr = insert_dummy_instr;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					dummy_instr_id_o <= 1'b0;
				else if (if_id_pipe_reg_we)
					dummy_instr_id_o <= insert_dummy_instr;
		end
		else begin : gen_no_dummy_instr
			wire unused_dummy_en;
			wire [2:0] unused_dummy_mask;
			wire unused_dummy_seed_en;
			wire [31:0] unused_dummy_seed;
			assign unused_dummy_en = dummy_instr_en_i;
			assign unused_dummy_mask = dummy_instr_mask_i;
			assign unused_dummy_seed_en = dummy_instr_seed_en_i;
			assign unused_dummy_seed = dummy_instr_seed_i;
			assign instr_out = instr_decompressed;
			assign instr_is_compressed_out = instr_is_compressed;
			assign instr_gets_expanded_out = instr_gets_expanded;
			assign illegal_c_instr_out = illegal_c_insn;
			assign instr_err_out = if_instr_err;
			assign stall_dummy_instr = 1'b0;
			wire [1:1] sv2v_tmp_C8A0C;
			assign sv2v_tmp_C8A0C = 1'b0;
			always @(*) dummy_instr_id_o = sv2v_tmp_C8A0C;
		end
	endgenerate
	assign instr_valid_id_d = ((if_instr_valid & id_in_ready_i) & ~pc_set_i) | (instr_valid_id_q & ~instr_valid_clear_i);
	assign instr_new_id_d = (if_instr_valid & id_in_ready_i) & ~pc_set_i;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			instr_valid_id_q <= 1'b0;
			instr_new_id_q <= 1'b0;
		end
		else begin
			instr_valid_id_q <= instr_valid_id_d;
			instr_new_id_q <= instr_new_id_d;
		end
	assign instr_valid_id_o = instr_valid_id_q;
	assign instr_new_id_o = instr_new_id_q;
	assign if_id_pipe_reg_we = instr_new_id_d;
	generate
		if (ResetAll) begin : g_instr_rdata_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					instr_rdata_id_o <= 1'sb0;
					instr_rdata_alu_id_o <= 1'sb0;
					instr_fetch_err_o <= 1'sb0;
					instr_fetch_err_plus2_o <= 1'sb0;
					instr_rdata_c_id_o <= 1'sb0;
					instr_is_compressed_id_o <= 1'sb0;
					instr_expanded_id_o <= 1'sb0;
					illegal_c_insn_id_o <= 1'sb0;
					pc_id_o <= 1'sb0;
				end
				else if (if_id_pipe_reg_we) begin
					instr_rdata_id_o <= instr_out;
					instr_rdata_alu_id_o <= instr_out;
					instr_fetch_err_o <= instr_err_out;
					instr_fetch_err_plus2_o <= if_instr_err_plus2;
					instr_rdata_c_id_o <= if_instr_rdata[15:0];
					instr_is_compressed_id_o <= instr_is_compressed_out;
					instr_expanded_id_o <= if_instr_rdata[15:0];
					illegal_c_insn_id_o <= illegal_c_instr_out;
					pc_id_o <= pc_if_o;
				end
		end
		else begin : g_instr_rdata_nr
			always @(posedge clk_i)
				if (if_id_pipe_reg_we) begin
					instr_rdata_id_o <= instr_out;
					instr_rdata_alu_id_o <= instr_out;
					instr_fetch_err_o <= instr_err_out;
					instr_fetch_err_plus2_o <= if_instr_err_plus2;
					instr_rdata_c_id_o <= if_instr_rdata[15:0];
					instr_is_compressed_id_o <= instr_is_compressed_out;
					instr_expanded_id_o <= if_instr_rdata[15:0];
					illegal_c_insn_id_o <= illegal_c_instr_out;
					pc_id_o <= pc_if_o;
				end
		end
	endgenerate
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			instr_gets_expanded_id_o <= 2'd0;
		else if (flush_expanded)
			instr_gets_expanded_id_o <= 2'd0;
		else if (if_id_pipe_reg_we)
			instr_gets_expanded_id_o <= instr_gets_expanded_out;
	generate
		if (BaseIsa == 32'sd1) begin : gen_cheriot_vio_regs
			if (ResetAll) begin : g_cheriot_vio_ra
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni) begin
						instr_fetch_cheriot_acc_vio_o <= 1'sb0;
						instr_fetch_cheriot_bound_vio_o <= 1'sb0;
					end
					else if (if_id_pipe_reg_we) begin
						instr_fetch_cheriot_acc_vio_o <= cheriot_acc_vio;
						instr_fetch_cheriot_bound_vio_o <= cheriot_bound_vio;
					end
			end
			else begin : g_cheriot_vio_nr
				always @(posedge clk_i)
					if (if_id_pipe_reg_we) begin
						instr_fetch_cheriot_acc_vio_o <= cheriot_acc_vio;
						instr_fetch_cheriot_bound_vio_o <= cheriot_bound_vio;
					end
			end
		end
		else begin : gen_cheriot_vio_tieoff
			wire [1:1] sv2v_tmp_D9D09;
			assign sv2v_tmp_D9D09 = 1'b0;
			always @(*) instr_fetch_cheriot_acc_vio_o = sv2v_tmp_D9D09;
			wire [1:1] sv2v_tmp_A3CC8;
			assign sv2v_tmp_A3CC8 = 1'b0;
			always @(*) instr_fetch_cheriot_bound_vio_o = sv2v_tmp_A3CC8;
		end
		if (PCIncrCheck) begin : g_secure_pc
			wire [31:0] prev_instr_addr_incr;
			wire [31:0] prev_instr_addr_incr_buf;
			reg prev_instr_seq_q;
			wire prev_instr_seq_d;
			assign prev_instr_seq_d = ((((prev_instr_seq_q | instr_new_id_d) & ~branch_req) & ~if_instr_err) & ~stall_dummy_instr) & !(|{instr_gets_expanded == 2'd1, instr_gets_expanded == 2'd2});
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					prev_instr_seq_q <= 1'b0;
				else
					prev_instr_seq_q <= prev_instr_seq_d;
			assign prev_instr_addr_incr = pc_id_o + (instr_is_compressed_id_o ? 32'd2 : 32'd4);
			prim_buf #(.Width(32)) u_prev_instr_addr_incr_buf(
				.in_i(prev_instr_addr_incr),
				.out_o(prev_instr_addr_incr_buf)
			);
			assign pc_mismatch_alert_o = prev_instr_seq_q & (pc_if_o != prev_instr_addr_incr_buf);
		end
		else begin : g_no_secure_pc
			assign pc_mismatch_alert_o = 1'b0;
		end
		if (BranchPredictor) begin : g_branch_predictor
			reg [31:0] instr_skid_data_q;
			reg [31:0] instr_skid_addr_q;
			reg instr_skid_bp_taken_q;
			reg instr_skid_valid_q;
			wire instr_skid_valid_d;
			wire instr_skid_en;
			reg instr_bp_taken_q;
			wire instr_bp_taken_d;
			wire predict_branch_taken_raw;
			if (ResetAll) begin : g_bp_taken_ra
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						instr_bp_taken_q <= 1'sb0;
					else if (if_id_pipe_reg_we)
						instr_bp_taken_q <= instr_bp_taken_d;
			end
			else begin : g_bp_taken_nr
				always @(posedge clk_i)
					if (if_id_pipe_reg_we)
						instr_bp_taken_q <= instr_bp_taken_d;
			end
			assign instr_skid_en = ((predict_branch_taken & ~pc_set_i) & ~id_in_ready_i) & ~instr_skid_valid_q;
			assign instr_skid_valid_d = (((instr_skid_valid_q & ~id_in_ready_i) & ~stall_dummy_instr) & !(|{instr_gets_expanded == 2'd1, instr_gets_expanded == 2'd2})) | instr_skid_en;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					instr_skid_valid_q <= 1'b0;
				else
					instr_skid_valid_q <= instr_skid_valid_d;
			if (ResetAll) begin : g_instr_skid_ra
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni) begin
						instr_skid_bp_taken_q <= 1'sb0;
						instr_skid_data_q <= 1'sb0;
						instr_skid_addr_q <= 1'sb0;
					end
					else if (instr_skid_en) begin
						instr_skid_bp_taken_q <= predict_branch_taken;
						instr_skid_data_q <= fetch_rdata;
						instr_skid_addr_q <= fetch_addr;
					end
			end
			else begin : g_instr_skid_nr
				always @(posedge clk_i)
					if (instr_skid_en) begin
						instr_skid_bp_taken_q <= predict_branch_taken;
						instr_skid_data_q <= fetch_rdata;
						instr_skid_addr_q <= fetch_addr;
					end
			end
			ibex_branch_predict branch_predict_i(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.fetch_rdata_i(fetch_rdata),
				.fetch_pc_i(fetch_addr),
				.fetch_valid_i(fetch_valid),
				.predict_branch_taken_o(predict_branch_taken_raw),
				.predict_branch_pc_o(predict_branch_pc)
			);
			assign predict_branch_taken = (predict_branch_taken_raw & ~instr_skid_valid_q) & ~fetch_err;
			assign if_instr_valid = fetch_valid | (instr_skid_valid_q & ~nt_branch_mispredict_i);
			assign if_instr_rdata = (instr_skid_valid_q ? instr_skid_data_q : fetch_rdata);
			assign if_instr_addr = (instr_skid_valid_q ? instr_skid_addr_q : fetch_addr);
			assign if_instr_bus_err = ~instr_skid_valid_q & fetch_err;
			assign instr_bp_taken_d = (instr_skid_valid_q ? instr_skid_bp_taken_q : predict_branch_taken);
			assign fetch_ready = ((id_in_ready_i & ~stall_dummy_instr) & !(|{instr_gets_expanded == 2'd1, instr_gets_expanded == 2'd2})) & ~instr_skid_valid_q;
			assign instr_bp_taken_o = instr_bp_taken_q;
		end
		else begin : g_no_branch_predictor
			assign instr_bp_taken_o = 1'b0;
			assign predict_branch_taken = 1'b0;
			assign predict_branch_pc = 32'b00000000000000000000000000000000;
			assign if_instr_valid = fetch_valid;
			assign if_instr_rdata = fetch_rdata;
			assign if_instr_addr = fetch_addr;
			assign if_instr_bus_err = fetch_err;
			assign fetch_ready = (id_in_ready_i & ~stall_dummy_instr) & !(|{instr_gets_expanded == 2'd1, instr_gets_expanded == 2'd2});
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
module ibex_load_store_unit (
	clk_i,
	rst_ni,
	cheriot_enable_i,
	data_req_o,
	data_gnt_i,
	data_rvalid_i,
	data_bus_err_i,
	data_pmp_err_i,
	data_addr_o,
	data_we_o,
	data_be_o,
	data_wdata_o,
	data_tag_o,
	data_rdata_i,
	data_tag_i,
	lsu_we_i,
	lsu_is_cap_i,
	lsu_cheriot_err_i,
	lsu_type_i,
	lsu_wdata_i,
	lsu_wcap_i,
	lsu_lc_clrperm_i,
	lsu_sign_ext_i,
	lsu_rcap_o,
	lsu_rdata_o,
	lsu_rdata_valid_o,
	lsu_req_i,
	adder_result_ex_i,
	addr_incr_req_o,
	addr_last_o,
	lsu_req_done_o,
	lsu_resp_valid_o,
	load_err_o,
	load_resp_intg_err_o,
	store_err_o,
	store_resp_intg_err_o,
	lsu_err_is_cheriot_o,
	busy_o,
	perf_load_o,
	perf_store_o
);
	reg _sv2v_0;
	parameter integer BaseIsa = 32'sd0;
	parameter [0:0] MemECC = 1'b0;
	parameter [31:0] MemDataWidth = (MemECC ? 39 : 32);
	input wire clk_i;
	input wire rst_ni;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	output reg data_req_o;
	input wire data_gnt_i;
	input wire data_rvalid_i;
	input wire data_bus_err_i;
	input wire data_pmp_err_i;
	output wire [31:0] data_addr_o;
	output wire data_we_o;
	output wire [3:0] data_be_o;
	output wire [MemDataWidth - 1:0] data_wdata_o;
	output wire data_tag_o;
	input wire [MemDataWidth - 1:0] data_rdata_i;
	input wire data_tag_i;
	input wire lsu_we_i;
	input wire lsu_is_cap_i;
	input wire lsu_cheriot_err_i;
	input wire [1:0] lsu_type_i;
	input wire [31:0] lsu_wdata_i;
	localparam [31:0] ibex_cheriot_pkg_CBOUND_W = 9;
	localparam [31:0] ibex_cheriot_pkg_CEXP_W = 4;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_W = 6;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_W = 3;
	input wire [34:0] lsu_wcap_i;
	input wire [2:0] lsu_lc_clrperm_i;
	input wire lsu_sign_ext_i;
	output wire [34:0] lsu_rcap_o;
	output wire [31:0] lsu_rdata_o;
	output wire lsu_rdata_valid_o;
	input wire lsu_req_i;
	input wire [31:0] adder_result_ex_i;
	output reg addr_incr_req_o;
	output wire [31:0] addr_last_o;
	output wire lsu_req_done_o;
	output wire lsu_resp_valid_o;
	output wire load_err_o;
	output wire load_resp_intg_err_o;
	output wire store_err_o;
	output wire store_resp_intg_err_o;
	output wire lsu_err_is_cheriot_o;
	output wire busy_o;
	output reg perf_load_o;
	output reg perf_store_o;
	wire [31:0] data_addr;
	wire [31:0] data_addr_w_aligned;
	reg [31:0] addr_last_q;
	wire [31:0] addr_last_d;
	reg addr_update;
	reg ctrl_update;
	reg rdata_update;
	reg [31:8] rdata_q;
	reg [1:0] rdata_offset_q;
	reg [1:0] data_type_q;
	reg data_sign_ext_q;
	reg data_we_q;
	wire [1:0] data_offset;
	reg [3:0] data_be;
	reg [31:0] data_wdata_data;
	reg data_wdata_tag;
	reg [31:0] data_rdata_ext;
	reg [31:0] rdata_w_ext;
	reg [31:0] rdata_h_ext;
	reg [31:0] rdata_b_ext;
	wire split_misaligned_access;
	reg handle_misaligned_q;
	reg handle_misaligned_d;
	reg pmp_err_q;
	reg pmp_err_d;
	reg lsu_err_q;
	reg lsu_err_d;
	reg lsu_intg_err_q;
	reg lsu_intg_err_d;
	wire data_intg_err;
	wire data_or_pmp_err;
	reg resp_is_cap_q;
	reg cheriot_err_d;
	reg cheriot_err_q;
	reg [2:0] resp_lc_clrperm_q;
	reg lsu_go;
	reg lsu_go_goodcap;
	wire cpu_req_erred;
	wire cpu_req_valid;
	reg [3:0] ls_fsm_cs;
	reg [3:0] ls_fsm_ns;
	reg [2:0] cap_rx_fsm_q;
	reg [2:0] cap_rx_fsm_d;
	reg cap_lsw_err_q;
	reg [31:0] cap_lsw_data_q;
	reg cap_lsw_tag_q;
	assign data_addr = adder_result_ex_i;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	assign data_offset = (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & lsu_is_cap_i ? 2'b00 : data_addr[1:0]);
	always @(*) begin
		if (_sv2v_0)
			;
		if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & lsu_is_cap_i)
			data_be = 4'b1111;
		else
			(* full_case, parallel_case *)
			case (lsu_type_i)
				2'b00:
					if (!handle_misaligned_q)
						(* full_case, parallel_case *)
						case (data_offset)
							2'b00: data_be = 4'b1111;
							2'b01: data_be = 4'b1110;
							2'b10: data_be = 4'b1100;
							2'b11: data_be = 4'b1000;
							default: data_be = 4'b1111;
						endcase
					else
						(* full_case, parallel_case *)
						case (data_offset)
							2'b00: data_be = 4'b0000;
							2'b01: data_be = 4'b0001;
							2'b10: data_be = 4'b0011;
							2'b11: data_be = 4'b0111;
							default: data_be = 4'b1111;
						endcase
				2'b01:
					if (!handle_misaligned_q)
						(* full_case, parallel_case *)
						case (data_offset)
							2'b00: data_be = 4'b0011;
							2'b01: data_be = 4'b0110;
							2'b10: data_be = 4'b1100;
							2'b11: data_be = 4'b1000;
							default: data_be = 4'b1111;
						endcase
					else
						data_be = 4'b0001;
				2'b10, 2'b11:
					(* full_case, parallel_case *)
					case (data_offset)
						2'b00: data_be = 4'b0001;
						2'b01: data_be = 4'b0010;
						2'b10: data_be = 4'b0100;
						2'b11: data_be = 4'b1000;
						default: data_be = 4'b1111;
					endcase
				default: data_be = 4'b1111;
			endcase
	end
	reg [31:0] wdata_int;
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (data_offset)
			2'b00: wdata_int = lsu_wdata_i;
			2'b01: wdata_int = {lsu_wdata_i[23:0], lsu_wdata_i[31:24]};
			2'b10: wdata_int = {lsu_wdata_i[15:0], lsu_wdata_i[31:16]};
			2'b11: wdata_int = {lsu_wdata_i[7:0], lsu_wdata_i[31:8]};
			default: wdata_int = lsu_wdata_i;
		endcase
	end
	localparam [31:0] ibex_cheriot_pkg_REGCAP_W = 35;
	function automatic [32:0] ibex_cheriot_pkg_cheriot_cap_to_mem;
		input reg [34:0] cap;
		reg [34:0] cap_bits;
		reg [1:0] unused_cap_corr;
		begin
			cap_bits = cap;
			unused_cap_corr = cap_bits[34:33];
			ibex_cheriot_pkg_cheriot_cap_to_mem = cap_bits[32:0];
		end
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & lsu_is_cap_i) begin
			if (lsu_we_i & (ls_fsm_cs == 4'd6))
				{data_wdata_tag, data_wdata_data} = ibex_cheriot_pkg_cheriot_cap_to_mem(lsu_wcap_i);
			else if (lsu_we_i)
				{data_wdata_tag, data_wdata_data} = {lsu_wcap_i[32], lsu_wdata_i};
			else
				{data_wdata_tag, data_wdata_data} = {1'b1, lsu_wdata_i};
		end
		else
			{data_wdata_tag, data_wdata_data} = {1'b0, wdata_int};
	end
	wire [1:0] unused_lsu_wcap_cor;
	assign unused_lsu_wcap_cor = lsu_wcap_i[34-:2];
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			rdata_q <= 1'sb0;
		else if (rdata_update)
			rdata_q <= data_rdata_i[31:8];
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			rdata_offset_q <= 2'h0;
			data_type_q <= 2'h0;
			data_sign_ext_q <= 1'b0;
			data_we_q <= 1'b0;
		end
		else if (ctrl_update) begin
			rdata_offset_q <= data_offset;
			data_type_q <= lsu_type_i;
			data_sign_ext_q <= lsu_sign_ext_i;
			data_we_q <= lsu_we_i;
		end
	assign addr_last_d = (addr_incr_req_o ? data_addr_w_aligned : data_addr);
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			addr_last_q <= 1'sb0;
		else if (addr_update)
			addr_last_q <= addr_last_d;
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (rdata_offset_q)
			2'b00: rdata_w_ext = data_rdata_i[31:0];
			2'b01: rdata_w_ext = {data_rdata_i[7:0], rdata_q[31:8]};
			2'b10: rdata_w_ext = {data_rdata_i[15:0], rdata_q[31:16]};
			2'b11: rdata_w_ext = {data_rdata_i[23:0], rdata_q[31:24]};
			default: rdata_w_ext = data_rdata_i[31:0];
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (rdata_offset_q)
			2'b00:
				if (!data_sign_ext_q)
					rdata_h_ext = {16'h0000, data_rdata_i[15:0]};
				else
					rdata_h_ext = {{16 {data_rdata_i[15]}}, data_rdata_i[15:0]};
			2'b01:
				if (!data_sign_ext_q)
					rdata_h_ext = {16'h0000, data_rdata_i[23:8]};
				else
					rdata_h_ext = {{16 {data_rdata_i[23]}}, data_rdata_i[23:8]};
			2'b10:
				if (!data_sign_ext_q)
					rdata_h_ext = {16'h0000, data_rdata_i[31:16]};
				else
					rdata_h_ext = {{16 {data_rdata_i[31]}}, data_rdata_i[31:16]};
			2'b11:
				if (!data_sign_ext_q)
					rdata_h_ext = {16'h0000, data_rdata_i[7:0], rdata_q[31:24]};
				else
					rdata_h_ext = {{16 {data_rdata_i[7]}}, data_rdata_i[7:0], rdata_q[31:24]};
			default: rdata_h_ext = {16'h0000, data_rdata_i[15:0]};
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (rdata_offset_q)
			2'b00:
				if (!data_sign_ext_q)
					rdata_b_ext = {24'h000000, data_rdata_i[7:0]};
				else
					rdata_b_ext = {{24 {data_rdata_i[7]}}, data_rdata_i[7:0]};
			2'b01:
				if (!data_sign_ext_q)
					rdata_b_ext = {24'h000000, data_rdata_i[15:8]};
				else
					rdata_b_ext = {{24 {data_rdata_i[15]}}, data_rdata_i[15:8]};
			2'b10:
				if (!data_sign_ext_q)
					rdata_b_ext = {24'h000000, data_rdata_i[23:16]};
				else
					rdata_b_ext = {{24 {data_rdata_i[23]}}, data_rdata_i[23:16]};
			2'b11:
				if (!data_sign_ext_q)
					rdata_b_ext = {24'h000000, data_rdata_i[31:24]};
				else
					rdata_b_ext = {{24 {data_rdata_i[31]}}, data_rdata_i[31:24]};
			default: rdata_b_ext = {24'h000000, data_rdata_i[7:0]};
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (data_type_q)
			2'b00: data_rdata_ext = rdata_w_ext;
			2'b01: data_rdata_ext = rdata_h_ext;
			2'b10, 2'b11: data_rdata_ext = rdata_b_ext;
			default: data_rdata_ext = rdata_w_ext;
		endcase
	end
	generate
		if (MemECC) begin : g_mem_rdata_ecc
			wire [1:0] ecc_err;
			wire [MemDataWidth - 1:0] data_rdata_buf;
			prim_buf #(.Width(MemDataWidth)) u_prim_buf_instr_rdata(
				.in_i(data_rdata_i),
				.out_o(data_rdata_buf)
			);
			prim_secded_inv_39_32_dec u_data_intg_dec(
				.data_i(data_rdata_buf),
				.data_o(),
				.syndrome_o(),
				.err_o(ecc_err)
			);
			assign data_intg_err = |ecc_err;
		end
		else begin : g_no_mem_data_ecc
			assign data_intg_err = 1'b0;
		end
	endgenerate
	assign split_misaligned_access = ((lsu_type_i == 2'b00) && (data_offset != 2'b00)) || ((lsu_type_i == 2'b01) && (data_offset == 2'b11));
	generate
		if (BaseIsa == 32'sd1) begin : gen_cheriot_req
			assign cpu_req_valid = lsu_req_i & ~((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & lsu_cheriot_err_i);
			assign cpu_req_erred = (lsu_req_i & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & lsu_cheriot_err_i;
		end
		else begin : gen_no_cheriot_req
			assign cpu_req_valid = lsu_req_i;
			assign cpu_req_erred = 1'b0;
			wire unused_lsu_cheriot_err;
			assign unused_lsu_cheriot_err = lsu_cheriot_err_i;
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		ls_fsm_ns = ls_fsm_cs;
		data_req_o = 1'b0;
		addr_incr_req_o = 1'b0;
		handle_misaligned_d = handle_misaligned_q;
		pmp_err_d = pmp_err_q;
		lsu_err_d = lsu_err_q;
		lsu_intg_err_d = lsu_intg_err_q;
		cheriot_err_d = cheriot_err_q & ((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn));
		addr_update = 1'b0;
		ctrl_update = 1'b0;
		rdata_update = 1'b0;
		perf_load_o = 1'b0;
		perf_store_o = 1'b0;
		lsu_go = 1'b0;
		lsu_go_goodcap = 1'b0;
		(* full_case, parallel_case *)
		case (ls_fsm_cs)
			4'd0: begin
				pmp_err_d = 1'b0;
				cheriot_err_d = 1'b0;
				if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & cpu_req_erred) begin
					data_req_o = 1'b0;
					cheriot_err_d = 1'b1;
					ctrl_update = 1'b1;
					addr_update = 1'b1;
					pmp_err_d = 1'b0;
					lsu_err_d = 1'b0;
					lsu_intg_err_d = 1'b0;
					perf_load_o = 1'b0;
					lsu_go = 1'b1;
					ls_fsm_ns = 4'd0;
				end
				else if ((((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & cpu_req_valid) & lsu_is_cap_i) begin
					data_req_o = 1'b1;
					cheriot_err_d = 1'b0;
					pmp_err_d = data_pmp_err_i;
					lsu_err_d = 1'b0;
					lsu_intg_err_d = 1'b0;
					perf_load_o = ~lsu_we_i;
					perf_store_o = lsu_we_i;
					lsu_go = 1'b1;
					lsu_go_goodcap = 1'b1;
					if (data_gnt_i) begin
						ctrl_update = 1'b1;
						addr_update = 1'b1;
						ls_fsm_ns = 4'd6;
					end
					else
						ls_fsm_ns = 4'd5;
				end
				else if (cpu_req_valid) begin
					data_req_o = 1'b1;
					cheriot_err_d = 1'b0;
					pmp_err_d = data_pmp_err_i;
					lsu_err_d = 1'b0;
					lsu_intg_err_d = 1'b0;
					perf_load_o = ~lsu_we_i;
					perf_store_o = lsu_we_i;
					lsu_go = 1'b1;
					if (data_gnt_i) begin
						ctrl_update = 1'b1;
						addr_update = 1'b1;
						handle_misaligned_d = split_misaligned_access;
						ls_fsm_ns = (split_misaligned_access ? 4'd2 : 4'd0);
					end
					else
						ls_fsm_ns = (split_misaligned_access ? 4'd1 : 4'd3);
				end
			end
			4'd1: begin
				data_req_o = 1'b1;
				if (data_gnt_i || pmp_err_q) begin
					addr_update = 1'b1;
					ctrl_update = 1'b1;
					handle_misaligned_d = 1'b1;
					ls_fsm_ns = 4'd2;
				end
			end
			4'd2: begin
				data_req_o = 1'b1;
				addr_incr_req_o = 1'b1;
				if (data_rvalid_i || pmp_err_q) begin
					pmp_err_d = data_pmp_err_i;
					lsu_err_d = data_bus_err_i | pmp_err_q;
					lsu_intg_err_d = data_intg_err & data_rvalid_i;
					rdata_update = ~data_we_q;
					ls_fsm_ns = (data_gnt_i ? 4'd0 : 4'd3);
					addr_update = data_gnt_i & ~(data_bus_err_i | pmp_err_q);
					handle_misaligned_d = ~data_gnt_i;
				end
				else if (data_gnt_i) begin
					ls_fsm_ns = 4'd4;
					handle_misaligned_d = 1'b0;
				end
			end
			4'd3: begin
				addr_incr_req_o = handle_misaligned_q;
				data_req_o = 1'b1;
				if (data_gnt_i || pmp_err_q) begin
					ctrl_update = 1'b1;
					addr_update = ~lsu_err_q;
					ls_fsm_ns = 4'd0;
					handle_misaligned_d = 1'b0;
				end
			end
			4'd4: begin
				addr_incr_req_o = 1'b1;
				if (data_rvalid_i) begin
					pmp_err_d = data_pmp_err_i;
					lsu_err_d = data_bus_err_i;
					lsu_intg_err_d = data_intg_err;
					addr_update = ~data_bus_err_i;
					rdata_update = ~data_we_q;
					ls_fsm_ns = 4'd0;
				end
			end
			4'd5:
				if (cheriot_enable_i == ibex_pkg_IbexMuBiOn) begin
					addr_incr_req_o = 1'b0;
					data_req_o = 1'b1;
					if (data_gnt_i) begin
						ls_fsm_ns = 4'd6;
						ctrl_update = 1'b1;
						addr_update = 1'b1;
					end
				end
				else
					ls_fsm_ns = 4'd0;
			4'd6:
				if (cheriot_enable_i == ibex_pkg_IbexMuBiOn) begin
					addr_incr_req_o = 1'b1;
					data_req_o = 1'b1;
					if (data_rvalid_i)
						lsu_intg_err_d = data_intg_err;
					if (data_gnt_i && (data_rvalid_i || (cap_rx_fsm_q == 3'd2)))
						ls_fsm_ns = 4'd0;
					else if (data_gnt_i)
						ls_fsm_ns = 4'd7;
				end
				else
					ls_fsm_ns = 4'd0;
			4'd7:
				if (cheriot_enable_i == ibex_pkg_IbexMuBiOn) begin
					addr_incr_req_o = 1'b1;
					data_req_o = 1'b0;
					if (data_rvalid_i) begin
						lsu_intg_err_d = data_intg_err;
						ls_fsm_ns = 4'd0;
					end
				end
				else
					ls_fsm_ns = 4'd0;
			default: ls_fsm_ns = 4'd0;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		cap_rx_fsm_d = cap_rx_fsm_q;
		(* full_case, parallel_case *)
		case (cap_rx_fsm_q)
			3'd0:
				if (((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) & lsu_go_goodcap)
					cap_rx_fsm_d = 3'd1;
			3'd1:
				if (data_rvalid_i)
					cap_rx_fsm_d = 3'd2;
			3'd2:
				if (data_rvalid_i && lsu_go_goodcap)
					cap_rx_fsm_d = 3'd1;
				else if (data_rvalid_i)
					cap_rx_fsm_d = 3'd0;
			default: cap_rx_fsm_d = 3'd0;
		endcase
	end
	wire lsu_req_done;
	assign lsu_req_done = (lsu_go | (ls_fsm_cs != 4'd0)) & (ls_fsm_ns == 4'd0);
	assign lsu_req_done_o = lsu_req_done;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			ls_fsm_cs <= 4'd0;
			handle_misaligned_q <= 1'sb0;
			pmp_err_q <= 1'sb0;
			lsu_err_q <= 1'sb0;
			lsu_intg_err_q <= 1'b0;
			resp_is_cap_q <= 1'b0;
			resp_lc_clrperm_q <= 1'sb0;
			cheriot_err_q <= 1'b0;
			cap_rx_fsm_q <= 3'd0;
			cap_lsw_err_q <= 1'b0;
			cap_lsw_data_q <= 1'sb0;
			cap_lsw_tag_q <= 1'b0;
		end
		else begin
			ls_fsm_cs <= ls_fsm_ns;
			handle_misaligned_q <= handle_misaligned_d;
			pmp_err_q <= pmp_err_d;
			lsu_err_q <= lsu_err_d;
			lsu_intg_err_q <= lsu_intg_err_d;
			cheriot_err_q <= cheriot_err_d;
			cap_rx_fsm_q <= cap_rx_fsm_d;
			if (lsu_go) begin
				resp_is_cap_q <= lsu_is_cap_i;
				resp_lc_clrperm_q <= lsu_lc_clrperm_i;
			end
			if (((((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) && (cap_rx_fsm_q == 3'd1)) && data_rvalid_i) && ~data_we_q) begin
				cap_lsw_data_q <= data_rdata_i[31:0];
				cap_lsw_tag_q <= data_tag_i;
			end
			if ((((BaseIsa == 32'sd1) & (cheriot_enable_i == ibex_pkg_IbexMuBiOn)) && (cap_rx_fsm_q == 3'd1)) && data_rvalid_i)
				cap_lsw_err_q <= data_bus_err_i;
		end
	wire all_resp;
	assign lsu_resp_valid_o = all_resp & (ls_fsm_cs == 4'd0);
	assign lsu_rdata_valid_o = (((((ls_fsm_cs == 4'd0) & data_rvalid_i) & ~data_or_pmp_err) & ~data_we_q) & ~data_intg_err) & ~lsu_intg_err_q;
	function automatic [5:0] sv2v_cast_4142A;
		input reg [5:0] inp;
		sv2v_cast_4142A = inp;
	endfunction
	function automatic [2:0] sv2v_cast_582E4;
		input reg [2:0] inp;
		sv2v_cast_582E4 = inp;
	endfunction
	function automatic [3:0] sv2v_cast_9125C;
		input reg [3:0] inp;
		sv2v_cast_9125C = inp;
	endfunction
	function automatic [8:0] sv2v_cast_69C01;
		input reg [8:0] inp;
		sv2v_cast_69C01 = inp;
	endfunction
	localparam [34:0] ibex_cheriot_pkg_NULL_CAP = {4'b0000, sv2v_cast_4142A(1'sb0), sv2v_cast_582E4(1'sb0), sv2v_cast_9125C(1'sb0), sv2v_cast_69C01(1'sb0), sv2v_cast_69C01(1'sb0)};
	localparam [31:0] ibex_cheriot_pkg_BASE_LO = 0;
	localparam [31:0] ibex_cheriot_pkg_TOP_LO = ibex_cheriot_pkg_BASE_LO + ibex_cheriot_pkg_CBOUND_W;
	localparam [31:0] ibex_cheriot_pkg_CEXP_LO = ibex_cheriot_pkg_TOP_LO + ibex_cheriot_pkg_CBOUND_W;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_LO = ibex_cheriot_pkg_CEXP_LO + ibex_cheriot_pkg_CEXP_W;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_LO = ibex_cheriot_pkg_OTYPE_LO + ibex_cheriot_pkg_OTYPE_W;
	localparam [2:0] ibex_cheriot_pkg_OTYPE_UNSEALED = 3'd0;
	localparam [31:0] ibex_cheriot_pkg_RSVD_LO = ibex_cheriot_pkg_CPERMS_LO + ibex_cheriot_pkg_CPERMS_W;
	function automatic [1:0] ibex_cheriot_pkg_cheriot_compute_corrections;
		input reg [8:0] top;
		input reg [8:0] base;
		input reg [8:0] addr;
		reg top_hi;
		reg addr_hi;
		begin
			top_hi = top < base;
			addr_hi = addr < base;
			ibex_cheriot_pkg_cheriot_compute_corrections = {top_hi ^ addr_hi, addr_hi};
		end
	endfunction
	localparam [3:0] ibex_cheriot_pkg_MAXCEXP = 4'd15;
	localparam [31:0] ibex_cheriot_pkg_EXP_W = 5;
	localparam [4:0] ibex_cheriot_pkg_MAXEXP = 5'd24;
	function automatic [4:0] ibex_cheriot_pkg_cheriot_expand_exp;
		input reg [3:0] cexp;
		ibex_cheriot_pkg_cheriot_expand_exp = (cexp == ibex_cheriot_pkg_MAXCEXP ? ibex_cheriot_pkg_MAXEXP : {1'b0, cexp});
	endfunction
	function automatic [5:0] ibex_cheriot_pkg_cheriot_mask_loaded_cperms;
		input reg [5:0] cperms_in;
		input reg [2:0] clrperm;
		input reg valid_in;
		input reg sealed;
		reg [5:0] cperms_out;
		reg clr_gl;
		reg clr_lg;
		reg clr_sdlm;
		reg unused_ctag;
		begin
			unused_ctag = clrperm[2];
			clr_gl = clrperm[0] & valid_in;
			clr_lg = (clrperm[0] & valid_in) & ~sealed;
			clr_sdlm = (clrperm[1] & valid_in) & ~sealed;
			cperms_out = cperms_in;
			cperms_out[5] = cperms_in[5] & ~clr_gl;
			if (cperms_in[4:3] == 2'b11) begin
				cperms_out[0] = cperms_in[0] & ~clr_lg;
				cperms_out[1] = cperms_in[1] & ~clr_sdlm;
				cperms_out[4:2] = (clr_sdlm ? 3'b101 : cperms_in[4:2]);
			end
			else if (cperms_in[4:2] == 3'b101) begin
				cperms_out[0] = cperms_in[0] & ~clr_lg;
				cperms_out[1] = cperms_in[1] & ~clr_sdlm;
			end
			else if (cperms_in[4:0] == 5'b10000)
				cperms_out[4:0] = (clr_sdlm ? 5'h00 : cperms_in[4:0]);
			else if (cperms_in[4:2] == 3'b100) begin
				cperms_out[4] = ~(clr_sdlm & ~cperms_in[1]);
				cperms_out[0] = cperms_in[0] & ~clr_sdlm;
			end
			else if (cperms_in[4:3] == 2'b01) begin
				cperms_out[0] = cperms_in[0] & ~clr_lg;
				cperms_out[1] = cperms_in[1] & ~clr_sdlm;
			end
			ibex_cheriot_pkg_cheriot_mask_loaded_cperms = cperms_out;
		end
	endfunction
	function automatic [8:0] sv2v_cast_1CF2E;
		input reg [8:0] inp;
		sv2v_cast_1CF2E = inp;
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_mem_to_cap;
		input reg [32:0] cap_mw;
		input reg [32:0] addr33;
		input reg [2:0] clrperm;
		reg [34:0] cap;
		reg [4:0] exp5;
		reg [5:0] cperms_mem;
		reg [8:0] addrmi9;
		reg sealed;
		reg valid_in;
		begin
			valid_in = cap_mw[32] & addr33[32];
			cap[32] = valid_in & ~clrperm[2];
			cap[8-:ibex_cheriot_pkg_CBOUND_W] = cap_mw[ibex_cheriot_pkg_BASE_LO+:ibex_cheriot_pkg_CBOUND_W];
			cap[17-:9] = cap_mw[ibex_cheriot_pkg_TOP_LO+:ibex_cheriot_pkg_CBOUND_W];
			cap[21-:4] = cap_mw[ibex_cheriot_pkg_CEXP_LO+:ibex_cheriot_pkg_CEXP_W];
			cap[24-:3] = cap_mw[ibex_cheriot_pkg_OTYPE_LO+:ibex_cheriot_pkg_OTYPE_W];
			sealed = cap[24-:3] != ibex_cheriot_pkg_OTYPE_UNSEALED;
			cperms_mem = cap_mw[ibex_cheriot_pkg_CPERMS_LO+:ibex_cheriot_pkg_CPERMS_W];
			cap[30-:6] = ibex_cheriot_pkg_cheriot_mask_loaded_cperms(cperms_mem, clrperm, cap[32], sealed);
			exp5 = ibex_cheriot_pkg_cheriot_expand_exp(cap[21-:4]);
			addrmi9 = sv2v_cast_1CF2E(addr33[31:0] >> exp5);
			cap[34-:2] = ibex_cheriot_pkg_cheriot_compute_corrections(cap[17-:9], cap[8-:ibex_cheriot_pkg_CBOUND_W], addrmi9);
			cap[31] = cap_mw[ibex_cheriot_pkg_RSVD_LO];
			ibex_cheriot_pkg_cheriot_mem_to_cap = cap;
		end
	endfunction
	generate
		if (BaseIsa == 32'sd1) begin : gen_memcap_rd
			assign data_or_pmp_err = ((lsu_err_q | data_bus_err_i) | pmp_err_q) | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & (cheriot_err_q | (resp_is_cap_q & cap_lsw_err_q)));
			assign all_resp = (data_rvalid_i | pmp_err_q) | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_err_q);
			assign lsu_rdata_o = ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & resp_is_cap_q ? cap_lsw_data_q : data_rdata_ext);
			assign lsu_rcap_o = ((((((cheriot_enable_i == ibex_pkg_IbexMuBiOn) && resp_is_cap_q) && data_rvalid_i) && (cap_rx_fsm_q == 3'd2)) && !data_or_pmp_err) && !(data_intg_err || lsu_intg_err_q) ? ibex_cheriot_pkg_cheriot_mem_to_cap({data_tag_i, data_rdata_i[31:0]}, {cap_lsw_tag_q, cap_lsw_data_q}, resp_lc_clrperm_q) : ibex_cheriot_pkg_NULL_CAP);
		end
		else begin : gen_no_cap_rd
			assign data_or_pmp_err = (lsu_err_q | data_bus_err_i) | pmp_err_q;
			assign all_resp = data_rvalid_i | pmp_err_q;
			assign lsu_rdata_o = data_rdata_ext;
			assign lsu_rcap_o = ibex_cheriot_pkg_NULL_CAP;
			wire unused_cap_rd_sigs;
			assign unused_cap_rd_sigs = ^{resp_lc_clrperm_q, cheriot_err_q, cap_lsw_err_q, cap_lsw_data_q, cap_lsw_tag_q, data_tag_i, resp_is_cap_q};
		end
	endgenerate
	assign data_addr_w_aligned = {data_addr[31:2], 2'b00};
	assign data_addr_o = data_addr_w_aligned;
	assign data_we_o = lsu_we_i;
	assign data_be_o = data_be;
	generate
		if (MemECC) begin : g_mem_wdata_ecc
			prim_secded_inv_39_32_enc u_data_gen(
				.data_i(data_wdata_data),
				.data_o(data_wdata_o)
			);
		end
		else begin : g_no_mem_wdata_ecc
			assign data_wdata_o = data_wdata_data;
		end
	endgenerate
	assign data_tag_o = data_wdata_tag;
	assign addr_last_o = addr_last_q;
	assign load_err_o = (data_or_pmp_err & ~data_we_q) & lsu_resp_valid_o;
	assign store_err_o = (data_or_pmp_err & data_we_q) & lsu_resp_valid_o;
	assign load_resp_intg_err_o = ((data_intg_err | lsu_intg_err_q) & data_rvalid_i) & ~data_we_q;
	assign store_resp_intg_err_o = (data_intg_err & data_rvalid_i) & data_we_q;
	generate
		if (BaseIsa == 32'sd1) begin : gen_cheriot_err
			assign lsu_err_is_cheriot_o = (cheriot_enable_i == ibex_pkg_IbexMuBiOn) & cheriot_err_q;
		end
		else begin : gen_no_cheriot_err
			assign lsu_err_is_cheriot_o = 1'b0;
		end
	endgenerate
	assign busy_o = ls_fsm_cs != 4'd0;
	initial _sv2v_0 = 0;
endmodule
module ibex_multdiv_fast (
	clk_i,
	rst_ni,
	mult_en_i,
	div_en_i,
	mult_sel_i,
	div_sel_i,
	operator_i,
	signed_mode_i,
	op_a_i,
	op_b_i,
	alu_adder_ext_i,
	alu_adder_i,
	equal_to_zero_i,
	data_ind_timing_i,
	alu_operand_a_o,
	alu_operand_b_o,
	imd_val_q_i,
	imd_val_d_o,
	imd_val_we_o,
	multdiv_ready_id_i,
	multdiv_result_o,
	valid_o
);
	reg _sv2v_0;
	parameter integer RV32M = 32'sd2;
	input wire clk_i;
	input wire rst_ni;
	input wire mult_en_i;
	input wire div_en_i;
	input wire mult_sel_i;
	input wire div_sel_i;
	input wire [1:0] operator_i;
	input wire [1:0] signed_mode_i;
	input wire [31:0] op_a_i;
	input wire [31:0] op_b_i;
	input wire [33:0] alu_adder_ext_i;
	input wire [31:0] alu_adder_i;
	input wire equal_to_zero_i;
	input wire data_ind_timing_i;
	output reg [32:0] alu_operand_a_o;
	output reg [32:0] alu_operand_b_o;
	input wire [67:0] imd_val_q_i;
	output wire [67:0] imd_val_d_o;
	output wire [1:0] imd_val_we_o;
	input wire multdiv_ready_id_i;
	output wire [31:0] multdiv_result_o;
	output wire valid_o;
	wire signed [34:0] mac_res_signed;
	wire [34:0] mac_res_ext;
	reg [33:0] accum;
	reg sign_a;
	reg sign_b;
	reg mult_valid;
	wire signed_mult;
	reg [33:0] mac_res_d;
	reg [33:0] op_remainder_d;
	wire [33:0] mac_res;
	wire div_sign_a;
	wire div_sign_b;
	reg is_greater_equal;
	wire div_change_sign;
	wire rem_change_sign;
	wire [31:0] one_shift;
	wire [31:0] op_denominator_q;
	reg [31:0] op_numerator_q;
	reg [31:0] op_quotient_q;
	reg [31:0] op_denominator_d;
	reg [31:0] op_numerator_d;
	reg [31:0] op_quotient_d;
	wire [31:0] next_remainder;
	wire [32:0] next_quotient;
	wire [31:0] res_adder_h;
	reg div_valid;
	reg [4:0] div_counter_q;
	reg [4:0] div_counter_d;
	wire multdiv_en;
	reg mult_hold;
	reg div_hold;
	reg div_by_zero_d;
	reg div_by_zero_q;
	wire mult_en_internal;
	wire div_en_internal;
	wire sva_mul_fsm_idle;
	reg [2:0] md_state_q;
	reg [2:0] md_state_d;
	wire unused_mult_sel_i;
	assign unused_mult_sel_i = mult_sel_i;
	assign mult_en_internal = mult_en_i & ~mult_hold;
	assign div_en_internal = div_en_i & ~div_hold;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			div_counter_q <= 1'sb0;
			md_state_q <= 3'd0;
			op_numerator_q <= 1'sb0;
			op_quotient_q <= 1'sb0;
			div_by_zero_q <= 1'sb0;
		end
		else if (div_en_internal) begin
			div_counter_q <= div_counter_d;
			op_numerator_q <= op_numerator_d;
			op_quotient_q <= op_quotient_d;
			md_state_q <= md_state_d;
			div_by_zero_q <= div_by_zero_d;
		end
	assign multdiv_en = mult_en_internal | div_en_internal;
	assign imd_val_d_o[34+:34] = (div_sel_i ? op_remainder_d : mac_res_d);
	assign imd_val_we_o[0] = multdiv_en;
	assign imd_val_d_o[0+:34] = {2'b00, op_denominator_d};
	assign imd_val_we_o[1] = div_en_internal;
	assign op_denominator_q = imd_val_q_i[31-:32];
	wire [1:0] unused_imd_val;
	assign unused_imd_val = imd_val_q_i[33-:2];
	wire unused_mac_res_ext;
	assign unused_mac_res_ext = mac_res_ext[34];
	assign signed_mult = signed_mode_i != 2'b00;
	assign multdiv_result_o = (div_sel_i ? imd_val_q_i[65-:32] : mac_res_d[31:0]);
	generate
		if (RV32M == 32'sd3) begin : gen_mult_single_cycle
			reg mult_state_q;
			reg mult_state_d;
			wire signed [33:0] mult1_res;
			wire signed [33:0] mult2_res;
			wire signed [33:0] mult3_res;
			wire [33:0] mult1_res_uns;
			wire [33:32] unused_mult1_res_uns;
			wire [15:0] mult1_op_a;
			wire [15:0] mult1_op_b;
			wire [15:0] mult2_op_a;
			wire [15:0] mult2_op_b;
			reg [15:0] mult3_op_a;
			reg [15:0] mult3_op_b;
			wire mult1_sign_a;
			wire mult1_sign_b;
			wire mult2_sign_a;
			wire mult2_sign_b;
			reg mult3_sign_a;
			reg mult3_sign_b;
			reg [33:0] summand1;
			reg [33:0] summand2;
			reg [33:0] summand3;
			assign mult1_res = $signed({mult1_sign_a, mult1_op_a}) * $signed({mult1_sign_b, mult1_op_b});
			assign mult2_res = $signed({mult2_sign_a, mult2_op_a}) * $signed({mult2_sign_b, mult2_op_b});
			assign mult3_res = $signed({mult3_sign_a, mult3_op_a}) * $signed({mult3_sign_b, mult3_op_b});
			assign mac_res_signed = ($signed(summand1) + $signed(summand2)) + $signed(summand3);
			assign mult1_res_uns = $unsigned(mult1_res);
			assign mac_res_ext = $unsigned(mac_res_signed);
			assign mac_res = mac_res_ext[33:0];
			wire [1:1] sv2v_tmp_5ADA8;
			assign sv2v_tmp_5ADA8 = signed_mode_i[0] & op_a_i[31];
			always @(*) sign_a = sv2v_tmp_5ADA8;
			wire [1:1] sv2v_tmp_C5449;
			assign sv2v_tmp_C5449 = signed_mode_i[1] & op_b_i[31];
			always @(*) sign_b = sv2v_tmp_C5449;
			assign mult1_sign_a = 1'b0;
			assign mult1_sign_b = 1'b0;
			assign mult1_op_a = op_a_i[15:0];
			assign mult1_op_b = op_b_i[15:0];
			assign mult2_sign_a = 1'b0;
			assign mult2_sign_b = sign_b;
			assign mult2_op_a = op_a_i[15:0];
			assign mult2_op_b = op_b_i[31:16];
			wire [18:1] sv2v_tmp_6FF3F;
			assign sv2v_tmp_6FF3F = imd_val_q_i[67-:18];
			always @(*) accum[17:0] = sv2v_tmp_6FF3F;
			wire [16:1] sv2v_tmp_A7770;
			assign sv2v_tmp_A7770 = {16 {signed_mult & imd_val_q_i[67]}};
			always @(*) accum[33:18] = sv2v_tmp_A7770;
			always @(*) begin
				if (_sv2v_0)
					;
				mult3_sign_a = sign_a;
				mult3_sign_b = 1'b0;
				mult3_op_a = op_a_i[31:16];
				mult3_op_b = op_b_i[15:0];
				summand1 = {18'h00000, mult1_res_uns[31:16]};
				summand2 = $unsigned(mult2_res);
				summand3 = $unsigned(mult3_res);
				mac_res_d = {2'b00, mac_res[15:0], mult1_res_uns[15:0]};
				mult_valid = mult_en_i;
				mult_state_d = 1'd0;
				mult_hold = 1'b0;
				(* full_case, parallel_case *)
				case (mult_state_q)
					1'd0:
						if (operator_i != 2'd0) begin
							mac_res_d = mac_res;
							mult_valid = 1'b0;
							mult_state_d = 1'd1;
						end
						else
							mult_hold = ~multdiv_ready_id_i;
					1'd1: begin
						mult3_sign_a = sign_a;
						mult3_sign_b = sign_b;
						mult3_op_a = op_a_i[31:16];
						mult3_op_b = op_b_i[31:16];
						mac_res_d = mac_res;
						summand1 = 1'sb0;
						summand2 = accum;
						summand3 = $unsigned(mult3_res);
						mult_state_d = 1'd0;
						mult_valid = 1'b1;
						mult_hold = ~multdiv_ready_id_i;
					end
					default: mult_state_d = 1'd0;
				endcase
			end
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					mult_state_q <= 1'd0;
				else if (mult_en_internal)
					mult_state_q <= mult_state_d;
			assign unused_mult1_res_uns = mult1_res_uns[33:32];
			assign sva_mul_fsm_idle = mult_state_q == 1'd0;
		end
		else begin : gen_mult_fast
			reg [15:0] mult_op_a;
			reg [15:0] mult_op_b;
			reg [1:0] mult_state_q;
			reg [1:0] mult_state_d;
			assign mac_res_signed = ($signed({sign_a, mult_op_a}) * $signed({sign_b, mult_op_b})) + $signed(accum);
			assign mac_res_ext = $unsigned(mac_res_signed);
			assign mac_res = mac_res_ext[33:0];
			always @(*) begin
				if (_sv2v_0)
					;
				mult_op_a = op_a_i[15:0];
				mult_op_b = op_b_i[15:0];
				sign_a = 1'b0;
				sign_b = 1'b0;
				accum = imd_val_q_i[34+:34];
				mac_res_d = mac_res;
				mult_state_d = mult_state_q;
				mult_valid = 1'b0;
				mult_hold = 1'b0;
				(* full_case, parallel_case *)
				case (mult_state_q)
					2'd0: begin
						mult_op_a = op_a_i[15:0];
						mult_op_b = op_b_i[15:0];
						sign_a = 1'b0;
						sign_b = 1'b0;
						accum = 1'sb0;
						mac_res_d = mac_res;
						mult_state_d = 2'd1;
					end
					2'd1: begin
						mult_op_a = op_a_i[15:0];
						mult_op_b = op_b_i[31:16];
						sign_a = 1'b0;
						sign_b = signed_mode_i[1] & op_b_i[31];
						accum = {18'b000000000000000000, imd_val_q_i[65-:16]};
						if (operator_i == 2'd0)
							mac_res_d = {2'b00, mac_res[15:0], imd_val_q_i[49-:16]};
						else
							mac_res_d = mac_res;
						mult_state_d = 2'd2;
					end
					2'd2: begin
						mult_op_a = op_a_i[31:16];
						mult_op_b = op_b_i[15:0];
						sign_a = signed_mode_i[0] & op_a_i[31];
						sign_b = 1'b0;
						if (operator_i == 2'd0) begin
							accum = {18'b000000000000000000, imd_val_q_i[65-:16]};
							mac_res_d = {2'b00, mac_res[15:0], imd_val_q_i[49-:16]};
							mult_valid = 1'b1;
							mult_state_d = 2'd0;
							mult_hold = ~multdiv_ready_id_i;
						end
						else begin
							accum = imd_val_q_i[34+:34];
							mac_res_d = mac_res;
							mult_state_d = 2'd3;
						end
					end
					2'd3: begin
						mult_op_a = op_a_i[31:16];
						mult_op_b = op_b_i[31:16];
						sign_a = signed_mode_i[0] & op_a_i[31];
						sign_b = signed_mode_i[1] & op_b_i[31];
						accum[17:0] = imd_val_q_i[67-:18];
						accum[33:18] = {16 {signed_mult & imd_val_q_i[67]}};
						mac_res_d = mac_res;
						mult_valid = 1'b1;
						mult_state_d = 2'd0;
						mult_hold = ~multdiv_ready_id_i;
					end
					default: mult_state_d = 2'd0;
				endcase
			end
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					mult_state_q <= 2'd0;
				else if (mult_en_internal)
					mult_state_q <= mult_state_d;
			assign sva_mul_fsm_idle = mult_state_q == 2'd0;
		end
	endgenerate
	assign res_adder_h = alu_adder_ext_i[32:1];
	wire [1:0] unused_alu_adder_ext;
	assign unused_alu_adder_ext = {alu_adder_ext_i[33], alu_adder_ext_i[0]};
	assign next_remainder = (is_greater_equal ? res_adder_h[31:0] : imd_val_q_i[65-:32]);
	assign next_quotient = (is_greater_equal ? {1'b0, op_quotient_q} | {1'b0, one_shift} : {1'b0, op_quotient_q});
	assign one_shift = 32'b00000000000000000000000000000001 << div_counter_q;
	always @(*) begin
		if (_sv2v_0)
			;
		if ((imd_val_q_i[65] ^ op_denominator_q[31]) == 1'b0)
			is_greater_equal = res_adder_h[31] == 1'b0;
		else
			is_greater_equal = imd_val_q_i[65];
	end
	assign div_sign_a = op_a_i[31] & signed_mode_i[0];
	assign div_sign_b = op_b_i[31] & signed_mode_i[1];
	assign div_change_sign = (div_sign_a ^ div_sign_b) & ~div_by_zero_q;
	assign rem_change_sign = div_sign_a;
	always @(*) begin
		if (_sv2v_0)
			;
		div_counter_d = div_counter_q - 5'h01;
		op_remainder_d = imd_val_q_i[34+:34];
		op_quotient_d = op_quotient_q;
		md_state_d = md_state_q;
		op_numerator_d = op_numerator_q;
		op_denominator_d = op_denominator_q;
		alu_operand_a_o = 33'h000000001;
		alu_operand_b_o = {~op_b_i, 1'b1};
		div_valid = 1'b0;
		div_hold = 1'b0;
		div_by_zero_d = div_by_zero_q;
		(* full_case, parallel_case *)
		case (md_state_q)
			3'd0: begin
				if (operator_i == 2'd2) begin
					op_remainder_d = 1'sb1;
					md_state_d = (!data_ind_timing_i && equal_to_zero_i ? 3'd6 : 3'd1);
					div_by_zero_d = equal_to_zero_i;
				end
				else begin
					op_remainder_d = {2'b00, op_a_i};
					md_state_d = (!data_ind_timing_i && equal_to_zero_i ? 3'd6 : 3'd1);
				end
				alu_operand_a_o = 33'h000000001;
				alu_operand_b_o = {~op_b_i, 1'b1};
				div_counter_d = 5'd31;
			end
			3'd1: begin
				op_quotient_d = 1'sb0;
				op_numerator_d = (div_sign_a ? alu_adder_i : op_a_i);
				md_state_d = 3'd2;
				div_counter_d = 5'd31;
				alu_operand_a_o = 33'h000000001;
				alu_operand_b_o = {~op_a_i, 1'b1};
			end
			3'd2: begin
				op_remainder_d = {33'h000000000, op_numerator_q[31]};
				op_denominator_d = (div_sign_b ? alu_adder_i : op_b_i);
				md_state_d = 3'd3;
				div_counter_d = 5'd31;
				alu_operand_a_o = 33'h000000001;
				alu_operand_b_o = {~op_b_i, 1'b1};
			end
			3'd3: begin
				op_remainder_d = {1'b0, next_remainder[31:0], op_numerator_q[div_counter_d]};
				op_quotient_d = next_quotient[31:0];
				md_state_d = (div_counter_q == 5'd1 ? 3'd4 : 3'd3);
				alu_operand_a_o = {imd_val_q_i[65-:32], 1'b1};
				alu_operand_b_o = {~op_denominator_q[31:0], 1'b1};
			end
			3'd4: begin
				if (operator_i == 2'd2)
					op_remainder_d = {1'b0, next_quotient};
				else
					op_remainder_d = {2'b00, next_remainder[31:0]};
				alu_operand_a_o = {imd_val_q_i[65-:32], 1'b1};
				alu_operand_b_o = {~op_denominator_q[31:0], 1'b1};
				md_state_d = 3'd5;
			end
			3'd5: begin
				md_state_d = 3'd6;
				if (operator_i == 2'd2)
					op_remainder_d = (div_change_sign ? {2'h0, alu_adder_i} : imd_val_q_i[34+:34]);
				else
					op_remainder_d = (rem_change_sign ? {2'h0, alu_adder_i} : imd_val_q_i[34+:34]);
				alu_operand_a_o = 33'h000000001;
				alu_operand_b_o = {~imd_val_q_i[65-:32], 1'b1};
			end
			3'd6: begin
				md_state_d = 3'd0;
				div_hold = ~multdiv_ready_id_i;
				div_valid = 1'b1;
			end
			default: md_state_d = 3'd0;
		endcase
	end
	assign valid_o = mult_valid | div_valid;
	wire unused_sva_mul_fsm_idle;
	assign unused_sva_mul_fsm_idle = sva_mul_fsm_idle;
	initial _sv2v_0 = 0;
endmodule
module ibex_multdiv_slow (
	clk_i,
	rst_ni,
	mult_en_i,
	div_en_i,
	mult_sel_i,
	div_sel_i,
	operator_i,
	signed_mode_i,
	op_a_i,
	op_b_i,
	alu_adder_ext_i,
	alu_adder_i,
	equal_to_zero_i,
	data_ind_timing_i,
	alu_operand_a_o,
	alu_operand_b_o,
	imd_val_q_i,
	imd_val_d_o,
	imd_val_we_o,
	multdiv_ready_id_i,
	multdiv_result_o,
	valid_o
);
	reg _sv2v_0;
	input wire clk_i;
	input wire rst_ni;
	input wire mult_en_i;
	input wire div_en_i;
	input wire mult_sel_i;
	input wire div_sel_i;
	input wire [1:0] operator_i;
	input wire [1:0] signed_mode_i;
	input wire [31:0] op_a_i;
	input wire [31:0] op_b_i;
	input wire [33:0] alu_adder_ext_i;
	input wire [31:0] alu_adder_i;
	input wire equal_to_zero_i;
	input wire data_ind_timing_i;
	output reg [32:0] alu_operand_a_o;
	output reg [32:0] alu_operand_b_o;
	input wire [67:0] imd_val_q_i;
	output wire [67:0] imd_val_d_o;
	output wire [1:0] imd_val_we_o;
	input wire multdiv_ready_id_i;
	output wire [31:0] multdiv_result_o;
	output wire valid_o;
	reg [2:0] md_state_q;
	reg [2:0] md_state_d;
	wire [32:0] accum_window_q;
	reg [32:0] accum_window_d;
	wire unused_imd_val0;
	wire [1:0] unused_imd_val1;
	wire [32:0] res_adder_l;
	wire [32:0] res_adder_h;
	reg [4:0] multdiv_count_q;
	reg [4:0] multdiv_count_d;
	reg [32:0] op_b_shift_q;
	reg [32:0] op_b_shift_d;
	reg [32:0] op_a_shift_q;
	reg [32:0] op_a_shift_d;
	wire [32:0] op_a_ext;
	wire [32:0] op_b_ext;
	wire [32:0] one_shift;
	wire [32:0] op_a_bw_pp;
	wire [32:0] op_a_bw_last_pp;
	wire [31:0] b_0;
	wire sign_a;
	wire sign_b;
	wire [32:0] next_quotient;
	wire [31:0] next_remainder;
	wire [31:0] op_numerator_q;
	reg [31:0] op_numerator_d;
	wire is_greater_equal;
	wire div_change_sign;
	wire rem_change_sign;
	reg div_by_zero_d;
	reg div_by_zero_q;
	reg multdiv_hold;
	wire multdiv_en;
	assign res_adder_l = alu_adder_ext_i[32:0];
	assign res_adder_h = alu_adder_ext_i[33:1];
	assign imd_val_d_o[34+:34] = {1'b0, accum_window_d};
	assign imd_val_we_o[0] = ~multdiv_hold;
	assign accum_window_q = imd_val_q_i[66-:33];
	assign unused_imd_val0 = imd_val_q_i[67];
	assign imd_val_d_o[0+:34] = {2'b00, op_numerator_d};
	assign imd_val_we_o[1] = multdiv_en;
	assign op_numerator_q = imd_val_q_i[31-:32];
	assign unused_imd_val1 = imd_val_q_i[33-:2];
	always @(*) begin
		if (_sv2v_0)
			;
		alu_operand_a_o = accum_window_q;
		(* full_case, parallel_case *)
		case (operator_i)
			2'd0: alu_operand_b_o = op_a_bw_pp;
			2'd1: alu_operand_b_o = (md_state_q == 3'd4 ? op_a_bw_last_pp : op_a_bw_pp);
			2'd2, 2'd3:
				(* full_case, parallel_case *)
				case (md_state_q)
					3'd0: begin
						alu_operand_a_o = 33'h000000001;
						alu_operand_b_o = {~op_b_i, 1'b1};
					end
					3'd1: begin
						alu_operand_a_o = 33'h000000001;
						alu_operand_b_o = {~op_a_i, 1'b1};
					end
					3'd2: begin
						alu_operand_a_o = 33'h000000001;
						alu_operand_b_o = {~op_b_i, 1'b1};
					end
					3'd5: begin
						alu_operand_a_o = 33'h000000001;
						alu_operand_b_o = {~accum_window_q[31:0], 1'b1};
					end
					default: begin
						alu_operand_a_o = {accum_window_q[31:0], 1'b1};
						alu_operand_b_o = {~op_b_shift_q[31:0], 1'b1};
					end
				endcase
			default: begin
				alu_operand_a_o = accum_window_q;
				alu_operand_b_o = {~op_b_shift_q[31:0], 1'b1};
			end
		endcase
	end
	assign b_0 = {32 {op_b_shift_q[0]}};
	assign op_a_bw_pp = {~(op_a_shift_q[32] & op_b_shift_q[0]), op_a_shift_q[31:0] & b_0};
	assign op_a_bw_last_pp = {op_a_shift_q[32] & op_b_shift_q[0], ~(op_a_shift_q[31:0] & b_0)};
	assign sign_a = op_a_i[31] & signed_mode_i[0];
	assign sign_b = op_b_i[31] & signed_mode_i[1];
	assign op_a_ext = {sign_a, op_a_i};
	assign op_b_ext = {sign_b, op_b_i};
	assign is_greater_equal = (accum_window_q[31] == op_b_shift_q[31] ? ~res_adder_h[31] : accum_window_q[31]);
	assign one_shift = 33'b000000000000000000000000000000001 << multdiv_count_q;
	assign next_remainder = (is_greater_equal ? res_adder_h[31:0] : accum_window_q[31:0]);
	assign next_quotient = (is_greater_equal ? op_a_shift_q | one_shift : op_a_shift_q);
	assign div_change_sign = (sign_a ^ sign_b) & ~div_by_zero_q;
	assign rem_change_sign = sign_a;
	always @(*) begin
		if (_sv2v_0)
			;
		multdiv_count_d = multdiv_count_q;
		accum_window_d = accum_window_q;
		op_b_shift_d = op_b_shift_q;
		op_a_shift_d = op_a_shift_q;
		op_numerator_d = op_numerator_q;
		md_state_d = md_state_q;
		multdiv_hold = 1'b0;
		div_by_zero_d = div_by_zero_q;
		if (mult_sel_i || div_sel_i)
			(* full_case, parallel_case *)
			case (md_state_q)
				3'd0: begin
					(* full_case, parallel_case *)
					case (operator_i)
						2'd0: begin
							op_a_shift_d = op_a_ext << 1;
							accum_window_d = {~(op_a_ext[32] & op_b_i[0]), op_a_ext[31:0] & {32 {op_b_i[0]}}};
							op_b_shift_d = op_b_ext >> 1;
							md_state_d = (!data_ind_timing_i && ((op_b_ext >> 1) == 0) ? 3'd4 : 3'd3);
						end
						2'd1: begin
							op_a_shift_d = op_a_ext;
							accum_window_d = {1'b1, ~(op_a_ext[32] & op_b_i[0]), op_a_ext[31:1] & {31 {op_b_i[0]}}};
							op_b_shift_d = op_b_ext >> 1;
							md_state_d = 3'd3;
						end
						2'd2: begin
							accum_window_d = {33 {1'b1}};
							md_state_d = (!data_ind_timing_i && equal_to_zero_i ? 3'd6 : 3'd1);
							div_by_zero_d = equal_to_zero_i;
						end
						2'd3: begin
							accum_window_d = op_a_ext;
							md_state_d = (!data_ind_timing_i && equal_to_zero_i ? 3'd6 : 3'd1);
						end
						default:
							;
					endcase
					multdiv_count_d = 5'd31;
				end
				3'd1: begin
					op_a_shift_d = 1'sb0;
					op_numerator_d = (sign_a ? alu_adder_i : op_a_i);
					md_state_d = 3'd2;
				end
				3'd2: begin
					accum_window_d = {32'h00000000, op_numerator_q[31]};
					op_b_shift_d = (sign_b ? {1'b0, alu_adder_i} : {1'b0, op_b_i});
					md_state_d = 3'd3;
				end
				3'd3: begin
					multdiv_count_d = multdiv_count_q - 5'h01;
					(* full_case, parallel_case *)
					case (operator_i)
						2'd0: begin
							accum_window_d = res_adder_l;
							op_a_shift_d = op_a_shift_q << 1;
							op_b_shift_d = op_b_shift_q >> 1;
							md_state_d = ((!data_ind_timing_i && (op_b_shift_d == 0)) || (multdiv_count_q == 5'd1) ? 3'd4 : 3'd3);
						end
						2'd1: begin
							accum_window_d = res_adder_h;
							op_a_shift_d = op_a_shift_q;
							op_b_shift_d = op_b_shift_q >> 1;
							md_state_d = (multdiv_count_q == 5'd1 ? 3'd4 : 3'd3);
						end
						2'd2, 2'd3: begin
							accum_window_d = {next_remainder[31:0], op_numerator_q[multdiv_count_d]};
							op_a_shift_d = next_quotient;
							md_state_d = (multdiv_count_q == 5'd1 ? 3'd4 : 3'd3);
						end
						default:
							;
					endcase
				end
				3'd4:
					(* full_case, parallel_case *)
					case (operator_i)
						2'd0: begin
							accum_window_d = res_adder_l;
							md_state_d = 3'd0;
							multdiv_hold = ~multdiv_ready_id_i;
						end
						2'd1: begin
							accum_window_d = res_adder_l;
							md_state_d = 3'd0;
							md_state_d = 3'd0;
							multdiv_hold = ~multdiv_ready_id_i;
						end
						2'd2: begin
							accum_window_d = next_quotient;
							md_state_d = 3'd5;
						end
						2'd3: begin
							accum_window_d = {1'b0, next_remainder[31:0]};
							md_state_d = 3'd5;
						end
						default:
							;
					endcase
				3'd5: begin
					md_state_d = 3'd6;
					(* full_case, parallel_case *)
					case (operator_i)
						2'd2: accum_window_d = (div_change_sign ? {1'b0, alu_adder_i} : accum_window_q);
						2'd3: accum_window_d = (rem_change_sign ? {1'b0, alu_adder_i} : accum_window_q);
						default:
							;
					endcase
				end
				3'd6: begin
					md_state_d = 3'd0;
					multdiv_hold = ~multdiv_ready_id_i;
				end
				default: md_state_d = 3'd0;
			endcase
	end
	assign multdiv_en = (mult_en_i | div_en_i) & ~multdiv_hold;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			multdiv_count_q <= 5'h00;
			op_b_shift_q <= 33'h000000000;
			op_a_shift_q <= 33'h000000000;
			md_state_q <= 3'd0;
			div_by_zero_q <= 1'b0;
		end
		else if (multdiv_en) begin
			multdiv_count_q <= multdiv_count_d;
			op_b_shift_q <= op_b_shift_d;
			op_a_shift_q <= op_a_shift_d;
			md_state_q <= md_state_d;
			div_by_zero_q <= div_by_zero_d;
		end
	assign valid_o = (md_state_q == 3'd6) | ((md_state_q == 3'd4) & ((operator_i == 2'd0) | (operator_i == 2'd1)));
	assign multdiv_result_o = (div_en_i ? accum_window_q[31:0] : res_adder_l[31:0]);
	initial _sv2v_0 = 0;
endmodule
module ibex_prefetch_buffer (
	clk_i,
	rst_ni,
	req_i,
	branch_i,
	addr_i,
	ready_i,
	valid_o,
	rdata_o,
	addr_o,
	err_o,
	err_plus2_o,
	cheriot_force_uc_i,
	instr_req_o,
	instr_gnt_i,
	instr_addr_o,
	instr_rdata_i,
	instr_err_i,
	instr_rvalid_i,
	busy_o
);
	parameter [0:0] ResetAll = 1'b0;
	input wire clk_i;
	input wire rst_ni;
	input wire req_i;
	input wire branch_i;
	input wire [31:0] addr_i;
	input wire ready_i;
	output wire valid_o;
	output wire [31:0] rdata_o;
	output wire [31:0] addr_o;
	output wire err_o;
	output wire err_plus2_o;
	input wire cheriot_force_uc_i;
	output wire instr_req_o;
	input wire instr_gnt_i;
	output wire [31:0] instr_addr_o;
	input wire [31:0] instr_rdata_i;
	input wire instr_err_i;
	input wire instr_rvalid_i;
	output wire busy_o;
	localparam [31:0] NUM_REQS = 2;
	wire valid_new_req;
	wire valid_req;
	wire valid_req_d;
	reg valid_req_q;
	wire discard_req_d;
	reg discard_req_q;
	wire [1:0] rdata_outstanding_n;
	wire [1:0] rdata_outstanding_s;
	reg [1:0] rdata_outstanding_q;
	wire [1:0] branch_discard_n;
	wire [1:0] branch_discard_s;
	reg [1:0] branch_discard_q;
	wire [1:0] rdata_outstanding_rev;
	wire [31:0] stored_addr_d;
	reg [31:0] stored_addr_q;
	wire stored_addr_en;
	wire [31:0] fetch_addr_q;
	wire [31:0] fetch_base_d;
	reg [31:0] fetch_base_q;
	wire fetch_inc_d;
	reg fetch_inc_q;
	wire fetch_addr_en;
	wire [31:0] instr_addr;
	wire [31:0] instr_addr_w_aligned;
	wire fifo_valid;
	wire [31:0] fifo_addr;
	wire fifo_ready;
	wire fifo_clear;
	wire [1:0] fifo_busy;
	assign busy_o = |rdata_outstanding_q | instr_req_o;
	assign fifo_clear = branch_i;
	genvar _gv_i_30;
	generate
		for (_gv_i_30 = 0; _gv_i_30 < NUM_REQS; _gv_i_30 = _gv_i_30 + 1) begin : gen_rd_rev
			localparam i = _gv_i_30;
			assign rdata_outstanding_rev[i] = rdata_outstanding_q[1 - i];
		end
	endgenerate
	assign fifo_ready = ~&(fifo_busy | rdata_outstanding_rev);
	ibex_fetch_fifo #(
		.NUM_REQS(NUM_REQS),
		.ResetAll(ResetAll)
	) fifo_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.clear_i(fifo_clear),
		.busy_o(fifo_busy),
		.in_valid_i(fifo_valid),
		.in_addr_i(fifo_addr),
		.in_rdata_i(instr_rdata_i),
		.in_err_i(instr_err_i),
		.cheriot_force_uc_i(cheriot_force_uc_i),
		.out_valid_o(valid_o),
		.out_ready_i(ready_i),
		.out_rdata_o(rdata_o),
		.out_addr_o(addr_o),
		.out_err_o(err_o),
		.out_err_plus2_o(err_plus2_o)
	);
	assign valid_new_req = (req_i & (fifo_ready | branch_i)) & ~rdata_outstanding_q[1];
	assign valid_req = valid_req_q | valid_new_req;
	assign valid_req_d = valid_req & ~instr_gnt_i;
	assign discard_req_d = valid_req_q & (branch_i | discard_req_q);
	assign stored_addr_en = (valid_new_req & ~valid_req_q) & ~instr_gnt_i;
	assign stored_addr_d = instr_addr;
	generate
		if (ResetAll) begin : g_stored_addr_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					stored_addr_q <= 1'sb0;
				else if (stored_addr_en)
					stored_addr_q <= stored_addr_d;
		end
		else begin : g_stored_addr_nr
			always @(posedge clk_i)
				if (stored_addr_en)
					stored_addr_q <= stored_addr_d;
		end
	endgenerate
	assign fetch_addr_en = branch_i | (valid_new_req & ~valid_req_q);
	assign fetch_base_d = (branch_i ? addr_i : {fetch_addr_q[31:2], 2'b00});
	assign fetch_inc_d = valid_new_req & ~valid_req_q;
	assign fetch_addr_q[1:0] = fetch_base_q[1:0];
	genvar _gv_g_1;
	generate
		for (_gv_g_1 = 0; _gv_g_1 < 5; _gv_g_1 = _gv_g_1 + 1) begin : g_fetch_increment
			localparam g = _gv_g_1;
			localparam signed [31:0] Lo = 2 + (6 * g);
			wire carry;
			if (g == 0) begin : g_first
				assign carry = fetch_inc_q;
			end
			else begin : g_upper
				assign carry = fetch_inc_q & (&fetch_base_q[Lo - 1:2]);
			end
			assign fetch_addr_q[Lo+:6] = fetch_base_q[Lo+:6] + {5'b00000, carry};
		end
		if (ResetAll) begin : g_fetch_addr_ra
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					fetch_base_q <= 1'sb0;
					fetch_inc_q <= 1'b0;
				end
				else if (fetch_addr_en) begin
					fetch_base_q <= fetch_base_d;
					fetch_inc_q <= fetch_inc_d;
				end
		end
		else begin : g_fetch_addr_nr
			always @(posedge clk_i)
				if (fetch_addr_en) begin
					fetch_base_q <= fetch_base_d;
					fetch_inc_q <= fetch_inc_d;
				end
		end
	endgenerate
	assign instr_addr = (valid_req_q ? stored_addr_q : (branch_i ? addr_i : fetch_addr_q));
	assign instr_addr_w_aligned = {instr_addr[31:2], 2'b00};
	genvar _gv_i_31;
	generate
		for (_gv_i_31 = 0; _gv_i_31 < NUM_REQS; _gv_i_31 = _gv_i_31 + 1) begin : g_outstanding_reqs
			localparam i = _gv_i_31;
			if (i == 0) begin : g_req0
				assign rdata_outstanding_n[i] = (valid_req & instr_gnt_i) | rdata_outstanding_q[i];
				assign branch_discard_n[i] = (((valid_req & instr_gnt_i) & discard_req_d) | (branch_i & rdata_outstanding_q[i])) | branch_discard_q[i];
			end
			else begin : g_reqtop
				assign rdata_outstanding_n[i] = ((valid_req & instr_gnt_i) & rdata_outstanding_q[i - 1]) | rdata_outstanding_q[i];
				assign branch_discard_n[i] = ((((valid_req & instr_gnt_i) & discard_req_d) & rdata_outstanding_q[i - 1]) | (branch_i & rdata_outstanding_q[i])) | branch_discard_q[i];
			end
		end
	endgenerate
	assign rdata_outstanding_s = (instr_rvalid_i ? {1'b0, rdata_outstanding_n[1:1]} : rdata_outstanding_n);
	assign branch_discard_s = (instr_rvalid_i ? {1'b0, branch_discard_n[1:1]} : branch_discard_n);
	assign fifo_valid = instr_rvalid_i & ~branch_discard_q[0];
	assign fifo_addr = addr_i;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			valid_req_q <= 1'b0;
			discard_req_q <= 1'b0;
			rdata_outstanding_q <= 'b0;
			branch_discard_q <= 'b0;
		end
		else begin
			valid_req_q <= valid_req_d;
			discard_req_q <= discard_req_d;
			rdata_outstanding_q <= rdata_outstanding_s;
			branch_discard_q <= branch_discard_s;
		end
	assign instr_req_o = valid_req;
	assign instr_addr_o = instr_addr_w_aligned;
endmodule
module ibex_pmp (
	csr_pmp_cfg_i,
	csr_pmp_addr_i,
	csr_pmp_mseccfg_i,
	debug_mode_i,
	priv_mode_i,
	pmp_req_addr_i,
	pmp_req_type_i,
	pmp_req_err_o
);
	reg _sv2v_0;
	parameter [31:0] DmBaseAddr = 32'h1a110000;
	parameter [31:0] DmAddrMask = 32'h00000fff;
	parameter [31:0] PMPGranularity = 0;
	parameter [31:0] PMPNumChan = 2;
	parameter [31:0] PMPNumRegions = 4;
	input wire [(PMPNumRegions * 6) - 1:0] csr_pmp_cfg_i;
	localparam [31:0] ibex_pkg_PMP_ADDR_MSB = 33;
	input wire [(PMPNumRegions * 34) - 1:0] csr_pmp_addr_i;
	input wire [2:0] csr_pmp_mseccfg_i;
	input wire debug_mode_i;
	input wire [(PMPNumChan * 2) - 1:0] priv_mode_i;
	input wire [(PMPNumChan * 34) - 1:0] pmp_req_addr_i;
	input wire [(PMPNumChan * 2) - 1:0] pmp_req_type_i;
	output wire [0:PMPNumChan - 1] pmp_req_err_o;
	wire [ibex_pkg_PMP_ADDR_MSB:0] region_start_addr [0:PMPNumRegions - 1];
	localparam [31:0] ibex_pkg_PMP_ADDR_LSB = 2;
	wire [ibex_pkg_PMP_ADDR_MSB:PMPGranularity + ibex_pkg_PMP_ADDR_LSB] region_addr_mask [0:PMPNumRegions - 1];
	wire [(PMPNumChan * PMPNumRegions) - 1:0] region_match_gt;
	wire [(PMPNumChan * PMPNumRegions) - 1:0] region_match_lt;
	wire [(PMPNumChan * PMPNumRegions) - 1:0] region_match_eq;
	reg [(PMPNumChan * PMPNumRegions) - 1:0] region_match_all;
	wire [(PMPNumChan * PMPNumRegions) - 1:0] region_basic_perm_check;
	wire [(PMPNumChan * PMPNumRegions) - 1:0] region_perm_check;
	wire [PMPNumChan - 1:0] access_fault_check_res;
	wire [PMPNumChan - 1:0] debug_mode_allowed_access;
	function automatic mml_perm_check;
		input reg [5:0] region_csr_pmp_cfg;
		input reg [1:0] pmp_req_type;
		input reg [1:0] priv_mode;
		input reg permission_check;
		reg result;
		reg unused_cfg;
		begin
			result = 1'b0;
			unused_cfg = |region_csr_pmp_cfg[4-:2];
			if (!region_csr_pmp_cfg[0] && region_csr_pmp_cfg[1])
				(* full_case, parallel_case *)
				case ({region_csr_pmp_cfg[5], region_csr_pmp_cfg[2]})
					2'b00: result = (pmp_req_type == 2'b10) | ((pmp_req_type == 2'b01) & (priv_mode == 2'b11));
					2'b01: result = (pmp_req_type == 2'b10) | (pmp_req_type == 2'b01);
					2'b10: result = pmp_req_type == 2'b00;
					2'b11: result = (pmp_req_type == 2'b00) | ((pmp_req_type == 2'b10) & (priv_mode == 2'b11));
					default:
						;
				endcase
			else if (((region_csr_pmp_cfg[0] & region_csr_pmp_cfg[1]) & region_csr_pmp_cfg[2]) & region_csr_pmp_cfg[5])
				result = pmp_req_type == 2'b10;
			else
				result = permission_check & (priv_mode == 2'b11 ? region_csr_pmp_cfg[5] : ~region_csr_pmp_cfg[5]);
			mml_perm_check = result;
		end
	endfunction
	function automatic orig_perm_check;
		input reg pmp_cfg_lock;
		input reg [1:0] priv_mode;
		input reg permission_check;
		orig_perm_check = (priv_mode == 2'b11 ? ~pmp_cfg_lock | permission_check : permission_check);
	endfunction
	function automatic perm_check_wrapper;
		input reg csr_pmp_mseccfg_mml;
		input reg [5:0] region_csr_pmp_cfg;
		input reg [1:0] pmp_req_type;
		input reg [1:0] priv_mode;
		input reg permission_check;
		perm_check_wrapper = (csr_pmp_mseccfg_mml ? mml_perm_check(region_csr_pmp_cfg, pmp_req_type, priv_mode, permission_check) : orig_perm_check(region_csr_pmp_cfg[5], priv_mode, permission_check));
	endfunction
	function automatic access_fault_check;
		input reg csr_pmp_mseccfg_mmwp;
		input reg csr_pmp_mseccfg_mml;
		input reg [1:0] pmp_req_type;
		input reg [PMPNumRegions - 1:0] match_all;
		input reg [1:0] priv_mode;
		input reg [PMPNumRegions - 1:0] final_perm_check;
		reg access_fail;
		reg matched;
		begin
			access_fail = (csr_pmp_mseccfg_mmwp | (priv_mode != 2'b11)) | (csr_pmp_mseccfg_mml && (pmp_req_type == 2'b00));
			matched = 1'b0;
			begin : sv2v_autoblock_1
				reg signed [31:0] r;
				for (r = 0; r < PMPNumRegions; r = r + 1)
					if (!matched && match_all[r]) begin
						access_fail = ~final_perm_check[r];
						matched = 1'b1;
					end
			end
			access_fault_check = access_fail;
		end
	endfunction
	genvar _gv_r_2;
	generate
		for (_gv_r_2 = 0; _gv_r_2 < PMPNumRegions; _gv_r_2 = _gv_r_2 + 1) begin : g_addr_exp
			localparam r = _gv_r_2;
			if (r == 0) begin : g_entry0
				assign region_start_addr[r] = (csr_pmp_cfg_i[(((PMPNumRegions - 1) - r) * 6) + 4-:2] == 2'b01 ? 34'h000000000 : csr_pmp_addr_i[0 + (((PMPNumRegions - 1) - r) * 34)+:34]);
			end
			else begin : g_oth
				assign region_start_addr[r] = (csr_pmp_cfg_i[(((PMPNumRegions - 1) - r) * 6) + 4-:2] == 2'b01 ? csr_pmp_addr_i[0 + (((PMPNumRegions - 1) - (r - 1)) * 34)+:34] : csr_pmp_addr_i[0 + (((PMPNumRegions - 1) - r) * 34)+:34]);
			end
			genvar _gv_b_3;
			for (_gv_b_3 = PMPGranularity + ibex_pkg_PMP_ADDR_LSB; _gv_b_3 < 34; _gv_b_3 = _gv_b_3 + 1) begin : g_bitmask
				localparam b = _gv_b_3;
				if (b == ibex_pkg_PMP_ADDR_LSB) begin : g_bit0
					assign region_addr_mask[r][b] = csr_pmp_cfg_i[(((PMPNumRegions - 1) - r) * 6) + 4-:2] != 2'b11;
				end
				else begin : g_others
					if (PMPGranularity == 0) begin : g_region_addr_mask_zero_granularity
						assign region_addr_mask[r][b] = (csr_pmp_cfg_i[(((PMPNumRegions - 1) - r) * 6) + 4-:2] != 2'b11) | ~&csr_pmp_addr_i[(((PMPNumRegions - 1) - r) * 34) + ((b - 1) >= ibex_pkg_PMP_ADDR_LSB ? b - 1 : ((b - 1) + ((b - 1) >= ibex_pkg_PMP_ADDR_LSB ? ((b - 1) - ibex_pkg_PMP_ADDR_LSB) + 1 : (ibex_pkg_PMP_ADDR_LSB - (b - 1)) + 1)) - 1)-:((b - 1) >= ibex_pkg_PMP_ADDR_LSB ? ((b - 1) - ibex_pkg_PMP_ADDR_LSB) + 1 : (ibex_pkg_PMP_ADDR_LSB - (b - 1)) + 1)];
					end
					else begin : g_region_addr_mask_other_granularity
						assign region_addr_mask[r][b] = (csr_pmp_cfg_i[(((PMPNumRegions - 1) - r) * 6) + 4-:2] != 2'b11) | ~&csr_pmp_addr_i[(((PMPNumRegions - 1) - r) * 34) + ((b - 1) >= (PMPGranularity + 1) ? b - 1 : ((b - 1) + ((b - 1) >= (PMPGranularity + 1) ? ((b - 1) - (PMPGranularity + 1)) + 1 : ((PMPGranularity + 1) - (b - 1)) + 1)) - 1)-:((b - 1) >= (PMPGranularity + 1) ? ((b - 1) - (PMPGranularity + 1)) + 1 : ((PMPGranularity + 1) - (b - 1)) + 1)];
					end
				end
			end
		end
	endgenerate
	genvar _gv_c_1;
	generate
		for (_gv_c_1 = 0; _gv_c_1 < PMPNumChan; _gv_c_1 = _gv_c_1 + 1) begin : g_access_check
			localparam c = _gv_c_1;
			genvar _gv_r_3;
			for (_gv_r_3 = 0; _gv_r_3 < PMPNumRegions; _gv_r_3 = _gv_r_3 + 1) begin : g_regions
				localparam r = _gv_r_3;
				assign region_match_eq[(c * PMPNumRegions) + r] = (pmp_req_addr_i[(((PMPNumChan - 1) - c) * 34) + (ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? ibex_pkg_PMP_ADDR_MSB : (ibex_pkg_PMP_ADDR_MSB + (ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? (ibex_pkg_PMP_ADDR_MSB - (PMPGranularity + ibex_pkg_PMP_ADDR_LSB)) + 1 : ((PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - ibex_pkg_PMP_ADDR_MSB) + 1)) - 1)-:(ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? (ibex_pkg_PMP_ADDR_MSB - (PMPGranularity + ibex_pkg_PMP_ADDR_LSB)) + 1 : ((PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - ibex_pkg_PMP_ADDR_MSB) + 1)] & region_addr_mask[r]) == (region_start_addr[r][ibex_pkg_PMP_ADDR_MSB:PMPGranularity + ibex_pkg_PMP_ADDR_LSB] & region_addr_mask[r]);
				assign region_match_gt[(c * PMPNumRegions) + r] = pmp_req_addr_i[(((PMPNumChan - 1) - c) * 34) + (ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? ibex_pkg_PMP_ADDR_MSB : (ibex_pkg_PMP_ADDR_MSB + (ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? (ibex_pkg_PMP_ADDR_MSB - (PMPGranularity + ibex_pkg_PMP_ADDR_LSB)) + 1 : ((PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - ibex_pkg_PMP_ADDR_MSB) + 1)) - 1)-:(ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? (ibex_pkg_PMP_ADDR_MSB - (PMPGranularity + ibex_pkg_PMP_ADDR_LSB)) + 1 : ((PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - ibex_pkg_PMP_ADDR_MSB) + 1)] > region_start_addr[r][ibex_pkg_PMP_ADDR_MSB:PMPGranularity + ibex_pkg_PMP_ADDR_LSB];
				assign region_match_lt[(c * PMPNumRegions) + r] = pmp_req_addr_i[(((PMPNumChan - 1) - c) * 34) + (ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? ibex_pkg_PMP_ADDR_MSB : (ibex_pkg_PMP_ADDR_MSB + (ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? (ibex_pkg_PMP_ADDR_MSB - (PMPGranularity + ibex_pkg_PMP_ADDR_LSB)) + 1 : ((PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - ibex_pkg_PMP_ADDR_MSB) + 1)) - 1)-:(ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? (ibex_pkg_PMP_ADDR_MSB - (PMPGranularity + ibex_pkg_PMP_ADDR_LSB)) + 1 : ((PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - ibex_pkg_PMP_ADDR_MSB) + 1)] < csr_pmp_addr_i[(((PMPNumRegions - 1) - r) * 34) + (ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? ibex_pkg_PMP_ADDR_MSB : (ibex_pkg_PMP_ADDR_MSB + (ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? (ibex_pkg_PMP_ADDR_MSB - (PMPGranularity + ibex_pkg_PMP_ADDR_LSB)) + 1 : ((PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - ibex_pkg_PMP_ADDR_MSB) + 1)) - 1)-:(ibex_pkg_PMP_ADDR_MSB >= (PMPGranularity + ibex_pkg_PMP_ADDR_LSB) ? (ibex_pkg_PMP_ADDR_MSB - (PMPGranularity + ibex_pkg_PMP_ADDR_LSB)) + 1 : ((PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - ibex_pkg_PMP_ADDR_MSB) + 1)];
				always @(*) begin
					if (_sv2v_0)
						;
					region_match_all[(c * PMPNumRegions) + r] = 1'b0;
					(* full_case, parallel_case *)
					case (csr_pmp_cfg_i[(((PMPNumRegions - 1) - r) * 6) + 4-:2])
						2'b00: region_match_all[(c * PMPNumRegions) + r] = 1'b0;
						2'b10: region_match_all[(c * PMPNumRegions) + r] = region_match_eq[(c * PMPNumRegions) + r];
						2'b11: region_match_all[(c * PMPNumRegions) + r] = region_match_eq[(c * PMPNumRegions) + r];
						2'b01: region_match_all[(c * PMPNumRegions) + r] = (region_match_eq[(c * PMPNumRegions) + r] | region_match_gt[(c * PMPNumRegions) + r]) & region_match_lt[(c * PMPNumRegions) + r];
						default: region_match_all[(c * PMPNumRegions) + r] = 1'b0;
					endcase
				end
				assign region_basic_perm_check[(c * PMPNumRegions) + r] = (((pmp_req_type_i[((PMPNumChan - 1) - c) * 2+:2] == 2'b00) & csr_pmp_cfg_i[(((PMPNumRegions - 1) - r) * 6) + 2]) | ((pmp_req_type_i[((PMPNumChan - 1) - c) * 2+:2] == 2'b01) & csr_pmp_cfg_i[(((PMPNumRegions - 1) - r) * 6) + 1])) | ((pmp_req_type_i[((PMPNumChan - 1) - c) * 2+:2] == 2'b10) & csr_pmp_cfg_i[((PMPNumRegions - 1) - r) * 6]);
				assign region_perm_check[(c * PMPNumRegions) + r] = perm_check_wrapper(csr_pmp_mseccfg_i[0], csr_pmp_cfg_i[((PMPNumRegions - 1) - r) * 6+:6], pmp_req_type_i[((PMPNumChan - 1) - c) * 2+:2], priv_mode_i[((PMPNumChan - 1) - c) * 2+:2], region_basic_perm_check[(c * PMPNumRegions) + r]);
				wire unused_sigs;
				assign unused_sigs = ^{region_start_addr[r][(PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - 1:0], pmp_req_addr_i[(((PMPNumChan - 1) - c) * 34) + ((PMPGranularity + ibex_pkg_PMP_ADDR_LSB) - 1)-:PMPGranularity + ibex_pkg_PMP_ADDR_LSB]};
			end
			assign debug_mode_allowed_access[c] = debug_mode_i & ((pmp_req_addr_i[(((PMPNumChan - 1) - c) * 34) + 31-:32] & ~DmAddrMask) == DmBaseAddr);
			assign access_fault_check_res[c] = access_fault_check(csr_pmp_mseccfg_i[1], csr_pmp_mseccfg_i[0], pmp_req_type_i[((PMPNumChan - 1) - c) * 2+:2], region_match_all[c * PMPNumRegions+:PMPNumRegions], priv_mode_i[((PMPNumChan - 1) - c) * 2+:2], region_perm_check[c * PMPNumRegions+:PMPNumRegions]);
			assign pmp_req_err_o[c] = ~debug_mode_allowed_access[c] & access_fault_check_res[c];
		end
	endgenerate
	wire unused_csr_pmp_mseccfg_rlb;
	assign unused_csr_pmp_mseccfg_rlb = csr_pmp_mseccfg_i[2];
	initial _sv2v_0 = 0;
endmodule
module ibex_wb_stage (
	clk_i,
	rst_ni,
	en_wb_i,
	instr_type_wb_i,
	pc_id_i,
	instr_is_compressed_id_i,
	instr_perf_count_id_i,
	instr_is_cheriot_i,
	cheriot_load_i,
	cheriot_store_i,
	ready_wb_o,
	rf_write_wb_o,
	outstanding_load_wb_o,
	outstanding_store_wb_o,
	pc_wb_o,
	perf_instr_ret_wb_o,
	perf_instr_ret_compressed_wb_o,
	perf_instr_ret_wb_spec_o,
	perf_instr_ret_compressed_wb_spec_o,
	rf_waddr_id_i,
	rf_wdata_id_i,
	rf_we_id_i,
	cheriot_rf_we_i,
	cheriot_rf_wdata_i,
	cheriot_rf_wcap_i,
	dummy_instr_id_i,
	rf_wdata_lsu_i,
	rf_wcap_lsu_i,
	rf_we_lsu_i,
	rf_wdata_fwd_wb_o,
	rf_wcap_fwd_wb_o,
	rf_waddr_wb_o,
	rf_wdata_wb_o,
	rf_wcap_wb_o,
	rf_we_wb_o,
	dummy_instr_wb_o,
	lsu_resp_valid_i,
	lsu_resp_err_i,
	cheriot_wb_err_i,
	instr_done_wb_o
);
	parameter [0:0] ResetAll = 1'b0;
	parameter [0:0] WritebackStage = 1'b0;
	parameter [0:0] DummyInstructions = 1'b0;
	input wire clk_i;
	input wire rst_ni;
	input wire en_wb_i;
	input wire [1:0] instr_type_wb_i;
	input wire [31:0] pc_id_i;
	input wire instr_is_compressed_id_i;
	input wire instr_perf_count_id_i;
	input wire instr_is_cheriot_i;
	input wire cheriot_load_i;
	input wire cheriot_store_i;
	output wire ready_wb_o;
	output wire rf_write_wb_o;
	output wire outstanding_load_wb_o;
	output wire outstanding_store_wb_o;
	output wire [31:0] pc_wb_o;
	output wire perf_instr_ret_wb_o;
	output wire perf_instr_ret_compressed_wb_o;
	output wire perf_instr_ret_wb_spec_o;
	output wire perf_instr_ret_compressed_wb_spec_o;
	input wire [4:0] rf_waddr_id_i;
	input wire [31:0] rf_wdata_id_i;
	input wire rf_we_id_i;
	input wire cheriot_rf_we_i;
	input wire [31:0] cheriot_rf_wdata_i;
	localparam [31:0] ibex_cheriot_pkg_CBOUND_W = 9;
	localparam [31:0] ibex_cheriot_pkg_CEXP_W = 4;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_W = 6;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_W = 3;
	input wire [34:0] cheriot_rf_wcap_i;
	input wire dummy_instr_id_i;
	input wire [31:0] rf_wdata_lsu_i;
	input wire [34:0] rf_wcap_lsu_i;
	input wire rf_we_lsu_i;
	output wire [31:0] rf_wdata_fwd_wb_o;
	output wire [34:0] rf_wcap_fwd_wb_o;
	output wire [4:0] rf_waddr_wb_o;
	output wire [31:0] rf_wdata_wb_o;
	output wire [34:0] rf_wcap_wb_o;
	output wire rf_we_wb_o;
	output wire dummy_instr_wb_o;
	input wire lsu_resp_valid_i;
	input wire lsu_resp_err_i;
	input wire cheriot_wb_err_i;
	output wire instr_done_wb_o;
	wire [31:0] rf_wdata_wb_mux [0:1];
	wire [1:0] rf_wdata_wb_mux_we;
	wire [34:0] rf_wcap_wb;
	function automatic [5:0] sv2v_cast_F2A12;
		input reg [5:0] inp;
		sv2v_cast_F2A12 = inp;
	endfunction
	function automatic [2:0] sv2v_cast_00AAE;
		input reg [2:0] inp;
		sv2v_cast_00AAE = inp;
	endfunction
	function automatic [3:0] sv2v_cast_B37C4;
		input reg [3:0] inp;
		sv2v_cast_B37C4 = inp;
	endfunction
	function automatic [8:0] sv2v_cast_E1D39;
		input reg [8:0] inp;
		sv2v_cast_E1D39 = inp;
	endfunction
	localparam [34:0] ibex_cheriot_pkg_NULL_CAP = {4'b0000, sv2v_cast_F2A12(1'sb0), sv2v_cast_00AAE(1'sb0), sv2v_cast_B37C4(1'sb0), sv2v_cast_E1D39(1'sb0), sv2v_cast_E1D39(1'sb0)};
	generate
		if (WritebackStage) begin : g_writeback_stage
			reg [31:0] rf_wdata_wb_q;
			reg rf_we_wb_q;
			reg [4:0] rf_waddr_wb_q;
			wire wb_done;
			reg wb_valid_q;
			reg [31:0] wb_pc_q;
			reg wb_compressed_q;
			reg wb_count_q;
			reg [1:0] wb_instr_type_q;
			wire wb_valid_d;
			reg wb_is_cheriot_q;
			reg wb_cheriot_load_q;
			reg wb_cheriot_store_q;
			reg cheriot_rf_we_q;
			reg [31:0] cheriot_rf_wdata_q;
			reg [34:0] cheriot_rf_wcap_q;
			assign wb_valid_d = (en_wb_i & ready_wb_o) | (wb_valid_q & ~wb_done);
			assign wb_done = ((wb_instr_type_q == 2'd2) && ~(wb_is_cheriot_q && (wb_cheriot_load_q | wb_cheriot_store_q))) | lsu_resp_valid_i;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					wb_valid_q <= 1'b0;
				else
					wb_valid_q <= wb_valid_d;
			if (ResetAll) begin : g_wb_regs_ra
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni) begin
						rf_we_wb_q <= 1'sb0;
						rf_waddr_wb_q <= 1'sb0;
						rf_wdata_wb_q <= 1'sb0;
						wb_instr_type_q <= 2'd0;
						wb_pc_q <= 1'sb0;
						wb_compressed_q <= 1'sb0;
						wb_count_q <= 1'sb0;
						wb_is_cheriot_q <= 1'b0;
						wb_cheriot_load_q <= 1'b0;
						wb_cheriot_store_q <= 1'b0;
						cheriot_rf_we_q <= 1'b0;
						cheriot_rf_wdata_q <= 1'sb0;
						cheriot_rf_wcap_q <= ibex_cheriot_pkg_NULL_CAP;
					end
					else if (en_wb_i) begin
						rf_we_wb_q <= rf_we_id_i;
						rf_waddr_wb_q <= rf_waddr_id_i;
						rf_wdata_wb_q <= rf_wdata_id_i;
						wb_instr_type_q <= instr_type_wb_i;
						wb_pc_q <= pc_id_i;
						wb_compressed_q <= instr_is_compressed_id_i;
						wb_count_q <= instr_perf_count_id_i;
						wb_is_cheriot_q <= instr_is_cheriot_i;
						wb_cheriot_load_q <= cheriot_load_i;
						wb_cheriot_store_q <= cheriot_store_i;
						cheriot_rf_we_q <= cheriot_rf_we_i;
						cheriot_rf_wdata_q <= cheriot_rf_wdata_i;
						cheriot_rf_wcap_q <= cheriot_rf_wcap_i;
					end
			end
			else begin : g_wb_regs_nr
				always @(posedge clk_i)
					if (en_wb_i) begin
						rf_we_wb_q <= rf_we_id_i;
						rf_waddr_wb_q <= rf_waddr_id_i;
						rf_wdata_wb_q <= rf_wdata_id_i;
						wb_instr_type_q <= instr_type_wb_i;
						wb_pc_q <= pc_id_i;
						wb_compressed_q <= instr_is_compressed_id_i;
						wb_count_q <= instr_perf_count_id_i;
						wb_is_cheriot_q <= instr_is_cheriot_i;
						wb_cheriot_load_q <= cheriot_load_i;
						wb_cheriot_store_q <= cheriot_store_i;
						cheriot_rf_we_q <= cheriot_rf_we_i;
						cheriot_rf_wdata_q <= cheriot_rf_wdata_i;
						cheriot_rf_wcap_q <= cheriot_rf_wcap_i;
					end
			end
			assign rf_waddr_wb_o = rf_waddr_wb_q;
			assign rf_wdata_wb_mux[0] = (wb_is_cheriot_q ? cheriot_rf_wdata_q : rf_wdata_wb_q);
			assign rf_wdata_wb_mux_we[0] = (wb_is_cheriot_q ? cheriot_rf_we_q : rf_we_wb_q) & wb_valid_q;
			assign ready_wb_o = ~wb_valid_q | wb_done;
			assign rf_write_wb_o = wb_valid_q & (((rf_we_wb_q | (wb_is_cheriot_q & cheriot_rf_we_q)) | (wb_instr_type_q == 2'd0)) | wb_cheriot_load_q);
			assign outstanding_load_wb_o = wb_valid_q & ((wb_instr_type_q == 2'd0) | wb_cheriot_load_q);
			assign outstanding_store_wb_o = wb_valid_q & ((wb_instr_type_q == 2'd1) | wb_cheriot_store_q);
			assign pc_wb_o = wb_pc_q;
			assign instr_done_wb_o = wb_valid_q & wb_done;
			assign perf_instr_ret_wb_spec_o = (wb_count_q & wb_valid_q) & ~dummy_instr_wb_o;
			assign perf_instr_ret_compressed_wb_spec_o = perf_instr_ret_wb_spec_o & wb_compressed_q;
			assign perf_instr_ret_wb_o = (((instr_done_wb_o & wb_count_q) & ~dummy_instr_wb_o) & ~cheriot_wb_err_i) & ~(lsu_resp_valid_i & lsu_resp_err_i);
			assign perf_instr_ret_compressed_wb_o = perf_instr_ret_wb_o & wb_compressed_q;
			assign rf_wdata_fwd_wb_o = (wb_is_cheriot_q ? cheriot_rf_wdata_q : rf_wdata_wb_q);
			assign rf_wcap_fwd_wb_o = (wb_is_cheriot_q ? cheriot_rf_wcap_q : ibex_cheriot_pkg_NULL_CAP);
			assign rf_wcap_wb = (wb_is_cheriot_q && ~wb_cheriot_load_q ? cheriot_rf_wcap_q : ibex_cheriot_pkg_NULL_CAP);
			assign rf_wdata_wb_mux_we[1] = rf_we_lsu_i;
			if (DummyInstructions) begin : g_dummy_instr_wb
				reg dummy_instr_wb_q;
				if (ResetAll) begin : g_dummy_instr_wb_regs_ra
					always @(posedge clk_i or negedge rst_ni)
						if (!rst_ni)
							dummy_instr_wb_q <= 1'b0;
						else if (en_wb_i)
							dummy_instr_wb_q <= dummy_instr_id_i;
				end
				else begin : g_dummy_instr_wb_regs_nr
					always @(posedge clk_i)
						if (en_wb_i)
							dummy_instr_wb_q <= dummy_instr_id_i;
				end
				assign dummy_instr_wb_o = dummy_instr_wb_q;
			end
			else begin : g_no_dummy_instr_wb
				wire unused_dummy_instr_id;
				assign unused_dummy_instr_id = dummy_instr_id_i;
				assign dummy_instr_wb_o = 1'b0;
			end
		end
		else begin : g_bypass_wb
			assign rf_waddr_wb_o = rf_waddr_id_i;
			assign rf_wdata_wb_mux[0] = (instr_is_cheriot_i ? cheriot_rf_wdata_i : rf_wdata_id_i);
			assign rf_wdata_wb_mux_we[0] = (instr_is_cheriot_i ? cheriot_rf_we_i : rf_we_id_i);
			assign rf_wdata_wb_mux_we[1] = rf_we_lsu_i;
			assign rf_wcap_wb = (instr_is_cheriot_i && ~cheriot_load_i ? cheriot_rf_wcap_i : ibex_cheriot_pkg_NULL_CAP);
			assign dummy_instr_wb_o = dummy_instr_id_i;
			assign perf_instr_ret_wb_spec_o = 1'b0;
			assign perf_instr_ret_compressed_wb_spec_o = 1'b0;
			assign perf_instr_ret_wb_o = ((instr_perf_count_id_i & en_wb_i) & ~dummy_instr_wb_o) & ~(lsu_resp_valid_i & lsu_resp_err_i);
			assign perf_instr_ret_compressed_wb_o = perf_instr_ret_wb_o & instr_is_compressed_id_i;
			assign ready_wb_o = 1'b1;
			wire unused_clk;
			wire unused_rst;
			wire [1:0] unused_instr_type_wb;
			wire [31:0] unused_pc_id;
			wire unused_dummy_instr_id;
			wire unused_cheriot_store;
			wire unused_cheriot_wb_err;
			assign unused_clk = clk_i;
			assign unused_rst = rst_ni;
			assign unused_instr_type_wb = instr_type_wb_i;
			assign unused_pc_id = pc_id_i;
			assign unused_dummy_instr_id = dummy_instr_id_i;
			assign unused_cheriot_store = cheriot_store_i;
			assign unused_cheriot_wb_err = cheriot_wb_err_i;
			assign outstanding_load_wb_o = 1'b0;
			assign outstanding_store_wb_o = 1'b0;
			assign pc_wb_o = 1'sb0;
			assign rf_write_wb_o = 1'b0;
			assign rf_wdata_fwd_wb_o = 32'b00000000000000000000000000000000;
			assign rf_wcap_fwd_wb_o = ibex_cheriot_pkg_NULL_CAP;
			assign instr_done_wb_o = 1'b0;
		end
	endgenerate
	assign rf_wdata_wb_mux[1] = rf_wdata_lsu_i;
	assign rf_wdata_wb_o = ({32 {rf_wdata_wb_mux_we[0]}} & rf_wdata_wb_mux[0]) | ({32 {rf_wdata_wb_mux_we[1]}} & rf_wdata_wb_mux[1]);
	assign rf_we_wb_o = |rf_wdata_wb_mux_we;
	assign rf_wcap_wb_o = (rf_wdata_wb_mux_we[0] ? rf_wcap_wb : (rf_wdata_wb_mux_we[1] ? rf_wcap_lsu_i : ibex_cheriot_pkg_NULL_CAP));
endmodule
module ibex_dummy_instr (
	clk_i,
	rst_ni,
	dummy_instr_en_i,
	dummy_instr_mask_i,
	dummy_instr_seed_en_i,
	dummy_instr_seed_i,
	dummy_instr_16regs_i,
	fetch_valid_i,
	id_in_ready_i,
	insert_hold_i,
	insert_dummy_instr_o,
	dummy_instr_data_o
);
	reg _sv2v_0;
	localparam signed [31:0] ibex_pkg_LfsrWidth = 32;
	localparam [31:0] ibex_pkg_RndCnstLfsrSeedDefault = 32'hac533bf4;
	parameter [31:0] RndCnstLfsrSeed = ibex_pkg_RndCnstLfsrSeedDefault;
	localparam [159:0] ibex_pkg_RndCnstLfsrPermDefault = 160'h1e35ecba467fd1b12e958152c04fa43878a8daed;
	parameter [159:0] RndCnstLfsrPerm = ibex_pkg_RndCnstLfsrPermDefault;
	input wire clk_i;
	input wire rst_ni;
	input wire dummy_instr_en_i;
	input wire [2:0] dummy_instr_mask_i;
	input wire dummy_instr_seed_en_i;
	input wire [31:0] dummy_instr_seed_i;
	input wire dummy_instr_16regs_i;
	input wire fetch_valid_i;
	input wire id_in_ready_i;
	input wire insert_hold_i;
	output wire insert_dummy_instr_o;
	output wire [31:0] dummy_instr_data_o;
	localparam [31:0] TIMEOUT_CNT_W = 5;
	localparam [31:0] OP_W = 5;
	localparam [31:0] LFSR_OUT_W = 17;
	wire [16:0] lfsr_data;
	wire [4:0] dummy_cnt_incr;
	wire [4:0] dummy_cnt_threshold;
	wire [4:0] dummy_cnt_d;
	reg [4:0] dummy_cnt_q;
	wire dummy_cnt_en;
	wire lfsr_en;
	wire [16:0] lfsr_state;
	wire insert_dummy_instr;
	reg [6:0] dummy_set;
	reg [2:0] dummy_opcode;
	wire [31:0] dummy_instr;
	wire [4:0] dummy_op_a;
	wire [4:0] dummy_op_b;
	reg [31:0] dummy_instr_seed_q;
	wire [31:0] dummy_instr_seed_d;
	assign lfsr_en = insert_dummy_instr & id_in_ready_i;
	assign dummy_instr_seed_d = dummy_instr_seed_q ^ dummy_instr_seed_i;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			dummy_instr_seed_q <= 1'sb0;
		else if (dummy_instr_seed_en_i)
			dummy_instr_seed_q <= dummy_instr_seed_d;
	localparam [31:0] sv2v_uu_lfsr_i_EntropyDw = 8;
	localparam [7:0] sv2v_uu_lfsr_i_ext_entropy_i_0 = 1'sb0;
	prim_lfsr #(
		.LfsrDw(ibex_pkg_LfsrWidth),
		.StateOutDw(LFSR_OUT_W),
		.DefaultSeed(RndCnstLfsrSeed),
		.StatePermEn(1'b1),
		.StatePerm(RndCnstLfsrPerm)
	) lfsr_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.seed_en_i(dummy_instr_seed_en_i),
		.seed_i(dummy_instr_seed_d),
		.lfsr_en_i(lfsr_en),
		.entropy_i(sv2v_uu_lfsr_i_ext_entropy_i_0),
		.state_o(lfsr_state)
	);
	function automatic [16:0] sv2v_cast_92F3A;
		input reg [16:0] inp;
		sv2v_cast_92F3A = inp;
	endfunction
	assign lfsr_data = sv2v_cast_92F3A(lfsr_state);
	assign dummy_cnt_threshold = lfsr_data[4-:TIMEOUT_CNT_W] & {dummy_instr_mask_i, {2 {1'b1}}};
	assign dummy_cnt_incr = dummy_cnt_q + {{4 {1'b0}}, 1'b1};
	assign dummy_cnt_d = (insert_dummy_instr ? {5 {1'sb0}} : dummy_cnt_incr);
	assign dummy_cnt_en = ((dummy_instr_en_i & id_in_ready_i) & ~insert_hold_i) & (fetch_valid_i | insert_dummy_instr);
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			dummy_cnt_q <= 1'sb0;
		else if (dummy_cnt_en)
			dummy_cnt_q <= dummy_cnt_d;
	assign insert_dummy_instr = (dummy_instr_en_i & ~insert_hold_i) & (dummy_cnt_q == dummy_cnt_threshold);
	always @(*) begin
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (lfsr_data[16-:2])
			2'b00: begin
				dummy_set = 7'b0000000;
				dummy_opcode = 3'b000;
			end
			2'b01: begin
				dummy_set = 7'b0000001;
				dummy_opcode = 3'b000;
			end
			2'b10: begin
				dummy_set = 7'b0000001;
				dummy_opcode = 3'b100;
			end
			2'b11: begin
				dummy_set = 7'b0000000;
				dummy_opcode = 3'b111;
			end
			default: begin
				dummy_set = 7'b0000000;
				dummy_opcode = 3'b000;
			end
		endcase
	end
	assign dummy_op_a = {lfsr_data[9] & ~dummy_instr_16regs_i, lfsr_data[8:5]};
	assign dummy_op_b = {lfsr_data[14] & ~dummy_instr_16regs_i, lfsr_data[13:10]};
	assign dummy_instr = {dummy_set, dummy_op_b, dummy_op_a, dummy_opcode, 12'h033};
	assign insert_dummy_instr_o = insert_dummy_instr;
	assign dummy_instr_data_o = dummy_instr;
	initial _sv2v_0 = 0;
endmodule
module ibex_core (
	clk_i,
	rst_ni,
	hart_id_i,
	boot_addr_i,
	cheriot_enable_i,
	instr_req_o,
	instr_gnt_i,
	instr_rvalid_i,
	instr_addr_o,
	instr_rdata_i,
	instr_err_i,
	data_req_o,
	data_gnt_i,
	data_rvalid_i,
	data_we_o,
	data_be_o,
	data_addr_o,
	data_wdata_o,
	data_tag_o,
	data_rdata_i,
	data_tag_i,
	data_err_i,
	dummy_instr_id_o,
	dummy_instr_wb_o,
	rf_raddr_a_o,
	rf_raddr_b_o,
	rf_waddr_wb_o,
	rf_we_wb_o,
	rf_wdata_wb_ecc_o,
	rf_rdata_a_ecc_i,
	rf_rdata_b_ecc_i,
	rf_wcap_ecc_wb_o,
	rf_rcap_a_ecc_i,
	rf_rcap_b_ecc_i,
	ic_tag_req_o,
	ic_tag_write_o,
	ic_tag_addr_o,
	ic_tag_wdata_o,
	ic_tag_rdata_i,
	ic_data_req_o,
	ic_data_write_o,
	ic_data_addr_o,
	ic_data_wdata_o,
	ic_data_rdata_i,
	ic_scr_key_valid_i,
	ic_scr_key_req_o,
	irq_software_i,
	irq_timer_i,
	irq_external_i,
	irq_fast_i,
	irq_nm_i,
	irq_pending_o,
	debug_req_i,
	crash_dump_o,
	double_fault_seen_o,
	fetch_enable_i,
	mcounteren_writable_i,
	alert_minor_o,
	alert_major_internal_o,
	alert_major_bus_o,
	core_busy_o
);
	parameter integer BaseIsa = 32'sd0;
	parameter [0:0] PMPEnable = 1'b0;
	parameter [31:0] PMPGranularity = 0;
	parameter [31:0] PMPNumRegions = 4;
	localparam [31:0] ibex_pkg_PMP_MAX_REGIONS = 16;
	localparam [95:0] ibex_pkg_PmpCfgRst = 96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	parameter [95:0] PMPRstCfg = ibex_pkg_PmpCfgRst;
	localparam [31:0] ibex_pkg_PMP_ADDR_MSB = 33;
	localparam [543:0] ibex_pkg_PmpAddrRst = 544'h0;
	parameter [543:0] PMPRstAddr = ibex_pkg_PmpAddrRst;
	localparam [2:0] ibex_pkg_PmpMseccfgRst = 3'b000;
	parameter [2:0] PMPRstMsecCfg = ibex_pkg_PmpMseccfgRst;
	parameter [31:0] MHPMCounterNum = 0;
	parameter [31:0] MHPMCounterWidth = 40;
	parameter [0:0] RV32E = 1'b0;
	parameter integer RV32M = 32'sd2;
	parameter integer RV32B = 32'sd0;
	parameter integer RV32ZC = 32'sd3;
	parameter [0:0] BranchTargetALU = 1'b0;
	parameter [0:0] WritebackStage = 1'b0;
	parameter [0:0] ICache = 1'b0;
	parameter [0:0] ICacheECC = 1'b0;
	parameter [0:0] ICacheTweakInfection = 1'b0;
	localparam [31:0] ibex_pkg_BUS_SIZE = 32;
	parameter [31:0] BusSizeECC = ibex_pkg_BUS_SIZE;
	localparam [31:0] ibex_pkg_ADDR_W = 32;
	localparam [31:0] ibex_pkg_IC_LINE_SIZE = 64;
	localparam [31:0] ibex_pkg_IC_LINE_BYTES = 8;
	localparam [31:0] ibex_pkg_IC_NUM_WAYS = 2;
	localparam [31:0] ibex_pkg_IC_SIZE_BYTES = 4096;
	localparam [31:0] ibex_pkg_IC_NUM_LINES = (ibex_pkg_IC_SIZE_BYTES / ibex_pkg_IC_NUM_WAYS) / ibex_pkg_IC_LINE_BYTES;
	localparam [31:0] ibex_pkg_IC_INDEX_W = $clog2(ibex_pkg_IC_NUM_LINES);
	localparam [31:0] ibex_pkg_IC_LINE_W = 3;
	localparam [31:0] ibex_pkg_IC_TAG_SIZE = ((ibex_pkg_ADDR_W - ibex_pkg_IC_INDEX_W) - ibex_pkg_IC_LINE_W) + 1;
	parameter [31:0] TagSizeECC = ibex_pkg_IC_TAG_SIZE;
	parameter [31:0] LineSizeECC = ibex_pkg_IC_LINE_SIZE;
	parameter [0:0] BranchPredictor = 1'b0;
	parameter [0:0] DbgTriggerEn = 1'b0;
	parameter [31:0] DbgHwBreakNum = 1;
	parameter [0:0] ResetAll = 1'b0;
	localparam signed [31:0] ibex_pkg_LfsrWidth = 32;
	localparam [31:0] ibex_pkg_RndCnstLfsrSeedDefault = 32'hac533bf4;
	parameter [31:0] RndCnstLfsrSeed = ibex_pkg_RndCnstLfsrSeedDefault;
	localparam [159:0] ibex_pkg_RndCnstLfsrPermDefault = 160'h1e35ecba467fd1b12e958152c04fa43878a8daed;
	parameter [159:0] RndCnstLfsrPerm = ibex_pkg_RndCnstLfsrPermDefault;
	parameter [0:0] SecureIbex = 1'b0;
	parameter [0:0] DummyInstructions = 1'b0;
	parameter [0:0] RegFileECC = 1'b0;
	parameter [31:0] RegFileDataWidth = 32;
	localparam [31:0] ibex_cheriot_pkg_REGCAP_W = 35;
	parameter [31:0] RegFileCapEccWidth = ibex_cheriot_pkg_REGCAP_W;
	parameter [0:0] MemECC = 1'b0;
	parameter [31:0] MemDataWidth = (MemECC ? 39 : 32);
	parameter [31:0] DmBaseAddr = 32'h1a110000;
	parameter [31:0] DmAddrMask = 32'h00000fff;
	parameter [31:0] DmHaltAddr = 32'h1a110800;
	parameter [31:0] DmExceptionAddr = 32'h1a110808;
	parameter [31:0] CsrMvendorId = 32'b00000000000000000000000000000000;
	parameter [31:0] CsrMimpId = 32'b00000000000000000000000000000000;
	input wire clk_i;
	input wire rst_ni;
	input wire [31:0] hart_id_i;
	input wire [31:0] boot_addr_i;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	output wire instr_req_o;
	input wire instr_gnt_i;
	input wire instr_rvalid_i;
	output wire [31:0] instr_addr_o;
	input wire [MemDataWidth - 1:0] instr_rdata_i;
	input wire instr_err_i;
	output wire data_req_o;
	input wire data_gnt_i;
	input wire data_rvalid_i;
	output wire data_we_o;
	output wire [3:0] data_be_o;
	output wire [31:0] data_addr_o;
	output wire [MemDataWidth - 1:0] data_wdata_o;
	output wire data_tag_o;
	input wire [MemDataWidth - 1:0] data_rdata_i;
	input wire data_tag_i;
	input wire data_err_i;
	output wire dummy_instr_id_o;
	output wire dummy_instr_wb_o;
	output wire [4:0] rf_raddr_a_o;
	output wire [4:0] rf_raddr_b_o;
	output wire [4:0] rf_waddr_wb_o;
	output wire rf_we_wb_o;
	output wire [RegFileDataWidth - 1:0] rf_wdata_wb_ecc_o;
	input wire [RegFileDataWidth - 1:0] rf_rdata_a_ecc_i;
	input wire [RegFileDataWidth - 1:0] rf_rdata_b_ecc_i;
	output wire [RegFileCapEccWidth - 1:0] rf_wcap_ecc_wb_o;
	input wire [RegFileCapEccWidth - 1:0] rf_rcap_a_ecc_i;
	input wire [RegFileCapEccWidth - 1:0] rf_rcap_b_ecc_i;
	output wire [1:0] ic_tag_req_o;
	output wire ic_tag_write_o;
	output wire [ibex_pkg_IC_INDEX_W - 1:0] ic_tag_addr_o;
	output wire [TagSizeECC - 1:0] ic_tag_wdata_o;
	input wire [(ibex_pkg_IC_NUM_WAYS * TagSizeECC) - 1:0] ic_tag_rdata_i;
	output wire [1:0] ic_data_req_o;
	output wire ic_data_write_o;
	output wire [ibex_pkg_IC_INDEX_W - 1:0] ic_data_addr_o;
	output wire [LineSizeECC - 1:0] ic_data_wdata_o;
	input wire [(ibex_pkg_IC_NUM_WAYS * LineSizeECC) - 1:0] ic_data_rdata_i;
	input wire ic_scr_key_valid_i;
	output wire ic_scr_key_req_o;
	input wire irq_software_i;
	input wire irq_timer_i;
	input wire irq_external_i;
	input wire [14:0] irq_fast_i;
	input wire irq_nm_i;
	output wire irq_pending_o;
	input wire debug_req_i;
	output wire [159:0] crash_dump_o;
	output wire double_fault_seen_o;
	input wire [3:0] fetch_enable_i;
	input wire [3:0] mcounteren_writable_i;
	output wire alert_minor_o;
	output wire alert_major_internal_o;
	output wire alert_major_bus_o;
	output wire [3:0] core_busy_o;
	localparam [31:0] PMPNumChan = 3;
	localparam [0:0] DataIndTiming = SecureIbex;
	localparam [0:0] PCIncrCheck = SecureIbex;
	localparam [0:0] ShadowCSR = 1'b0;
	wire dummy_instr_id;
	wire instr_valid_id;
	wire instr_new_id;
	wire [31:0] instr_rdata_id;
	wire [31:0] instr_rdata_alu_id;
	wire [15:0] instr_rdata_c_id;
	wire instr_is_compressed_id;
	wire [1:0] instr_gets_expanded_id;
	wire [15:0] instr_expanded_id;
	wire instr_perf_count_id;
	wire instr_bp_taken_id;
	wire instr_fetch_err;
	wire instr_fetch_err_plus2;
	wire instr_fetch_cheriot_acc_vio;
	wire instr_fetch_cheriot_bound_vio;
	wire illegal_c_insn_id;
	wire [31:0] pc_if;
	wire [31:0] pc_id;
	wire [31:0] pc_wb;
	wire [67:0] imd_val_d_ex;
	wire [67:0] imd_val_q_ex;
	wire [1:0] imd_val_we_ex;
	wire data_ind_timing;
	wire dummy_instr_en;
	wire [2:0] dummy_instr_mask;
	wire dummy_instr_seed_en;
	wire [31:0] dummy_instr_seed;
	wire icache_enable;
	wire icache_inval;
	wire icache_ecc_error;
	wire pc_mismatch_alert;
	wire csr_shadow_err;
	wire cheriot_enable_mubi_err;
	wire instr_first_cycle_id;
	wire instr_valid_clear;
	wire pc_set;
	wire nt_branch_mispredict;
	wire [31:0] nt_branch_addr;
	wire [2:0] pc_mux_id;
	wire [1:0] exc_pc_mux_id;
	wire [6:0] exc_cause;
	wire instr_intg_err;
	wire lsu_load_err;
	wire lsu_load_err_raw;
	wire lsu_store_err;
	wire lsu_store_err_raw;
	wire lsu_load_resp_intg_err;
	wire lsu_store_resp_intg_err;
	wire lsu_err_is_cheriot;
	wire expecting_load_resp_id;
	wire expecting_store_resp_id;
	wire lsu_addr_incr_req;
	wire [31:0] lsu_addr_last;
	wire [31:0] lsu_addr;
	wire [31:0] branch_target_ex_rv32;
	wire [31:0] branch_target_ex_cheriot;
	wire [31:0] branch_target_ex;
	wire branch_decision;
	wire ctrl_busy;
	wire if_busy;
	wire lsu_busy;
	wire [4:0] rf_raddr_a;
	wire [31:0] rf_rdata_a;
	wire [4:0] rf_raddr_b;
	wire [31:0] rf_rdata_b;
	wire rf_ren_a;
	wire rf_ren_b;
	wire [4:0] rf_waddr_wb;
	wire [31:0] rf_wdata_wb;
	localparam [31:0] ibex_cheriot_pkg_CBOUND_W = 9;
	localparam [31:0] ibex_cheriot_pkg_CEXP_W = 4;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_W = 6;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_W = 3;
	wire [34:0] rf_wcap_wb;
	wire [34:0] rf_rcap_a;
	wire [34:0] rf_rcap_b;
	function automatic [34:0] sv2v_cast_F2778;
		input reg [34:0] inp;
		sv2v_cast_F2778 = inp;
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_vec_to_regcap;
		input reg [34:0] vec_in;
		ibex_cheriot_pkg_cheriot_vec_to_regcap = sv2v_cast_F2778(vec_in);
	endfunction
	assign rf_rcap_a = ibex_cheriot_pkg_cheriot_vec_to_regcap(rf_rcap_a_ecc_i[34:0]);
	assign rf_rcap_b = ibex_cheriot_pkg_cheriot_vec_to_regcap(rf_rcap_b_ecc_i[34:0]);
	wire [31:0] rf_wdata_fwd_wb;
	wire [34:0] rf_wcap_fwd_wb;
	wire [31:0] rf_wdata_lsu;
	wire [34:0] rf_wcap_lsu;
	wire rf_we_wb;
	wire rf_we_lsu;
	wire rf_ecc_err_comb;
	wire [4:0] rf_waddr_id;
	wire [31:0] rf_wdata_id;
	wire rf_we_id;
	wire rf_rd_a_wb_match;
	wire rf_rd_b_wb_match;
	wire [6:0] alu_operator_ex;
	wire [31:0] alu_operand_a_ex;
	wire [31:0] alu_operand_b_ex;
	wire [31:0] bt_a_operand;
	wire [31:0] bt_b_operand;
	wire [31:0] alu_adder_result_ex;
	wire [31:0] result_ex;
	wire mult_en_ex;
	wire div_en_ex;
	wire mult_sel_ex;
	wire div_sel_ex;
	wire [1:0] multdiv_operator_ex;
	wire [1:0] multdiv_signed_mode_ex;
	wire [31:0] multdiv_operand_a_ex;
	wire [31:0] multdiv_operand_b_ex;
	wire multdiv_ready_id;
	wire csr_access;
	wire [1:0] csr_op;
	wire csr_op_en;
	wire [11:0] csr_addr;
	wire [31:0] csr_rdata;
	wire [31:0] csr_wdata;
	wire illegal_csr_insn_id;
	wire lsu_we;
	wire [1:0] lsu_type;
	wire lsu_sign_ext;
	wire lsu_req;
	wire lsu_rdata_valid;
	wire [31:0] lsu_wdata;
	wire [34:0] lsu_wcap;
	wire lsu_req_done;
	wire id_in_ready;
	wire ex_valid;
	wire lsu_resp_valid;
	wire lsu_resp_err;
	wire instr_req_int;
	wire instr_req_gated;
	wire instr_exec;
	wire en_wb;
	wire [1:0] instr_type_wb;
	wire ready_wb;
	wire rf_write_wb;
	wire outstanding_load_wb;
	wire outstanding_store_wb;
	wire dummy_instr_wb;
	wire nmi_mode;
	wire [17:0] irqs;
	wire csr_mstatus_mie;
	wire [31:0] csr_mepc;
	wire [31:0] csr_depc;
	wire [(PMPNumRegions * 34) - 1:0] csr_pmp_addr;
	wire [(PMPNumRegions * 6) - 1:0] csr_pmp_cfg;
	wire [2:0] csr_pmp_mseccfg;
	wire pmp_req_err [0:2];
	wire data_req_out;
	wire csr_save_if;
	wire csr_save_id;
	wire csr_save_wb;
	wire csr_restore_mret_id;
	wire csr_restore_dret_id;
	wire csr_save_cause;
	wire csr_mepcc_clrtag;
	wire csr_mtvec_init;
	wire [31:0] csr_mtvec;
	wire [31:0] csr_mtval;
	wire csr_mstatus_tw;
	wire [1:0] priv_mode_id;
	wire [1:0] priv_mode_lsu;
	wire debug_mode;
	wire debug_mode_entering;
	wire [2:0] debug_cause;
	wire debug_csr_save;
	wire debug_single_step;
	wire debug_ebreakm;
	wire debug_ebreaku;
	wire trigger_match;
	wire instr_id_done;
	wire instr_done_wb;
	wire perf_instr_ret_wb;
	wire perf_instr_ret_compressed_wb;
	wire perf_instr_ret_wb_spec;
	wire perf_instr_ret_compressed_wb_spec;
	wire perf_iside_wait;
	wire perf_dside_wait;
	wire perf_mul_wait;
	wire perf_div_wait;
	wire perf_jump;
	wire perf_branch;
	wire perf_tbranch;
	wire perf_load;
	wire perf_store;
	wire illegal_insn_id;
	wire unused_illegal_insn_id;
	localparam [31:0] ibex_cheriot_pkg_ADDR_W = 32;
	wire [111:0] pcc_cap_r;
	wire [111:0] pcc_cap_w;
	wire cheriot_branch_req;
	wire cheriot_branch_req_spec;
	wire instr_is_cheriot_id;
	wire instr_is_rv32lsu_id;
	wire cheriot_exec_id;
	wire [11:0] cheriot_imm12;
	wire [19:0] cheriot_imm20;
	wire [20:0] cheriot_imm21;
	wire [4:0] cheriot_cs2_dec;
	wire [2:0] cheriot_cap_field_sel;
	wire [2:0] cheriot_adder_a_sel;
	wire [1:0] cheriot_adder_b_sel;
	wire [2:0] cheriot_setaddr_sel;
	wire [2:0] cheriot_setbounds_sel;
	wire cheriot_load_id;
	wire cheriot_store_id;
	wire cheriot_rf_we;
	wire [31:0] cheriot_result_data;
	wire [34:0] cheriot_result_cap;
	wire cheriot_ex_valid;
	wire cheriot_ex_err;
	wire [11:0] cheriot_ex_err_info;
	wire cheriot_wb_err;
	wire [15:0] cheriot_wb_err_info;
	wire [25:0] cheriot_operator;
	wire rv32_lsu_req;
	wire rv32_lsu_we;
	wire [1:0] rv32_lsu_type;
	wire [31:0] rv32_lsu_wdata;
	wire rv32_lsu_sign_ext;
	wire rv32_lsu_addr_incr_req;
	wire [31:0] rv32_lsu_addr_last;
	wire cheriot_csr_access;
	wire [4:0] cheriot_csr_addr;
	wire [31:0] cheriot_csr_wdata;
	wire [34:0] cheriot_csr_wcap;
	wire [4:0] cheriot_csr_op;
	wire cheriot_csr_op_en;
	wire [31:0] cheriot_csr_rdata;
	wire [34:0] cheriot_csr_rcap;
	wire cheriot_csr_set_mie;
	wire cheriot_csr_clr_mie;
	wire lsu_is_cap;
	wire lsu_cheriot_err;
	wire [2:0] lsu_lc_clrperm;
	wire csr_dbg_tclr_fault;
	wire cheriot_fatal_err;
	wire [31:0] csr_mshwm;
	wire [31:0] csr_mshwmb;
	wire csr_mshwm_set;
	wire [31:0] csr_mshwm_new;
	localparam [3:0] ibex_pkg_IbexMuBiOff = 4'b1010;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	generate
		if (SecureIbex) begin : g_core_busy_secure
			localparam [31:0] NumBusySignals = 3;
			localparam [31:0] NumBusyBits = ibex_pkg_IbexMuBiWidth * NumBusySignals;
			wire [NumBusyBits - 1:0] busy_bits_buf;
			prim_buf #(.Width(NumBusyBits)) u_fetch_enable_buf(
				.in_i({ibex_pkg_IbexMuBiWidth {ctrl_busy, if_busy, lsu_busy}}),
				.out_o(busy_bits_buf)
			);
			genvar _gv_i_32;
			for (_gv_i_32 = 0; _gv_i_32 < ibex_pkg_IbexMuBiWidth; _gv_i_32 = _gv_i_32 + 1) begin : g_core_busy_bits
				localparam i = _gv_i_32;
				if (ibex_pkg_IbexMuBiOn[i] == 1'b1) begin : g_pos
					assign core_busy_o[i] = |busy_bits_buf[i * NumBusySignals+:NumBusySignals];
				end
				else begin : g_neg
					assign core_busy_o[i] = ~|busy_bits_buf[i * NumBusySignals+:NumBusySignals];
				end
			end
		end
		else begin : g_core_busy_non_secure
			assign core_busy_o = ((ctrl_busy || if_busy) || lsu_busy ? ibex_pkg_IbexMuBiOn : ibex_pkg_IbexMuBiOff);
		end
	endgenerate
	localparam [31:0] ibex_pkg_PMP_I = 0;
	localparam [31:0] ibex_pkg_PMP_I2 = 1;
	ibex_if_stage #(
		.DmHaltAddr(DmHaltAddr),
		.DmExceptionAddr(DmExceptionAddr),
		.DummyInstructions(DummyInstructions),
		.ICache(ICache),
		.RV32ZC(RV32ZC),
		.ICacheECC(ICacheECC),
		.ICacheTweakInfection(ICacheTweakInfection),
		.BusSizeECC(BusSizeECC),
		.TagSizeECC(TagSizeECC),
		.LineSizeECC(LineSizeECC),
		.PCIncrCheck(PCIncrCheck),
		.ResetAll(ResetAll),
		.RndCnstLfsrSeed(RndCnstLfsrSeed),
		.RndCnstLfsrPerm(RndCnstLfsrPerm),
		.BranchPredictor(BranchPredictor),
		.MemECC(MemECC),
		.MemDataWidth(MemDataWidth),
		.BaseIsa(BaseIsa),
		.RV32E(RV32E)
	) if_stage_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.cheriot_enable_i(cheriot_enable_i),
		.boot_addr_i(boot_addr_i),
		.req_i(instr_req_gated),
		.debug_mode_i(debug_mode),
		.instr_req_o(instr_req_o),
		.instr_addr_o(instr_addr_o),
		.instr_gnt_i(instr_gnt_i),
		.instr_rvalid_i(instr_rvalid_i),
		.instr_rdata_i(instr_rdata_i),
		.instr_bus_err_i(instr_err_i),
		.instr_intg_err_o(instr_intg_err),
		.ic_tag_req_o(ic_tag_req_o),
		.ic_tag_write_o(ic_tag_write_o),
		.ic_tag_addr_o(ic_tag_addr_o),
		.ic_tag_wdata_o(ic_tag_wdata_o),
		.ic_tag_rdata_i(ic_tag_rdata_i),
		.ic_data_req_o(ic_data_req_o),
		.ic_data_write_o(ic_data_write_o),
		.ic_data_addr_o(ic_data_addr_o),
		.ic_data_wdata_o(ic_data_wdata_o),
		.ic_data_rdata_i(ic_data_rdata_i),
		.ic_scr_key_valid_i(ic_scr_key_valid_i),
		.ic_scr_key_req_o(ic_scr_key_req_o),
		.instr_valid_id_o(instr_valid_id),
		.instr_new_id_o(instr_new_id),
		.instr_rdata_id_o(instr_rdata_id),
		.instr_rdata_alu_id_o(instr_rdata_alu_id),
		.instr_rdata_c_id_o(instr_rdata_c_id),
		.instr_is_compressed_id_o(instr_is_compressed_id),
		.instr_gets_expanded_id_o(instr_gets_expanded_id),
		.instr_expanded_id_o(instr_expanded_id),
		.instr_bp_taken_o(instr_bp_taken_id),
		.instr_fetch_err_o(instr_fetch_err),
		.instr_fetch_err_plus2_o(instr_fetch_err_plus2),
		.instr_fetch_cheriot_acc_vio_o(instr_fetch_cheriot_acc_vio),
		.instr_fetch_cheriot_bound_vio_o(instr_fetch_cheriot_bound_vio),
		.illegal_c_insn_id_o(illegal_c_insn_id),
		.dummy_instr_id_o(dummy_instr_id),
		.pc_if_o(pc_if),
		.pc_id_o(pc_id),
		.pmp_err_if_i(pmp_req_err[ibex_pkg_PMP_I]),
		.pmp_err_if_plus2_i(pmp_req_err[ibex_pkg_PMP_I2]),
		.instr_valid_clear_i(instr_valid_clear),
		.pc_set_i(pc_set),
		.pc_mux_i(pc_mux_id),
		.nt_branch_mispredict_i(nt_branch_mispredict),
		.exc_pc_mux_i(exc_pc_mux_id),
		.exc_cause(exc_cause),
		.dummy_instr_en_i(dummy_instr_en),
		.dummy_instr_mask_i(dummy_instr_mask),
		.dummy_instr_seed_en_i(dummy_instr_seed_en),
		.dummy_instr_seed_i(dummy_instr_seed),
		.icache_enable_i(icache_enable),
		.icache_inval_i(icache_inval),
		.icache_ecc_error_o(icache_ecc_error),
		.branch_target_ex_i(branch_target_ex),
		.nt_branch_addr_i(nt_branch_addr),
		.csr_mepc_i(csr_mepc),
		.csr_depc_i(csr_depc),
		.csr_mtvec_i(csr_mtvec),
		.csr_mtvec_init_o(csr_mtvec_init),
		.id_in_ready_i(id_in_ready),
		.pc_mismatch_alert_o(pc_mismatch_alert),
		.if_busy_o(if_busy),
		.pcc_cap_i(pcc_cap_r)
	);
	assign perf_iside_wait = id_in_ready & ~instr_valid_id;
	generate
		if (SecureIbex) begin : g_instr_req_gated_secure
			assign instr_req_gated = instr_req_int & (fetch_enable_i == ibex_pkg_IbexMuBiOn);
			assign instr_exec = fetch_enable_i == ibex_pkg_IbexMuBiOn;
		end
		else begin : g_instr_req_gated_non_secure
			wire unused_fetch_enable;
			assign unused_fetch_enable = ^fetch_enable_i[3:1];
			assign instr_req_gated = instr_req_int & fetch_enable_i[0];
			assign instr_exec = fetch_enable_i[0];
		end
	endgenerate
	ibex_id_stage #(
		.RV32E(RV32E),
		.RV32M(RV32M),
		.RV32B(RV32B),
		.BranchTargetALU(BranchTargetALU),
		.DataIndTiming(DataIndTiming),
		.WritebackStage(WritebackStage),
		.BranchPredictor(BranchPredictor),
		.MemECC(MemECC),
		.BaseIsa(BaseIsa)
	) id_stage_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.cheriot_enable_i(cheriot_enable_i),
		.ctrl_busy_o(ctrl_busy),
		.illegal_insn_o(illegal_insn_id),
		.instr_valid_i(instr_valid_id),
		.dummy_instr_id_i(dummy_instr_id),
		.instr_rdata_i(instr_rdata_id),
		.instr_rdata_alu_i(instr_rdata_alu_id),
		.instr_rdata_c_i(instr_rdata_c_id),
		.instr_is_compressed_i(instr_is_compressed_id),
		.instr_gets_expanded_i(instr_gets_expanded_id),
		.instr_bp_taken_i(instr_bp_taken_id),
		.branch_decision_i(branch_decision),
		.instr_first_cycle_id_o(instr_first_cycle_id),
		.instr_valid_clear_o(instr_valid_clear),
		.id_in_ready_o(id_in_ready),
		.instr_exec_i(instr_exec),
		.instr_req_o(instr_req_int),
		.pc_set_o(pc_set),
		.pc_mux_o(pc_mux_id),
		.nt_branch_mispredict_o(nt_branch_mispredict),
		.nt_branch_addr_o(nt_branch_addr),
		.exc_pc_mux_o(exc_pc_mux_id),
		.exc_cause_o(exc_cause),
		.icache_inval_o(icache_inval),
		.instr_fetch_err_i(instr_fetch_err),
		.instr_fetch_err_plus2_i(instr_fetch_err_plus2),
		.instr_fetch_cheriot_acc_vio_i(instr_fetch_cheriot_acc_vio),
		.instr_fetch_cheriot_bound_vio_i(instr_fetch_cheriot_bound_vio),
		.illegal_c_insn_i(illegal_c_insn_id),
		.pc_id_i(pc_id),
		.ex_valid_i(ex_valid),
		.lsu_resp_valid_i(lsu_resp_valid),
		.alu_operator_ex_o(alu_operator_ex),
		.alu_operand_a_ex_o(alu_operand_a_ex),
		.alu_operand_b_ex_o(alu_operand_b_ex),
		.imd_val_q_ex_o(imd_val_q_ex),
		.imd_val_d_ex_i(imd_val_d_ex),
		.imd_val_we_ex_i(imd_val_we_ex),
		.bt_a_operand_o(bt_a_operand),
		.bt_b_operand_o(bt_b_operand),
		.mult_en_ex_o(mult_en_ex),
		.div_en_ex_o(div_en_ex),
		.mult_sel_ex_o(mult_sel_ex),
		.div_sel_ex_o(div_sel_ex),
		.multdiv_operator_ex_o(multdiv_operator_ex),
		.multdiv_signed_mode_ex_o(multdiv_signed_mode_ex),
		.multdiv_operand_a_ex_o(multdiv_operand_a_ex),
		.multdiv_operand_b_ex_o(multdiv_operand_b_ex),
		.multdiv_ready_id_o(multdiv_ready_id),
		.csr_access_o(csr_access),
		.csr_op_o(csr_op),
		.csr_addr_o(csr_addr),
		.csr_op_en_o(csr_op_en),
		.csr_save_if_o(csr_save_if),
		.csr_save_id_o(csr_save_id),
		.csr_save_wb_o(csr_save_wb),
		.csr_restore_mret_id_o(csr_restore_mret_id),
		.csr_restore_dret_id_o(csr_restore_dret_id),
		.csr_save_cause_o(csr_save_cause),
		.csr_mepcc_clrtag_o(csr_mepcc_clrtag),
		.csr_mtval_o(csr_mtval),
		.priv_mode_i(priv_mode_id),
		.csr_mstatus_tw_i(csr_mstatus_tw),
		.illegal_csr_insn_i(illegal_csr_insn_id),
		.data_ind_timing_i(data_ind_timing),
		.csr_pcc_perm_sr_i(pcc_cap_r[42]),
		.lsu_req_o(rv32_lsu_req),
		.lsu_we_o(rv32_lsu_we),
		.lsu_type_o(rv32_lsu_type),
		.lsu_sign_ext_o(rv32_lsu_sign_ext),
		.lsu_wdata_o(rv32_lsu_wdata),
		.lsu_req_done_i(lsu_req_done),
		.lsu_addr_incr_req_i(rv32_lsu_addr_incr_req),
		.lsu_addr_last_i(rv32_lsu_addr_last),
		.lsu_load_err_i(lsu_load_err),
		.lsu_load_resp_intg_err_i(lsu_load_resp_intg_err),
		.lsu_store_err_i(lsu_store_err),
		.lsu_store_resp_intg_err_i(lsu_store_resp_intg_err),
		.lsu_err_is_cheriot_i(lsu_err_is_cheriot),
		.expecting_load_resp_o(expecting_load_resp_id),
		.expecting_store_resp_o(expecting_store_resp_id),
		.csr_mstatus_mie_i(csr_mstatus_mie),
		.irq_pending_i(irq_pending_o),
		.irqs_i(irqs),
		.irq_nm_i(irq_nm_i),
		.nmi_mode_o(nmi_mode),
		.debug_mode_o(debug_mode),
		.debug_mode_entering_o(debug_mode_entering),
		.debug_cause_o(debug_cause),
		.debug_csr_save_o(debug_csr_save),
		.debug_req_i(debug_req_i),
		.debug_single_step_i(debug_single_step),
		.debug_ebreakm_i(debug_ebreakm),
		.debug_ebreaku_i(debug_ebreaku),
		.trigger_match_i(trigger_match),
		.result_ex_i(result_ex),
		.csr_rdata_i(csr_rdata),
		.rf_raddr_a_o(rf_raddr_a),
		.rf_rdata_a_i(rf_rdata_a),
		.rf_raddr_b_o(rf_raddr_b),
		.rf_rdata_b_i(rf_rdata_b),
		.rf_ren_a_o(rf_ren_a),
		.rf_ren_b_o(rf_ren_b),
		.rf_waddr_id_o(rf_waddr_id),
		.rf_wdata_id_o(rf_wdata_id),
		.rf_we_id_o(rf_we_id),
		.rf_rd_a_wb_match_o(rf_rd_a_wb_match),
		.rf_rd_b_wb_match_o(rf_rd_b_wb_match),
		.rf_waddr_wb_i(rf_waddr_wb),
		.rf_wdata_fwd_wb_i(rf_wdata_fwd_wb),
		.rf_write_wb_i(rf_write_wb),
		.en_wb_o(en_wb),
		.instr_type_wb_o(instr_type_wb),
		.instr_perf_count_id_o(instr_perf_count_id),
		.ready_wb_i(ready_wb),
		.outstanding_load_wb_i(outstanding_load_wb),
		.outstanding_store_wb_i(outstanding_store_wb),
		.perf_jump_o(perf_jump),
		.perf_branch_o(perf_branch),
		.perf_tbranch_o(perf_tbranch),
		.perf_dside_wait_o(perf_dside_wait),
		.perf_mul_wait_o(perf_mul_wait),
		.perf_div_wait_o(perf_div_wait),
		.instr_id_done_o(instr_id_done),
		.cheriot_exec_id_o(cheriot_exec_id),
		.instr_is_cheriot_id_o(instr_is_cheriot_id),
		.instr_is_rv32lsu_id_o(instr_is_rv32lsu_id),
		.cheriot_imm12_o(cheriot_imm12),
		.cheriot_imm20_o(cheriot_imm20),
		.cheriot_imm21_o(cheriot_imm21),
		.cheriot_operator_o(cheriot_operator),
		.cheriot_cs2_dec_o(cheriot_cs2_dec),
		.cheriot_cap_field_sel_o(cheriot_cap_field_sel),
		.cheriot_adder_a_sel_o(cheriot_adder_a_sel),
		.cheriot_adder_b_sel_o(cheriot_adder_b_sel),
		.cheriot_setaddr_sel_o(cheriot_setaddr_sel),
		.cheriot_setbounds_sel_o(cheriot_setbounds_sel),
		.cheriot_load_o(cheriot_load_id),
		.cheriot_store_o(cheriot_store_id),
		.cheriot_ex_valid_i(cheriot_ex_valid),
		.cheriot_ex_err_i(cheriot_ex_err),
		.cheriot_ex_err_info_i(cheriot_ex_err_info),
		.cheriot_wb_err_i(cheriot_wb_err),
		.cheriot_wb_err_info_i(cheriot_wb_err_info),
		.cheriot_branch_req_i(cheriot_branch_req_spec),
		.cheriot_branch_target_i(branch_target_ex_cheriot)
	);
	assign unused_illegal_insn_id = illegal_insn_id;
	ibex_ex_block #(
		.RV32M(RV32M),
		.RV32B(RV32B),
		.BranchTargetALU(BranchTargetALU)
	) ex_block_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.alu_operator_i(alu_operator_ex),
		.alu_operand_a_i(alu_operand_a_ex),
		.alu_operand_b_i(alu_operand_b_ex),
		.bt_a_operand_i(bt_a_operand),
		.bt_b_operand_i(bt_b_operand),
		.multdiv_operator_i(multdiv_operator_ex),
		.mult_en_i(mult_en_ex),
		.div_en_i(div_en_ex),
		.mult_sel_i(mult_sel_ex),
		.div_sel_i(div_sel_ex),
		.multdiv_signed_mode_i(multdiv_signed_mode_ex),
		.multdiv_operand_a_i(multdiv_operand_a_ex),
		.multdiv_operand_b_i(multdiv_operand_b_ex),
		.multdiv_ready_id_i(multdiv_ready_id),
		.data_ind_timing_i(data_ind_timing),
		.imd_val_we_o(imd_val_we_ex),
		.imd_val_d_o(imd_val_d_ex),
		.imd_val_q_i(imd_val_q_ex),
		.alu_adder_result_ex_o(alu_adder_result_ex),
		.result_ex_o(result_ex),
		.branch_target_o(branch_target_ex_rv32),
		.branch_decision_o(branch_decision),
		.ex_valid_o(ex_valid)
	);
	function automatic [5:0] sv2v_cast_7F253;
		input reg [5:0] inp;
		sv2v_cast_7F253 = inp;
	endfunction
	function automatic [2:0] sv2v_cast_752DF;
		input reg [2:0] inp;
		sv2v_cast_752DF = inp;
	endfunction
	function automatic [3:0] sv2v_cast_A52E5;
		input reg [3:0] inp;
		sv2v_cast_A52E5 = inp;
	endfunction
	function automatic [8:0] sv2v_cast_A24F8;
		input reg [8:0] inp;
		sv2v_cast_A24F8 = inp;
	endfunction
	localparam [34:0] ibex_cheriot_pkg_NULL_CAP = {4'b0000, sv2v_cast_7F253(1'sb0), sv2v_cast_752DF(1'sb0), sv2v_cast_A52E5(1'sb0), sv2v_cast_A24F8(1'sb0), sv2v_cast_A24F8(1'sb0)};
	localparam [111:0] ibex_cheriot_pkg_NULL_DECODED_CAP = 112'b0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	generate
		if (BaseIsa == 32'sd1) begin : g_cheriot_ex
			ibex_cheriot_ex #(.WritebackStage(WritebackStage)) u_ibex_cheriot_ex(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.cheriot_enable_i(cheriot_enable_i),
				.debug_mode_i(debug_mode),
				.fwd_we_i(rf_write_wb),
				.fwd_waddr_i(rf_waddr_wb),
				.fwd_wdata_i(rf_wdata_fwd_wb),
				.fwd_wcap_i(rf_wcap_fwd_wb),
				.rf_raddr_a_i(rf_raddr_a),
				.rf_rdata_a_i(rf_rdata_a),
				.rf_rcap_a_i(rf_rcap_a),
				.rf_raddr_b_i(rf_raddr_b),
				.rf_rdata_b_i(rf_rdata_b),
				.rf_rcap_b_i(rf_rcap_b),
				.rf_waddr_i(rf_waddr_id),
				.pcc_cap_i(pcc_cap_r),
				.pcc_cap_o(pcc_cap_w),
				.pc_id_i(pc_id),
				.branch_req_o(cheriot_branch_req),
				.branch_req_spec_o(cheriot_branch_req_spec),
				.branch_target_o(branch_target_ex_cheriot),
				.cheriot_exec_id_i(cheriot_exec_id),
				.instr_valid_i(instr_valid_id),
				.instr_first_cycle_i(instr_first_cycle_id),
				.instr_is_cheriot_i(instr_is_cheriot_id),
				.instr_is_rv32lsu_i(instr_is_rv32lsu_id),
				.instr_is_compressed_i(instr_is_compressed_id),
				.cheriot_imm12_i(cheriot_imm12),
				.cheriot_imm20_i(cheriot_imm20),
				.cheriot_imm21_i(cheriot_imm21),
				.cheriot_operator_i(cheriot_operator),
				.cheriot_cs2_dec_i(cheriot_cs2_dec),
				.cheriot_cap_field_sel_i(cheriot_cap_field_sel),
				.cheriot_adder_a_sel_i(cheriot_adder_a_sel),
				.cheriot_adder_b_sel_i(cheriot_adder_b_sel),
				.cheriot_setaddr_sel_i(cheriot_setaddr_sel),
				.cheriot_setbounds_sel_i(cheriot_setbounds_sel),
				.cheriot_rf_we_o(cheriot_rf_we),
				.result_data_o(cheriot_result_data),
				.result_cap_o(cheriot_result_cap),
				.cheriot_ex_valid_o(cheriot_ex_valid),
				.cheriot_ex_err_o(cheriot_ex_err),
				.cheriot_ex_err_info_o(cheriot_ex_err_info),
				.cheriot_wb_err_o(cheriot_wb_err),
				.cheriot_wb_err_info_o(cheriot_wb_err_info),
				.lsu_req_o(lsu_req),
				.lsu_is_cap_o(lsu_is_cap),
				.lsu_lc_clrperm_o(lsu_lc_clrperm),
				.lsu_cheriot_err_o(lsu_cheriot_err),
				.lsu_we_o(lsu_we),
				.lsu_addr_o(lsu_addr),
				.lsu_type_o(lsu_type),
				.lsu_wdata_o(lsu_wdata),
				.lsu_wcap_o(lsu_wcap),
				.lsu_sign_ext_o(lsu_sign_ext),
				.addr_incr_req_i(lsu_addr_incr_req),
				.addr_last_i(lsu_addr_last),
				.rv32_lsu_req_i(rv32_lsu_req),
				.rv32_lsu_we_i(rv32_lsu_we),
				.rv32_lsu_type_i(rv32_lsu_type),
				.rv32_lsu_wdata_i(rv32_lsu_wdata),
				.rv32_lsu_sign_ext_i(rv32_lsu_sign_ext),
				.rv32_lsu_addr_i(alu_adder_result_ex),
				.rv32_addr_incr_req_o(rv32_lsu_addr_incr_req),
				.rv32_addr_last_o(rv32_lsu_addr_last),
				.csr_rdata_i(cheriot_csr_rdata),
				.csr_rcap_i(cheriot_csr_rcap),
				.csr_mstatus_mie_i(csr_mstatus_mie),
				.csr_access_o(cheriot_csr_access),
				.csr_addr_o(cheriot_csr_addr),
				.csr_wdata_o(cheriot_csr_wdata),
				.csr_wcap_o(cheriot_csr_wcap),
				.csr_op_o(cheriot_csr_op),
				.csr_op_en_o(cheriot_csr_op_en),
				.csr_set_mie_o(cheriot_csr_set_mie),
				.csr_clr_mie_o(cheriot_csr_clr_mie),
				.csr_mshwm_i(csr_mshwm),
				.csr_mshwmb_i(csr_mshwmb),
				.csr_mshwm_set_o(csr_mshwm_set),
				.csr_mshwm_new_o(csr_mshwm_new),
				.csr_dbg_tclr_fault_i(csr_dbg_tclr_fault)
			);
			assign branch_target_ex = (instr_valid_id & instr_is_cheriot_id ? branch_target_ex_cheriot : branch_target_ex_rv32);
		end
		else begin : gen_no_cheriot_ex
			assign cheriot_branch_req = 1'b0;
			assign cheriot_branch_req_spec = 1'b0;
			assign branch_target_ex = branch_target_ex_rv32;
			assign pcc_cap_w = ibex_cheriot_pkg_NULL_DECODED_CAP;
			assign cheriot_rf_we = 1'b0;
			assign cheriot_result_data = 32'h00000000;
			assign cheriot_result_cap = ibex_cheriot_pkg_NULL_CAP;
			assign cheriot_ex_valid = 1'b0;
			assign cheriot_ex_err = 1'b0;
			assign cheriot_ex_err_info = 12'h000;
			assign cheriot_wb_err = 1'b0;
			assign cheriot_wb_err_info = 16'h0000;
			assign lsu_req = rv32_lsu_req;
			assign lsu_is_cap = 1'b0;
			assign lsu_lc_clrperm = 1'sb0;
			assign lsu_cheriot_err = 1'b0;
			assign lsu_we = rv32_lsu_we;
			assign lsu_addr = alu_adder_result_ex;
			assign lsu_type = rv32_lsu_type;
			assign lsu_wdata = rv32_lsu_wdata;
			assign lsu_wcap = ibex_cheriot_pkg_NULL_CAP;
			assign lsu_sign_ext = rv32_lsu_sign_ext;
			assign rv32_lsu_addr_incr_req = lsu_addr_incr_req;
			assign rv32_lsu_addr_last = lsu_addr_last;
			assign cheriot_csr_access = 1'b0;
			assign cheriot_csr_addr = 5'h00;
			assign cheriot_csr_wdata = 32'h00000000;
			assign cheriot_csr_wcap = ibex_cheriot_pkg_NULL_CAP;
			assign cheriot_csr_op = 5'd0;
			assign cheriot_csr_op_en = 1'b0;
			assign cheriot_csr_set_mie = 1'b0;
			assign cheriot_csr_clr_mie = 1'b0;
			assign csr_mshwm_set = 1'b0;
			assign csr_mshwm_new = 32'h00000000;
			assign branch_target_ex_cheriot = 32'h00000000;
			wire unused_cheriot_core_sigs;
			assign unused_cheriot_core_sigs = ((((((((((((((((((((^rf_rcap_a_ecc_i | ^rf_rcap_b_ecc_i) | cheriot_exec_id) | instr_is_rv32lsu_id) | ^cheriot_imm12) | ^cheriot_imm20) | ^cheriot_imm21) | ^cheriot_cs2_dec) | ^cheriot_operator) | ^cheriot_csr_rdata) | ^cheriot_csr_rcap) | csr_dbg_tclr_fault) | ^csr_mshwm) | ^csr_mshwmb) | ^rf_wcap_fwd_wb) | ^cheriot_cap_field_sel) | ^cheriot_adder_a_sel) | ^cheriot_adder_b_sel) | ^cheriot_setaddr_sel) | ^cheriot_setbounds_sel) | ^rf_rcap_a) | ^rf_rcap_b;
		end
	endgenerate
	localparam [31:0] ibex_pkg_PMP_D = 2;
	assign data_req_o = data_req_out & ~pmp_req_err[ibex_pkg_PMP_D];
	assign lsu_resp_err = lsu_load_err | lsu_store_err;
	ibex_load_store_unit #(
		.MemECC(MemECC),
		.MemDataWidth(MemDataWidth),
		.BaseIsa(BaseIsa)
	) load_store_unit_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.cheriot_enable_i(cheriot_enable_i),
		.data_req_o(data_req_out),
		.data_gnt_i(data_gnt_i),
		.data_rvalid_i(data_rvalid_i),
		.data_bus_err_i(data_err_i),
		.data_pmp_err_i(pmp_req_err[ibex_pkg_PMP_D]),
		.data_addr_o(data_addr_o),
		.data_we_o(data_we_o),
		.data_be_o(data_be_o),
		.data_wdata_o(data_wdata_o),
		.data_tag_o(data_tag_o),
		.data_rdata_i(data_rdata_i),
		.data_tag_i(data_tag_i),
		.lsu_we_i(lsu_we),
		.lsu_type_i(lsu_type),
		.lsu_wdata_i(lsu_wdata),
		.lsu_wcap_i(lsu_wcap),
		.lsu_sign_ext_i(lsu_sign_ext),
		.lsu_rdata_o(rf_wdata_lsu),
		.lsu_rcap_o(rf_wcap_lsu),
		.lsu_rdata_valid_o(lsu_rdata_valid),
		.lsu_req_i(lsu_req),
		.lsu_is_cap_i(lsu_is_cap),
		.lsu_lc_clrperm_i(lsu_lc_clrperm),
		.lsu_cheriot_err_i(lsu_cheriot_err),
		.adder_result_ex_i(lsu_addr),
		.addr_incr_req_o(lsu_addr_incr_req),
		.addr_last_o(lsu_addr_last),
		.lsu_req_done_o(lsu_req_done),
		.lsu_resp_valid_o(lsu_resp_valid),
		.load_err_o(lsu_load_err_raw),
		.load_resp_intg_err_o(lsu_load_resp_intg_err),
		.store_err_o(lsu_store_err_raw),
		.store_resp_intg_err_o(lsu_store_resp_intg_err),
		.lsu_err_is_cheriot_o(lsu_err_is_cheriot),
		.busy_o(lsu_busy),
		.perf_load_o(perf_load),
		.perf_store_o(perf_store)
	);
	ibex_wb_stage #(
		.ResetAll(ResetAll),
		.WritebackStage(WritebackStage),
		.DummyInstructions(DummyInstructions)
	) wb_stage_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.en_wb_i(en_wb),
		.instr_type_wb_i(instr_type_wb),
		.pc_id_i(pc_id),
		.instr_is_compressed_id_i(instr_is_compressed_id),
		.instr_perf_count_id_i(instr_perf_count_id),
		.instr_is_cheriot_i(instr_is_cheriot_id),
		.cheriot_load_i(cheriot_load_id),
		.cheriot_store_i(cheriot_store_id),
		.ready_wb_o(ready_wb),
		.rf_write_wb_o(rf_write_wb),
		.outstanding_load_wb_o(outstanding_load_wb),
		.outstanding_store_wb_o(outstanding_store_wb),
		.pc_wb_o(pc_wb),
		.perf_instr_ret_wb_o(perf_instr_ret_wb),
		.perf_instr_ret_compressed_wb_o(perf_instr_ret_compressed_wb),
		.perf_instr_ret_wb_spec_o(perf_instr_ret_wb_spec),
		.perf_instr_ret_compressed_wb_spec_o(perf_instr_ret_compressed_wb_spec),
		.rf_waddr_id_i(rf_waddr_id),
		.rf_wdata_id_i(rf_wdata_id),
		.rf_we_id_i(rf_we_id),
		.dummy_instr_id_i(dummy_instr_id),
		.cheriot_rf_we_i(cheriot_rf_we),
		.cheriot_rf_wdata_i(cheriot_result_data),
		.cheriot_rf_wcap_i(cheriot_result_cap),
		.rf_wdata_lsu_i(rf_wdata_lsu),
		.rf_wcap_lsu_i(rf_wcap_lsu),
		.rf_we_lsu_i(rf_we_lsu),
		.rf_wdata_fwd_wb_o(rf_wdata_fwd_wb),
		.rf_wcap_fwd_wb_o(rf_wcap_fwd_wb),
		.rf_waddr_wb_o(rf_waddr_wb),
		.rf_wdata_wb_o(rf_wdata_wb),
		.rf_wcap_wb_o(rf_wcap_wb),
		.rf_we_wb_o(rf_we_wb),
		.dummy_instr_wb_o(dummy_instr_wb),
		.lsu_resp_valid_i(lsu_resp_valid),
		.lsu_resp_err_i(lsu_resp_err),
		.cheriot_wb_err_i(cheriot_wb_err),
		.instr_done_wb_o(instr_done_wb)
	);
	generate
		if (SecureIbex) begin : g_check_mem_response
			assign lsu_load_err = lsu_load_err_raw & (outstanding_load_wb | expecting_load_resp_id);
			assign lsu_store_err = lsu_store_err_raw & (outstanding_store_wb | expecting_store_resp_id);
			assign rf_we_lsu = lsu_rdata_valid & (outstanding_load_wb | expecting_load_resp_id);
		end
		else begin : g_no_check_mem_response
			assign lsu_load_err = lsu_load_err_raw;
			assign lsu_store_err = lsu_store_err_raw;
			assign rf_we_lsu = lsu_rdata_valid;
			wire unused_expecting_load_resp_id;
			wire unused_expecting_store_resp_id;
			assign unused_expecting_load_resp_id = expecting_load_resp_id;
			assign unused_expecting_store_resp_id = expecting_store_resp_id;
		end
	endgenerate
	assign dummy_instr_id_o = dummy_instr_id;
	assign dummy_instr_wb_o = dummy_instr_wb;
	assign rf_raddr_a_o = rf_raddr_a;
	assign rf_waddr_wb_o = rf_waddr_wb;
	assign rf_we_wb_o = rf_we_wb;
	assign rf_raddr_b_o = rf_raddr_b;
	function automatic [34:0] sv2v_cast_4FBCE;
		input reg [34:0] inp;
		sv2v_cast_4FBCE = inp;
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_regcap_to_vec;
		input reg [34:0] cap;
		ibex_cheriot_pkg_cheriot_regcap_to_vec = sv2v_cast_4FBCE(cap);
	endfunction
	generate
		if (RegFileECC) begin : gen_regfile_ecc
			wire [1:0] rf_ecc_err_a;
			wire [1:0] rf_ecc_err_b;
			wire rf_ecc_err_a_id;
			wire rf_ecc_err_b_id;
			prim_secded_inv_39_32_enc regfile_ecc_enc(
				.data_i(rf_wdata_wb),
				.data_o(rf_wdata_wb_ecc_o)
			);
			prim_secded_inv_39_32_dec regfile_ecc_dec_a(
				.data_i(rf_rdata_a_ecc_i),
				.data_o(),
				.syndrome_o(),
				.err_o(rf_ecc_err_a)
			);
			prim_secded_inv_39_32_dec regfile_ecc_dec_b(
				.data_i(rf_rdata_b_ecc_i),
				.data_o(),
				.syndrome_o(),
				.err_o(rf_ecc_err_b)
			);
			assign rf_rdata_a = rf_rdata_a_ecc_i[31:0];
			assign rf_rdata_b = rf_rdata_b_ecc_i[31:0];
			if (BaseIsa == 32'sd1) begin : gen_cheriot_cap_ecc
				wire [1:0] rf_cap_ecc_err_a;
				wire [1:0] rf_cap_ecc_err_b;
				wire [63:0] wcap_ecc_tmp;
				wire [56:0] unused_wcap_ecc_tmp;
				prim_secded_inv_64_57_enc regfile_cap_ecc_enc(
					.data_i({22'b0000000000000000000000, ibex_cheriot_pkg_cheriot_regcap_to_vec(rf_wcap_wb)}),
					.data_o(wcap_ecc_tmp)
				);
				assign rf_wcap_ecc_wb_o = {wcap_ecc_tmp[63:57], ibex_cheriot_pkg_cheriot_regcap_to_vec(rf_wcap_wb)};
				assign unused_wcap_ecc_tmp = wcap_ecc_tmp[56:0];
				prim_secded_inv_64_57_dec regfile_cap_ecc_dec_a(
					.data_i({rf_rcap_a_ecc_i[RegFileCapEccWidth - 1:ibex_cheriot_pkg_REGCAP_W], 22'b0000000000000000000000, rf_rcap_a_ecc_i[34:0]}),
					.data_o(),
					.syndrome_o(),
					.err_o(rf_cap_ecc_err_a)
				);
				prim_secded_inv_64_57_dec regfile_cap_ecc_dec_b(
					.data_i({rf_rcap_b_ecc_i[RegFileCapEccWidth - 1:ibex_cheriot_pkg_REGCAP_W], 22'b0000000000000000000000, rf_rcap_b_ecc_i[34:0]}),
					.data_o(),
					.syndrome_o(),
					.err_o(rf_cap_ecc_err_b)
				);
				assign rf_ecc_err_a_id = ((|rf_ecc_err_a | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & |rf_cap_ecc_err_a)) & rf_ren_a) & ~(rf_rd_a_wb_match & rf_write_wb);
				assign rf_ecc_err_b_id = ((|rf_ecc_err_b | ((cheriot_enable_i == ibex_pkg_IbexMuBiOn) & |rf_cap_ecc_err_b)) & rf_ren_b) & ~(rf_rd_b_wb_match & rf_write_wb);
				assign rf_ecc_err_comb = instr_valid_id & (rf_ecc_err_a_id | rf_ecc_err_b_id);
			end
			else begin : gen_no_cheriot_cap_ecc
				wire unused_rf_cap_ecc_i;
				assign unused_rf_cap_ecc_i = ^rf_rcap_a_ecc_i ^ ^rf_rcap_b_ecc_i;
				assign rf_wcap_ecc_wb_o = {7'b0000000, ibex_cheriot_pkg_cheriot_regcap_to_vec(rf_wcap_wb)};
				assign rf_ecc_err_a_id = (|rf_ecc_err_a & rf_ren_a) & ~(rf_rd_a_wb_match & rf_write_wb);
				assign rf_ecc_err_b_id = (|rf_ecc_err_b & rf_ren_b) & ~(rf_rd_b_wb_match & rf_write_wb);
				assign rf_ecc_err_comb = instr_valid_id & (rf_ecc_err_a_id | rf_ecc_err_b_id);
			end
		end
		else begin : gen_no_regfile_ecc
			wire unused_rf_ren_a;
			wire unused_rf_ren_b;
			wire unused_rf_rd_a_wb_match;
			wire unused_rf_rd_b_wb_match;
			assign unused_rf_ren_a = rf_ren_a;
			assign unused_rf_ren_b = rf_ren_b;
			assign unused_rf_rd_a_wb_match = rf_rd_a_wb_match;
			assign unused_rf_rd_b_wb_match = rf_rd_b_wb_match;
			assign rf_wdata_wb_ecc_o = rf_wdata_wb;
			assign rf_wcap_ecc_wb_o = ibex_cheriot_pkg_cheriot_regcap_to_vec(rf_wcap_wb);
			assign rf_rdata_a = rf_rdata_a_ecc_i;
			assign rf_rdata_b = rf_rdata_b_ecc_i;
			assign rf_ecc_err_comb = 1'b0;
		end
	endgenerate
	wire [31:0] crash_dump_mtval;
	assign crash_dump_o[159-:32] = pc_id;
	assign crash_dump_o[127-:32] = pc_if;
	assign crash_dump_o[95-:32] = lsu_addr_last;
	assign crash_dump_o[63-:32] = csr_mepc;
	assign crash_dump_o[31-:32] = crash_dump_mtval;
	assign alert_minor_o = icache_ecc_error;
	generate
		if (BaseIsa == 32'sd1) begin : gen_cheriot_enable_check
			assign cheriot_enable_mubi_err = instr_exec & !((cheriot_enable_i == ibex_pkg_IbexMuBiOn) || (cheriot_enable_i == ibex_pkg_IbexMuBiOff));
		end
		else begin : gen_no_cheriot_enable_check
			assign cheriot_enable_mubi_err = 1'b0;
		end
	endgenerate
	assign alert_major_internal_o = (((rf_ecc_err_comb | pc_mismatch_alert) | csr_shadow_err) | cheriot_fatal_err) | cheriot_enable_mubi_err;
	assign alert_major_bus_o = (lsu_load_resp_intg_err | lsu_store_resp_intg_err) | instr_intg_err;
	assign csr_wdata = alu_operand_a_ex;
	ibex_cs_registers #(
		.DbgTriggerEn(DbgTriggerEn),
		.DbgHwBreakNum(DbgHwBreakNum),
		.DataIndTiming(DataIndTiming),
		.DummyInstructions(DummyInstructions),
		.ShadowCSR(ShadowCSR),
		.ICache(ICache),
		.MHPMCounterNum(MHPMCounterNum),
		.MHPMCounterWidth(MHPMCounterWidth),
		.PMPEnable(PMPEnable),
		.PMPGranularity(PMPGranularity),
		.PMPNumRegions(PMPNumRegions),
		.PMPRstCfg(PMPRstCfg),
		.PMPRstAddr(PMPRstAddr),
		.PMPRstMsecCfg(PMPRstMsecCfg),
		.RV32E(RV32E),
		.RV32M(RV32M),
		.RV32B(RV32B),
		.CsrMvendorId(CsrMvendorId),
		.CsrMimpId(CsrMimpId),
		.BaseIsa(BaseIsa)
	) cs_registers_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.cheriot_enable_i(cheriot_enable_i),
		.hart_id_i(hart_id_i),
		.priv_mode_id_o(priv_mode_id),
		.priv_mode_lsu_o(priv_mode_lsu),
		.csr_mtvec_o(csr_mtvec),
		.csr_mtvec_init_i(csr_mtvec_init),
		.boot_addr_i(boot_addr_i),
		.csr_access_i(csr_access),
		.csr_addr_i(csr_addr),
		.csr_wdata_i(csr_wdata),
		.csr_op_i(csr_op),
		.csr_op_en_i(csr_op_en),
		.csr_rdata_o(csr_rdata),
		.cheriot_csr_access_i(cheriot_csr_access),
		.cheriot_csr_addr_i(cheriot_csr_addr),
		.cheriot_csr_wdata_i(cheriot_csr_wdata),
		.cheriot_csr_wcap_i(cheriot_csr_wcap),
		.cheriot_csr_op_i(cheriot_csr_op),
		.cheriot_csr_op_en_i(cheriot_csr_op_en),
		.cheriot_csr_set_mie_i(cheriot_csr_set_mie),
		.cheriot_csr_clr_mie_i(cheriot_csr_clr_mie),
		.cheriot_csr_rdata_o(cheriot_csr_rdata),
		.cheriot_csr_rcap_o(cheriot_csr_rcap),
		.csr_mshwm_o(csr_mshwm),
		.csr_mshwmb_o(csr_mshwmb),
		.csr_mshwm_set_i(csr_mshwm_set),
		.csr_mshwm_new_i(csr_mshwm_new),
		.irq_software_i(irq_software_i),
		.irq_timer_i(irq_timer_i),
		.irq_external_i(irq_external_i),
		.irq_fast_i(irq_fast_i),
		.nmi_mode_i(nmi_mode),
		.irq_pending_o(irq_pending_o),
		.irqs_o(irqs),
		.csr_mstatus_mie_o(csr_mstatus_mie),
		.csr_mstatus_tw_o(csr_mstatus_tw),
		.csr_mepc_o(csr_mepc),
		.csr_mtval_o(crash_dump_mtval),
		.csr_pmp_cfg_o(csr_pmp_cfg),
		.csr_pmp_addr_o(csr_pmp_addr),
		.csr_pmp_mseccfg_o(csr_pmp_mseccfg),
		.csr_depc_o(csr_depc),
		.debug_mode_i(debug_mode),
		.debug_mode_entering_i(debug_mode_entering),
		.debug_cause_i(debug_cause),
		.debug_csr_save_i(debug_csr_save),
		.debug_single_step_o(debug_single_step),
		.debug_ebreakm_o(debug_ebreakm),
		.debug_ebreaku_o(debug_ebreaku),
		.trigger_match_o(trigger_match),
		.pc_if_i(pc_if),
		.pc_id_i(pc_id),
		.pc_wb_i(pc_wb),
		.data_ind_timing_o(data_ind_timing),
		.dummy_instr_en_o(dummy_instr_en),
		.dummy_instr_mask_o(dummy_instr_mask),
		.dummy_instr_seed_en_o(dummy_instr_seed_en),
		.dummy_instr_seed_o(dummy_instr_seed),
		.icache_enable_o(icache_enable),
		.csr_shadow_err_o(csr_shadow_err),
		.ic_scr_key_valid_i(ic_scr_key_valid_i),
		.mcounteren_writable_i(mcounteren_writable_i),
		.csr_save_if_i(csr_save_if),
		.csr_save_id_i(csr_save_id),
		.csr_save_wb_i(csr_save_wb),
		.csr_restore_mret_i(csr_restore_mret_id),
		.csr_restore_dret_i(csr_restore_dret_id),
		.csr_save_cause_i(csr_save_cause),
		.csr_mepcc_clrtag_i(csr_mepcc_clrtag),
		.csr_mcause_i(exc_cause),
		.csr_mtval_i(csr_mtval),
		.illegal_csr_insn_o(illegal_csr_insn_id),
		.double_fault_seen_o(double_fault_seen_o),
		.instr_ret_i(perf_instr_ret_wb),
		.instr_ret_compressed_i(perf_instr_ret_compressed_wb),
		.instr_ret_spec_i(perf_instr_ret_wb_spec),
		.instr_ret_compressed_spec_i(perf_instr_ret_compressed_wb_spec),
		.iside_wait_i(perf_iside_wait),
		.jump_i(perf_jump),
		.branch_i(perf_branch),
		.branch_taken_i(perf_tbranch),
		.mem_load_i(perf_load),
		.mem_store_i(perf_store),
		.dside_wait_i(perf_dside_wait),
		.mul_wait_i(perf_mul_wait),
		.div_wait_i(perf_div_wait),
		.cheriot_branch_req_i(cheriot_branch_req),
		.cheriot_branch_target_i(branch_target_ex_cheriot),
		.pcc_cap_i(pcc_cap_w),
		.pcc_cap_o(pcc_cap_r),
		.csr_dbg_tclr_fault_o(csr_dbg_tclr_fault),
		.cheriot_fatal_err_o(cheriot_fatal_err)
	);
	generate
		if (PMPEnable) begin : g_pmp
			wire [31:0] pc_if_inc;
			wire [101:0] pmp_req_addr;
			wire [5:0] pmp_req_type;
			wire [5:0] pmp_priv_lvl;
			wire [0:2] pmp_req_err_raw;
			assign pc_if_inc = pc_if + 32'd2;
			if (BaseIsa == 32'sd1) begin : g_pmp_addr_gate
				assign pmp_req_addr[68+:34] = (cheriot_enable_i == ibex_pkg_IbexMuBiOn ? {34 {1'sb0}} : {2'b00, pc_if});
				assign pmp_req_addr[34+:34] = (cheriot_enable_i == ibex_pkg_IbexMuBiOn ? {34 {1'sb0}} : {2'b00, pc_if_inc});
				assign pmp_req_addr[0+:34] = (cheriot_enable_i == ibex_pkg_IbexMuBiOn ? {34 {1'sb0}} : {2'b00, data_addr_o[31:0]});
			end
			else begin : g_pmp_addr_no_gate
				assign pmp_req_addr[68+:34] = {2'b00, pc_if};
				assign pmp_req_addr[34+:34] = {2'b00, pc_if_inc};
				assign pmp_req_addr[0+:34] = {2'b00, data_addr_o[31:0]};
			end
			assign pmp_req_type[4+:2] = 2'b00;
			assign pmp_priv_lvl[4+:2] = priv_mode_id;
			assign pmp_req_type[2+:2] = 2'b00;
			assign pmp_priv_lvl[2+:2] = priv_mode_id;
			assign pmp_req_type[0+:2] = (data_we_o ? 2'b01 : 2'b10);
			assign pmp_priv_lvl[0+:2] = priv_mode_lsu;
			ibex_pmp #(
				.DmBaseAddr(DmBaseAddr),
				.DmAddrMask(DmAddrMask),
				.PMPGranularity(PMPGranularity),
				.PMPNumChan(PMPNumChan),
				.PMPNumRegions(PMPNumRegions)
			) pmp_i(
				.csr_pmp_cfg_i(csr_pmp_cfg),
				.csr_pmp_addr_i(csr_pmp_addr),
				.csr_pmp_mseccfg_i(csr_pmp_mseccfg),
				.debug_mode_i(debug_mode),
				.priv_mode_i(pmp_priv_lvl),
				.pmp_req_addr_i(pmp_req_addr),
				.pmp_req_type_i(pmp_req_type),
				.pmp_req_err_o(pmp_req_err_raw)
			);
			if (BaseIsa == 32'sd1) begin : g_pmp_cheriot_gate
				assign pmp_req_err[ibex_pkg_PMP_I] = (cheriot_enable_i == ibex_pkg_IbexMuBiOn ? 1'b0 : pmp_req_err_raw[ibex_pkg_PMP_I]);
				assign pmp_req_err[ibex_pkg_PMP_I2] = (cheriot_enable_i == ibex_pkg_IbexMuBiOn ? 1'b0 : pmp_req_err_raw[ibex_pkg_PMP_I2]);
				assign pmp_req_err[ibex_pkg_PMP_D] = (cheriot_enable_i == ibex_pkg_IbexMuBiOn ? 1'b0 : pmp_req_err_raw[ibex_pkg_PMP_D]);
			end
			else begin : g_pmp_no_cheriot_gate
				assign pmp_req_err[ibex_pkg_PMP_I] = pmp_req_err_raw[ibex_pkg_PMP_I];
				assign pmp_req_err[ibex_pkg_PMP_I2] = pmp_req_err_raw[ibex_pkg_PMP_I2];
				assign pmp_req_err[ibex_pkg_PMP_D] = pmp_req_err_raw[ibex_pkg_PMP_D];
			end
		end
		else begin : g_no_pmp
			wire [1:0] unused_priv_lvl_ls;
			wire [(PMPNumRegions * 34) - 1:0] unused_csr_pmp_addr;
			wire [(PMPNumRegions * 6) - 1:0] unused_csr_pmp_cfg;
			wire [2:0] unused_csr_pmp_mseccfg;
			assign unused_priv_lvl_ls = priv_mode_lsu;
			assign unused_csr_pmp_addr = csr_pmp_addr;
			assign unused_csr_pmp_cfg = csr_pmp_cfg;
			assign unused_csr_pmp_mseccfg = csr_pmp_mseccfg;
			assign pmp_req_err[ibex_pkg_PMP_I] = 1'b0;
			assign pmp_req_err[ibex_pkg_PMP_I2] = 1'b0;
			assign pmp_req_err[ibex_pkg_PMP_D] = 1'b0;
		end
	endgenerate
	wire unused_instr_new_id;
	wire unused_instr_id_done;
	wire unused_instr_done_wb;
	wire unused_instr_expanded_id;
	wire unused_instr_gets_expanded_id;
	assign unused_instr_id_done = instr_id_done;
	assign unused_instr_new_id = instr_new_id;
	assign unused_instr_done_wb = instr_done_wb;
	assign unused_instr_expanded_id = ^instr_expanded_id;
	assign unused_instr_gets_expanded_id = ^instr_gets_expanded_id;
endmodule
module prim_fifo_sync (
	clk_i,
	rst_ni,
	clr_i,
	wvalid_i,
	wready_o,
	wdata_i,
	rvalid_o,
	rready_i,
	rdata_o,
	full_o,
	depth_o,
	err_o
);
	parameter [31:0] Width = 16;
	parameter [0:0] Pass = 1'b1;
	parameter [31:0] Depth = 4;
	parameter [0:0] OutputZeroIfEmpty = 1'b1;
	parameter [0:0] NeverClears = 1'b0;
	parameter [0:0] Secure = 1'b0;
	function automatic integer prim_util_pkg_vbits;
		input integer value;
		prim_util_pkg_vbits = (value == 1 ? 1 : $clog2(value));
	endfunction
	localparam signed [31:0] DepthW = prim_util_pkg_vbits(Depth + 1);
	input clk_i;
	input rst_ni;
	input clr_i;
	input wvalid_i;
	output wire wready_o;
	input [Width - 1:0] wdata_i;
	output wire rvalid_o;
	input rready_i;
	output wire [Width - 1:0] rdata_o;
	output wire full_o;
	output wire [DepthW - 1:0] depth_o;
	output wire err_o;
	function automatic signed [Width - 1:0] sv2v_cast_62596_signed;
		input reg signed [Width - 1:0] inp;
		sv2v_cast_62596_signed = inp;
	endfunction
	generate
		if (Depth == 0) begin : gen_passthru_fifo
			assign depth_o = 1'b0;
			assign rvalid_o = wvalid_i;
			assign rdata_o = wdata_i;
			assign wready_o = rready_i;
			assign full_o = 1'b1;
			wire unused_clr;
			assign unused_clr = clr_i;
			assign err_o = 1'b0;
		end
		else if (Depth == 1) begin : gen_singleton_fifo
			wire full_d;
			reg full_q;
			assign full_o = full_q;
			assign depth_o = full_q;
			assign wready_o = ~full_q;
			assign rvalid_o = full_q || (Pass && wvalid_i);
			assign full_d = (rvalid_o ? !rready_i : wvalid_i) && !clr_i;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					full_q <= 1'b0;
				else
					full_q <= full_d;
			reg [Width - 1:0] storage;
			always @(posedge clk_i)
				if (wvalid_i && wready_o)
					storage <= wdata_i;
			wire [Width - 1:0] rdata_int;
			assign rdata_int = (full_q || (Pass == 1'b0) ? storage : wdata_i);
			assign rdata_o = (OutputZeroIfEmpty && !rvalid_o ? sv2v_cast_62596_signed(0) : rdata_int);
			if (!Secure) begin : gen_not_secure
				assign err_o = 1'b0;
			end
			else begin : gen_secure
				wire inv_full;
				prim_flop #(
					.Width(1),
					.ResetValue(1'b1)
				) u_inv_full(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.d_i(~full_d),
					.q_o(inv_full)
				);
				wire err_d;
				reg err_q;
				assign err_d = ~(full_q ^ inv_full);
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						err_q <= 1'b0;
					else
						err_q <= err_d;
				assign err_o = err_q;
			end
		end
		else begin : gen_normal_fifo
			localparam [31:0] PtrW = prim_util_pkg_vbits(Depth);
			wire [PtrW - 1:0] fifo_wptr;
			wire [PtrW - 1:0] fifo_rptr;
			wire fifo_incr_wptr;
			wire fifo_incr_rptr;
			wire fifo_empty;
			reg under_rst;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					under_rst <= 1'b1;
				else if (under_rst)
					under_rst <= ~under_rst;
			wire empty;
			assign wready_o = ~full_o & ~under_rst;
			prim_fifo_sync_cnt #(
				.Depth(Depth),
				.Secure(Secure),
				.NeverClears(NeverClears)
			) u_fifo_cnt(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.clr_i(clr_i),
				.incr_wptr_i(fifo_incr_wptr),
				.incr_rptr_i(fifo_incr_rptr),
				.wptr_o(fifo_wptr),
				.rptr_o(fifo_rptr),
				.full_o(full_o),
				.empty_o(fifo_empty),
				.depth_o(depth_o),
				.err_o(err_o)
			);
			assign fifo_incr_wptr = wvalid_i & wready_o;
			assign fifo_incr_rptr = (rvalid_o & rready_i) & ~under_rst;
			reg [(Depth * Width) - 1:0] storage;
			wire [Width - 1:0] storage_rdata;
			assign storage_rdata = storage[fifo_rptr * Width+:Width];
			always @(posedge clk_i)
				if (fifo_incr_wptr)
					storage[fifo_wptr * Width+:Width] <= wdata_i;
			wire [Width - 1:0] rdata_int;
			if (Pass == 1'b1) begin : gen_pass
				assign rdata_int = (fifo_empty && wvalid_i ? wdata_i : storage_rdata);
				assign empty = fifo_empty & ~wvalid_i;
				assign rvalid_o = ~empty & ~under_rst;
			end
			else begin : gen_nopass
				assign rdata_int = storage_rdata;
				assign empty = fifo_empty;
				assign rvalid_o = ~empty;
			end
			if (OutputZeroIfEmpty == 1'b1) begin : gen_output_zero
				assign rdata_o = (empty ? sv2v_cast_62596_signed(0) : rdata_int);
			end
			else begin : gen_no_output_zero
				assign rdata_o = rdata_int;
			end
		end
	endgenerate
endmodule
module prim_fifo_sync_cnt (
	clk_i,
	rst_ni,
	clr_i,
	incr_wptr_i,
	incr_rptr_i,
	wptr_o,
	rptr_o,
	full_o,
	empty_o,
	depth_o,
	err_o
);
	parameter [31:0] Depth = 4;
	parameter [0:0] Secure = 1'b0;
	parameter [0:0] NeverClears = 1'b0;
	function automatic integer prim_util_pkg_vbits;
		input integer value;
		prim_util_pkg_vbits = (value == 1 ? 1 : $clog2(value));
	endfunction
	localparam [31:0] PtrW = prim_util_pkg_vbits(Depth);
	localparam [31:0] DepthW = prim_util_pkg_vbits(Depth + 1);
	input clk_i;
	input rst_ni;
	input clr_i;
	input incr_wptr_i;
	input incr_rptr_i;
	output wire [PtrW - 1:0] wptr_o;
	output wire [PtrW - 1:0] rptr_o;
	output wire full_o;
	output wire empty_o;
	output wire [DepthW - 1:0] depth_o;
	output wire err_o;
	localparam [31:0] WrapPtrW = PtrW + 1;
	reg [WrapPtrW - 1:0] wptr_wrap_cnt_q;
	wire [WrapPtrW - 1:0] wptr_wrap_set_cnt;
	reg [WrapPtrW - 1:0] rptr_wrap_cnt_q;
	wire [WrapPtrW - 1:0] rptr_wrap_set_cnt;
	assign wptr_o = wptr_wrap_cnt_q[PtrW - 1:0];
	assign rptr_o = rptr_wrap_cnt_q[PtrW - 1:0];
	wire wptr_wrap_msb;
	wire rptr_wrap_msb;
	assign wptr_wrap_msb = wptr_wrap_cnt_q[WrapPtrW - 1];
	assign rptr_wrap_msb = rptr_wrap_cnt_q[WrapPtrW - 1];
	wire wptr_wrap_set;
	wire rptr_wrap_set;
	function automatic [PtrW - 1:0] sv2v_cast_09B00;
		input reg [PtrW - 1:0] inp;
		sv2v_cast_09B00 = inp;
	endfunction
	assign wptr_wrap_set = incr_wptr_i & (wptr_o == sv2v_cast_09B00(Depth - 1));
	assign rptr_wrap_set = incr_rptr_i & (rptr_o == sv2v_cast_09B00(Depth - 1));
	assign wptr_wrap_set_cnt = {~wptr_wrap_msb, {WrapPtrW - 1 {1'b0}}};
	assign rptr_wrap_set_cnt = {~rptr_wrap_msb, {WrapPtrW - 1 {1'b0}}};
	assign full_o = wptr_wrap_cnt_q == (rptr_wrap_cnt_q ^ {1'b1, {WrapPtrW - 1 {1'b0}}});
	assign empty_o = wptr_wrap_cnt_q == rptr_wrap_cnt_q;
	function automatic [DepthW - 1:0] sv2v_cast_2DA09;
		input reg [DepthW - 1:0] inp;
		sv2v_cast_2DA09 = inp;
	endfunction
	assign depth_o = (full_o ? sv2v_cast_2DA09(Depth) : (wptr_wrap_msb == rptr_wrap_msb ? sv2v_cast_2DA09(wptr_o) - sv2v_cast_2DA09(rptr_o) : (sv2v_cast_2DA09(Depth) - sv2v_cast_2DA09(rptr_o)) + sv2v_cast_2DA09(wptr_o)));
	function automatic [WrapPtrW - 1:0] sv2v_cast_00CF8;
		input reg [WrapPtrW - 1:0] inp;
		sv2v_cast_00CF8 = inp;
	endfunction
	generate
		if (Secure) begin : gen_secure_ptrs
			wire wptr_err;
			wire [WrapPtrW:1] sv2v_tmp_u_wptr_cnt_o;
			always @(*) wptr_wrap_cnt_q = sv2v_tmp_u_wptr_cnt_o;
			prim_count #(
				.Width(WrapPtrW),
				.PossibleActions(((NeverClears ? 4'd0 : 4'h1) | 4'h2) | 4'h4)
			) u_wptr(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.clr_i(clr_i),
				.set_i(wptr_wrap_set),
				.set_cnt_i(wptr_wrap_set_cnt),
				.incr_en_i(incr_wptr_i),
				.decr_en_i(1'b0),
				.step_i(sv2v_cast_00CF8(1'b1)),
				.commit_i(1'b1),
				.cnt_o(sv2v_tmp_u_wptr_cnt_o),
				.cnt_after_commit_o(),
				.err_o(wptr_err)
			);
			wire rptr_err;
			wire [WrapPtrW:1] sv2v_tmp_u_rptr_cnt_o;
			always @(*) rptr_wrap_cnt_q = sv2v_tmp_u_rptr_cnt_o;
			prim_count #(
				.Width(WrapPtrW),
				.PossibleActions(((NeverClears ? 4'd0 : 4'h1) | 4'h2) | 4'h4)
			) u_rptr(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.clr_i(clr_i),
				.set_i(rptr_wrap_set),
				.set_cnt_i(rptr_wrap_set_cnt),
				.incr_en_i(incr_rptr_i),
				.decr_en_i(1'b0),
				.step_i(sv2v_cast_00CF8(1'b1)),
				.commit_i(1'b1),
				.cnt_o(sv2v_tmp_u_rptr_cnt_o),
				.cnt_after_commit_o(),
				.err_o(rptr_err)
			);
			assign err_o = wptr_err | rptr_err;
		end
		else begin : gen_normal_ptrs
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					wptr_wrap_cnt_q <= {WrapPtrW {1'b0}};
				else if (clr_i)
					wptr_wrap_cnt_q <= {WrapPtrW {1'b0}};
				else if (wptr_wrap_set)
					wptr_wrap_cnt_q <= wptr_wrap_set_cnt;
				else if (incr_wptr_i)
					wptr_wrap_cnt_q <= wptr_wrap_cnt_q + {{WrapPtrW - 1 {1'b0}}, 1'b1};
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					rptr_wrap_cnt_q <= {WrapPtrW {1'b0}};
				else if (clr_i)
					rptr_wrap_cnt_q <= {WrapPtrW {1'b0}};
				else if (rptr_wrap_set)
					rptr_wrap_cnt_q <= rptr_wrap_set_cnt;
				else if (incr_rptr_i)
					rptr_wrap_cnt_q <= rptr_wrap_cnt_q + {{WrapPtrW - 1 {1'b0}}, 1'b1};
			assign err_o = 1'sb0;
		end
	endgenerate
endmodule
module prim_ram_1p_scr (
	clk_i,
	rst_ni,
	key_valid_i,
	key_i,
	nonce_i,
	req_i,
	gnt_o,
	write_i,
	addr_i,
	wdata_i,
	wmask_i,
	intg_error_i,
	rdata_o,
	rvalid_o,
	rerror_o,
	raddr_o,
	cfg_i,
	cfg_o,
	wr_collision_o,
	write_pending_o,
	alert_o
);
	reg _sv2v_0;
	parameter signed [31:0] Depth = 16384;
	parameter signed [31:0] InstDepth = Depth;
	parameter signed [31:0] Width = 32;
	parameter signed [31:0] DataBitsPerMask = 8;
	parameter [0:0] EnableParity = 1;
	parameter signed [31:0] NumPrinceRoundsHalf = 3;
	parameter signed [31:0] NumDiffRounds = 0;
	parameter signed [31:0] DiffWidth = DataBitsPerMask;
	parameter signed [31:0] NumAddrScrRounds = 2;
	parameter [0:0] ReplicateKeyStream = 1'b0;
	function automatic integer prim_util_pkg_vbits;
		input integer value;
		prim_util_pkg_vbits = (value == 1 ? 1 : $clog2(value));
	endfunction
	localparam signed [31:0] AddrWidth = prim_util_pkg_vbits(Depth);
	localparam signed [31:0] NumParScr = (ReplicateKeyStream ? 1 : (Width + 63) / 64);
	localparam signed [31:0] NumParKeystr = (ReplicateKeyStream ? (Width + 63) / 64 : 1);
	localparam signed [31:0] DataKeyWidth = 128;
	localparam signed [31:0] NonceWidth = 64 * NumParScr;
	function automatic integer prim_util_pkg_ceil_div;
		input integer dividend;
		input integer divisor;
		prim_util_pkg_ceil_div = ((dividend % divisor) != 0 ? (dividend / divisor) + 1 : dividend / divisor);
	endfunction
	localparam signed [31:0] NumRamInst = prim_util_pkg_ceil_div(Depth, InstDepth);
	input clk_i;
	input rst_ni;
	input key_valid_i;
	input [127:0] key_i;
	input [NonceWidth - 1:0] nonce_i;
	input req_i;
	output wire gnt_o;
	input write_i;
	input [AddrWidth - 1:0] addr_i;
	input [Width - 1:0] wdata_i;
	input [Width - 1:0] wmask_i;
	input intg_error_i;
	output reg [Width - 1:0] rdata_o;
	output reg rvalid_o;
	output wire [1:0] rerror_o;
	output wire [AddrWidth - 1:0] raddr_o;
	localparam [31:0] prim_ram_1p_pkg_Ram1pReqWidth = 32'd13;
	input wire [(NumRamInst * prim_ram_1p_pkg_Ram1pReqWidth) - 1:0] cfg_i;
	localparam [31:0] prim_ram_1p_pkg_Ram1pRspWidth = 32'd1;
	output wire [(NumRamInst * prim_ram_1p_pkg_Ram1pRspWidth) - 1:0] cfg_o;
	output wire wr_collision_o;
	output wire write_pending_o;
	output wire alert_o;
	localparam [0:0] DepthPow2 = (2 ** $clog2(Depth)) == Depth;
	localparam signed [31:0] MinChunkDepth = 4096;
	localparam signed [31:0] DepthPow2OrDivisibleByMinChunkDepthCheck_L = (((NumAddrScrRounds <= {32 {1'sb0}}) || DepthPow2) || ((Depth % MinChunkDepth) == 0) ? 1 : 2);
	function automatic [DepthPow2OrDivisibleByMinChunkDepthCheck_L - 1:0] sv2v_cast_20A64;
		input reg [DepthPow2OrDivisibleByMinChunkDepthCheck_L - 1:0] inp;
		sv2v_cast_20A64 = inp;
	endfunction
	always @(*) begin : sv2v_autoblock_1
		reg unused_assert_static_lint_error;
		if (_sv2v_0)
			;
		unused_assert_static_lint_error = sv2v_cast_20A64(1'b1);
	end
	localparam signed [31:0] prim_mubi_pkg_MuBi4Width = 4;
	wire [3:0] read_en;
	wire [3:0] read_en_buf;
	wire read_en_b;
	wire [3:0] write_en_d;
	wire [3:0] write_en_buf_d;
	wire [3:0] write_en_q;
	wire write_en_b;
	wire [3:0] read_en_b_buf;
	wire [3:0] write_en_buf_b_d;
	assign gnt_o = req_i & key_valid_i;
	function automatic [3:0] sv2v_cast_EECFA;
		input reg [3:0] inp;
		sv2v_cast_EECFA = inp;
	endfunction
	function automatic [3:0] prim_mubi_pkg_mubi4_bool_to_mubi;
		input reg val;
		prim_mubi_pkg_mubi4_bool_to_mubi = (val ? sv2v_cast_EECFA(4'h6) : sv2v_cast_EECFA(4'h9));
	endfunction
	assign read_en = prim_mubi_pkg_mubi4_bool_to_mubi(gnt_o & ~write_i);
	assign write_en_d = prim_mubi_pkg_mubi4_bool_to_mubi(gnt_o & write_i);
	prim_buf #(.Width(prim_mubi_pkg_MuBi4Width)) u_read_en_buf(
		.in_i(read_en),
		.out_o(read_en_b_buf)
	);
	assign read_en_buf = sv2v_cast_EECFA(read_en_b_buf);
	prim_buf #(.Width(prim_mubi_pkg_MuBi4Width)) u_write_en_d_buf(
		.in_i(write_en_d),
		.out_o(write_en_buf_b_d)
	);
	assign write_en_buf_d = sv2v_cast_EECFA(write_en_buf_b_d);
	wire [3:0] write_pending_q;
	wire [3:0] addr_collision_d;
	wire [3:0] addr_collision_q;
	wire [AddrWidth - 1:0] addr_scr;
	reg [AddrWidth - 1:0] waddr_scr_q;
	wire [3:0] addr_match;
	wire [3:0] addr_match_buf;
	assign addr_match = (addr_scr == waddr_scr_q ? sv2v_cast_EECFA(4'h6) : sv2v_cast_EECFA(4'h9));
	prim_buf #(.Width(prim_mubi_pkg_MuBi4Width)) u_addr_match_buf(
		.in_i(addr_match),
		.out_o(addr_match_buf)
	);
	function automatic [3:0] prim_mubi_pkg_mubi4_and;
		input reg [3:0] a;
		input reg [3:0] b;
		input reg [3:0] act;
		reg [3:0] a_in;
		reg [3:0] b_in;
		reg [3:0] act_in;
		reg [3:0] out;
		begin
			a_in = a;
			b_in = b;
			act_in = act;
			begin : sv2v_autoblock_2
				reg signed [31:0] k;
				for (k = 0; k < prim_mubi_pkg_MuBi4Width; k = k + 1)
					if (act_in[k])
						out[k] = a_in[k] && b_in[k];
					else
						out[k] = a_in[k] || b_in[k];
			end
			prim_mubi_pkg_mubi4_and = sv2v_cast_EECFA(out);
		end
	endfunction
	function automatic [3:0] prim_mubi_pkg_mubi4_and_hi;
		input reg [3:0] a;
		input reg [3:0] b;
		prim_mubi_pkg_mubi4_and_hi = prim_mubi_pkg_mubi4_and(a, b, sv2v_cast_EECFA(4'h6));
	endfunction
	function automatic [3:0] prim_mubi_pkg_mubi4_or;
		input reg [3:0] a;
		input reg [3:0] b;
		input reg [3:0] act;
		reg [3:0] a_in;
		reg [3:0] b_in;
		reg [3:0] act_in;
		reg [3:0] out;
		begin
			a_in = a;
			b_in = b;
			act_in = act;
			begin : sv2v_autoblock_3
				reg signed [31:0] k;
				for (k = 0; k < prim_mubi_pkg_MuBi4Width; k = k + 1)
					if (act_in[k])
						out[k] = a_in[k] || b_in[k];
					else
						out[k] = a_in[k] && b_in[k];
			end
			prim_mubi_pkg_mubi4_or = sv2v_cast_EECFA(out);
		end
	endfunction
	function automatic [3:0] prim_mubi_pkg_mubi4_or_hi;
		input reg [3:0] a;
		input reg [3:0] b;
		prim_mubi_pkg_mubi4_or_hi = prim_mubi_pkg_mubi4_or(a, b, sv2v_cast_EECFA(4'h6));
	endfunction
	assign addr_collision_d = prim_mubi_pkg_mubi4_and_hi(prim_mubi_pkg_mubi4_and_hi(prim_mubi_pkg_mubi4_or_hi(write_en_q, write_pending_q), read_en_buf), sv2v_cast_EECFA(addr_match_buf));
	wire intg_error_buf;
	reg intg_error_w_q;
	prim_buf u_intg_error(
		.in_i(intg_error_i),
		.out_o(intg_error_buf)
	);
	wire macro_req;
	function automatic prim_mubi_pkg_mubi4_test_true_loose;
		input reg [3:0] val;
		prim_mubi_pkg_mubi4_test_true_loose = sv2v_cast_EECFA(4'h9) != val;
	endfunction
	assign macro_req = (~intg_error_w_q & ~intg_error_buf) & prim_mubi_pkg_mubi4_test_true_loose(prim_mubi_pkg_mubi4_or_hi(prim_mubi_pkg_mubi4_or_hi(read_en_buf, write_en_q), write_pending_q));
	wire macro_write;
	assign macro_write = (prim_mubi_pkg_mubi4_test_true_loose(prim_mubi_pkg_mubi4_or_hi(write_en_q, write_pending_q)) & ~prim_mubi_pkg_mubi4_test_true_loose(read_en_buf)) & ~intg_error_w_q;
	wire rw_collision;
	assign rw_collision = prim_mubi_pkg_mubi4_test_true_loose(prim_mubi_pkg_mubi4_and_hi(write_en_q, read_en_buf));
	assign write_pending_o = macro_write | prim_mubi_pkg_mubi4_test_true_loose(write_en_buf_d);
	assign wr_collision_o = prim_mubi_pkg_mubi4_test_true_loose(addr_collision_q);
	wire [AddrWidth - 1:0] addr_mux;
	assign addr_mux = (prim_mubi_pkg_mubi4_test_true_loose(read_en_buf) ? addr_scr : waddr_scr_q);
	generate
		if (NumAddrScrRounds > 0) begin : gen_addr_scr
			wire [AddrWidth - 1:0] addr_scr_nonce;
			assign addr_scr_nonce = nonce_i[NonceWidth - AddrWidth+:AddrWidth];
			localparam [31:0] ChunkDepth = (DepthPow2 ? Depth : Depth & -Depth);
			localparam [31:0] NumChunks = Depth / ChunkDepth;
			localparam [31:0] ChunkAddrWidth = prim_util_pkg_vbits(ChunkDepth);
			wire [ChunkAddrWidth - 1:0] addr_scr_in_data;
			wire [ChunkAddrWidth - 1:0] addr_scr_in_key;
			wire [ChunkAddrWidth - 1:0] addr_scr_out;
			if (DepthPow2) begin : gen_pow_2_addr_scr
				assign addr_scr_in_data = addr_i;
				assign addr_scr_in_key = addr_scr_nonce;
				assign addr_scr = addr_scr_out;
				wire unused_params;
				assign unused_params = ^{MinChunkDepth};
			end
			else begin : gen_non_pow_2_addr_scr
				localparam [31:0] ChunkIdxWidth = AddrWidth - ChunkAddrWidth;
				wire [ChunkIdxWidth - 1:0] chunk_idx_in;
				wire [ChunkIdxWidth - 1:0] chunk_offset;
				reg [ChunkIdxWidth - 1:0] chunk_idx_out;
				assign chunk_idx_in = addr_i[AddrWidth - 1:ChunkAddrWidth];
				assign chunk_offset = addr_scr_nonce[AddrWidth - 1:ChunkAddrWidth];
				always @(*) begin : sv2v_autoblock_4
					reg [ChunkIdxWidth:0] chunk_idx;
					if (_sv2v_0)
						;
					chunk_idx = chunk_offset + chunk_idx_in;
					if (chunk_idx >= NumChunks[ChunkIdxWidth:0])
						chunk_idx = chunk_idx - NumChunks[ChunkIdxWidth:0];
					chunk_idx_out = chunk_idx[ChunkIdxWidth - 1:0];
				end
				assign addr_scr_in_data = addr_i[ChunkAddrWidth - 1:0];
				assign addr_scr_in_key = addr_scr_nonce[ChunkAddrWidth - 1:0];
				assign addr_scr = {chunk_idx_out, addr_scr_out};
			end
			prim_subst_perm #(
				.DataWidth(ChunkAddrWidth),
				.NumRounds(NumAddrScrRounds),
				.Decrypt(0)
			) u_prim_subst_perm(
				.data_i(addr_scr_in_data),
				.key_i(addr_scr_in_key),
				.data_o(addr_scr_out)
			);
		end
		else begin : gen_no_addr_scr
			assign addr_scr = addr_i;
			wire unused_params;
			assign unused_params = ^{DepthPow2, MinChunkDepth};
			wire unused_addr_scr_nonce;
			assign unused_addr_scr_nonce = ^nonce_i[NonceWidth - AddrWidth+:AddrWidth];
		end
	endgenerate
	reg [AddrWidth - 1:0] raddr_q;
	assign raddr_o = raddr_q;
	localparam signed [31:0] DataNonceWidth = 64 - AddrWidth;
	wire [(NumParScr * 64) - 1:0] keystream;
	wire [(NumParScr * DataNonceWidth) - 1:0] data_scr_nonce;
	genvar _gv_k_36;
	generate
		for (_gv_k_36 = 0; _gv_k_36 < NumParScr; _gv_k_36 = _gv_k_36 + 1) begin : gen_par_scr
			localparam k = _gv_k_36;
			assign data_scr_nonce[k * DataNonceWidth+:DataNonceWidth] = nonce_i[k * DataNonceWidth+:DataNonceWidth];
			prim_prince #(
				.DataWidth(64),
				.KeyWidth(128),
				.NumRoundsHalf(NumPrinceRoundsHalf),
				.UseOldKeySched(1'b0),
				.HalfwayDataReg(1'b1),
				.HalfwayKeyReg(1'b0)
			) u_prim_prince(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.valid_i(gnt_o),
				.data_i({data_scr_nonce[k * DataNonceWidth+:DataNonceWidth], addr_i}),
				.key_i(key_i),
				.dec_i(1'b0),
				.data_o(keystream[k * 64+:64]),
				.valid_o()
			);
			if ((k == (NumParKeystr - 1)) && ((Width % 64) > 0)) begin : gen_unread_last
				localparam signed [31:0] UnusedWidth = 64 - (Width % 64);
				wire [UnusedWidth - 1:0] unused_keystream;
				assign unused_keystream = keystream[((k + 1) * 64) - 1-:UnusedWidth];
			end
		end
	endgenerate
	wire [Width - 1:0] keystream_repl;
	function automatic [Width - 1:0] sv2v_cast_62596;
		input reg [Width - 1:0] inp;
		sv2v_cast_62596 = inp;
	endfunction
	assign keystream_repl = sv2v_cast_62596({NumParKeystr {keystream}});
	wire [Width - 1:0] rdata_scr;
	wire [Width - 1:0] rdata;
	wire [Width - 1:0] wdata_scr_d;
	reg [Width - 1:0] wdata_scr_q;
	reg [Width - 1:0] wdata_q;
	genvar _gv_k_37;
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	generate
		for (_gv_k_37 = 0; _gv_k_37 < (((Width + DiffWidth) - 1) / DiffWidth); _gv_k_37 = _gv_k_37 + 1) begin : gen_diffuse_data
			localparam k = _gv_k_37;
			localparam signed [31:0] LocalWidth = ((Width - (k * DiffWidth)) >= DiffWidth ? DiffWidth : Width - (k * DiffWidth));
			wire [LocalWidth - 1:0] wdata_xor;
			assign wdata_xor = wdata_q[k * DiffWidth+:LocalWidth] ^ keystream_repl[k * DiffWidth+:LocalWidth];
			localparam signed [31:0] sv2v_uu_u_prim_subst_perm_enc_DataWidth = LocalWidth;
			localparam [sv2v_cast_32_signed(((Width - (_gv_k_37 * DiffWidth)) >= DiffWidth ? DiffWidth : Width - (_gv_k_37 * DiffWidth))) - 1:0] sv2v_uu_u_prim_subst_perm_enc_ext_key_i_0 = 1'sb0;
			prim_subst_perm #(
				.DataWidth(LocalWidth),
				.NumRounds(NumDiffRounds),
				.Decrypt(0)
			) u_prim_subst_perm_enc(
				.data_i(wdata_xor),
				.key_i(sv2v_uu_u_prim_subst_perm_enc_ext_key_i_0),
				.data_o(wdata_scr_d[k * DiffWidth+:LocalWidth])
			);
			wire [LocalWidth - 1:0] rdata_xor;
			localparam signed [31:0] sv2v_uu_u_prim_subst_perm_dec_DataWidth = LocalWidth;
			localparam [sv2v_cast_32_signed(((Width - (_gv_k_37 * DiffWidth)) >= DiffWidth ? DiffWidth : Width - (_gv_k_37 * DiffWidth))) - 1:0] sv2v_uu_u_prim_subst_perm_dec_ext_key_i_0 = 1'sb0;
			prim_subst_perm #(
				.DataWidth(LocalWidth),
				.NumRounds(NumDiffRounds),
				.Decrypt(1)
			) u_prim_subst_perm_dec(
				.data_i(rdata_scr[k * DiffWidth+:LocalWidth]),
				.key_i(sv2v_uu_u_prim_subst_perm_dec_ext_key_i_0),
				.data_o(rdata_xor)
			);
			assign rdata[k * DiffWidth+:LocalWidth] = rdata_xor ^ keystream_repl[k * DiffWidth+:LocalWidth];
		end
	endgenerate
	wire [3:0] write_scr_pending_d;
	assign write_scr_pending_d = (macro_write ? sv2v_cast_EECFA(4'h9) : (rw_collision ? sv2v_cast_EECFA(4'h6) : write_pending_q));
	wire [Width - 1:0] wdata_scr;
	assign wdata_scr = (prim_mubi_pkg_mubi4_test_true_loose(write_pending_q) ? wdata_scr_q : wdata_scr_d);
	wire [3:0] rvalid_q;
	reg intg_error_r_q;
	reg [Width - 1:0] wmask_q;
	always @(*) begin : p_forward_mux
		if (_sv2v_0)
			;
		rdata_o = 1'sb0;
		rvalid_o = 1'b0;
		if (!intg_error_r_q && prim_mubi_pkg_mubi4_test_true_loose(rvalid_q)) begin
			rvalid_o = 1'b1;
			if (prim_mubi_pkg_mubi4_test_true_loose(addr_collision_q)) begin : sv2v_autoblock_5
				reg signed [31:0] k;
				for (k = 0; k < Width; k = k + 1)
					if (wmask_q[k])
						rdata_o[k] = wdata_q[k];
					else
						rdata_o[k] = rdata[k];
			end
			else
				rdata_o = rdata;
		end
	end
	wire ram_alert;
	function automatic prim_mubi_pkg_mubi4_test_invalid;
		input reg [3:0] val;
		prim_mubi_pkg_mubi4_test_invalid = ~(|{((sv2v_cast_EECFA(4'h6) ^ (val ^ val)) === (val ^ (sv2v_cast_EECFA(4'h6) ^ sv2v_cast_EECFA(4'h6)))) & ((((val ^ val) ^ (sv2v_cast_EECFA(4'h6) ^ sv2v_cast_EECFA(4'h6))) === (sv2v_cast_EECFA(4'h6) ^ sv2v_cast_EECFA(4'h6))) | 1'bx), ((sv2v_cast_EECFA(4'h9) ^ (val ^ val)) === (val ^ (sv2v_cast_EECFA(4'h9) ^ sv2v_cast_EECFA(4'h9)))) & ((((val ^ val) ^ (sv2v_cast_EECFA(4'h9) ^ sv2v_cast_EECFA(4'h9))) === (sv2v_cast_EECFA(4'h9) ^ sv2v_cast_EECFA(4'h9))) | 1'bx)});
	endfunction
	assign alert_o = (((prim_mubi_pkg_mubi4_test_invalid(write_en_q) | prim_mubi_pkg_mubi4_test_invalid(addr_collision_q)) | prim_mubi_pkg_mubi4_test_invalid(write_pending_q)) | prim_mubi_pkg_mubi4_test_invalid(rvalid_q)) | ram_alert;
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	prim_flop #(
		.Width(prim_mubi_pkg_MuBi4Width),
		.ResetValue(sv2v_cast_4(sv2v_cast_EECFA(4'h9)))
	) u_write_en_flop(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.d_i(sv2v_cast_4(write_en_buf_d)),
		.q_o({write_en_q})
	);
	prim_flop #(
		.Width(prim_mubi_pkg_MuBi4Width),
		.ResetValue(sv2v_cast_4(sv2v_cast_EECFA(4'h9)))
	) u_addr_collision_flop(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.d_i(sv2v_cast_4(addr_collision_d)),
		.q_o({addr_collision_q})
	);
	prim_flop #(
		.Width(prim_mubi_pkg_MuBi4Width),
		.ResetValue(sv2v_cast_4(sv2v_cast_EECFA(4'h9)))
	) u_write_pending_flop(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.d_i(sv2v_cast_4(write_scr_pending_d)),
		.q_o({write_pending_q})
	);
	prim_flop #(
		.Width(prim_mubi_pkg_MuBi4Width),
		.ResetValue(sv2v_cast_4(sv2v_cast_EECFA(4'h9)))
	) u_rvalid_flop(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.d_i(sv2v_cast_4(read_en_buf)),
		.q_o({rvalid_q})
	);
	assign read_en_b = prim_mubi_pkg_mubi4_test_true_loose(read_en_buf);
	assign write_en_b = prim_mubi_pkg_mubi4_test_true_loose(write_en_buf_d);
	always @(posedge clk_i or negedge rst_ni) begin : p_wdata_buf
		if (!rst_ni) begin
			intg_error_r_q <= 1'b0;
			intg_error_w_q <= 1'b0;
			raddr_q <= 1'sb0;
			waddr_scr_q <= 1'sb0;
			wmask_q <= 1'sb0;
			wdata_q <= 1'sb0;
			wdata_scr_q <= 1'sb0;
		end
		else begin
			intg_error_r_q <= intg_error_buf;
			if (read_en_b)
				raddr_q <= addr_i;
			if (write_en_b) begin
				waddr_scr_q <= addr_scr;
				wmask_q <= wmask_i;
				wdata_q <= wdata_i;
				intg_error_w_q <= intg_error_buf;
			end
			if (rw_collision)
				wdata_scr_q <= wdata_scr_d;
		end
	end
	prim_ram_1p_adv #(
		.Depth(Depth),
		.InstDepth(InstDepth),
		.Width(Width),
		.DataBitsPerMask(DataBitsPerMask),
		.EnableECC(1'b0),
		.EnableParity(EnableParity),
		.EnableInputPipeline(1'b0),
		.EnableOutputPipeline(1'b0)
	) u_prim_ram_1p_adv(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.req_i(macro_req),
		.write_i(macro_write),
		.addr_i(addr_mux),
		.wdata_i(wdata_scr),
		.wmask_i(wmask_q),
		.rdata_o(rdata_scr),
		.rvalid_o(),
		.rerror_o(rerror_o),
		.cfg_i(cfg_i),
		.cfg_o(cfg_o),
		.alert_o(ram_alert)
	);
	initial _sv2v_0 = 0;
endmodule
module ibex_register_file_ff (
	clk_i,
	rst_ni,
	test_en_i,
	dummy_instr_id_i,
	dummy_instr_wb_i,
	cheriot_enable_i,
	raddr_a_i,
	rdata_a_o,
	rcap_a_o,
	raddr_b_i,
	rdata_b_o,
	rcap_b_o,
	waddr_a_i,
	wdata_a_i,
	wcap_a_i,
	we_a_i
);
	reg _sv2v_0;
	parameter integer BaseIsa = 32'sd0;
	parameter [0:0] RV32E = 0;
	parameter [31:0] DataWidth = 32;
	parameter [0:0] DummyInstructions = 0;
	parameter [DataWidth - 1:0] WordZeroVal = 1'sb0;
	localparam [31:0] ibex_cheriot_pkg_REGCAP_W = 35;
	parameter [31:0] CapWidth = ibex_cheriot_pkg_REGCAP_W;
	parameter [CapWidth - 1:0] CapWordZeroVal = 1'sb0;
	input wire clk_i;
	input wire rst_ni;
	input wire test_en_i;
	input wire dummy_instr_id_i;
	input wire dummy_instr_wb_i;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	input wire [4:0] raddr_a_i;
	output wire [DataWidth - 1:0] rdata_a_o;
	output wire [CapWidth - 1:0] rcap_a_o;
	input wire [4:0] raddr_b_i;
	output wire [DataWidth - 1:0] rdata_b_o;
	output wire [CapWidth - 1:0] rcap_b_o;
	input wire [4:0] waddr_a_i;
	input wire [DataWidth - 1:0] wdata_a_i;
	input wire [CapWidth - 1:0] wcap_a_i;
	input wire we_a_i;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	function automatic [4:0] sv2v_cast_5;
		input reg [4:0] inp;
		sv2v_cast_5 = inp;
	endfunction
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	function automatic [CapWidth - 1:0] sv2v_cast_A5509;
		input reg [CapWidth - 1:0] inp;
		sv2v_cast_A5509 = inp;
	endfunction
	function automatic [DataWidth - 1:0] sv2v_cast_8536A;
		input reg [DataWidth - 1:0] inp;
		sv2v_cast_8536A = inp;
	endfunction
	generate
		if (BaseIsa == 32'sd1) begin : g_cheriot_rf
			wire cheriot_enabled;
			assign cheriot_enabled = cheriot_enable_i == ibex_pkg_IbexMuBiOn;
			wire [DataWidth - 1:0] rf_data [0:15];
			wire [CapWidth - 1:0] rf_shared [0:15];
			reg [15:0] we_a_dec;
			always @(*) begin : we_a_decoder
				if (_sv2v_0)
					;
				begin : sv2v_autoblock_1
					reg [31:0] i;
					for (i = 0; i < 16; i = i + 1)
						we_a_dec[i] = (waddr_a_i[3:0] == sv2v_cast_4(i) ? we_a_i : 1'b0);
				end
			end
			wire [CapWidth - 1:0] wshared_data;
			assign wshared_data = (cheriot_enabled ? wcap_a_i : sv2v_cast_A5509(wdata_a_i));
			genvar _gv_i_33;
			for (_gv_i_33 = 1; _gv_i_33 < 16; _gv_i_33 = _gv_i_33 + 1) begin : g_rf_data_flops
				localparam i = _gv_i_33;
				reg [DataWidth - 1:0] rf_reg_q;
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						rf_reg_q <= WordZeroVal;
					else if (we_a_dec[i] && !waddr_a_i[4])
						rf_reg_q <= wdata_a_i;
				assign rf_data[i] = rf_reg_q;
			end
			genvar _gv_i_34;
			for (_gv_i_34 = 1; _gv_i_34 < 16; _gv_i_34 = _gv_i_34 + 1) begin : g_rf_shared_flops
				localparam i = _gv_i_34;
				reg [CapWidth - 1:0] rf_reg_q;
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						rf_reg_q <= CapWordZeroVal;
					else if (((cheriot_enabled && we_a_dec[i]) && !waddr_a_i[4]) || (((!cheriot_enabled && !RV32E) && we_a_dec[i]) && waddr_a_i[4]))
						rf_reg_q <= wshared_data;
				assign rf_shared[i] = rf_reg_q;
			end
			wire [CapWidth - 1:0] rcap_r0;
			if (DummyInstructions) begin : g_dummy_r0
				wire we_data_r0;
				wire we_shared_r0;
				assign we_data_r0 = (we_a_dec[0] && !waddr_a_i[4]) && dummy_instr_wb_i;
				assign we_shared_r0 = (cheriot_enabled ? we_data_r0 : (!RV32E && we_a_dec[0]) && waddr_a_i[4]);
				reg [DataWidth - 1:0] rf_data_r0_q;
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						rf_data_r0_q <= WordZeroVal;
					else if (we_data_r0)
						rf_data_r0_q <= wdata_a_i;
				assign rf_data[0] = (dummy_instr_id_i ? rf_data_r0_q : WordZeroVal);
				reg [CapWidth - 1:0] rf_shared_r0_q;
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						rf_shared_r0_q <= CapWordZeroVal;
					else if (we_shared_r0)
						rf_shared_r0_q <= wshared_data;
				assign rf_shared[0] = rf_shared_r0_q;
				assign rcap_r0 = (dummy_instr_id_i ? rf_shared[0] : CapWordZeroVal);
			end
			else begin : g_normal_r0
				assign rf_data[0] = WordZeroVal;
				assign rcap_r0 = CapWordZeroVal;
				wire unused_dummy_instr;
				assign unused_dummy_instr = dummy_instr_id_i ^ dummy_instr_wb_i;
				if (!RV32E) begin : g_rf_shared0_x16
					reg [DataWidth - 1:0] rf_shared_r0_q;
					always @(posedge clk_i or negedge rst_ni)
						if (!rst_ni)
							rf_shared_r0_q <= WordZeroVal;
						else if ((!cheriot_enabled && we_a_dec[0]) && waddr_a_i[4])
							rf_shared_r0_q <= wdata_a_i;
					assign rf_shared[0] = sv2v_cast_A5509(rf_shared_r0_q);
				end
				else begin : g_rf_shared0_no_x16
					assign rf_shared[0] = CapWordZeroVal;
					wire unused_we_a_dec0;
					assign unused_we_a_dec0 = we_a_dec[0];
				end
			end
			assign rdata_a_o = (raddr_a_i[4] && !cheriot_enabled ? sv2v_cast_8536A(rf_shared[raddr_a_i[3:0]]) : rf_data[raddr_a_i[3:0]]);
			assign rdata_b_o = (raddr_b_i[4] && !cheriot_enabled ? sv2v_cast_8536A(rf_shared[raddr_b_i[3:0]]) : rf_data[raddr_b_i[3:0]]);
			assign rcap_a_o = (cheriot_enabled ? (raddr_a_i[3:0] == {4 {1'sb0}} ? rcap_r0 : rf_shared[raddr_a_i[3:0]]) : CapWordZeroVal);
			assign rcap_b_o = (cheriot_enabled ? (raddr_b_i[3:0] == {4 {1'sb0}} ? rcap_r0 : rf_shared[raddr_b_i[3:0]]) : CapWordZeroVal);
			wire unused_test_en;
			assign unused_test_en = test_en_i;
		end
		else begin : g_plain_rf
			localparam [31:0] ADDR_WIDTH = (RV32E ? 4 : 5);
			localparam [31:0] NUM_WORDS = 2 ** ADDR_WIDTH;
			wire [DataWidth - 1:0] rf_reg [0:NUM_WORDS - 1];
			reg [NUM_WORDS - 1:0] we_a_dec;
			always @(*) begin : we_a_decoder
				if (_sv2v_0)
					;
				begin : sv2v_autoblock_2
					reg [31:0] i;
					for (i = 0; i < NUM_WORDS; i = i + 1)
						we_a_dec[i] = (waddr_a_i == sv2v_cast_5(i) ? we_a_i : 1'b0);
				end
			end
			wire unused_strobe;
			assign unused_strobe = we_a_dec[0];
			genvar _gv_i_35;
			for (_gv_i_35 = 1; _gv_i_35 < NUM_WORDS; _gv_i_35 = _gv_i_35 + 1) begin : g_rf_flops
				localparam i = _gv_i_35;
				reg [DataWidth - 1:0] rf_reg_q;
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						rf_reg_q <= WordZeroVal;
					else if (we_a_dec[i])
						rf_reg_q <= wdata_a_i;
				assign rf_reg[i] = rf_reg_q;
			end
			if (DummyInstructions) begin : g_dummy_r0
				wire we_r0_dummy;
				reg [DataWidth - 1:0] rf_r0_q;
				assign we_r0_dummy = we_a_i & dummy_instr_wb_i;
				always @(posedge clk_i or negedge rst_ni)
					if (!rst_ni)
						rf_r0_q <= WordZeroVal;
					else if (we_r0_dummy)
						rf_r0_q <= wdata_a_i;
				assign rf_reg[0] = (dummy_instr_id_i ? rf_r0_q : WordZeroVal);
			end
			else begin : g_normal_r0
				wire unused_dummy_instr;
				assign unused_dummy_instr = dummy_instr_id_i ^ dummy_instr_wb_i;
				assign rf_reg[0] = WordZeroVal;
			end
			assign rdata_a_o = rf_reg[raddr_a_i[ADDR_WIDTH - 1:0]];
			assign rdata_b_o = rf_reg[raddr_b_i[ADDR_WIDTH - 1:0]];
			if (RV32E) begin : g_unused_raddr_msb
				wire [1:0] unused_raddr_msb;
				assign unused_raddr_msb = {raddr_a_i[4], raddr_b_i[4]};
			end
			wire unused_test_en;
			assign unused_test_en = test_en_i;
			assign rcap_a_o = CapWordZeroVal;
			assign rcap_b_o = CapWordZeroVal;
			wire unused_wcap_a;
			assign unused_wcap_a = ^wcap_a_i;
			wire unused_cheriot_enable;
			assign unused_cheriot_enable = ^cheriot_enable_i;
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
module ibex_register_file_fpga (
	clk_i,
	rst_ni,
	test_en_i,
	dummy_instr_id_i,
	dummy_instr_wb_i,
	cheriot_enable_i,
	raddr_a_i,
	rdata_a_o,
	rcap_a_o,
	raddr_b_i,
	rdata_b_o,
	rcap_b_o,
	waddr_a_i,
	wdata_a_i,
	wcap_a_i,
	we_a_i
);
	parameter integer BaseIsa = 32'sd0;
	parameter [0:0] RV32E = 0;
	parameter [31:0] DataWidth = 32;
	parameter [0:0] DummyInstructions = 0;
	parameter [DataWidth - 1:0] WordZeroVal = 1'sb0;
	localparam [31:0] ibex_cheriot_pkg_REGCAP_W = 35;
	parameter [31:0] CapWidth = ibex_cheriot_pkg_REGCAP_W;
	parameter [CapWidth - 1:0] CapWordZeroVal = 1'sb0;
	input wire clk_i;
	input wire rst_ni;
	input wire test_en_i;
	input wire dummy_instr_id_i;
	input wire dummy_instr_wb_i;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	input wire [4:0] raddr_a_i;
	output wire [DataWidth - 1:0] rdata_a_o;
	output wire [CapWidth - 1:0] rcap_a_o;
	input wire [4:0] raddr_b_i;
	output wire [DataWidth - 1:0] rdata_b_o;
	output wire [CapWidth - 1:0] rcap_b_o;
	input wire [4:0] waddr_a_i;
	input wire [DataWidth - 1:0] wdata_a_i;
	input wire [CapWidth - 1:0] wcap_a_i;
	input wire we_a_i;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	function automatic [CapWidth - 1:0] sv2v_cast_A5509;
		input reg [CapWidth - 1:0] inp;
		sv2v_cast_A5509 = inp;
	endfunction
	function automatic [DataWidth - 1:0] sv2v_cast_8536A;
		input reg [DataWidth - 1:0] inp;
		sv2v_cast_8536A = inp;
	endfunction
	generate
		if (BaseIsa == 32'sd1) begin : g_cheriot_rf
			wire cheriot_enabled;
			assign cheriot_enabled = cheriot_enable_i == ibex_pkg_IbexMuBiOn;
			reg [DataWidth - 1:0] rf_data [0:15];
			reg [CapWidth - 1:0] rf_shared [0:15];
			wire unused_dummy_instr;
			assign unused_dummy_instr = dummy_instr_id_i ^ dummy_instr_wb_i;
			always @(posedge clk_i) begin : sync_data_write
				if ((we_a_i && !waddr_a_i[4]) && (waddr_a_i[3:0] != {4 {1'sb0}}))
					rf_data[waddr_a_i[3:0]] <= wdata_a_i;
			end
			always @(posedge clk_i) begin : sync_shared_write
				if (cheriot_enabled) begin
					if ((we_a_i && !waddr_a_i[4]) && (waddr_a_i[3:0] != {4 {1'sb0}}))
						rf_shared[waddr_a_i[3:0]] <= wcap_a_i;
				end
				else if (!RV32E) begin
					if (we_a_i && waddr_a_i[4])
						rf_shared[waddr_a_i[3:0]] <= sv2v_cast_A5509(wdata_a_i);
				end
			end
			initial begin : sv2v_autoblock_1
				reg signed [31:0] k;
				for (k = 0; k < 16; k = k + 1)
					begin
						rf_data[k] = WordZeroVal;
						rf_shared[k] = CapWordZeroVal;
					end
			end
			assign rdata_a_o = (raddr_a_i[4] && !cheriot_enabled ? sv2v_cast_8536A(rf_shared[raddr_a_i[3:0]]) : rf_data[raddr_a_i[3:0]]);
			assign rdata_b_o = (raddr_b_i[4] && !cheriot_enabled ? sv2v_cast_8536A(rf_shared[raddr_b_i[3:0]]) : rf_data[raddr_b_i[3:0]]);
			assign rcap_a_o = (cheriot_enabled ? (raddr_a_i[3:0] == {4 {1'sb0}} ? CapWordZeroVal : rf_shared[raddr_a_i[3:0]]) : CapWordZeroVal);
			assign rcap_b_o = (cheriot_enabled ? (raddr_b_i[3:0] == {4 {1'sb0}} ? CapWordZeroVal : rf_shared[raddr_b_i[3:0]]) : CapWordZeroVal);
			wire unused_rst_ni;
			assign unused_rst_ni = rst_ni;
			wire unused_test_en;
			assign unused_test_en = test_en_i;
		end
		else begin : g_plain_rf
			localparam signed [31:0] ADDR_WIDTH = (RV32E ? 4 : 5);
			localparam signed [31:0] NUM_WORDS = 2 ** ADDR_WIDTH;
			reg [DataWidth - 1:0] mem [0:NUM_WORDS - 1];
			wire we;
			assign rdata_a_o = (raddr_a_i == {5 {1'sb0}} ? WordZeroVal : mem[raddr_a_i]);
			assign rdata_b_o = (raddr_b_i == {5 {1'sb0}} ? WordZeroVal : mem[raddr_b_i]);
			assign we = (waddr_a_i == {5 {1'sb0}} ? 1'b0 : we_a_i);
			always @(posedge clk_i) begin : sync_write
				if (we == 1'b1)
					mem[waddr_a_i] <= wdata_a_i;
			end
			initial begin : sv2v_autoblock_2
				reg signed [31:0] k;
				for (k = 0; k < NUM_WORDS; k = k + 1)
					mem[k] = WordZeroVal;
			end
			wire unused_rst_ni;
			assign unused_rst_ni = rst_ni;
			wire unused_dummy_instr;
			assign unused_dummy_instr = dummy_instr_id_i ^ dummy_instr_wb_i;
			wire unused_test_en;
			assign unused_test_en = test_en_i;
			assign rcap_a_o = CapWordZeroVal;
			assign rcap_b_o = CapWordZeroVal;
			wire unused_wcap_a;
			assign unused_wcap_a = ^wcap_a_i;
			wire unused_cheriot_enable;
			assign unused_cheriot_enable = ^cheriot_enable_i;
		end
	endgenerate
endmodule
module ibex_register_file_latch (
	clk_i,
	rst_ni,
	test_en_i,
	dummy_instr_id_i,
	dummy_instr_wb_i,
	cheriot_enable_i,
	raddr_a_i,
	rdata_a_o,
	rcap_a_o,
	raddr_b_i,
	rdata_b_o,
	rcap_b_o,
	waddr_a_i,
	wdata_a_i,
	wcap_a_i,
	we_a_i
);
	reg _sv2v_0;
	parameter integer BaseIsa = 32'sd0;
	parameter [0:0] RV32E = 0;
	parameter [31:0] DataWidth = 32;
	parameter [0:0] DummyInstructions = 0;
	parameter [DataWidth - 1:0] WordZeroVal = 1'sb0;
	localparam [31:0] ibex_cheriot_pkg_REGCAP_W = 35;
	parameter [31:0] CapWidth = ibex_cheriot_pkg_REGCAP_W;
	parameter [CapWidth - 1:0] CapWordZeroVal = 1'sb0;
	input wire clk_i;
	input wire rst_ni;
	input wire test_en_i;
	input wire dummy_instr_id_i;
	input wire dummy_instr_wb_i;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	input wire [4:0] raddr_a_i;
	output wire [DataWidth - 1:0] rdata_a_o;
	output wire [CapWidth - 1:0] rcap_a_o;
	input wire [4:0] raddr_b_i;
	output wire [DataWidth - 1:0] rdata_b_o;
	output wire [CapWidth - 1:0] rcap_b_o;
	input wire [4:0] waddr_a_i;
	input wire [DataWidth - 1:0] wdata_a_i;
	input wire [CapWidth - 1:0] wcap_a_i;
	input wire we_a_i;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	function automatic signed [4:0] sv2v_cast_5_signed;
		input reg signed [4:0] inp;
		sv2v_cast_5_signed = inp;
	endfunction
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	function automatic [CapWidth - 1:0] sv2v_cast_A5509;
		input reg [CapWidth - 1:0] inp;
		sv2v_cast_A5509 = inp;
	endfunction
	function automatic [DataWidth - 1:0] sv2v_cast_8536A;
		input reg [DataWidth - 1:0] inp;
		sv2v_cast_8536A = inp;
	endfunction
	generate
		if (BaseIsa == 32'sd1) begin : g_cheriot_rf
			wire cheriot_enabled;
			assign cheriot_enabled = cheriot_enable_i == ibex_pkg_IbexMuBiOn;
			reg [DataWidth - 1:0] rf_data [0:15];
			reg [CapWidth - 1:0] rf_shared [0:15];
			wire clk_int;
			prim_clock_gating cg_we_global(
				.clk_i(clk_i),
				.en_i(we_a_i),
				.test_en_i(test_en_i),
				.clk_o(clk_int)
			);
			reg [15:0] we_a_dec;
			always @(*) begin : we_a_decoder
				if (_sv2v_0)
					;
				begin : sv2v_autoblock_1
					reg [31:0] i;
					for (i = 0; i < 16; i = i + 1)
						we_a_dec[i] = (waddr_a_i[3:0] == sv2v_cast_4(i) ? we_a_i : 1'b0);
				end
			end
			wire [CapWidth - 1:0] wshared_data;
			assign wshared_data = (cheriot_enabled ? wcap_a_i : sv2v_cast_A5509(wdata_a_i));
			reg [DataWidth - 1:0] wdata_a_q;
			reg [CapWidth - 1:0] wshared_a_q;
			always @(posedge clk_int or negedge rst_ni) begin : sample_wdata
				if (!rst_ni)
					wdata_a_q <= WordZeroVal;
				else if (we_a_i)
					wdata_a_q <= wdata_a_i;
			end
			always @(posedge clk_int or negedge rst_ni) begin : sample_wshared
				if (!rst_ni)
					wshared_a_q <= CapWordZeroVal;
				else if (we_a_i)
					wshared_a_q <= wshared_data;
			end
			wire [15:1] data_clocks;
			wire [15:1] shared_clocks;
			genvar _gv_x_1;
			for (_gv_x_1 = 1; _gv_x_1 < 16; _gv_x_1 = _gv_x_1 + 1) begin : gen_data_cg_word_iter
				localparam x = _gv_x_1;
				prim_clock_gating cg_i(
					.clk_i(clk_int),
					.en_i(we_a_dec[x] && !waddr_a_i[4]),
					.test_en_i(test_en_i),
					.clk_o(data_clocks[x])
				);
			end
			genvar _gv_x_2;
			for (_gv_x_2 = 1; _gv_x_2 < 16; _gv_x_2 = _gv_x_2 + 1) begin : gen_shared_cg_word_iter
				localparam x = _gv_x_2;
				prim_clock_gating cg_i(
					.clk_i(clk_int),
					.en_i(((cheriot_enabled && we_a_dec[x]) && !waddr_a_i[4]) || (((!cheriot_enabled && !RV32E) && we_a_dec[x]) && waddr_a_i[4])),
					.test_en_i(test_en_i),
					.clk_o(shared_clocks[x])
				);
			end
			genvar _gv_i_36;
			for (_gv_i_36 = 1; _gv_i_36 < 16; _gv_i_36 = _gv_i_36 + 1) begin : g_rf_data_latches
				localparam i = _gv_i_36;
				always @(*) begin
					if (_sv2v_0)
						;
					if (data_clocks[i])
						rf_data[i] = wdata_a_q;
				end
			end
			genvar _gv_i_37;
			for (_gv_i_37 = 1; _gv_i_37 < 16; _gv_i_37 = _gv_i_37 + 1) begin : g_rf_shared_latches
				localparam i = _gv_i_37;
				always @(*) begin
					if (_sv2v_0)
						;
					if (shared_clocks[i])
						rf_shared[i] = wshared_a_q;
				end
			end
			wire [CapWidth - 1:0] rcap_r0;
			if (DummyInstructions) begin : g_dummy_r0
				wire we_data_r0;
				wire we_shared_r0;
				assign we_data_r0 = (we_a_dec[0] && !waddr_a_i[4]) && dummy_instr_wb_i;
				assign we_shared_r0 = (cheriot_enabled ? we_data_r0 : (!RV32E && we_a_dec[0]) && waddr_a_i[4]);
				wire r0_data_clock;
				wire r0_shared_clock;
				prim_clock_gating cg_r0_data(
					.clk_i(clk_int),
					.en_i(we_data_r0),
					.test_en_i(test_en_i),
					.clk_o(r0_data_clock)
				);
				prim_clock_gating cg_r0_shared(
					.clk_i(clk_int),
					.en_i(we_shared_r0),
					.test_en_i(test_en_i),
					.clk_o(r0_shared_clock)
				);
				reg [DataWidth - 1:0] rf_data_r0;
				reg [CapWidth - 1:0] rf_shared_r0;
				always @(*) begin : latch_data_r0
					if (_sv2v_0)
						;
					if (r0_data_clock)
						rf_data_r0 = wdata_a_q;
				end
				always @(*) begin : latch_shared_r0
					if (_sv2v_0)
						;
					if (r0_shared_clock)
						rf_shared_r0 = wshared_a_q;
				end
				wire [DataWidth:1] sv2v_tmp_E25DB;
				assign sv2v_tmp_E25DB = (dummy_instr_id_i ? rf_data_r0 : WordZeroVal);
				always @(*) rf_data[0] = sv2v_tmp_E25DB;
				wire [CapWidth:1] sv2v_tmp_D2CC8;
				assign sv2v_tmp_D2CC8 = rf_shared_r0;
				always @(*) rf_shared[0] = sv2v_tmp_D2CC8;
				assign rcap_r0 = (dummy_instr_id_i ? rf_shared[0] : CapWordZeroVal);
			end
			else begin : g_normal_r0
				wire [DataWidth:1] sv2v_tmp_896BA;
				assign sv2v_tmp_896BA = WordZeroVal;
				always @(*) rf_data[0] = sv2v_tmp_896BA;
				assign rcap_r0 = CapWordZeroVal;
				wire unused_dummy_instr;
				assign unused_dummy_instr = dummy_instr_id_i ^ dummy_instr_wb_i;
				if (!RV32E) begin : g_rf_shared0_x16
					wire r0_shared_clock;
					reg [DataWidth - 1:0] rf_shared_r0;
					prim_clock_gating cg_r0_shared(
						.clk_i(clk_int),
						.en_i((we_a_dec[0] && waddr_a_i[4]) && !cheriot_enabled),
						.test_en_i(test_en_i),
						.clk_o(r0_shared_clock)
					);
					always @(*) begin : latch_shared_r0
						if (_sv2v_0)
							;
						if (r0_shared_clock)
							rf_shared_r0 = wdata_a_q;
					end
					wire [CapWidth:1] sv2v_tmp_D8032;
					assign sv2v_tmp_D8032 = sv2v_cast_A5509(rf_shared_r0);
					always @(*) rf_shared[0] = sv2v_tmp_D8032;
				end
				else begin : g_rf_shared0_no_x16
					wire [CapWidth:1] sv2v_tmp_52B34;
					assign sv2v_tmp_52B34 = CapWordZeroVal;
					always @(*) rf_shared[0] = sv2v_tmp_52B34;
					wire unused_we_a_dec0;
					assign unused_we_a_dec0 = we_a_dec[0];
				end
			end
			assign rdata_a_o = (raddr_a_i[4] && !cheriot_enabled ? sv2v_cast_8536A(rf_shared[raddr_a_i[3:0]]) : rf_data[raddr_a_i[3:0]]);
			assign rdata_b_o = (raddr_b_i[4] && !cheriot_enabled ? sv2v_cast_8536A(rf_shared[raddr_b_i[3:0]]) : rf_data[raddr_b_i[3:0]]);
			assign rcap_a_o = (cheriot_enabled ? (raddr_a_i[3:0] == {4 {1'sb0}} ? rcap_r0 : rf_shared[raddr_a_i[3:0]]) : CapWordZeroVal);
			assign rcap_b_o = (cheriot_enabled ? (raddr_b_i[3:0] == {4 {1'sb0}} ? rcap_r0 : rf_shared[raddr_b_i[3:0]]) : CapWordZeroVal);
		end
		else begin : g_plain_rf
			localparam [31:0] ADDR_WIDTH = (RV32E ? 4 : 5);
			localparam [31:0] NUM_WORDS = 2 ** ADDR_WIDTH;
			reg [DataWidth - 1:0] mem [0:NUM_WORDS - 1];
			reg [NUM_WORDS - 1:0] waddr_onehot_a;
			wire [NUM_WORDS - 1:1] mem_clocks;
			reg [DataWidth - 1:0] wdata_a_q;
			wire [ADDR_WIDTH - 1:0] raddr_a_int;
			wire [ADDR_WIDTH - 1:0] raddr_b_int;
			wire [ADDR_WIDTH - 1:0] waddr_a_int;
			assign raddr_a_int = raddr_a_i[ADDR_WIDTH - 1:0];
			assign raddr_b_int = raddr_b_i[ADDR_WIDTH - 1:0];
			assign waddr_a_int = waddr_a_i[ADDR_WIDTH - 1:0];
			wire clk_int;
			assign rdata_a_o = mem[raddr_a_int];
			assign rdata_b_o = mem[raddr_b_int];
			assign rcap_a_o = CapWordZeroVal;
			assign rcap_b_o = CapWordZeroVal;
			wire unused_wcap_a;
			assign unused_wcap_a = ^wcap_a_i;
			wire unused_cheriot_enable;
			assign unused_cheriot_enable = ^cheriot_enable_i;
			prim_clock_gating cg_we_global(
				.clk_i(clk_i),
				.en_i(we_a_i),
				.test_en_i(test_en_i),
				.clk_o(clk_int)
			);
			always @(posedge clk_int or negedge rst_ni) begin : sample_wdata
				if (!rst_ni)
					wdata_a_q <= WordZeroVal;
				else if (we_a_i)
					wdata_a_q <= wdata_a_i;
			end
			always @(*) begin : wad
				if (_sv2v_0)
					;
				begin : sv2v_autoblock_2
					reg signed [31:0] i;
					for (i = 0; i < NUM_WORDS; i = i + 1)
						begin : wad_word_iter
							if (we_a_i && (waddr_a_int == sv2v_cast_5_signed(i)))
								waddr_onehot_a[i] = 1'b1;
							else
								waddr_onehot_a[i] = 1'b0;
						end
				end
			end
			wire unused_strobe;
			assign unused_strobe = waddr_onehot_a[0];
			genvar _gv_x_3;
			for (_gv_x_3 = 1; _gv_x_3 < NUM_WORDS; _gv_x_3 = _gv_x_3 + 1) begin : gen_cg_word_iter
				localparam x = _gv_x_3;
				prim_clock_gating cg_i(
					.clk_i(clk_int),
					.en_i(waddr_onehot_a[x]),
					.test_en_i(test_en_i),
					.clk_o(mem_clocks[x])
				);
			end
			genvar _gv_i_38;
			for (_gv_i_38 = 1; _gv_i_38 < NUM_WORDS; _gv_i_38 = _gv_i_38 + 1) begin : g_rf_latches
				localparam i = _gv_i_38;
				always @(*) begin
					if (_sv2v_0)
						;
					if (mem_clocks[i])
						mem[i] = wdata_a_q;
				end
			end
			if (DummyInstructions) begin : g_dummy_r0
				wire we_r0_dummy;
				wire r0_clock;
				reg [DataWidth - 1:0] mem_r0;
				assign we_r0_dummy = we_a_i & dummy_instr_wb_i;
				prim_clock_gating cg_i(
					.clk_i(clk_int),
					.en_i(we_r0_dummy),
					.test_en_i(test_en_i),
					.clk_o(r0_clock)
				);
				always @(*) begin : latch_wdata
					if (_sv2v_0)
						;
					if (r0_clock)
						mem_r0 = wdata_a_q;
				end
				wire [DataWidth:1] sv2v_tmp_D5853;
				assign sv2v_tmp_D5853 = (dummy_instr_id_i ? mem_r0 : WordZeroVal);
				always @(*) mem[0] = sv2v_tmp_D5853;
			end
			else begin : g_normal_r0
				wire unused_dummy_instr;
				assign unused_dummy_instr = dummy_instr_id_i ^ dummy_instr_wb_i;
				wire [DataWidth:1] sv2v_tmp_2D0F8;
				assign sv2v_tmp_2D0F8 = WordZeroVal;
				always @(*) mem[0] = sv2v_tmp_2D0F8;
			end
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
module ibex_trvk (
	clk_i,
	rst_ni,
	heap_base_addr_i,
	upstream_req_i,
	upstream_gnt_o,
	upstream_rvalid_o,
	upstream_we_i,
	upstream_be_i,
	upstream_addr_i,
	upstream_wdata_i,
	upstream_wdata_intg_i,
	upstream_rdata_o,
	upstream_rdata_intg_o,
	upstream_err_o,
	upstream_tag_i,
	upstream_tag_o,
	downstream_req_o,
	downstream_gnt_i,
	downstream_rvalid_i,
	downstream_we_o,
	downstream_be_o,
	downstream_addr_o,
	downstream_wdata_o,
	downstream_wdata_intg_o,
	downstream_rdata_i,
	downstream_rdata_intg_i,
	downstream_err_i,
	downstream_tag_o,
	downstream_tag_i,
	revbm_req_o,
	revbm_gnt_i,
	revbm_rvalid_i,
	revbm_addr_o,
	revbm_rdata_i,
	revbm_rdata_intg_i,
	revbm_err_i,
	revbm_data_intg_error_o,
	revbm_device_error_o
);
	parameter [31:0] NumOutstanding = 32'd4;
	parameter [31:0] RevBitmapAddrWidth = 32'd11;
	parameter [31:0] RevBitmapBaseAddr = 32'h00000000;
	parameter [0:0] MemECC = 1'b1;
	input wire clk_i;
	input wire rst_ni;
	input wire [31:0] heap_base_addr_i;
	input wire upstream_req_i;
	output wire upstream_gnt_o;
	output wire upstream_rvalid_o;
	input wire upstream_we_i;
	input wire [3:0] upstream_be_i;
	input wire [31:0] upstream_addr_i;
	input wire [31:0] upstream_wdata_i;
	input wire [6:0] upstream_wdata_intg_i;
	output wire [31:0] upstream_rdata_o;
	output wire [6:0] upstream_rdata_intg_o;
	output wire upstream_err_o;
	input wire upstream_tag_i;
	output wire upstream_tag_o;
	output wire downstream_req_o;
	input wire downstream_gnt_i;
	input wire downstream_rvalid_i;
	output wire downstream_we_o;
	output wire [3:0] downstream_be_o;
	output wire [31:0] downstream_addr_o;
	output wire [31:0] downstream_wdata_o;
	output wire [6:0] downstream_wdata_intg_o;
	input wire [31:0] downstream_rdata_i;
	input wire [6:0] downstream_rdata_intg_i;
	input wire downstream_err_i;
	output wire downstream_tag_o;
	input wire downstream_tag_i;
	output wire revbm_req_o;
	input wire revbm_gnt_i;
	input wire revbm_rvalid_i;
	output wire [31:0] revbm_addr_o;
	input wire [31:0] revbm_rdata_i;
	input wire [6:0] revbm_rdata_intg_i;
	input wire revbm_err_i;
	output wire revbm_data_intg_error_o;
	output wire revbm_device_error_o;
	localparam [31:0] RevBitmapWordAddrWidth = RevBitmapAddrWidth - 32'd2;
	localparam [31:0] ibex_cheriot_pkg_CBOUND_W = 9;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_W = 6;
	localparam [31:0] ibex_cheriot_pkg_EXP_W = 5;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_W = 3;
	wire align_fork_valid;
	wire align_fork_ready;
	wire misalign_flag_out;
	wire misalign_flag_out_valid;
	wire misalign_flag_out_ready;
	reg [31:0] ptr_storage_q;
	reg ptr_storage_valid_q;
	wire ptr_storage_enable;
	wire [40:0] downstream_rsp_in;
	wire [40:0] downstream_rsp_out;
	wire downstream_rsp_out_valid;
	wire downstream_rsp_out_ready;
	wire downstream_rsp_wready;
	wire unused_downstream_rsp_wready;
	wire [(((ibex_cheriot_pkg_EXP_W + ibex_cheriot_pkg_CBOUND_W) + ibex_cheriot_pkg_OTYPE_W) + ibex_cheriot_pkg_CPERMS_W) - 1:0] cap_meta;
	wire unused_cap_meta;
	wire is_sealing_cap;
	wire [32:0] cap_base_33;
	wire unused_cap_base_33;
	wire [31:0] cap_base;
	wire [8:0] addr_mid;
	wire [1:0] cap_correction;
	wire unused_cap_correction;
	wire [31:0] revbm_cap_addr;
	wire [31:0] revbm_bit_addr;
	wire [4:0] revbm_bit_select;
	wire [RevBitmapWordAddrWidth - 1:0] revbm_addr;
	wire revbm_out_of_range;
	wire revbm_req_required;
	wire revbm_rsp_ready;
	reg revbm_outstanding_q;
	wire revbm_revoked;
	wire [1:0] revbm_rsp_data_intg_error;
	stream_fork #(.N_OUP(32'd2)) u_stream_fork_us2ds(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.valid_i(upstream_req_i),
		.ready_o(upstream_gnt_o),
		.valid_o({align_fork_valid, downstream_req_o}),
		.ready_i({align_fork_ready, downstream_gnt_i})
	);
	stream_join_dynamic #(.N_INP(32'd2)) u_stream_join_dynamic_ds2us(
		.inp_valid_i({revbm_rvalid_i, downstream_rsp_out_valid}),
		.inp_ready_o({revbm_rsp_ready, downstream_rsp_out_ready}),
		.sel_i({revbm_req_required, 1'b1}),
		.oup_valid_o(upstream_rvalid_o),
		.oup_ready_i(1'b1)
	);
	assign downstream_we_o = upstream_we_i;
	assign downstream_be_o = upstream_be_i;
	assign downstream_addr_o = upstream_addr_i;
	assign downstream_wdata_o = upstream_wdata_i;
	assign downstream_wdata_intg_o = upstream_wdata_intg_i;
	assign upstream_rdata_o = downstream_rsp_out[40-:32];
	assign upstream_rdata_intg_o = downstream_rsp_out[8-:7];
	assign upstream_err_o = downstream_rsp_out[0];
	assign downstream_tag_o = upstream_tag_i;
	assign upstream_tag_o = (revbm_rvalid_i ? !revbm_revoked : 1'b1) & downstream_rsp_out[1];
	prim_fifo_sync #(
		.Width(32'd1),
		.Pass(1'b0),
		.Depth(NumOutstanding),
		.NeverClears(1'b1),
		.Secure(1'b0)
	) u_prim_fifo_sync_align(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.clr_i(1'b0),
		.wvalid_i(align_fork_valid),
		.wready_o(align_fork_ready),
		.wdata_i(upstream_addr_i[2]),
		.rvalid_o(misalign_flag_out_valid),
		.rready_i(misalign_flag_out_ready),
		.rdata_o(misalign_flag_out),
		.full_o(),
		.depth_o(),
		.err_o()
	);
	assign misalign_flag_out_ready = upstream_rvalid_o;
	assign ptr_storage_enable = (downstream_rsp_out[1] && !misalign_flag_out) && misalign_flag_out_valid;
	always @(posedge clk_i or negedge rst_ni) begin : proc_pointer_store
		if (!rst_ni)
			ptr_storage_q <= 1'sb0;
		else if (misalign_flag_out_ready && ptr_storage_enable)
			ptr_storage_q <= downstream_rsp_out[40-:32];
	end
	always @(posedge clk_i or negedge rst_ni) begin : proc_pointer_valid_store
		if (!rst_ni)
			ptr_storage_valid_q <= 1'b0;
		else if (misalign_flag_out_ready)
			ptr_storage_valid_q <= ptr_storage_enable;
	end
	assign downstream_rsp_in = {downstream_rdata_i, downstream_rdata_intg_i, downstream_tag_i, downstream_err_i};
	prim_fifo_sync #(
		.Width(41),
		.Pass(1'b1),
		.Depth(NumOutstanding),
		.NeverClears(1'b1),
		.Secure(1'b0)
	) u_prim_fifo_ds_rsp_store(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.clr_i(1'b0),
		.wvalid_i(downstream_rvalid_i),
		.wready_o(downstream_rsp_wready),
		.wdata_i(downstream_rsp_in),
		.rvalid_o(downstream_rsp_out_valid),
		.rready_i(downstream_rsp_out_ready),
		.rdata_o(downstream_rsp_out),
		.full_o(),
		.depth_o(),
		.err_o()
	);
	localparam [31:0] ibex_cheriot_pkg_CEXP_W = 4;
	localparam [3:0] ibex_cheriot_pkg_MAXCEXP = 4'd15;
	localparam [4:0] ibex_cheriot_pkg_MAXEXP = 5'd24;
	function automatic [4:0] ibex_cheriot_pkg_cheriot_expand_exp;
		input reg [3:0] cexp;
		ibex_cheriot_pkg_cheriot_expand_exp = (cexp == ibex_cheriot_pkg_MAXCEXP ? ibex_cheriot_pkg_MAXEXP : {1'b0, cexp});
	endfunction
	function automatic [4:0] sv2v_cast_C6CBD;
		input reg [4:0] inp;
		sv2v_cast_C6CBD = inp;
	endfunction
	function automatic [8:0] sv2v_cast_1CF2E;
		input reg [8:0] inp;
		sv2v_cast_1CF2E = inp;
	endfunction
	function automatic [2:0] sv2v_cast_E4109;
		input reg [2:0] inp;
		sv2v_cast_E4109 = inp;
	endfunction
	function automatic [5:0] sv2v_cast_A63C5;
		input reg [5:0] inp;
		sv2v_cast_A63C5 = inp;
	endfunction
	assign cap_meta = {sv2v_cast_C6CBD(ibex_cheriot_pkg_cheriot_expand_exp(downstream_rsp_out[30:27])), sv2v_cast_1CF2E(downstream_rsp_out[17:9]), sv2v_cast_E4109(downstream_rsp_out[33:31]), sv2v_cast_A63C5(downstream_rsp_out[39:34])};
	assign unused_cap_meta = ^{cap_meta[8-:3], cap_meta[5]};
	function automatic ibex_cheriot_pkg_cheriot_is_sealing_cap;
		input reg [5:0] cperms;
		reg unused_cperms_gl;
		begin
			unused_cperms_gl = cperms[5];
			ibex_cheriot_pkg_cheriot_is_sealing_cap = (cperms[4:3] == 2'b00) && |cperms[2:0];
		end
	endfunction
	assign is_sealing_cap = ibex_cheriot_pkg_cheriot_is_sealing_cap(cap_meta[5-:ibex_cheriot_pkg_CPERMS_W]);
	assign addr_mid = sv2v_cast_1CF2E(ptr_storage_q >> cap_meta[22-:5]);
	function automatic [1:0] ibex_cheriot_pkg_cheriot_compute_corrections;
		input reg [8:0] top;
		input reg [8:0] base;
		input reg [8:0] addr;
		reg top_hi;
		reg addr_hi;
		begin
			top_hi = top < base;
			addr_hi = addr < base;
			ibex_cheriot_pkg_cheriot_compute_corrections = {top_hi ^ addr_hi, addr_hi};
		end
	endfunction
	assign cap_correction = ibex_cheriot_pkg_cheriot_compute_corrections(1'sb0, cap_meta[17-:9], addr_mid);
	function automatic [32:0] ibex_cheriot_pkg_cheriot_expand_bound33;
		input reg [8:0] mant;
		input reg [1:0] cor;
		input reg [4:0] exp5;
		input reg [31:0] addr;
		reg [32:0] cor_val;
		reg [32:0] mask;
		reg [32:0] bound;
		reg [32:0] mant_ext;
		begin
			if (cor[1])
				cor_val = {33 {1'b1}};
			else
				cor_val = {32'h00000000, cor[0]};
			cor_val = (cor_val << exp5) << ibex_cheriot_pkg_CBOUND_W;
			mask = (33'h1ffffffff << exp5) << ibex_cheriot_pkg_CBOUND_W;
			bound = ({1'b0, addr} & mask) + cor_val;
			mant_ext = {24'h000000, mant};
			bound = bound | (mant_ext << exp5);
			ibex_cheriot_pkg_cheriot_expand_bound33 = bound;
		end
	endfunction
	function automatic [1:0] ibex_cheriot_pkg_cheriot_get_base_correction;
		input reg [1:0] cap_cor;
		reg unused_top_cor_bit;
		begin
			unused_top_cor_bit = cap_cor[1];
			ibex_cheriot_pkg_cheriot_get_base_correction = {2 {cap_cor[0]}};
		end
	endfunction
	assign cap_base_33 = ibex_cheriot_pkg_cheriot_expand_bound33(cap_meta[17-:9], ibex_cheriot_pkg_cheriot_get_base_correction(cap_correction), cap_meta[22-:5], ptr_storage_q);
	assign unused_cap_correction = ^cap_correction;
	assign {unused_cap_base_33, cap_base} = cap_base_33;
	assign revbm_cap_addr = cap_base - heap_base_addr_i;
	assign revbm_bit_addr = revbm_cap_addr >> 3;
	assign revbm_addr = revbm_bit_addr[RevBitmapWordAddrWidth + 4:5];
	assign revbm_bit_select = revbm_bit_addr[4:0];
	assign revbm_out_of_range = |revbm_bit_addr[31:RevBitmapWordAddrWidth + 5];
	assign revbm_req_required = (((((!is_sealing_cap && ptr_storage_valid_q) && downstream_rsp_out[1]) && downstream_rsp_out_valid) && misalign_flag_out) && misalign_flag_out_valid) && !revbm_out_of_range;
	assign revbm_req_o = revbm_req_required && !revbm_outstanding_q;
	assign revbm_addr_o = RevBitmapBaseAddr + {{(32 - RevBitmapWordAddrWidth) - 2 {1'b0}}, revbm_addr, 2'b00};
	assign revbm_revoked = (revbm_rdata_i[revbm_bit_select] || revbm_err_i) || |revbm_rsp_data_intg_error;
	assign revbm_device_error_o = revbm_rvalid_i && revbm_err_i;
	generate
		if (MemECC) begin : gen_revbm_intg_check
			prim_secded_inv_39_32_dec u_prim_secded_inv_39_32_dec_bm_rsp_data(
				.data_i({revbm_rdata_intg_i, revbm_rdata_i}),
				.data_o(),
				.syndrome_o(),
				.err_o(revbm_rsp_data_intg_error)
			);
			assign revbm_data_intg_error_o = revbm_rvalid_i && |revbm_rsp_data_intg_error;
		end
		else begin : gen_no_revbm_intg_check
			wire unused_revbm_rdata_intg;
			assign unused_revbm_rdata_intg = ^revbm_rdata_intg_i;
			assign revbm_rsp_data_intg_error = 2'b00;
			assign revbm_data_intg_error_o = 1'b0;
		end
	endgenerate
	always @(posedge clk_i or negedge rst_ni) begin : proc_rev_req_store
		if (!rst_ni)
			revbm_outstanding_q <= 1'b0;
		else if (revbm_rvalid_i && revbm_rsp_ready)
			revbm_outstanding_q <= 1'b0;
		else if (revbm_req_o && revbm_gnt_i)
			revbm_outstanding_q <= 1'b1;
	end
	assign unused_downstream_rsp_wready = downstream_rsp_wready;
endmodule
module ibex_lockstep (
	clk_i,
	rst_ni,
	hart_id_i,
	boot_addr_i,
	cheriot_enable_shadow_i,
	trvk_heap_base_addr_i,
	instr_req_i,
	instr_gnt_i,
	instr_rvalid_i,
	instr_addr_i,
	instr_rdata_i,
	instr_err_i,
	data_req_i,
	data_gnt_i,
	data_rvalid_i,
	data_we_i,
	data_be_i,
	data_addr_i,
	data_wdata_i,
	data_tag_i,
	data_rdata_i,
	data_rdata_tag_i,
	data_err_i,
	trvk_revbm_req_i,
	trvk_revbm_gnt_i,
	trvk_revbm_rvalid_i,
	trvk_revbm_addr_i,
	trvk_revbm_rdata_i,
	trvk_revbm_rdata_intg_i,
	trvk_revbm_err_i,
	rf_raddr_a_i,
	rf_raddr_b_i,
	rf_waddr_wb_i,
	rf_we_wb_i,
	rf_wdata_wb_i,
	rf_rdata_a_i,
	rf_rdata_b_i,
	rf_wcap_wb_i,
	rf_rcap_a_i,
	rf_rcap_b_i,
	ic_tag_req_i,
	ic_tag_write_i,
	ic_tag_addr_i,
	ic_tag_wdata_i,
	ic_tag_rdata_i,
	ic_data_req_i,
	ic_data_write_i,
	ic_data_addr_i,
	ic_data_wdata_i,
	ic_data_rdata_i,
	ic_scr_key_valid_i,
	ic_scr_key_req_i,
	irq_software_i,
	irq_timer_i,
	irq_external_i,
	irq_fast_i,
	irq_nm_i,
	irq_pending_i,
	debug_req_i,
	crash_dump_i,
	double_fault_seen_i,
	fetch_enable_i,
	mcounteren_writable_i,
	alert_minor_o,
	alert_major_internal_o,
	alert_major_bus_o,
	core_busy_i,
	test_en_i,
	scan_rst_ni,
	lockstep_cmp_en_o,
	cheriot_enable_shadow_o,
	data_req_shadow_o,
	data_we_shadow_o,
	data_be_shadow_o,
	data_addr_shadow_o,
	data_wdata_shadow_o,
	data_wdata_intg_shadow_o,
	instr_req_shadow_o,
	instr_addr_shadow_o,
	trvk_revbm_req_shadow_o,
	trvk_revbm_addr_shadow_o
);
	parameter integer BaseIsa = 32'sd0;
	parameter [31:0] LockstepOffset = 1;
	parameter [0:0] PMPEnable = 1'b0;
	parameter [31:0] PMPGranularity = 0;
	parameter [31:0] PMPNumRegions = 4;
	localparam [31:0] ibex_pkg_PMP_MAX_REGIONS = 16;
	localparam [95:0] ibex_pkg_PmpCfgRst = 96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	parameter [95:0] PMPRstCfg = ibex_pkg_PmpCfgRst;
	localparam [31:0] ibex_pkg_PMP_ADDR_MSB = 33;
	localparam [543:0] ibex_pkg_PmpAddrRst = 544'h0;
	parameter [543:0] PMPRstAddr = ibex_pkg_PmpAddrRst;
	localparam [2:0] ibex_pkg_PmpMseccfgRst = 3'b000;
	parameter [2:0] PMPRstMsecCfg = ibex_pkg_PmpMseccfgRst;
	parameter [31:0] CheriotRevBitmapAddrWidth = 32'd11;
	parameter [31:0] CheriotRevBitmapBaseAddr = 32'h00000000;
	parameter [31:0] TrvkNumOutstanding = 2;
	parameter [31:0] MHPMCounterNum = 0;
	parameter [31:0] MHPMCounterWidth = 40;
	parameter [0:0] RV32E = 1'b0;
	parameter integer RV32M = 32'sd2;
	parameter integer RV32B = 32'sd0;
	parameter integer RV32ZC = 32'sd3;
	parameter [0:0] BranchTargetALU = 1'b0;
	parameter [0:0] WritebackStage = 1'b0;
	parameter [0:0] ICache = 1'b0;
	parameter [0:0] ICacheECC = 1'b0;
	parameter [0:0] ICacheTweakInfection = 1'b0;
	localparam [31:0] ibex_pkg_BUS_SIZE = 32;
	parameter [31:0] BusSizeECC = ibex_pkg_BUS_SIZE;
	localparam [31:0] ibex_pkg_ADDR_W = 32;
	localparam [31:0] ibex_pkg_IC_LINE_SIZE = 64;
	localparam [31:0] ibex_pkg_IC_LINE_BYTES = 8;
	localparam [31:0] ibex_pkg_IC_NUM_WAYS = 2;
	localparam [31:0] ibex_pkg_IC_SIZE_BYTES = 4096;
	localparam [31:0] ibex_pkg_IC_NUM_LINES = (ibex_pkg_IC_SIZE_BYTES / ibex_pkg_IC_NUM_WAYS) / ibex_pkg_IC_LINE_BYTES;
	localparam [31:0] ibex_pkg_IC_INDEX_W = $clog2(ibex_pkg_IC_NUM_LINES);
	localparam [31:0] ibex_pkg_IC_LINE_W = 3;
	localparam [31:0] ibex_pkg_IC_TAG_SIZE = ((ibex_pkg_ADDR_W - ibex_pkg_IC_INDEX_W) - ibex_pkg_IC_LINE_W) + 1;
	parameter [31:0] TagSizeECC = ibex_pkg_IC_TAG_SIZE;
	parameter [31:0] LineSizeECC = ibex_pkg_IC_LINE_SIZE;
	parameter [0:0] BranchPredictor = 1'b0;
	parameter [0:0] DbgTriggerEn = 1'b0;
	parameter [31:0] DbgHwBreakNum = 1;
	parameter [0:0] ResetAll = 1'b0;
	localparam signed [31:0] ibex_pkg_LfsrWidth = 32;
	localparam [31:0] ibex_pkg_RndCnstLfsrSeedDefault = 32'hac533bf4;
	parameter [31:0] RndCnstLfsrSeed = ibex_pkg_RndCnstLfsrSeedDefault;
	localparam [159:0] ibex_pkg_RndCnstLfsrPermDefault = 160'h1e35ecba467fd1b12e958152c04fa43878a8daed;
	parameter [159:0] RndCnstLfsrPerm = ibex_pkg_RndCnstLfsrPermDefault;
	parameter [0:0] SecureIbex = 1'b0;
	parameter [0:0] DummyInstructions = 1'b0;
	parameter [0:0] RegFileECC = 1'b0;
	parameter [31:0] RegFileDataWidth = 32;
	parameter [31:0] RegFileDataEccWidth = 39;
	localparam [31:0] ibex_cheriot_pkg_REGCAP_W = 35;
	parameter [31:0] RegFileCapEccWidth = 42;
	parameter integer RegFile = 32'sd0;
	parameter [0:0] MemECC = 1'b0;
	parameter [31:0] MemDataWidth = (MemECC ? 39 : 32);
	parameter [31:0] DmBaseAddr = 32'h1a110000;
	parameter [31:0] DmAddrMask = 32'h00000fff;
	parameter [31:0] DmHaltAddr = 32'h1a110800;
	parameter [31:0] DmExceptionAddr = 32'h1a110808;
	parameter [31:0] CsrMvendorId = 32'b00000000000000000000000000000000;
	parameter [31:0] CsrMimpId = 32'b00000000000000000000000000000000;
	input wire clk_i;
	input wire rst_ni;
	input wire [31:0] hart_id_i;
	input wire [31:0] boot_addr_i;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_shadow_i;
	input wire [31:0] trvk_heap_base_addr_i;
	input wire instr_req_i;
	input wire instr_gnt_i;
	input wire instr_rvalid_i;
	input wire [31:0] instr_addr_i;
	input wire [MemDataWidth - 1:0] instr_rdata_i;
	input wire instr_err_i;
	input wire data_req_i;
	input wire data_gnt_i;
	input wire data_rvalid_i;
	input wire data_we_i;
	input wire [3:0] data_be_i;
	input wire [31:0] data_addr_i;
	input wire [31:0] data_wdata_i;
	input wire [3:0] data_tag_i;
	input wire [MemDataWidth - 1:0] data_rdata_i;
	input wire [3:0] data_rdata_tag_i;
	input wire data_err_i;
	input wire trvk_revbm_req_i;
	input wire trvk_revbm_gnt_i;
	input wire trvk_revbm_rvalid_i;
	input wire [31:0] trvk_revbm_addr_i;
	input wire [31:0] trvk_revbm_rdata_i;
	input wire [6:0] trvk_revbm_rdata_intg_i;
	input wire trvk_revbm_err_i;
	input wire [4:0] rf_raddr_a_i;
	input wire [4:0] rf_raddr_b_i;
	input wire [4:0] rf_waddr_wb_i;
	input wire rf_we_wb_i;
	input wire [RegFileDataWidth - 1:0] rf_wdata_wb_i;
	input wire [RegFileDataWidth - 1:0] rf_rdata_a_i;
	input wire [RegFileDataWidth - 1:0] rf_rdata_b_i;
	localparam [31:0] ibex_cheriot_pkg_CBOUND_W = 9;
	localparam [31:0] ibex_cheriot_pkg_CEXP_W = 4;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_W = 6;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_W = 3;
	input wire [34:0] rf_wcap_wb_i;
	input wire [34:0] rf_rcap_a_i;
	input wire [34:0] rf_rcap_b_i;
	input wire [1:0] ic_tag_req_i;
	input wire ic_tag_write_i;
	input wire [ibex_pkg_IC_INDEX_W - 1:0] ic_tag_addr_i;
	input wire [TagSizeECC - 1:0] ic_tag_wdata_i;
	input wire [(ibex_pkg_IC_NUM_WAYS * TagSizeECC) - 1:0] ic_tag_rdata_i;
	input wire [1:0] ic_data_req_i;
	input wire ic_data_write_i;
	input wire [ibex_pkg_IC_INDEX_W - 1:0] ic_data_addr_i;
	input wire [LineSizeECC - 1:0] ic_data_wdata_i;
	input wire [(ibex_pkg_IC_NUM_WAYS * LineSizeECC) - 1:0] ic_data_rdata_i;
	input wire ic_scr_key_valid_i;
	input wire ic_scr_key_req_i;
	input wire irq_software_i;
	input wire irq_timer_i;
	input wire irq_external_i;
	input wire [14:0] irq_fast_i;
	input wire irq_nm_i;
	input wire irq_pending_i;
	input wire debug_req_i;
	input wire [159:0] crash_dump_i;
	input wire double_fault_seen_i;
	input wire [3:0] fetch_enable_i;
	input wire [3:0] mcounteren_writable_i;
	output wire alert_minor_o;
	output wire alert_major_internal_o;
	output wire alert_major_bus_o;
	input wire [3:0] core_busy_i;
	input wire test_en_i;
	input wire scan_rst_ni;
	output wire [3:0] lockstep_cmp_en_o;
	output wire [3:0] cheriot_enable_shadow_o;
	output wire data_req_shadow_o;
	output wire data_we_shadow_o;
	output wire [3:0] data_be_shadow_o;
	output wire [31:0] data_addr_shadow_o;
	output wire [31:0] data_wdata_shadow_o;
	output wire [6:0] data_wdata_intg_shadow_o;
	output wire instr_req_shadow_o;
	output wire [31:0] instr_addr_shadow_o;
	output wire trvk_revbm_req_shadow_o;
	output wire [31:0] trvk_revbm_addr_shadow_o;
	function automatic integer prim_util_pkg_vbits;
		input integer value;
		prim_util_pkg_vbits = (value == 1 ? 1 : $clog2(value));
	endfunction
	localparam [31:0] LockstepOffsetW = prim_util_pkg_vbits(LockstepOffset);
	localparam [31:0] OutputsOffset = LockstepOffset + 1;
	wire rst_shadow_cnt_err;
	wire [3:0] rst_shadow_set_d;
	wire [3:0] rst_shadow_set_q;
	wire rst_shadow_n;
	reg [3:0] enable_cmp_d;
	wire [3:0] enable_cmp_q;
	localparam [3:0] ibex_pkg_IbexMuBiOff = 4'b1010;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	function automatic [LockstepOffsetW - 1:0] sv2v_cast_5A7C9;
		input reg [LockstepOffsetW - 1:0] inp;
		sv2v_cast_5A7C9 = inp;
	endfunction
	generate
		if (LockstepOffset > 1) begin : gen_reset_counter
			wire [LockstepOffsetW - 1:0] rst_shadow_cnt;
			localparam signed [31:0] sv2v_uu_u_rst_shadow_cnt_Width = LockstepOffsetW;
			localparam [sv2v_uu_u_rst_shadow_cnt_Width - 1:0] sv2v_uu_u_rst_shadow_cnt_ext_set_cnt_i_0 = 1'sb0;
			prim_count #(
				.Width(LockstepOffsetW),
				.ResetValue(sv2v_cast_5A7C9(1'b0))
			) u_rst_shadow_cnt(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.clr_i(1'b0),
				.set_i(1'b0),
				.set_cnt_i(sv2v_uu_u_rst_shadow_cnt_ext_set_cnt_i_0),
				.incr_en_i(1'b1),
				.decr_en_i(1'b0),
				.step_i(sv2v_cast_5A7C9(1'b1)),
				.commit_i(1'b1),
				.cnt_o(rst_shadow_cnt),
				.cnt_after_commit_o(),
				.err_o(rst_shadow_cnt_err)
			);
			assign rst_shadow_set_d = (rst_shadow_cnt >= sv2v_cast_5A7C9(LockstepOffset - 1) ? ibex_pkg_IbexMuBiOn : ibex_pkg_IbexMuBiOff);
			wire [4:1] sv2v_tmp_62DA3;
			assign sv2v_tmp_62DA3 = rst_shadow_set_q;
			always @(*) enable_cmp_d = sv2v_tmp_62DA3;
		end
		else begin : gen_no_reset_counter
			assign rst_shadow_set_d = ibex_pkg_IbexMuBiOn;
			assign rst_shadow_cnt_err = 1'b0;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					enable_cmp_d <= ibex_pkg_IbexMuBiOff;
				else
					enable_cmp_d <= ibex_pkg_IbexMuBiOn;
			wire [2:0] unused_bits;
			assign unused_bits = rst_shadow_set_q[3:1];
		end
	endgenerate
	prim_flop #(
		.Width(ibex_pkg_IbexMuBiWidth),
		.ResetValue(ibex_pkg_IbexMuBiOff)
	) u_prim_rst_shadow_set_flop(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.d_i(rst_shadow_set_d),
		.q_o(rst_shadow_set_q)
	);
	prim_flop #(
		.Width(ibex_pkg_IbexMuBiWidth),
		.ResetValue(ibex_pkg_IbexMuBiOff)
	) u_prim_enable_cmp_flop(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.d_i(enable_cmp_d),
		.q_o(enable_cmp_q)
	);
	prim_clock_mux2 #(.NoFpgaBufG(1'b1)) u_prim_rst_shadow_n_mux2(
		.clk0_i(rst_shadow_set_q[0]),
		.clk1_i(scan_rst_ni),
		.sel_i(test_en_i),
		.clk_o(rst_shadow_n)
	);
	reg [((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? (LockstepOffset * (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 71)) - 1 : (LockstepOffset * (1 - (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70))) + (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 69)):((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70)] shadow_inputs_q;
	wire [((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70:0] shadow_inputs_in;
	wire [(ibex_pkg_IC_NUM_WAYS * TagSizeECC) - 1:0] shadow_tag_rdata_delayed;
	wire [(ibex_pkg_IC_NUM_WAYS * LineSizeECC) - 1:0] shadow_data_rdata_delayed;
	function automatic [((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70:0] sv2v_cast_AD8B6;
		input reg [((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70:0] inp;
		sv2v_cast_AD8B6 = inp;
	endfunction
	function automatic [TagSizeECC - 1:0] sv2v_cast_0CBAD;
		input reg [TagSizeECC - 1:0] inp;
		sv2v_cast_0CBAD = inp;
	endfunction
	function automatic [LineSizeECC - 1:0] sv2v_cast_033B0;
		input reg [LineSizeECC - 1:0] inp;
		sv2v_cast_033B0 = inp;
	endfunction
	generate
		if (LockstepOffset > 1) begin : gen_multi_cycle_delay
			reg [(LockstepOffset * TagSizeECC) - 1:0] shadow_tag_rdata_q [0:1];
			reg [(LockstepOffset * LineSizeECC) - 1:0] shadow_data_rdata_q [0:1];
			assign shadow_tag_rdata_delayed = shadow_tag_rdata_q[0];
			assign shadow_data_rdata_delayed = shadow_data_rdata_q[0];
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin : sv2v_autoblock_1
					reg [31:0] i;
					for (i = 0; i < LockstepOffset; i = i + 1)
						begin
							shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) + (i * ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 71 : 1 - (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70)))+:((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 71 : 1 - (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70))] <= sv2v_cast_AD8B6(1'sb0);
							shadow_tag_rdata_q[i] <= {LockstepOffset {sv2v_cast_0CBAD(0)}};
							shadow_data_rdata_q[i] <= {LockstepOffset {sv2v_cast_033B0(0)}};
						end
				end
				else begin
					begin : sv2v_autoblock_2
						reg [31:0] i;
						for (i = 0; i < (LockstepOffset - 1); i = i + 1)
							begin
								shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) + (i * ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 71 : 1 - (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70)))+:((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 71 : 1 - (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70))] <= shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) + ((i + 1) * ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 71 : 1 - (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70)))+:((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 71 : 1 - (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70))];
								shadow_tag_rdata_q[i] <= shadow_tag_rdata_q[i + 1];
								shadow_data_rdata_q[i] <= shadow_data_rdata_q[i + 1];
							end
					end
					shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) + ((LockstepOffset - 1) * ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 71 : 1 - (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70)))+:((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 71 : 1 - (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70))] <= shadow_inputs_in;
					shadow_tag_rdata_q[LockstepOffset - 1] <= ic_tag_rdata_i;
					shadow_data_rdata_q[LockstepOffset - 1] <= ic_data_rdata_i;
				end
		end
		else begin : gen_single_cycle_delay
			reg [(ibex_pkg_IC_NUM_WAYS * TagSizeECC) - 1:0] shadow_tag_rdata_q;
			reg [(ibex_pkg_IC_NUM_WAYS * LineSizeECC) - 1:0] shadow_data_rdata_q;
			assign shadow_tag_rdata_delayed = shadow_tag_rdata_q;
			assign shadow_data_rdata_delayed = shadow_data_rdata_q;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					shadow_inputs_q <= sv2v_cast_AD8B6(1'sb0);
					shadow_tag_rdata_q <= {ibex_pkg_IC_NUM_WAYS {sv2v_cast_0CBAD(0)}};
					shadow_data_rdata_q <= {ibex_pkg_IC_NUM_WAYS {sv2v_cast_033B0(0)}};
				end
				else begin
					shadow_inputs_q <= shadow_inputs_in;
					shadow_tag_rdata_q <= ic_tag_rdata_i;
					shadow_data_rdata_q <= ic_data_rdata_i;
				end
		end
	endgenerate
	assign shadow_inputs_in[2 + (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))] = instr_gnt_i;
	assign shadow_inputs_in[1 + (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))] = instr_rvalid_i;
	assign shadow_inputs_in[MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))))-:((MemDataWidth + (3 + (MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))))) >= (3 + (MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 99))))) ? ((MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))))) - (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 99))))))) + 1 : ((3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 99)))))) - (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))) + 1)] = instr_rdata_i;
	assign shadow_inputs_in[3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))] = instr_err_i;
	assign shadow_inputs_in[2 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))] = data_gnt_i;
	assign shadow_inputs_in[1 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))] = data_rvalid_i;
	assign shadow_inputs_in[MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))-:((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) >= (79 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 99))))) + 1 : ((ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 99)))) - (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))) + 1)] = data_rdata_i;
	assign shadow_inputs_in[ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))-:((79 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (75 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (75 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((75 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + 1)] = data_rdata_tag_i;
	assign shadow_inputs_in[75 + (RegFileDataWidth + (RegFileDataWidth + 98))] = data_err_i;
	assign shadow_inputs_in[74 + (RegFileDataWidth + (RegFileDataWidth + 98))] = trvk_revbm_gnt_i;
	assign shadow_inputs_in[73 + (RegFileDataWidth + (RegFileDataWidth + 98))] = trvk_revbm_rvalid_i;
	assign shadow_inputs_in[72 + (RegFileDataWidth + (RegFileDataWidth + 98))-:((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (40 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((40 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (72 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)] = trvk_revbm_rdata_i;
	assign shadow_inputs_in[40 + (RegFileDataWidth + (RegFileDataWidth + 98))-:((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (33 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (33 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((33 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)] = trvk_revbm_rdata_intg_i;
	assign shadow_inputs_in[33 + (RegFileDataWidth + (RegFileDataWidth + 98))] = trvk_revbm_err_i;
	assign shadow_inputs_in[32 + (RegFileDataWidth + (RegFileDataWidth + 98))-:((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (RegFileDataWidth + (RegFileDataWidth + 99)) ? ((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (RegFileDataWidth + (RegFileDataWidth + 99))) + 1 : ((RegFileDataWidth + (RegFileDataWidth + 99)) - (32 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)] = trvk_heap_base_addr_i;
	assign shadow_inputs_in[RegFileDataWidth + (RegFileDataWidth + 98)-:((RegFileDataWidth + (RegFileDataWidth + 98)) >= (RegFileDataWidth + 99) ? ((RegFileDataWidth + (RegFileDataWidth + 98)) - (RegFileDataWidth + 99)) + 1 : ((RegFileDataWidth + 99) - (RegFileDataWidth + (RegFileDataWidth + 98))) + 1)] = rf_rdata_a_i;
	assign shadow_inputs_in[RegFileDataWidth + 98-:((RegFileDataWidth + 98) >= 99 ? RegFileDataWidth : 100 - (RegFileDataWidth + 98))] = rf_rdata_b_i;
	assign shadow_inputs_in[98] = irq_software_i;
	assign shadow_inputs_in[97] = irq_timer_i;
	assign shadow_inputs_in[96] = irq_external_i;
	assign shadow_inputs_in[95-:15] = irq_fast_i;
	assign shadow_inputs_in[80] = irq_nm_i;
	assign shadow_inputs_in[79] = debug_req_i;
	assign shadow_inputs_in[78-:4] = fetch_enable_i;
	assign shadow_inputs_in[74-:4] = mcounteren_writable_i;
	assign shadow_inputs_in[70] = ic_scr_key_valid_i;
	assign shadow_inputs_in[69-:35] = rf_rcap_a_i;
	assign shadow_inputs_in[34-:35] = rf_rcap_b_i;
	wire [3:0] cheriot_enable_shadow_core;
	wire [3:0] cheriot_enable_shadow_rf;
	localparam signed [31:0] prim_mubi_pkg_MuBi4Width = 4;
	function automatic [3:0] sv2v_cast_EECFA;
		input reg [3:0] inp;
		sv2v_cast_EECFA = inp;
	endfunction
	function automatic [3:0] sv2v_cast_B7A9A;
		input reg [3:0] inp;
		sv2v_cast_B7A9A = inp;
	endfunction
	generate
		if (BaseIsa == 32'sd1) begin : gen_cheriot_enable_shadow
			wire [3:0] cheriot_enable_shadow;
			if (LockstepOffset > 1) begin : gen_cheriot_enable_shadow_delay
				wire [(LockstepOffset * ibex_pkg_IbexMuBiWidth) - 1:0] cheriot_enable_shadow_q;
				assign cheriot_enable_shadow_q[(LockstepOffset - 1) * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth] = cheriot_enable_shadow_i;
				genvar _gv_i_39;
				for (_gv_i_39 = 0; _gv_i_39 < (LockstepOffset - 1); _gv_i_39 = _gv_i_39 + 1) begin : gen_stages
					localparam i = _gv_i_39;
					prim_flop #(
						.Width(ibex_pkg_IbexMuBiWidth),
						.ResetValue(ibex_pkg_IbexMuBiOff)
					) u_prim_cheriot_enable_shadow_flop(
						.clk_i(clk_i),
						.rst_ni(rst_ni),
						.d_i(cheriot_enable_shadow_q[(i + 1) * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth]),
						.q_o(cheriot_enable_shadow_q[i * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth])
					);
				end
				assign cheriot_enable_shadow = cheriot_enable_shadow_q[0+:ibex_pkg_IbexMuBiWidth];
			end
			else begin : gen_no_cheriot_enable_shadow_delay
				assign cheriot_enable_shadow = cheriot_enable_shadow_i;
			end
			wire [(2'd3 * prim_mubi_pkg_MuBi4Width) - 1:0] cheriot_enable_shadow_buf;
			prim_mubi4_sync #(
				.NumCopies(32'sd3),
				.AsyncOn(1'b0)
			) u_cheriot_enable_shadow_sync(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.mubi_i(sv2v_cast_EECFA(cheriot_enable_shadow)),
				.mubi_o(cheriot_enable_shadow_buf)
			);
			assign cheriot_enable_shadow_core = sv2v_cast_B7A9A(cheriot_enable_shadow_buf[2'd0 * prim_mubi_pkg_MuBi4Width+:prim_mubi_pkg_MuBi4Width]);
			assign cheriot_enable_shadow_rf = sv2v_cast_B7A9A(cheriot_enable_shadow_buf[2'd1 * prim_mubi_pkg_MuBi4Width+:prim_mubi_pkg_MuBi4Width]);
			assign cheriot_enable_shadow_o = sv2v_cast_B7A9A(cheriot_enable_shadow_buf[2'd2 * prim_mubi_pkg_MuBi4Width+:prim_mubi_pkg_MuBi4Width]);
		end
		else begin : gen_no_cheriot_enable_shadow
			assign cheriot_enable_shadow_core = ibex_pkg_IbexMuBiOff;
			assign cheriot_enable_shadow_rf = ibex_pkg_IbexMuBiOff;
			assign cheriot_enable_shadow_o = ibex_pkg_IbexMuBiOff;
			wire unused_cheriot_enable_shadow;
			assign unused_cheriot_enable_shadow = ^cheriot_enable_shadow_i;
		end
	endgenerate
	reg [(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? (OutputsOffset * ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 35)) - 1 : (OutputsOffset * (1 - ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34))) + ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 33)):(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? 0 : (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34)] core_outputs_q;
	wire [(((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34:0] core_outputs_in;
	wire [(((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34:0] shadow_outputs_d;
	reg [(((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34:0] shadow_outputs_q;
	wire [3:0] shadow_data_tag;
	assign core_outputs_in[152 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))] = instr_req_i;
	assign core_outputs_in[151 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((151 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (119 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((151 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (151 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = instr_addr_i;
	assign core_outputs_in[119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))] = data_req_i;
	assign core_outputs_in[118 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))] = data_we_i;
	assign core_outputs_in[117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((117 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (113 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = data_be_i;
	assign core_outputs_in[113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((113 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (81 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = data_addr_i;
	assign core_outputs_in[81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((81 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (49 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = data_wdata_i;
	assign core_outputs_in[49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))] = trvk_revbm_req_i;
	assign core_outputs_in[48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((48 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (16 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = trvk_revbm_addr_i;
	assign core_outputs_in[16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((16 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (11 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = rf_raddr_a_i;
	assign core_outputs_in[11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((11 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (6 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = rf_raddr_b_i;
	assign core_outputs_in[6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((6 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (1 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (1 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((1 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = rf_waddr_wb_i;
	assign core_outputs_in[1 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))] = rf_we_wb_i;
	assign core_outputs_in[RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))-:((RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))) >= (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))) ? ((RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))) - (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))) + 1 : ((ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) - (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) + 1)] = rf_wdata_wb_i;
	assign core_outputs_in[ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))-:((3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))) >= (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))) ? ((ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) - (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) + 1 : ((1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))) - (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))) + 1)] = ic_tag_req_i;
	assign core_outputs_in[1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))] = ic_tag_write_i;
	assign core_outputs_in[ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))-:((ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))) >= (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))) ? ((ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))) - (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))) + 1 : ((TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))) - (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))) + 1)] = ic_tag_addr_i;
	assign core_outputs_in[TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))-:((TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))) >= (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))) ? ((TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))) - (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))) + 1 : ((ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))) - (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))) + 1)] = ic_tag_wdata_i;
	assign core_outputs_in[ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))-:((3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))) >= (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))) ? ((ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))) - (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))) + 1 : ((1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))) - (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))) + 1)] = ic_data_req_i;
	assign core_outputs_in[1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))] = ic_data_write_i;
	assign core_outputs_in[ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)-:((ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)) >= (LineSizeECC + 202) ? ((ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)) - (LineSizeECC + 202)) + 1 : ((LineSizeECC + 202) - (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))) + 1)] = ic_data_addr_i;
	assign core_outputs_in[LineSizeECC + 201-:((LineSizeECC + 201) >= 202 ? LineSizeECC : 203 - (LineSizeECC + 201))] = ic_data_wdata_i;
	assign core_outputs_in[201] = ic_scr_key_req_i;
	assign core_outputs_in[200] = irq_pending_i;
	assign core_outputs_in[199-:160] = crash_dump_i;
	assign core_outputs_in[39] = double_fault_seen_i;
	assign core_outputs_in[38-:4] = core_busy_i;
	assign core_outputs_in[34-:35] = rf_wcap_wb_i;
	always @(posedge clk_i) begin
		begin : sv2v_autoblock_3
			reg [31:0] i;
			for (i = 0; i < (OutputsOffset - 1); i = i + 1)
				core_outputs_q[(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? 0 : (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34) + (i * (((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 35 : 1 - ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34)))+:(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 35 : 1 - ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34))] <= core_outputs_q[(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? 0 : (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34) + ((i + 1) * (((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 35 : 1 - ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34)))+:(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 35 : 1 - ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34))];
		end
		core_outputs_q[(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? 0 : (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34) + ((OutputsOffset - 1) * (((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 35 : 1 - ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34)))+:(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 35 : 1 - ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34))] <= core_outputs_in;
	end
	wire [RegFileDataEccWidth - 1:0] shadow_rf_wdata_wb_ecc;
	wire [4:0] shadow_rf_raddr_a;
	wire [4:0] shadow_rf_raddr_b;
	wire [4:0] shadow_rf_waddr_wb;
	wire shadow_rf_we_wb;
	wire shadow_dummy_instr_id;
	wire shadow_dummy_instr_wb;
	wire [6:0] shadow_data_wdata_intg;
	wire shadow_trvk_req;
	wire shadow_trvk_gnt;
	wire shadow_trvk_rvalid;
	wire shadow_trvk_we;
	wire [3:0] shadow_trvk_be;
	wire [31:0] shadow_trvk_addr;
	wire [31:0] shadow_trvk_wdata;
	wire [6:0] shadow_trvk_wdata_intg;
	wire shadow_trvk_wtag;
	wire [31:0] shadow_trvk_rdata;
	wire [6:0] shadow_trvk_rdata_intg;
	wire shadow_trvk_rtag;
	wire shadow_trvk_err;
	wire [MemDataWidth - 1:0] shadow_data_wdata_full;
	wire [MemDataWidth - 1:0] shadow_data_rdata_full;
	wire shadow_trvk_revbm_data_intg_error;
	wire shadow_trvk_revbm_device_error;
	wire [31:0] shadow_data_rdata;
	wire [6:0] shadow_data_rdata_intg;
	wire shadow_alert_minor;
	wire shadow_alert_major_internal;
	wire shadow_alert_major_bus;
	wire [(RegFileDataEccWidth - RegFileDataWidth) - 1:0] shadow_rf_rdata_a_intg;
	wire [(RegFileDataEccWidth - RegFileDataWidth) - 1:0] shadow_rf_rdata_b_intg;
	wire [RegFileCapEccWidth - 1:0] shadow_rf_wcap_ecc_wb;
	wire [6:0] shadow_rf_rcap_a_ecc;
	wire [6:0] shadow_rf_rcap_b_ecc;
	function automatic [34:0] sv2v_cast_4FBCE;
		input reg [34:0] inp;
		sv2v_cast_4FBCE = inp;
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_regcap_to_vec;
		input reg [34:0] cap;
		ibex_cheriot_pkg_cheriot_regcap_to_vec = sv2v_cast_4FBCE(cap);
	endfunction
	ibex_core #(
		.PMPEnable(PMPEnable),
		.PMPGranularity(PMPGranularity),
		.PMPNumRegions(PMPNumRegions),
		.PMPRstCfg(PMPRstCfg),
		.PMPRstAddr(PMPRstAddr),
		.PMPRstMsecCfg(PMPRstMsecCfg),
		.MHPMCounterNum(MHPMCounterNum),
		.MHPMCounterWidth(MHPMCounterWidth),
		.RV32E(RV32E),
		.RV32M(RV32M),
		.RV32B(RV32B),
		.RV32ZC(RV32ZC),
		.BranchTargetALU(BranchTargetALU),
		.ICache(ICache),
		.ICacheECC(ICacheECC),
		.ICacheTweakInfection(ICacheTweakInfection),
		.BusSizeECC(BusSizeECC),
		.TagSizeECC(TagSizeECC),
		.LineSizeECC(LineSizeECC),
		.BranchPredictor(BranchPredictor),
		.DbgTriggerEn(DbgTriggerEn),
		.DbgHwBreakNum(DbgHwBreakNum),
		.WritebackStage(WritebackStage),
		.ResetAll(ResetAll),
		.RndCnstLfsrSeed(RndCnstLfsrSeed),
		.RndCnstLfsrPerm(RndCnstLfsrPerm),
		.SecureIbex(SecureIbex),
		.DummyInstructions(DummyInstructions),
		.RegFileECC(RegFileECC),
		.RegFileDataWidth(RegFileDataEccWidth),
		.RegFileCapEccWidth(RegFileCapEccWidth),
		.MemECC(MemECC),
		.MemDataWidth(MemDataWidth),
		.DmBaseAddr(DmBaseAddr),
		.DmAddrMask(DmAddrMask),
		.DmHaltAddr(DmHaltAddr),
		.DmExceptionAddr(DmExceptionAddr),
		.CsrMvendorId(CsrMvendorId),
		.CsrMimpId(CsrMimpId),
		.BaseIsa(BaseIsa)
	) u_shadow_core(
		.clk_i(clk_i),
		.rst_ni(rst_shadow_n),
		.hart_id_i(hart_id_i),
		.boot_addr_i(boot_addr_i),
		.cheriot_enable_i(cheriot_enable_shadow_core),
		.instr_req_o(shadow_outputs_d[152 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))]),
		.instr_gnt_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 2 + (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (2 + (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))))]),
		.instr_rvalid_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 1 + (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (1 + (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))))]),
		.instr_addr_o(shadow_outputs_d[151 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((151 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (119 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((151 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (151 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)]),
		.instr_rdata_i(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))))))) + ((MemDataWidth + (3 + (MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))))) >= (3 + (MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 99))))) ? ((MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))))) - (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 99))))))) + 1 : ((3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 99)))))) - (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))) + 1)) - 1)-:((MemDataWidth + (3 + (MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))))) >= (3 + (MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 99))))) ? ((MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))))) - (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 99))))))) + 1 : ((3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 99)))))) - (MemDataWidth + (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))) + 1)]),
		.instr_err_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (3 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))]),
		.data_req_o(shadow_trvk_req),
		.data_gnt_i(shadow_trvk_gnt),
		.data_rvalid_i(shadow_trvk_rvalid),
		.data_we_o(shadow_trvk_we),
		.data_be_o(shadow_trvk_be),
		.data_addr_o(shadow_trvk_addr),
		.data_wdata_o(shadow_data_wdata_full),
		.data_tag_o(shadow_trvk_wtag),
		.data_rdata_i(shadow_data_rdata_full),
		.data_tag_i(shadow_trvk_rtag),
		.data_err_i(shadow_trvk_err),
		.dummy_instr_id_o(shadow_dummy_instr_id),
		.dummy_instr_wb_o(shadow_dummy_instr_wb),
		.rf_raddr_a_o(shadow_rf_raddr_a),
		.rf_raddr_b_o(shadow_rf_raddr_b),
		.rf_waddr_wb_o(shadow_rf_waddr_wb),
		.rf_we_wb_o(shadow_rf_we_wb),
		.rf_wdata_wb_ecc_o(shadow_rf_wdata_wb_ecc),
		.rf_rdata_a_ecc_i({shadow_rf_rdata_a_intg, shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? RegFileDataWidth + (RegFileDataWidth + 98) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (RegFileDataWidth + (RegFileDataWidth + 98))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? RegFileDataWidth + (RegFileDataWidth + 98) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (RegFileDataWidth + (RegFileDataWidth + 98)))) + ((RegFileDataWidth + (RegFileDataWidth + 98)) >= (RegFileDataWidth + 99) ? ((RegFileDataWidth + (RegFileDataWidth + 98)) - (RegFileDataWidth + 99)) + 1 : ((RegFileDataWidth + 99) - (RegFileDataWidth + (RegFileDataWidth + 98))) + 1)) - 1)-:((RegFileDataWidth + (RegFileDataWidth + 98)) >= (RegFileDataWidth + 99) ? ((RegFileDataWidth + (RegFileDataWidth + 98)) - (RegFileDataWidth + 99)) + 1 : ((RegFileDataWidth + 99) - (RegFileDataWidth + (RegFileDataWidth + 98))) + 1)]}),
		.rf_rdata_b_ecc_i({shadow_rf_rdata_b_intg, shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? RegFileDataWidth + 98 : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (RegFileDataWidth + 98)) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? RegFileDataWidth + 98 : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (RegFileDataWidth + 98))) + ((RegFileDataWidth + 98) >= 99 ? RegFileDataWidth : 100 - (RegFileDataWidth + 98))) - 1)-:((RegFileDataWidth + 98) >= 99 ? RegFileDataWidth : 100 - (RegFileDataWidth + 98))]}),
		.rf_wcap_ecc_wb_o(shadow_rf_wcap_ecc_wb),
		.rf_rcap_a_ecc_i({shadow_rf_rcap_a_ecc, ibex_cheriot_pkg_cheriot_regcap_to_vec(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 69 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 1) : (0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 69 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 1)) + 34)-:35])}),
		.rf_rcap_b_ecc_i({shadow_rf_rcap_b_ecc, ibex_cheriot_pkg_cheriot_regcap_to_vec(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 34 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 36) : (0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 34 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 36)) + 34)-:35])}),
		.ic_tag_req_o(shadow_outputs_d[ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))-:((3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))) >= (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))) ? ((ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) - (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) + 1 : ((1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))) - (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))) + 1)]),
		.ic_tag_write_o(shadow_outputs_d[1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))]),
		.ic_tag_addr_o(shadow_outputs_d[ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))-:((ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))) >= (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))) ? ((ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))) - (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))) + 1 : ((TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))) - (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))) + 1)]),
		.ic_tag_wdata_o(shadow_outputs_d[TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))-:((TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))) >= (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))) ? ((TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))) - (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))) + 1 : ((ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))) - (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))) + 1)]),
		.ic_tag_rdata_i(shadow_tag_rdata_delayed),
		.ic_data_req_o(shadow_outputs_d[ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))-:((3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))) >= (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))) ? ((ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))) - (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))) + 1 : ((1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))) - (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))) + 1)]),
		.ic_data_write_o(shadow_outputs_d[1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))]),
		.ic_data_addr_o(shadow_outputs_d[ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)-:((ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)) >= (LineSizeECC + 202) ? ((ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)) - (LineSizeECC + 202)) + 1 : ((LineSizeECC + 202) - (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))) + 1)]),
		.ic_data_wdata_o(shadow_outputs_d[LineSizeECC + 201-:((LineSizeECC + 201) >= 202 ? LineSizeECC : 203 - (LineSizeECC + 201))]),
		.ic_data_rdata_i(shadow_data_rdata_delayed),
		.ic_scr_key_valid_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 70 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 0)]),
		.ic_scr_key_req_o(shadow_outputs_d[201]),
		.irq_software_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 98 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 28)]),
		.irq_timer_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 97 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 27)]),
		.irq_external_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 96 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 26)]),
		.irq_fast_i(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 95 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 25) : (0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 95 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 25)) + 14)-:15]),
		.irq_nm_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 80 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 10)]),
		.irq_pending_o(shadow_outputs_d[200]),
		.debug_req_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 79 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 9)]),
		.crash_dump_o(shadow_outputs_d[199-:160]),
		.double_fault_seen_o(shadow_outputs_d[39]),
		.fetch_enable_i(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 78 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 8) : (0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 78 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 8)) + 3)-:4]),
		.mcounteren_writable_i(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 74 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 4) : (0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 74 : ((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) - 4)) + 3)-:4]),
		.alert_minor_o(shadow_alert_minor),
		.alert_major_internal_o(shadow_alert_major_internal),
		.alert_major_bus_o(shadow_alert_major_bus),
		.core_busy_o(shadow_outputs_d[38-:4])
	);
	assign shadow_outputs_d[16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((16 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (11 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = shadow_rf_raddr_a;
	assign shadow_outputs_d[11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((11 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (6 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (11 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = shadow_rf_raddr_b;
	assign shadow_outputs_d[6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((6 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (1 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (1 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((1 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (6 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = shadow_rf_waddr_wb;
	assign shadow_outputs_d[1 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))] = shadow_rf_we_wb;
	assign shadow_outputs_d[RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))-:((RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))) >= (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))) ? ((RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))) - (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))) + 1 : ((ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) - (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) + 1)] = shadow_rf_wdata_wb_ecc[RegFileDataWidth - 1:0];
	function automatic [34:0] sv2v_cast_F2778;
		input reg [34:0] inp;
		sv2v_cast_F2778 = inp;
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_vec_to_regcap;
		input reg [34:0] vec_in;
		ibex_cheriot_pkg_cheriot_vec_to_regcap = sv2v_cast_F2778(vec_in);
	endfunction
	assign shadow_outputs_d[34-:35] = ibex_cheriot_pkg_cheriot_vec_to_regcap(shadow_rf_wcap_ecc_wb[34:0]);
	assign shadow_trvk_wdata = shadow_data_wdata_full[31:0];
	assign shadow_data_rdata = shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32) : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32))) + 1)) - 1) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32) : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32))) + 1)) - 1)) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32) : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32))) + 1)) - 1) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32) : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32))) + 1)) - 1))) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32))) + 1)) - 1)-:(((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 32)) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 1)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 1)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 32))) + 1)];
	assign shadow_data_rdata_full[31:0] = shadow_trvk_rdata;
	generate
		if (MemECC) begin : gen_shadow_mem_ecc
			assign shadow_trvk_wdata_intg = shadow_data_wdata_full[MemDataWidth - 1:32];
			assign shadow_data_rdata_intg = shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)) : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)))) + 1)) - 1) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)) : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)))) + 1)) - 1)) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)) : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)))) + 1)) - 1) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)) : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)))) + 1)) - 1))) + (((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)))) + 1)) - 1)-:(((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) >= ((MemDataWidth + (79 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (MemDataWidth - 33)) ? (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1))) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33))) + 1 : (((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - (MemDataWidth - 33)) - ((MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) - ((MemDataWidth - 1) - (MemDataWidth - 1)))) + 1)];
			assign shadow_data_rdata_full[MemDataWidth - 1:32] = shadow_trvk_rdata_intg;
		end
		else begin : gen_shadow_no_mem_ecc
			wire unused_shadow_trvk_rdata_intg;
			assign shadow_trvk_wdata_intg = 1'sb0;
			assign shadow_data_rdata_intg = 1'sb0;
			assign unused_shadow_trvk_rdata_intg = ^shadow_trvk_rdata_intg;
		end
		if (BaseIsa == 32'sd1) begin : gen_shadow_trvk
			wire shadow_data_wtag;
			wire shadow_data_rtag;
			wire [3:0] shadow_data_wtag_enc;
			wire [3:0] shadow_data_rtag_buf;
			prim_mubi4_sender #(
				.AsyncOn(1'b0),
				.EnSecBuf(1'b1)
			) u_shadow_data_tag_sender(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.mubi_i(sv2v_cast_EECFA((shadow_data_wtag ? ibex_pkg_IbexMuBiOn : ibex_pkg_IbexMuBiOff))),
				.mubi_o(shadow_data_wtag_enc)
			);
			assign shadow_data_tag = sv2v_cast_B7A9A(shadow_data_wtag_enc);
			prim_sec_anchor_buf #(.Width(ibex_pkg_IbexMuBiWidth)) u_shadow_data_tag_buf(
				.in_i(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))) + ((79 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (75 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (75 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((75 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + 1)) - 1)-:((79 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (75 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (75 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((75 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + 1)]),
				.out_o(shadow_data_rtag_buf)
			);
			assign shadow_data_rtag = shadow_data_rtag_buf == ibex_pkg_IbexMuBiOn;
			ibex_trvk #(
				.NumOutstanding(TrvkNumOutstanding),
				.MemECC(MemECC),
				.RevBitmapAddrWidth(CheriotRevBitmapAddrWidth),
				.RevBitmapBaseAddr(CheriotRevBitmapBaseAddr)
			) u_shadow_trvk(
				.clk_i(clk_i),
				.rst_ni(rst_shadow_n),
				.heap_base_addr_i(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 32 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (32 + (RegFileDataWidth + (RegFileDataWidth + 98)))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 32 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (32 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + ((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (RegFileDataWidth + (RegFileDataWidth + 99)) ? ((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (RegFileDataWidth + (RegFileDataWidth + 99))) + 1 : ((RegFileDataWidth + (RegFileDataWidth + 99)) - (32 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)) - 1)-:((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (RegFileDataWidth + (RegFileDataWidth + 99)) ? ((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (RegFileDataWidth + (RegFileDataWidth + 99))) + 1 : ((RegFileDataWidth + (RegFileDataWidth + 99)) - (32 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)]),
				.upstream_req_i(shadow_trvk_req),
				.upstream_gnt_o(shadow_trvk_gnt),
				.upstream_rvalid_o(shadow_trvk_rvalid),
				.upstream_we_i(shadow_trvk_we),
				.upstream_be_i(shadow_trvk_be),
				.upstream_addr_i(shadow_trvk_addr),
				.upstream_wdata_i(shadow_trvk_wdata),
				.upstream_wdata_intg_i(shadow_trvk_wdata_intg),
				.upstream_rdata_o(shadow_trvk_rdata),
				.upstream_rdata_intg_o(shadow_trvk_rdata_intg),
				.upstream_err_o(shadow_trvk_err),
				.upstream_tag_i(shadow_trvk_wtag),
				.upstream_tag_o(shadow_trvk_rtag),
				.downstream_req_o(shadow_outputs_d[119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))]),
				.downstream_gnt_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 2 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (2 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))]),
				.downstream_rvalid_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 1 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (1 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))]),
				.downstream_we_o(shadow_outputs_d[118 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))]),
				.downstream_be_o(shadow_outputs_d[117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((117 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (113 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)]),
				.downstream_addr_o(shadow_outputs_d[113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((113 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (81 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)]),
				.downstream_wdata_o(shadow_outputs_d[81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((81 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (49 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)]),
				.downstream_wdata_intg_o(shadow_data_wdata_intg),
				.downstream_rdata_i(shadow_data_rdata),
				.downstream_rdata_intg_i(shadow_data_rdata_intg),
				.downstream_err_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 75 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))]),
				.downstream_tag_o(shadow_data_wtag),
				.downstream_tag_i(shadow_data_rtag),
				.revbm_req_o(shadow_outputs_d[49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))]),
				.revbm_gnt_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 74 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (74 + (RegFileDataWidth + (RegFileDataWidth + 98))))]),
				.revbm_rvalid_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 73 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (73 + (RegFileDataWidth + (RegFileDataWidth + 98))))]),
				.revbm_addr_o(shadow_outputs_d[48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((48 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (16 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)]),
				.revbm_rdata_i(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 72 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (72 + (RegFileDataWidth + (RegFileDataWidth + 98)))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 72 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (72 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + ((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (40 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((40 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (72 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)) - 1)-:((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (40 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((40 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (72 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)]),
				.revbm_rdata_intg_i(shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 40 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (40 + (RegFileDataWidth + (RegFileDataWidth + 98)))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 40 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (40 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + ((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (33 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (33 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((33 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)) - 1)-:((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (33 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (33 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((33 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)]),
				.revbm_err_i(shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 33 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (33 + (RegFileDataWidth + (RegFileDataWidth + 98))))]),
				.revbm_data_intg_error_o(shadow_trvk_revbm_data_intg_error),
				.revbm_device_error_o(shadow_trvk_revbm_device_error)
			);
		end
		else begin : gen_no_shadow_trvk
			wire unused_shadow_trvk;
			assign shadow_outputs_d[119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))] = shadow_trvk_req;
			assign shadow_trvk_gnt = shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 2 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (2 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))];
			assign shadow_trvk_rvalid = shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 1 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (1 + (MemDataWidth + (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))))];
			assign shadow_outputs_d[118 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))] = shadow_trvk_we;
			assign shadow_outputs_d[117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((117 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (113 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = shadow_trvk_be;
			assign shadow_outputs_d[113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((113 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (81 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = shadow_trvk_addr;
			assign shadow_outputs_d[81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((81 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (49 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = shadow_trvk_wdata;
			assign shadow_data_wdata_intg = shadow_trvk_wdata_intg;
			assign shadow_trvk_rdata = shadow_data_rdata;
			assign shadow_trvk_rdata_intg = shadow_data_rdata_intg;
			assign shadow_trvk_err = shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 75 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))];
			assign shadow_trvk_rtag = 1'b0;
			assign shadow_data_tag = ibex_pkg_IbexMuBiOff;
			assign shadow_outputs_d[49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))] = 1'b0;
			assign shadow_outputs_d[48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((48 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (16 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)] = 1'sb0;
			assign shadow_trvk_revbm_data_intg_error = 1'b0;
			assign shadow_trvk_revbm_device_error = 1'b0;
			assign unused_shadow_trvk = ^{shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 32 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (32 + (RegFileDataWidth + (RegFileDataWidth + 98)))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 32 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (32 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + ((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (RegFileDataWidth + (RegFileDataWidth + 99)) ? ((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (RegFileDataWidth + (RegFileDataWidth + 99))) + 1 : ((RegFileDataWidth + (RegFileDataWidth + 99)) - (32 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)) - 1)-:((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (RegFileDataWidth + (RegFileDataWidth + 99)) ? ((32 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (RegFileDataWidth + (RegFileDataWidth + 99))) + 1 : ((RegFileDataWidth + (RegFileDataWidth + 99)) - (32 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)], shadow_trvk_wtag, shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))))) + ((79 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (75 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (75 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((75 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + 1)) - 1)-:((79 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (75 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98)))) - (75 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((75 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (ibex_pkg_IbexMuBiWidth + (75 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + 1)], shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 74 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (74 + (RegFileDataWidth + (RegFileDataWidth + 98))))], shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 73 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (73 + (RegFileDataWidth + (RegFileDataWidth + 98))))], shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 72 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (72 + (RegFileDataWidth + (RegFileDataWidth + 98)))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 72 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (72 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + ((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (40 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((40 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (72 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)) - 1)-:((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (40 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((72 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((40 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (72 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)], shadow_inputs_q[((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 40 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (40 + (RegFileDataWidth + (RegFileDataWidth + 98)))) : ((0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 40 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (40 + (RegFileDataWidth + (RegFileDataWidth + 98))))) + ((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (33 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (33 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((33 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)) - 1)-:((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) >= (33 + (RegFileDataWidth + (RegFileDataWidth + 99))) ? ((40 + (RegFileDataWidth + (RegFileDataWidth + 98))) - (33 + (RegFileDataWidth + (RegFileDataWidth + 99)))) + 1 : ((33 + (RegFileDataWidth + (RegFileDataWidth + 99))) - (40 + (RegFileDataWidth + (RegFileDataWidth + 98)))) + 1)], shadow_inputs_q[0 + ((((((((2 + MemDataWidth) + 3) + MemDataWidth) + 79) + RegFileDataWidth) + RegFileDataWidth) + 98) >= 0 ? 33 + (RegFileDataWidth + (RegFileDataWidth + 98)) : (((((((((((2 + MemDataWidth) + 3) + MemDataWidth) + ibex_pkg_IbexMuBiWidth) + 75) + RegFileDataWidth) + RegFileDataWidth) + 20) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + 70) - (33 + (RegFileDataWidth + (RegFileDataWidth + 98))))]};
		end
	endgenerate
	always @(posedge clk_i) shadow_outputs_q <= shadow_outputs_d;
	localparam [38:0] prim_secded_pkg_SecdedInv3932ZeroWord = 39'h2a00000000;
	localparam [6:0] prim_secded_pkg_SecdedInv6457ZeroEcc = 7'h2a;
	generate
		if (RegFile == 32'sd0) begin : gen_shadow_regfile_ff
			ibex_register_file_ff #(
				.BaseIsa(BaseIsa),
				.RV32E(RV32E),
				.DataWidth(RegFileDataEccWidth - RegFileDataWidth),
				.DummyInstructions(DummyInstructions),
				.WordZeroVal(prim_secded_pkg_SecdedInv3932ZeroWord[RegFileDataEccWidth - 1:RegFileDataWidth]),
				.CapWidth(7),
				.CapWordZeroVal(prim_secded_pkg_SecdedInv6457ZeroEcc)
			) register_file_shadow_i(
				.clk_i(clk_i),
				.rst_ni(rst_shadow_n),
				.test_en_i(test_en_i),
				.dummy_instr_id_i(shadow_dummy_instr_id),
				.dummy_instr_wb_i(shadow_dummy_instr_wb),
				.cheriot_enable_i(cheriot_enable_shadow_rf),
				.raddr_a_i(shadow_rf_raddr_a),
				.rdata_a_o(shadow_rf_rdata_a_intg),
				.rcap_a_o(shadow_rf_rcap_a_ecc),
				.raddr_b_i(shadow_rf_raddr_b),
				.rdata_b_o(shadow_rf_rdata_b_intg),
				.rcap_b_o(shadow_rf_rcap_b_ecc),
				.waddr_a_i(shadow_rf_waddr_wb),
				.wdata_a_i(shadow_rf_wdata_wb_ecc[RegFileDataEccWidth - 1:RegFileDataWidth]),
				.wcap_a_i(shadow_rf_wcap_ecc_wb[RegFileCapEccWidth - 1:ibex_cheriot_pkg_REGCAP_W]),
				.we_a_i(shadow_rf_we_wb)
			);
		end
		else if (RegFile == 32'sd1) begin : gen_regfile_fpga
			ibex_register_file_fpga #(
				.BaseIsa(BaseIsa),
				.RV32E(RV32E),
				.DataWidth(RegFileDataEccWidth - RegFileDataWidth),
				.DummyInstructions(DummyInstructions),
				.WordZeroVal(prim_secded_pkg_SecdedInv3932ZeroWord[RegFileDataEccWidth - 1:RegFileDataWidth]),
				.CapWidth(7),
				.CapWordZeroVal(prim_secded_pkg_SecdedInv6457ZeroEcc)
			) register_file_shadow_i(
				.clk_i(clk_i),
				.rst_ni(rst_shadow_n),
				.test_en_i(test_en_i),
				.dummy_instr_id_i(shadow_dummy_instr_id),
				.dummy_instr_wb_i(shadow_dummy_instr_wb),
				.cheriot_enable_i(cheriot_enable_shadow_rf),
				.raddr_a_i(shadow_rf_raddr_a),
				.rdata_a_o(shadow_rf_rdata_a_intg),
				.rcap_a_o(shadow_rf_rcap_a_ecc),
				.raddr_b_i(shadow_rf_raddr_b),
				.rdata_b_o(shadow_rf_rdata_b_intg),
				.rcap_b_o(shadow_rf_rcap_b_ecc),
				.waddr_a_i(shadow_rf_waddr_wb),
				.wdata_a_i(shadow_rf_wdata_wb_ecc[RegFileDataEccWidth - 1:RegFileDataWidth]),
				.wcap_a_i(shadow_rf_wcap_ecc_wb[RegFileCapEccWidth - 1:ibex_cheriot_pkg_REGCAP_W]),
				.we_a_i(shadow_rf_we_wb)
			);
		end
		else if (RegFile == 32'sd2) begin : gen_regfile_latch
			ibex_register_file_latch #(
				.BaseIsa(BaseIsa),
				.RV32E(RV32E),
				.DataWidth(RegFileDataEccWidth - RegFileDataWidth),
				.DummyInstructions(DummyInstructions),
				.WordZeroVal(prim_secded_pkg_SecdedInv3932ZeroWord[RegFileDataEccWidth - 1:RegFileDataWidth]),
				.CapWidth(7),
				.CapWordZeroVal(prim_secded_pkg_SecdedInv6457ZeroEcc)
			) register_file_shadow_i(
				.clk_i(clk_i),
				.rst_ni(rst_shadow_n),
				.test_en_i(test_en_i),
				.dummy_instr_id_i(shadow_dummy_instr_id),
				.dummy_instr_wb_i(shadow_dummy_instr_wb),
				.cheriot_enable_i(cheriot_enable_shadow_rf),
				.raddr_a_i(shadow_rf_raddr_a),
				.rdata_a_o(shadow_rf_rdata_a_intg),
				.rcap_a_o(shadow_rf_rcap_a_ecc),
				.raddr_b_i(shadow_rf_raddr_b),
				.rdata_b_o(shadow_rf_rdata_b_intg),
				.rcap_b_o(shadow_rf_rcap_b_ecc),
				.waddr_a_i(shadow_rf_waddr_wb),
				.wdata_a_i(shadow_rf_wdata_wb_ecc[RegFileDataEccWidth - 1:RegFileDataWidth]),
				.wcap_a_i(shadow_rf_wcap_ecc_wb[RegFileCapEccWidth - 1:ibex_cheriot_pkg_REGCAP_W]),
				.we_a_i(shadow_rf_we_wb)
			);
		end
	endgenerate
	wire outputs_mismatch;
	wire data_tag_mismatch;
	generate
		if (BaseIsa == 32'sd1) begin : gen_data_tag_cmp
			wire [(OutputsOffset >= 0 ? ((OutputsOffset + 1) * ibex_pkg_IbexMuBiWidth) - 1 : ((1 - OutputsOffset) * ibex_pkg_IbexMuBiWidth) + ((OutputsOffset * ibex_pkg_IbexMuBiWidth) - 1)):(OutputsOffset >= 0 ? 0 : OutputsOffset * ibex_pkg_IbexMuBiWidth)] core_data_tag_q;
			wire [3:0] shadow_data_tag_q;
			wire [3:0] core_data_tag_cmp;
			wire [3:0] shadow_data_tag_cmp;
			assign core_data_tag_q[(OutputsOffset >= 0 ? OutputsOffset : OutputsOffset - OutputsOffset) * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth] = data_tag_i;
			genvar _gv_i_40;
			for (_gv_i_40 = 0; _gv_i_40 < OutputsOffset; _gv_i_40 = _gv_i_40 + 1) begin : gen_core_data_tag_stages
				localparam i = _gv_i_40;
				prim_flop #(
					.Width(ibex_pkg_IbexMuBiWidth),
					.ResetValue(ibex_pkg_IbexMuBiOff)
				) u_prim_core_data_tag_flop(
					.clk_i(clk_i),
					.rst_ni(rst_ni),
					.d_i(core_data_tag_q[(OutputsOffset >= 0 ? i + 1 : OutputsOffset - (i + 1)) * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth]),
					.q_o(core_data_tag_q[(OutputsOffset >= 0 ? i : OutputsOffset - i) * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth])
				);
			end
			prim_flop #(
				.Width(ibex_pkg_IbexMuBiWidth),
				.ResetValue(ibex_pkg_IbexMuBiOff)
			) u_prim_shadow_data_tag_flop(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.d_i(shadow_data_tag),
				.q_o(shadow_data_tag_q)
			);
			prim_mubi4_sync #(
				.NumCopies(1),
				.AsyncOn(1'b0)
			) u_core_data_tag_cmp_sync(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.mubi_i(sv2v_cast_EECFA(core_data_tag_q[(OutputsOffset >= 0 ? 0 : OutputsOffset) * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth])),
				.mubi_o(core_data_tag_cmp)
			);
			prim_mubi4_sync #(
				.NumCopies(1),
				.AsyncOn(1'b0)
			) u_shadow_data_tag_cmp_sync(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.mubi_i(sv2v_cast_EECFA(shadow_data_tag_q)),
				.mubi_o(shadow_data_tag_cmp)
			);
			assign data_tag_mismatch = core_data_tag_cmp[0+:prim_mubi_pkg_MuBi4Width] != shadow_data_tag_cmp[0+:prim_mubi_pkg_MuBi4Width];
		end
		else begin : gen_no_data_tag_cmp
			wire unused_data_tag;
			assign unused_data_tag = ^{data_tag_i, shadow_data_tag};
			assign data_tag_mismatch = 1'b0;
		end
	endgenerate
	assign outputs_mismatch = (enable_cmp_q != ibex_pkg_IbexMuBiOff) & ((shadow_outputs_q != core_outputs_q[(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? 0 : (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34) + 0+:(((((((((152 + RegFileDataWidth) + 3) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + 3) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 201) >= 0 ? (((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 35 : 1 - ((((((((((((152 + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 163) + ibex_pkg_IbexMuBiWidth) + 34))]) | data_tag_mismatch);
	assign alert_major_internal_o = (outputs_mismatch | shadow_alert_major_internal) | rst_shadow_cnt_err;
	assign alert_major_bus_o = (shadow_alert_major_bus | shadow_trvk_revbm_data_intg_error) | shadow_trvk_revbm_device_error;
	assign alert_minor_o = shadow_alert_minor;
	assign lockstep_cmp_en_o = enable_cmp_q;
	assign data_req_shadow_o = shadow_outputs_d[119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))];
	assign data_we_shadow_o = shadow_outputs_d[118 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))];
	assign data_be_shadow_o = shadow_outputs_d[117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((117 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (113 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (117 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)];
	assign data_addr_shadow_o = shadow_outputs_d[113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((113 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (81 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (113 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)];
	assign data_wdata_shadow_o = shadow_outputs_d[81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((81 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (49 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (81 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)];
	assign data_wdata_intg_shadow_o = shadow_data_wdata_intg;
	assign instr_req_shadow_o = shadow_outputs_d[152 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))];
	assign instr_addr_shadow_o = shadow_outputs_d[151 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((151 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (119 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((151 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((119 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (151 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)];
	assign trvk_revbm_req_shadow_o = shadow_outputs_d[49 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))];
	assign trvk_revbm_addr_shadow_o = shadow_outputs_d[48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))-:((48 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))) >= (16 + (RegFileDataWidth + (3 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (3 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))) ? ((48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201)))))))))) - (16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202))))))))))) + 1 : ((16 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 202)))))))))) - (48 + (RegFileDataWidth + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (TagSizeECC + (ibex_pkg_IC_NUM_WAYS + (1 + (ibex_pkg_IC_INDEX_W + (LineSizeECC + 201))))))))))) + 1)];
endmodule
module ibex_top (
	clk_i,
	rst_ni,
	test_en_i,
	ram_cfg_icache_tag_i,
	ram_cfg_icache_tag_o,
	ram_cfg_icache_data_i,
	ram_cfg_icache_data_o,
	cheriot_enable_i,
	cheriot_enable_shadow_i,
	cheriot_enable_cmp_i,
	hart_id_i,
	boot_addr_i,
	trvk_heap_base_addr_i,
	instr_req_o,
	instr_gnt_i,
	instr_rvalid_i,
	instr_addr_o,
	instr_rdata_i,
	instr_rdata_intg_i,
	instr_err_i,
	data_req_o,
	data_gnt_i,
	data_rvalid_i,
	data_we_o,
	data_be_o,
	data_addr_o,
	data_wdata_o,
	data_wdata_intg_o,
	data_tag_o,
	data_rdata_i,
	data_rdata_intg_i,
	data_tag_i,
	data_err_i,
	trvk_revbm_req_o,
	trvk_revbm_gnt_i,
	trvk_revbm_rvalid_i,
	trvk_revbm_addr_o,
	trvk_revbm_rdata_i,
	trvk_revbm_rdata_intg_i,
	trvk_revbm_err_i,
	irq_software_i,
	irq_timer_i,
	irq_external_i,
	irq_fast_i,
	irq_nm_i,
	scramble_key_valid_i,
	scramble_key_i,
	scramble_nonce_i,
	scramble_req_o,
	debug_req_i,
	crash_dump_o,
	double_fault_seen_o,
	fetch_enable_i,
	mcounteren_writable_i,
	alert_minor_o,
	alert_major_internal_o,
	alert_major_bus_o,
	core_sleep_o,
	scan_rst_ni,
	lockstep_cmp_en_o,
	data_req_shadow_o,
	data_we_shadow_o,
	data_be_shadow_o,
	data_addr_shadow_o,
	data_wdata_shadow_o,
	data_wdata_intg_shadow_o,
	instr_req_shadow_o,
	instr_addr_shadow_o,
	trvk_revbm_req_shadow_o,
	trvk_revbm_addr_shadow_o
);
	parameter integer BaseIsa = 32'sd0;
	parameter [0:0] PMPEnable = 1'b0;
	parameter [31:0] PMPGranularity = 0;
	parameter [31:0] PMPNumRegions = 4;
	parameter [31:0] MHPMCounterNum = 0;
	parameter [31:0] MHPMCounterWidth = 40;
	localparam [31:0] ibex_pkg_PMP_MAX_REGIONS = 16;
	localparam [95:0] ibex_pkg_PmpCfgRst = 96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	parameter [95:0] PMPRstCfg = ibex_pkg_PmpCfgRst;
	localparam [31:0] ibex_pkg_PMP_ADDR_MSB = 33;
	localparam [543:0] ibex_pkg_PmpAddrRst = 544'h0;
	parameter [543:0] PMPRstAddr = ibex_pkg_PmpAddrRst;
	localparam [2:0] ibex_pkg_PmpMseccfgRst = 3'b000;
	parameter [2:0] PMPRstMsecCfg = ibex_pkg_PmpMseccfgRst;
	parameter [31:0] CheriotRevBitmapAddrWidth = 32'd11;
	parameter [31:0] CheriotRevBitmapBaseAddr = 32'h00000000;
	parameter [0:0] RV32E = 1'b0;
	parameter integer RV32M = 32'sd2;
	parameter integer RV32B = 32'sd0;
	parameter integer RV32ZC = 32'sd3;
	parameter integer RegFile = 32'sd0;
	parameter [0:0] BranchTargetALU = 1'b0;
	parameter [0:0] WritebackStage = 1'b0;
	parameter [0:0] ICache = 1'b0;
	parameter [0:0] ICacheECC = 1'b0;
	parameter [0:0] BranchPredictor = 1'b0;
	parameter [0:0] DbgTriggerEn = 1'b0;
	parameter [31:0] DbgHwBreakNum = 1;
	parameter [0:0] SecureIbex = 1'b0;
	parameter [31:0] LockstepOffset = 1;
	parameter [0:0] MemECC = SecureIbex;
	parameter [31:0] MemDataWidth = (MemECC ? 39 : 32);
	parameter [0:0] ICacheScramble = 1'b0;
	parameter [31:0] ICacheScrNumPrinceRoundsHalf = 2;
	parameter [0:0] ICacheTweakInfection = SecureIbex;
	localparam signed [31:0] ibex_pkg_LfsrWidth = 32;
	localparam [31:0] ibex_pkg_RndCnstLfsrSeedDefault = 32'hac533bf4;
	parameter [31:0] RndCnstLfsrSeed = ibex_pkg_RndCnstLfsrSeedDefault;
	localparam [159:0] ibex_pkg_RndCnstLfsrPermDefault = 160'h1e35ecba467fd1b12e958152c04fa43878a8daed;
	parameter [159:0] RndCnstLfsrPerm = ibex_pkg_RndCnstLfsrPermDefault;
	parameter [31:0] DmBaseAddr = 32'h1a110000;
	parameter [31:0] DmAddrMask = 32'h00000fff;
	parameter [31:0] DmHaltAddr = 32'h1a110800;
	parameter [31:0] DmExceptionAddr = 32'h1a110808;
	localparam [31:0] ibex_pkg_SCRAMBLE_KEY_W = 128;
	localparam [127:0] ibex_pkg_RndCnstIbexKeyDefault = 128'h14e8cecae3040d5e12286bb3cc113298;
	parameter [127:0] RndCnstIbexKey = ibex_pkg_RndCnstIbexKeyDefault;
	localparam [31:0] ibex_pkg_SCRAMBLE_NONCE_W = 64;
	localparam [63:0] ibex_pkg_RndCnstIbexNonceDefault = 64'hf79780bc735f3843;
	parameter [63:0] RndCnstIbexNonce = ibex_pkg_RndCnstIbexNonceDefault;
	parameter [31:0] CsrMvendorId = 32'b00000000000000000000000000000000;
	parameter [31:0] CsrMimpId = 32'b00000000000000000000000000000000;
	input wire clk_i;
	input wire rst_ni;
	input wire test_en_i;
	localparam [31:0] ibex_pkg_IC_NUM_WAYS = 2;
	localparam [31:0] prim_ram_1p_pkg_Ram1pReqWidth = 32'd13;
	input wire [(ibex_pkg_IC_NUM_WAYS * prim_ram_1p_pkg_Ram1pReqWidth) - 1:0] ram_cfg_icache_tag_i;
	localparam [31:0] prim_ram_1p_pkg_Ram1pRspWidth = 32'd1;
	output wire [(ibex_pkg_IC_NUM_WAYS * prim_ram_1p_pkg_Ram1pRspWidth) - 1:0] ram_cfg_icache_tag_o;
	input wire [(ibex_pkg_IC_NUM_WAYS * prim_ram_1p_pkg_Ram1pReqWidth) - 1:0] ram_cfg_icache_data_i;
	output wire [(ibex_pkg_IC_NUM_WAYS * prim_ram_1p_pkg_Ram1pRspWidth) - 1:0] ram_cfg_icache_data_o;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	input wire [3:0] cheriot_enable_i;
	input wire [3:0] cheriot_enable_shadow_i;
	input wire [3:0] cheriot_enable_cmp_i;
	input wire [31:0] hart_id_i;
	input wire [31:0] boot_addr_i;
	input wire [31:0] trvk_heap_base_addr_i;
	output wire instr_req_o;
	input wire instr_gnt_i;
	input wire instr_rvalid_i;
	output wire [31:0] instr_addr_o;
	input wire [31:0] instr_rdata_i;
	input wire [6:0] instr_rdata_intg_i;
	input wire instr_err_i;
	output wire data_req_o;
	input wire data_gnt_i;
	input wire data_rvalid_i;
	output wire data_we_o;
	output wire [3:0] data_be_o;
	output wire [31:0] data_addr_o;
	output wire [31:0] data_wdata_o;
	output wire [6:0] data_wdata_intg_o;
	output wire [3:0] data_tag_o;
	input wire [31:0] data_rdata_i;
	input wire [6:0] data_rdata_intg_i;
	input wire [3:0] data_tag_i;
	input wire data_err_i;
	output wire trvk_revbm_req_o;
	input wire trvk_revbm_gnt_i;
	input wire trvk_revbm_rvalid_i;
	output wire [31:0] trvk_revbm_addr_o;
	input wire [31:0] trvk_revbm_rdata_i;
	input wire [6:0] trvk_revbm_rdata_intg_i;
	input wire trvk_revbm_err_i;
	input wire irq_software_i;
	input wire irq_timer_i;
	input wire irq_external_i;
	input wire [14:0] irq_fast_i;
	input wire irq_nm_i;
	input wire scramble_key_valid_i;
	input wire [127:0] scramble_key_i;
	input wire [63:0] scramble_nonce_i;
	output wire scramble_req_o;
	input wire debug_req_i;
	output wire [159:0] crash_dump_o;
	output wire double_fault_seen_o;
	input wire [3:0] fetch_enable_i;
	input wire [3:0] mcounteren_writable_i;
	output wire alert_minor_o;
	output wire alert_major_internal_o;
	output wire alert_major_bus_o;
	output wire core_sleep_o;
	input wire scan_rst_ni;
	output wire [3:0] lockstep_cmp_en_o;
	output wire data_req_shadow_o;
	output wire data_we_shadow_o;
	output wire [3:0] data_be_shadow_o;
	output wire [31:0] data_addr_shadow_o;
	output wire [31:0] data_wdata_shadow_o;
	output wire [6:0] data_wdata_intg_shadow_o;
	output wire instr_req_shadow_o;
	output wire [31:0] instr_addr_shadow_o;
	output wire trvk_revbm_req_shadow_o;
	output wire [31:0] trvk_revbm_addr_shadow_o;
	localparam [0:0] Lockstep = SecureIbex;
	localparam [0:0] ResetAll = Lockstep;
	localparam [0:0] DummyInstructions = SecureIbex;
	localparam [0:0] RegFileECC = 1'b0;
	localparam [0:0] RegFileLockstepECC = Lockstep;
	localparam [31:0] RegFileDataWidth = 32;
	localparam [31:0] RegFileDataEccWidth = 39;
	localparam [31:0] ibex_cheriot_pkg_REGCAP_W = 35;
	localparam [31:0] RegFileCapEccWidth = 42;
	localparam [31:0] ibex_pkg_BUS_SIZE = 32;
	localparam [31:0] ibex_pkg_IC_DATA_ECC_SIZE = 7;
	localparam [31:0] BusSizeECC = (ICacheECC ? ibex_pkg_BUS_SIZE + ibex_pkg_IC_DATA_ECC_SIZE : ibex_pkg_BUS_SIZE);
	localparam [31:0] ibex_pkg_BUS_BYTES = 4;
	localparam [31:0] ibex_pkg_IC_LINE_SIZE = 64;
	localparam [31:0] ibex_pkg_IC_LINE_BYTES = 8;
	localparam [31:0] ibex_pkg_IC_LINE_BEATS = ibex_pkg_IC_LINE_BYTES / ibex_pkg_BUS_BYTES;
	localparam [31:0] LineSizeECC = BusSizeECC * ibex_pkg_IC_LINE_BEATS;
	localparam [31:0] ibex_pkg_IC_TAG_ECC_SIZE = 6;
	localparam [31:0] ibex_pkg_ADDR_W = 32;
	localparam [31:0] ibex_pkg_IC_SIZE_BYTES = 4096;
	localparam [31:0] ibex_pkg_IC_NUM_LINES = (ibex_pkg_IC_SIZE_BYTES / ibex_pkg_IC_NUM_WAYS) / ibex_pkg_IC_LINE_BYTES;
	localparam [31:0] ibex_pkg_IC_INDEX_W = $clog2(ibex_pkg_IC_NUM_LINES);
	localparam [31:0] ibex_pkg_IC_LINE_W = 3;
	localparam [31:0] ibex_pkg_IC_TAG_SIZE = ((ibex_pkg_ADDR_W - ibex_pkg_IC_INDEX_W) - ibex_pkg_IC_LINE_W) + 1;
	localparam [31:0] TagSizeECC = (ICacheECC ? ibex_pkg_IC_TAG_SIZE + ibex_pkg_IC_TAG_ECC_SIZE : ibex_pkg_IC_TAG_SIZE);
	localparam [31:0] NumAddrScrRounds = (ICacheScramble ? 2 : 0);
	localparam [31:0] MaxOutstandingDSideAccesses = 2;
	wire clk;
	wire [3:0] core_busy_d;
	reg [3:0] core_busy_q;
	wire clock_en;
	wire clock_gate_err;
	wire [3:0] core_busy_buf;
	wire debug_req_buf;
	wire irq_pending_buf;
	wire irq_nm_buf;
	wire irq_pending;
	wire dummy_instr_id;
	wire dummy_instr_wb;
	wire [4:0] rf_raddr_a;
	wire [4:0] rf_raddr_b;
	wire [4:0] rf_waddr_wb;
	wire rf_we_wb;
	wire [31:0] rf_wdata_wb;
	wire [31:0] rf_rdata_a;
	wire [31:0] rf_rdata_b;
	wire [34:0] rf_rcap_a;
	wire [34:0] rf_rcap_b;
	wire [34:0] rf_wcap;
	wire [MemDataWidth - 1:0] data_wdata_core;
	wire [MemDataWidth - 1:0] data_rdata_core;
	wire [MemDataWidth - 1:0] instr_rdata_core;
	wire trvk_req;
	wire trvk_gnt;
	wire trvk_rvalid;
	wire trvk_we;
	wire [3:0] trvk_be;
	wire [31:0] trvk_addr;
	wire [31:0] trvk_wdata;
	wire [6:0] trvk_wdata_intg;
	wire trvk_wtag;
	wire [31:0] trvk_rdata;
	wire [6:0] trvk_rdata_intg;
	wire trvk_rtag;
	wire trvk_err;
	wire trvk_revbm_data_intg_error;
	wire trvk_revbm_device_error;
	wire [1:0] ic_tag_req;
	wire ic_tag_write;
	wire [ibex_pkg_IC_INDEX_W - 1:0] ic_tag_addr;
	wire [TagSizeECC - 1:0] ic_tag_wdata;
	wire [(ibex_pkg_IC_NUM_WAYS * TagSizeECC) - 1:0] ic_tag_rdata;
	wire [1:0] ic_data_req;
	wire ic_data_write;
	wire [ibex_pkg_IC_INDEX_W - 1:0] ic_data_addr;
	wire [LineSizeECC - 1:0] ic_data_wdata;
	wire [(ibex_pkg_IC_NUM_WAYS * LineSizeECC) - 1:0] ic_data_rdata;
	wire ic_scr_key_req;
	wire core_alert_major_internal;
	wire core_alert_major_bus;
	wire core_alert_minor;
	wire lockstep_alert_major_internal;
	wire lockstep_alert_major_bus;
	wire lockstep_alert_minor;
	reg [127:0] scramble_key_q;
	reg [63:0] scramble_nonce_q;
	wire scramble_key_valid_d;
	reg scramble_key_valid_q;
	wire scramble_req_d;
	reg scramble_req_q;
	wire [3:0] fetch_enable_buf;
	wire [3:0] mcounteren_writable_buf;
	localparam [3:0] ibex_pkg_IbexMuBiOff = 4'b1010;
	generate
		if (SecureIbex) begin : g_clock_en_secure
			wire [4:1] sv2v_tmp_u_prim_core_busy_flop_q_o;
			always @(*) core_busy_q = sv2v_tmp_u_prim_core_busy_flop_q_o;
			prim_flop #(
				.Width(ibex_pkg_IbexMuBiWidth),
				.ResetValue(ibex_pkg_IbexMuBiOff)
			) u_prim_core_busy_flop(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.d_i(core_busy_d),
				.q_o(sv2v_tmp_u_prim_core_busy_flop_q_o)
			);
			assign clock_en = (((core_busy_q != ibex_pkg_IbexMuBiOff) | debug_req_i) | irq_pending) | irq_nm_i;
			wire [3:0] core_busy_chk_q;
			wire clock_en_chk;
			prim_flop #(
				.Width(ibex_pkg_IbexMuBiWidth),
				.ResetValue(ibex_pkg_IbexMuBiOff)
			) u_prim_core_busy_chk_flop(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.d_i(core_busy_buf),
				.q_o(core_busy_chk_q)
			);
			assign clock_en_chk = (((core_busy_chk_q != ibex_pkg_IbexMuBiOff) | debug_req_buf) | irq_pending_buf) | irq_nm_buf;
			reg clk_toggle_q;
			always @(posedge clk or negedge rst_ni)
				if (!rst_ni)
					clk_toggle_q <= 1'b0;
				else
					clk_toggle_q <= ~clk_toggle_q;
			reg clk_toggle_prev_q;
			reg clock_en_chk_q;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					clk_toggle_prev_q <= 1'b0;
					clock_en_chk_q <= 1'b0;
				end
				else begin
					clk_toggle_prev_q <= clk_toggle_q;
					clock_en_chk_q <= clock_en_chk;
				end
			assign clock_gate_err = clock_en_chk_q & (clk_toggle_q == clk_toggle_prev_q);
		end
		else begin : g_clock_en_non_secure
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					core_busy_q <= ibex_pkg_IbexMuBiOff;
				else
					core_busy_q <= core_busy_d;
			assign clock_en = ((core_busy_q[0] | debug_req_i) | irq_pending) | irq_nm_i;
			assign clock_gate_err = 1'b0;
			wire unused_core_busy;
			assign unused_core_busy = ^{core_busy_q[3:1], core_busy_buf, debug_req_buf, irq_pending_buf, irq_nm_buf};
		end
	endgenerate
	assign core_sleep_o = ~clock_en;
	prim_clock_gating core_clock_gate_i(
		.clk_i(clk_i),
		.en_i(clock_en),
		.test_en_i(test_en_i),
		.clk_o(clk)
	);
	prim_buf #(.Width(ibex_pkg_IbexMuBiWidth)) u_fetch_enable_buf(
		.in_i(fetch_enable_i),
		.out_o(fetch_enable_buf)
	);
	prim_buf #(.Width(ibex_pkg_IbexMuBiWidth)) u_mcounteren_writable_buf(
		.in_i(mcounteren_writable_i),
		.out_o(mcounteren_writable_buf)
	);
	wire [3:0] cheriot_enable_core;
	wire [3:0] cheriot_enable_rf;
	assign data_rdata_core[31:0] = trvk_rdata;
	assign instr_rdata_core[31:0] = instr_rdata_i;
	generate
		if (MemECC) begin : gen_mem_rdata_ecc
			assign data_rdata_core[MemDataWidth - 1:32] = trvk_rdata_intg;
			assign instr_rdata_core[MemDataWidth - 1:32] = instr_rdata_intg_i;
		end
		else begin : gen_non_mem_rdata_ecc
			wire unused_intg;
			assign unused_intg = ^{instr_rdata_intg_i, trvk_rdata_intg};
		end
	endgenerate
	ibex_core #(
		.PMPEnable(PMPEnable),
		.PMPGranularity(PMPGranularity),
		.PMPNumRegions(PMPNumRegions),
		.PMPRstCfg(PMPRstCfg),
		.PMPRstAddr(PMPRstAddr),
		.PMPRstMsecCfg(PMPRstMsecCfg),
		.MHPMCounterNum(MHPMCounterNum),
		.MHPMCounterWidth(MHPMCounterWidth),
		.RV32E(RV32E),
		.RV32M(RV32M),
		.RV32B(RV32B),
		.RV32ZC(RV32ZC),
		.BranchTargetALU(BranchTargetALU),
		.ICache(ICache),
		.ICacheECC(ICacheECC),
		.ICacheTweakInfection(ICacheTweakInfection),
		.BusSizeECC(BusSizeECC),
		.TagSizeECC(TagSizeECC),
		.LineSizeECC(LineSizeECC),
		.BranchPredictor(BranchPredictor),
		.DbgTriggerEn(DbgTriggerEn),
		.DbgHwBreakNum(DbgHwBreakNum),
		.WritebackStage(WritebackStage),
		.ResetAll(ResetAll),
		.RndCnstLfsrSeed(RndCnstLfsrSeed),
		.RndCnstLfsrPerm(RndCnstLfsrPerm),
		.SecureIbex(SecureIbex),
		.DummyInstructions(DummyInstructions),
		.RegFileECC(RegFileECC),
		.RegFileDataWidth(RegFileDataWidth),
		.RegFileCapEccWidth(ibex_cheriot_pkg_REGCAP_W),
		.MemECC(MemECC),
		.MemDataWidth(MemDataWidth),
		.DmBaseAddr(DmBaseAddr),
		.DmAddrMask(DmAddrMask),
		.DmHaltAddr(DmHaltAddr),
		.DmExceptionAddr(DmExceptionAddr),
		.CsrMvendorId(CsrMvendorId),
		.CsrMimpId(CsrMimpId),
		.BaseIsa(BaseIsa)
	) u_ibex_core(
		.clk_i(clk),
		.rst_ni(rst_ni),
		.hart_id_i(hart_id_i),
		.boot_addr_i(boot_addr_i),
		.cheriot_enable_i(cheriot_enable_core),
		.instr_req_o(instr_req_o),
		.instr_gnt_i(instr_gnt_i),
		.instr_rvalid_i(instr_rvalid_i),
		.instr_addr_o(instr_addr_o),
		.instr_rdata_i(instr_rdata_core),
		.instr_err_i(instr_err_i),
		.data_req_o(trvk_req),
		.data_gnt_i(trvk_gnt),
		.data_rvalid_i(trvk_rvalid),
		.data_we_o(trvk_we),
		.data_be_o(trvk_be),
		.data_addr_o(trvk_addr),
		.data_wdata_o(data_wdata_core),
		.data_tag_o(trvk_wtag),
		.data_rdata_i(data_rdata_core),
		.data_tag_i(trvk_rtag),
		.data_err_i(trvk_err),
		.dummy_instr_id_o(dummy_instr_id),
		.dummy_instr_wb_o(dummy_instr_wb),
		.rf_raddr_a_o(rf_raddr_a),
		.rf_raddr_b_o(rf_raddr_b),
		.rf_waddr_wb_o(rf_waddr_wb),
		.rf_we_wb_o(rf_we_wb),
		.rf_wdata_wb_ecc_o(rf_wdata_wb),
		.rf_rdata_a_ecc_i(rf_rdata_a),
		.rf_rdata_b_ecc_i(rf_rdata_b),
		.rf_wcap_ecc_wb_o(rf_wcap),
		.rf_rcap_a_ecc_i(rf_rcap_a),
		.rf_rcap_b_ecc_i(rf_rcap_b),
		.ic_tag_req_o(ic_tag_req),
		.ic_tag_write_o(ic_tag_write),
		.ic_tag_addr_o(ic_tag_addr),
		.ic_tag_wdata_o(ic_tag_wdata),
		.ic_tag_rdata_i(ic_tag_rdata),
		.ic_data_req_o(ic_data_req),
		.ic_data_write_o(ic_data_write),
		.ic_data_addr_o(ic_data_addr),
		.ic_data_wdata_o(ic_data_wdata),
		.ic_data_rdata_i(ic_data_rdata),
		.ic_scr_key_valid_i(scramble_key_valid_q),
		.ic_scr_key_req_o(ic_scr_key_req),
		.irq_software_i(irq_software_i),
		.irq_timer_i(irq_timer_i),
		.irq_external_i(irq_external_i),
		.irq_fast_i(irq_fast_i),
		.irq_nm_i(irq_nm_i),
		.irq_pending_o(irq_pending),
		.debug_req_i(debug_req_i),
		.crash_dump_o(crash_dump_o),
		.double_fault_seen_o(double_fault_seen_o),
		.fetch_enable_i(fetch_enable_buf),
		.mcounteren_writable_i(mcounteren_writable_buf),
		.alert_minor_o(core_alert_minor),
		.alert_major_internal_o(core_alert_major_internal),
		.alert_major_bus_o(core_alert_major_bus),
		.core_busy_o(core_busy_d)
	);
	localparam [38:0] prim_secded_pkg_SecdedInv3932ZeroWord = 39'h2a00000000;
	function automatic [31:0] sv2v_cast_DEBC9;
		input reg [31:0] inp;
		sv2v_cast_DEBC9 = inp;
	endfunction
	generate
		if (RegFile == 32'sd0) begin : gen_regfile_ff
			ibex_register_file_ff #(
				.BaseIsa(BaseIsa),
				.RV32E(RV32E),
				.DataWidth(RegFileDataWidth),
				.DummyInstructions(DummyInstructions),
				.WordZeroVal(sv2v_cast_DEBC9(prim_secded_pkg_SecdedInv3932ZeroWord))
			) register_file_i(
				.clk_i(clk),
				.rst_ni(rst_ni),
				.test_en_i(test_en_i),
				.dummy_instr_id_i(dummy_instr_id),
				.dummy_instr_wb_i(dummy_instr_wb),
				.cheriot_enable_i(cheriot_enable_rf),
				.raddr_a_i(rf_raddr_a),
				.rdata_a_o(rf_rdata_a),
				.rcap_a_o(rf_rcap_a),
				.raddr_b_i(rf_raddr_b),
				.rdata_b_o(rf_rdata_b),
				.rcap_b_o(rf_rcap_b),
				.waddr_a_i(rf_waddr_wb),
				.wdata_a_i(rf_wdata_wb),
				.wcap_a_i(rf_wcap),
				.we_a_i(rf_we_wb)
			);
		end
		else if (RegFile == 32'sd1) begin : gen_regfile_fpga
			ibex_register_file_fpga #(
				.BaseIsa(BaseIsa),
				.RV32E(RV32E),
				.DataWidth(RegFileDataWidth),
				.DummyInstructions(DummyInstructions),
				.WordZeroVal(sv2v_cast_DEBC9(prim_secded_pkg_SecdedInv3932ZeroWord))
			) register_file_i(
				.clk_i(clk),
				.rst_ni(rst_ni),
				.test_en_i(test_en_i),
				.dummy_instr_id_i(dummy_instr_id),
				.dummy_instr_wb_i(dummy_instr_wb),
				.cheriot_enable_i(cheriot_enable_rf),
				.raddr_a_i(rf_raddr_a),
				.rdata_a_o(rf_rdata_a),
				.rcap_a_o(rf_rcap_a),
				.raddr_b_i(rf_raddr_b),
				.rdata_b_o(rf_rdata_b),
				.rcap_b_o(rf_rcap_b),
				.waddr_a_i(rf_waddr_wb),
				.wdata_a_i(rf_wdata_wb),
				.wcap_a_i(rf_wcap),
				.we_a_i(rf_we_wb)
			);
		end
		else if (RegFile == 32'sd2) begin : gen_regfile_latch
			ibex_register_file_latch #(
				.BaseIsa(BaseIsa),
				.RV32E(RV32E),
				.DataWidth(RegFileDataWidth),
				.DummyInstructions(DummyInstructions),
				.WordZeroVal(sv2v_cast_DEBC9(prim_secded_pkg_SecdedInv3932ZeroWord))
			) register_file_i(
				.clk_i(clk),
				.rst_ni(rst_ni),
				.test_en_i(test_en_i),
				.dummy_instr_id_i(dummy_instr_id),
				.dummy_instr_wb_i(dummy_instr_wb),
				.cheriot_enable_i(cheriot_enable_rf),
				.raddr_a_i(rf_raddr_a),
				.rdata_a_o(rf_rdata_a),
				.rcap_a_o(rf_rcap_a),
				.raddr_b_i(rf_raddr_b),
				.rdata_b_o(rf_rdata_b),
				.rcap_b_o(rf_rcap_b),
				.waddr_a_i(rf_waddr_wb),
				.wdata_a_i(rf_wdata_wb),
				.wcap_a_i(rf_wcap),
				.we_a_i(rf_we_wb)
			);
		end
		if (ICacheScramble) begin : gen_scramble
			assign scramble_key_valid_d = (scramble_req_q ? scramble_key_valid_i : (ic_scr_key_req ? 1'b0 : scramble_key_valid_q));
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					scramble_key_q <= RndCnstIbexKey;
					scramble_nonce_q <= RndCnstIbexNonce;
				end
				else if (scramble_key_valid_i) begin
					scramble_key_q <= scramble_key_i;
					scramble_nonce_q <= scramble_nonce_i;
				end
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni) begin
					scramble_key_valid_q <= 1'b1;
					scramble_req_q <= 1'sb0;
				end
				else begin
					scramble_key_valid_q <= scramble_key_valid_d;
					scramble_req_q <= scramble_req_d;
				end
			assign scramble_req_d = (scramble_req_q ? ~scramble_key_valid_i : ic_scr_key_req);
			assign scramble_req_o = scramble_req_q;
		end
		else begin : gen_noscramble
			reg unused_scramble_inputs = (((((((((((scramble_key_valid_i & |scramble_key_i) & |RndCnstIbexKey) & |scramble_nonce_i) & |RndCnstIbexNonce) & scramble_req_q) & ic_scr_key_req) & scramble_key_valid_d) & scramble_req_d) & |scramble_key_q) & |scramble_nonce_q) & scramble_key_valid_q) & scramble_key_valid_d;
			assign scramble_req_d = 1'b0;
			wire [1:1] sv2v_tmp_2E9FB;
			assign sv2v_tmp_2E9FB = 1'b0;
			always @(*) scramble_req_q = sv2v_tmp_2E9FB;
			assign scramble_req_o = 1'b0;
			wire [128:1] sv2v_tmp_E270A;
			assign sv2v_tmp_E270A = 1'sb0;
			always @(*) scramble_key_q = sv2v_tmp_E270A;
			wire [64:1] sv2v_tmp_F758A;
			assign sv2v_tmp_F758A = 1'sb0;
			always @(*) scramble_nonce_q = sv2v_tmp_F758A;
			wire [1:1] sv2v_tmp_604FC;
			assign sv2v_tmp_604FC = 1'b1;
			always @(*) scramble_key_valid_q = sv2v_tmp_604FC;
			assign scramble_key_valid_d = 1'b1;
		end
	endgenerate
	wire [1:0] icache_tag_alert;
	wire [1:0] icache_data_alert;
	localparam [0:0] prim_ram_1p_pkg_RAM_1P_CFG_RSP_DEFAULT = 1'sb0;
	function automatic [0:0] sv2v_cast_97975;
		input reg [0:0] inp;
		sv2v_cast_97975 = inp;
	endfunction
	function automatic [TagSizeECC - 1:0] sv2v_cast_0CBAD;
		input reg [TagSizeECC - 1:0] inp;
		sv2v_cast_0CBAD = inp;
	endfunction
	function automatic [LineSizeECC - 1:0] sv2v_cast_033B0;
		input reg [LineSizeECC - 1:0] inp;
		sv2v_cast_033B0 = inp;
	endfunction
	generate
		if (ICache) begin : gen_rams
			genvar _gv_way_6;
			for (_gv_way_6 = 0; _gv_way_6 < ibex_pkg_IC_NUM_WAYS; _gv_way_6 = _gv_way_6 + 1) begin : gen_rams_inner
				localparam way = _gv_way_6;
				if (ICacheScramble) begin : gen_scramble_rams
					prim_ram_1p_scr #(
						.Width(TagSizeECC),
						.Depth(ibex_pkg_IC_NUM_LINES),
						.DataBitsPerMask(TagSizeECC),
						.EnableParity(0),
						.NumPrinceRoundsHalf(ICacheScrNumPrinceRoundsHalf),
						.NumAddrScrRounds(NumAddrScrRounds)
					) tag_bank(
						.clk_i(clk_i),
						.rst_ni(rst_ni),
						.key_valid_i(scramble_key_valid_q),
						.key_i(scramble_key_q),
						.nonce_i(scramble_nonce_q),
						.req_i(ic_tag_req[way]),
						.gnt_o(),
						.write_i(ic_tag_write),
						.addr_i(ic_tag_addr),
						.wdata_i(ic_tag_wdata),
						.wmask_i({TagSizeECC {1'b1}}),
						.intg_error_i(1'b0),
						.rdata_o(ic_tag_rdata[(1 - way) * TagSizeECC+:TagSizeECC]),
						.rvalid_o(),
						.raddr_o(),
						.rerror_o(),
						.cfg_i(ram_cfg_icache_tag_i[way * prim_ram_1p_pkg_Ram1pReqWidth+:prim_ram_1p_pkg_Ram1pReqWidth]),
						.cfg_o(ram_cfg_icache_tag_o[way * prim_ram_1p_pkg_Ram1pRspWidth+:prim_ram_1p_pkg_Ram1pRspWidth]),
						.wr_collision_o(),
						.write_pending_o(),
						.alert_o(icache_tag_alert[way])
					);
					prim_ram_1p_scr #(
						.Width(LineSizeECC),
						.Depth(ibex_pkg_IC_NUM_LINES),
						.DataBitsPerMask(LineSizeECC),
						.ReplicateKeyStream(1),
						.EnableParity(0),
						.NumPrinceRoundsHalf(ICacheScrNumPrinceRoundsHalf),
						.NumAddrScrRounds(NumAddrScrRounds)
					) data_bank(
						.clk_i(clk_i),
						.rst_ni(rst_ni),
						.key_valid_i(scramble_key_valid_q),
						.key_i(scramble_key_q),
						.nonce_i(scramble_nonce_q),
						.req_i(ic_data_req[way]),
						.gnt_o(),
						.write_i(ic_data_write),
						.addr_i(ic_data_addr),
						.wdata_i(ic_data_wdata),
						.wmask_i({LineSizeECC {1'b1}}),
						.intg_error_i(1'b0),
						.rdata_o(ic_data_rdata[(1 - way) * LineSizeECC+:LineSizeECC]),
						.rvalid_o(),
						.raddr_o(),
						.rerror_o(),
						.cfg_i(ram_cfg_icache_data_i[way * prim_ram_1p_pkg_Ram1pReqWidth+:prim_ram_1p_pkg_Ram1pReqWidth]),
						.cfg_o(ram_cfg_icache_data_o[way * prim_ram_1p_pkg_Ram1pRspWidth+:prim_ram_1p_pkg_Ram1pRspWidth]),
						.wr_collision_o(),
						.write_pending_o(),
						.alert_o(icache_data_alert[way])
					);
				end
				else begin : gen_noscramble_rams
					prim_ram_1p #(
						.Width(TagSizeECC),
						.Depth(ibex_pkg_IC_NUM_LINES),
						.DataBitsPerMask(TagSizeECC)
					) tag_bank(
						.clk_i(clk_i),
						.rst_ni(rst_ni),
						.req_i(ic_tag_req[way]),
						.write_i(ic_tag_write),
						.addr_i(ic_tag_addr),
						.wdata_i(ic_tag_wdata),
						.wmask_i({TagSizeECC {1'b1}}),
						.rdata_o(ic_tag_rdata[(1 - way) * TagSizeECC+:TagSizeECC]),
						.cfg_i(ram_cfg_icache_tag_i[way * prim_ram_1p_pkg_Ram1pReqWidth+:prim_ram_1p_pkg_Ram1pReqWidth]),
						.cfg_o(ram_cfg_icache_tag_o[way * prim_ram_1p_pkg_Ram1pRspWidth+:prim_ram_1p_pkg_Ram1pRspWidth])
					);
					prim_ram_1p #(
						.Width(LineSizeECC),
						.Depth(ibex_pkg_IC_NUM_LINES),
						.DataBitsPerMask(LineSizeECC)
					) data_bank(
						.clk_i(clk_i),
						.rst_ni(rst_ni),
						.req_i(ic_data_req[way]),
						.write_i(ic_data_write),
						.addr_i(ic_data_addr),
						.wdata_i(ic_data_wdata),
						.wmask_i({LineSizeECC {1'b1}}),
						.rdata_o(ic_data_rdata[(1 - way) * LineSizeECC+:LineSizeECC]),
						.cfg_i(ram_cfg_icache_data_i[way * prim_ram_1p_pkg_Ram1pReqWidth+:prim_ram_1p_pkg_Ram1pReqWidth]),
						.cfg_o(ram_cfg_icache_data_o[way * prim_ram_1p_pkg_Ram1pRspWidth+:prim_ram_1p_pkg_Ram1pRspWidth])
					);
					assign icache_tag_alert = {ibex_pkg_IC_NUM_WAYS {1'b0}};
					assign icache_data_alert = {ibex_pkg_IC_NUM_WAYS {1'b0}};
				end
			end
		end
		else begin : gen_norams
			wire unused_ram_cfg;
			wire unused_ram_inputs;
			assign unused_ram_cfg = |{ram_cfg_icache_tag_i, ram_cfg_icache_data_i};
			assign ram_cfg_icache_tag_o = {ibex_pkg_IC_NUM_WAYS {sv2v_cast_97975(prim_ram_1p_pkg_RAM_1P_CFG_RSP_DEFAULT)}};
			assign ram_cfg_icache_data_o = {ibex_pkg_IC_NUM_WAYS {sv2v_cast_97975(prim_ram_1p_pkg_RAM_1P_CFG_RSP_DEFAULT)}};
			assign unused_ram_inputs = (((((((|ic_tag_req & ic_tag_write) & |ic_tag_addr) & |ic_tag_wdata) & |ic_data_req) & ic_data_write) & |ic_data_addr) & |ic_data_wdata) & |NumAddrScrRounds;
			assign ic_tag_rdata = {ibex_pkg_IC_NUM_WAYS {sv2v_cast_0CBAD('b0)}};
			assign ic_data_rdata = {ibex_pkg_IC_NUM_WAYS {sv2v_cast_033B0('b0)}};
			assign icache_tag_alert = {ibex_pkg_IC_NUM_WAYS {1'b0}};
			assign icache_data_alert = {ibex_pkg_IC_NUM_WAYS {1'b0}};
		end
	endgenerate
	assign trvk_wdata = data_wdata_core[31:0];
	generate
		if (MemECC) begin : gen_mem_wdata_ecc
			prim_buf #(.Width(7)) u_prim_buf_data_wdata_intg(
				.in_i(data_wdata_core[MemDataWidth - 1:32]),
				.out_o(trvk_wdata_intg)
			);
		end
		else begin : gen_no_mem_ecc
			assign trvk_wdata_intg = 1'sb0;
		end
	endgenerate
	localparam [31:0] ibex_cheriot_pkg_CBOUND_W = 9;
	localparam [31:0] ibex_cheriot_pkg_CEXP_W = 4;
	localparam [31:0] ibex_cheriot_pkg_CPERMS_W = 6;
	localparam [31:0] ibex_cheriot_pkg_OTYPE_W = 3;
	function automatic [34:0] sv2v_cast_F2778;
		input reg [34:0] inp;
		sv2v_cast_F2778 = inp;
	endfunction
	function automatic [34:0] ibex_cheriot_pkg_cheriot_vec_to_regcap;
		input reg [34:0] vec_in;
		ibex_cheriot_pkg_cheriot_vec_to_regcap = sv2v_cast_F2778(vec_in);
	endfunction
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	localparam signed [31:0] prim_mubi_pkg_MuBi4Width = 4;
	function automatic [3:0] sv2v_cast_EECFA;
		input reg [3:0] inp;
		sv2v_cast_EECFA = inp;
	endfunction
	function automatic [3:0] sv2v_cast_B7A9A;
		input reg [3:0] inp;
		sv2v_cast_B7A9A = inp;
	endfunction
	generate
		if (Lockstep) begin : gen_lockstep
			wire [MemDataWidth - 1:0] data_rdata_bus;
			assign data_rdata_bus[31:0] = data_rdata_i;
			if (MemECC) begin : gen_data_rdata_bus_ecc
				assign data_rdata_bus[MemDataWidth - 1:32] = data_rdata_intg_i;
			end
			localparam [31:0] NumBufferBits = (((((((((((((((((((((99 + MemDataWidth) + 73) + MemDataWidth) + 17) + RegFileDataWidth) + RegFileDataWidth) + RegFileDataWidth) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + TagSizeECC) + ibex_pkg_IC_NUM_WAYS) + 1) + ibex_pkg_IC_INDEX_W) + LineSizeECC) + 184) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + ibex_pkg_IbexMuBiWidth) + ibex_cheriot_pkg_REGCAP_W) + ibex_cheriot_pkg_REGCAP_W) + ibex_cheriot_pkg_REGCAP_W;
			wire [NumBufferBits - 1:0] buf_in;
			wire [NumBufferBits - 1:0] buf_out;
			wire [31:0] hart_id_local;
			wire [31:0] boot_addr_local;
			wire [31:0] trvk_heap_base_addr_local;
			wire instr_req_local;
			wire instr_gnt_local;
			wire instr_rvalid_local;
			wire [31:0] instr_addr_local;
			wire [MemDataWidth - 1:0] instr_rdata_local;
			wire instr_err_local;
			wire data_req_local;
			wire data_gnt_local;
			wire data_rvalid_local;
			wire data_we_local;
			wire [3:0] data_be_local;
			wire [31:0] data_addr_local;
			wire [31:0] data_wdata_local;
			wire [3:0] data_tag_local;
			wire [MemDataWidth - 1:0] data_rdata_local;
			wire [3:0] data_rdata_tag_local;
			wire data_err_local;
			wire trvk_revbm_req_local;
			wire trvk_revbm_gnt_local;
			wire trvk_revbm_rvalid_local;
			wire [31:0] trvk_revbm_addr_local;
			wire [31:0] trvk_revbm_rdata_local;
			wire [6:0] trvk_revbm_rdata_intg_local;
			wire trvk_revbm_err_local;
			wire [4:0] rf_raddr_a_local;
			wire [4:0] rf_raddr_b_local;
			wire [4:0] rf_waddr_wb_local;
			wire rf_we_wb_local;
			wire [31:0] rf_wdata_wb_local;
			wire [31:0] rf_rdata_a_local;
			wire [31:0] rf_rdata_b_local;
			wire [34:0] rf_wcap_vec_local;
			wire [34:0] rf_rcap_a_vec_local;
			wire [34:0] rf_rcap_b_vec_local;
			wire [34:0] rf_wcap_local;
			wire [34:0] rf_rcap_a_local;
			wire [34:0] rf_rcap_b_local;
			wire [1:0] ic_tag_req_local;
			wire ic_tag_write_local;
			wire [ibex_pkg_IC_INDEX_W - 1:0] ic_tag_addr_local;
			wire [TagSizeECC - 1:0] ic_tag_wdata_local;
			wire [1:0] ic_data_req_local;
			wire ic_data_write_local;
			wire [ibex_pkg_IC_INDEX_W - 1:0] ic_data_addr_local;
			wire [LineSizeECC - 1:0] ic_data_wdata_local;
			wire scramble_key_valid_local;
			wire ic_scr_key_req_local;
			wire irq_software_local;
			wire irq_timer_local;
			wire irq_external_local;
			wire [14:0] irq_fast_local;
			wire irq_nm_local;
			wire irq_pending_local;
			wire debug_req_local;
			wire [159:0] crash_dump_local;
			wire double_fault_seen_local;
			wire [3:0] fetch_enable_local;
			wire [3:0] mcounteren_writable_local;
			wire [3:0] core_busy_local;
			assign buf_in = {hart_id_i, boot_addr_i, instr_req_o, instr_gnt_i, instr_rvalid_i, instr_addr_o, instr_rdata_core, instr_err_i, data_req_o, data_gnt_i, data_rvalid_i, data_we_o, data_be_o, data_addr_o, data_wdata_o, data_rdata_bus, data_err_i, rf_raddr_a, rf_raddr_b, rf_waddr_wb, rf_we_wb, rf_wdata_wb, rf_rdata_a, rf_rdata_b, ic_tag_req, ic_tag_write, ic_tag_addr, ic_tag_wdata, ic_data_req, ic_data_write, ic_data_addr, ic_data_wdata, scramble_key_valid_q, ic_scr_key_req, irq_software_i, irq_timer_i, irq_external_i, irq_fast_i, irq_nm_i, irq_pending, debug_req_i, crash_dump_o, double_fault_seen_o, fetch_enable_i, mcounteren_writable_i, core_busy_d, rf_wcap, rf_rcap_a, rf_rcap_b};
			assign {hart_id_local, boot_addr_local, instr_req_local, instr_gnt_local, instr_rvalid_local, instr_addr_local, instr_rdata_local, instr_err_local, data_req_local, data_gnt_local, data_rvalid_local, data_we_local, data_be_local, data_addr_local, data_wdata_local, data_rdata_local, data_err_local, rf_raddr_a_local, rf_raddr_b_local, rf_waddr_wb_local, rf_we_wb_local, rf_wdata_wb_local, rf_rdata_a_local, rf_rdata_b_local, ic_tag_req_local, ic_tag_write_local, ic_tag_addr_local, ic_tag_wdata_local, ic_data_req_local, ic_data_write_local, ic_data_addr_local, ic_data_wdata_local, scramble_key_valid_local, ic_scr_key_req_local, irq_software_local, irq_timer_local, irq_external_local, irq_fast_local, irq_nm_local, irq_pending_local, debug_req_local, crash_dump_local, double_fault_seen_local, fetch_enable_local, mcounteren_writable_local, core_busy_local, rf_wcap_vec_local, rf_rcap_a_vec_local, rf_rcap_b_vec_local} = buf_out;
			assign rf_wcap_local = ibex_cheriot_pkg_cheriot_vec_to_regcap(rf_wcap_vec_local);
			assign rf_rcap_a_local = ibex_cheriot_pkg_cheriot_vec_to_regcap(rf_rcap_a_vec_local);
			assign rf_rcap_b_local = ibex_cheriot_pkg_cheriot_vec_to_regcap(rf_rcap_b_vec_local);
			prim_buf #(.Width(NumBufferBits)) u_signals_prim_buf(
				.in_i(buf_in),
				.out_o(buf_out)
			);
			assign core_busy_buf = core_busy_local;
			assign debug_req_buf = debug_req_local;
			assign irq_pending_buf = irq_pending_local;
			assign irq_nm_buf = irq_nm_local;
			if (BaseIsa == 32'sd1) begin : gen_cheriot_buf
				localparam [31:0] NumCheriotBufferBits = 115;
				wire [114:0] cheriot_buf_in;
				wire [114:0] cheriot_buf_out;
				assign cheriot_buf_in = {trvk_heap_base_addr_i, data_tag_o, data_tag_i, trvk_revbm_req_o, trvk_revbm_gnt_i, trvk_revbm_rvalid_i, trvk_revbm_addr_o, trvk_revbm_rdata_i, trvk_revbm_rdata_intg_i, trvk_revbm_err_i};
				assign {trvk_heap_base_addr_local, data_tag_local, data_rdata_tag_local, trvk_revbm_req_local, trvk_revbm_gnt_local, trvk_revbm_rvalid_local, trvk_revbm_addr_local, trvk_revbm_rdata_local, trvk_revbm_rdata_intg_local, trvk_revbm_err_local} = cheriot_buf_out;
				prim_buf #(.Width(NumCheriotBufferBits)) u_cheriot_signals_prim_buf(
					.in_i(cheriot_buf_in),
					.out_o(cheriot_buf_out)
				);
			end
			else begin : gen_no_cheriot_buf
				assign trvk_heap_base_addr_local = 1'sb0;
				assign data_tag_local = ibex_pkg_IbexMuBiOff;
				assign data_rdata_tag_local = ibex_pkg_IbexMuBiOff;
				assign trvk_revbm_req_local = 1'b0;
				assign trvk_revbm_gnt_local = 1'b0;
				assign trvk_revbm_rvalid_local = 1'b0;
				assign trvk_revbm_addr_local = 1'sb0;
				assign trvk_revbm_rdata_local = 1'sb0;
				assign trvk_revbm_rdata_intg_local = 1'sb0;
				assign trvk_revbm_err_local = 1'b0;
			end
			wire [(ibex_pkg_IC_NUM_WAYS * TagSizeECC) - 1:0] ic_tag_rdata_local;
			wire [(ibex_pkg_IC_NUM_WAYS * LineSizeECC) - 1:0] ic_data_rdata_local;
			genvar _gv_k_38;
			for (_gv_k_38 = 0; _gv_k_38 < ibex_pkg_IC_NUM_WAYS; _gv_k_38 = _gv_k_38 + 1) begin : gen_ways
				localparam k = _gv_k_38;
				prim_buf #(.Width(TagSizeECC)) u_tag_prim_buf(
					.in_i(ic_tag_rdata[(1 - k) * TagSizeECC+:TagSizeECC]),
					.out_o(ic_tag_rdata_local[(1 - k) * TagSizeECC+:TagSizeECC])
				);
				prim_buf #(.Width(LineSizeECC)) u_data_prim_buf(
					.in_i(ic_data_rdata[(1 - k) * LineSizeECC+:LineSizeECC]),
					.out_o(ic_data_rdata_local[(1 - k) * LineSizeECC+:LineSizeECC])
				);
			end
			wire lockstep_alert_minor_local;
			wire lockstep_alert_major_internal_local;
			wire lockstep_alert_major_bus_local;
			wire [3:0] cheriot_enable_shadow_cmp;
			wire cheriot_enable_mismatch;
			if (BaseIsa == 32'sd1) begin : gen_cheriot_enable
				wire [(2'd3 * prim_mubi_pkg_MuBi4Width) - 1:0] cheriot_enable_buf;
				wire [3:0] cheriot_enable_cmp_buf;
				wire [3:0] cheriot_enable_main_cmp;
				wire [3:0] cheriot_enable_cmp_delayed;
				prim_mubi4_sync #(
					.NumCopies(32'sd3),
					.AsyncOn(1'b0)
				) u_cheriot_enable_sync(
					.clk_i(clk),
					.rst_ni(rst_ni),
					.mubi_i(sv2v_cast_EECFA(cheriot_enable_i)),
					.mubi_o(cheriot_enable_buf)
				);
				prim_mubi4_sync #(
					.NumCopies(1),
					.AsyncOn(1'b0)
				) u_cheriot_enable_cmp_sync(
					.clk_i(clk),
					.rst_ni(rst_ni),
					.mubi_i(sv2v_cast_EECFA(cheriot_enable_cmp_i)),
					.mubi_o(cheriot_enable_cmp_buf)
				);
				assign cheriot_enable_core = sv2v_cast_B7A9A(cheriot_enable_buf[2'd0 * prim_mubi_pkg_MuBi4Width+:prim_mubi_pkg_MuBi4Width]);
				assign cheriot_enable_rf = sv2v_cast_B7A9A(cheriot_enable_buf[2'd1 * prim_mubi_pkg_MuBi4Width+:prim_mubi_pkg_MuBi4Width]);
				assign cheriot_enable_main_cmp = sv2v_cast_B7A9A(cheriot_enable_buf[2'd2 * prim_mubi_pkg_MuBi4Width+:prim_mubi_pkg_MuBi4Width]);
				if (LockstepOffset > 1) begin : gen_cheriot_enable_cmp_delay
					wire [(LockstepOffset * ibex_pkg_IbexMuBiWidth) - 1:0] cheriot_enable_cmp_q;
					assign cheriot_enable_cmp_q[(LockstepOffset - 1) * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth] = sv2v_cast_B7A9A(cheriot_enable_cmp_buf[0+:prim_mubi_pkg_MuBi4Width]);
					genvar _gv_i_41;
					for (_gv_i_41 = 0; _gv_i_41 < (LockstepOffset - 1); _gv_i_41 = _gv_i_41 + 1) begin : gen_stages
						localparam i = _gv_i_41;
						prim_flop #(
							.Width(ibex_pkg_IbexMuBiWidth),
							.ResetValue(ibex_pkg_IbexMuBiOff)
						) u_prim_cheriot_enable_cmp_flop(
							.clk_i(clk),
							.rst_ni(rst_ni),
							.d_i(cheriot_enable_cmp_q[(i + 1) * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth]),
							.q_o(cheriot_enable_cmp_q[i * ibex_pkg_IbexMuBiWidth+:ibex_pkg_IbexMuBiWidth])
						);
					end
					assign cheriot_enable_cmp_delayed = cheriot_enable_cmp_q[0+:ibex_pkg_IbexMuBiWidth];
				end
				else begin : gen_no_cheriot_enable_cmp_delay
					assign cheriot_enable_cmp_delayed = sv2v_cast_B7A9A(cheriot_enable_cmp_buf[0+:prim_mubi_pkg_MuBi4Width]);
				end
				assign cheriot_enable_mismatch = (cheriot_enable_cmp_delayed != ibex_pkg_IbexMuBiOff) & ((!(|{cheriot_enable_main_cmp == ibex_pkg_IbexMuBiOn, cheriot_enable_main_cmp == ibex_pkg_IbexMuBiOff}) | !(|{cheriot_enable_shadow_cmp == ibex_pkg_IbexMuBiOn, cheriot_enable_shadow_cmp == ibex_pkg_IbexMuBiOff})) | (cheriot_enable_main_cmp != cheriot_enable_shadow_cmp));
			end
			else begin : gen_no_cheriot_enable
				assign cheriot_enable_core = ibex_pkg_IbexMuBiOff;
				assign cheriot_enable_rf = ibex_pkg_IbexMuBiOff;
				assign cheriot_enable_mismatch = 1'b0;
				wire unused_cheriot_enable;
				assign unused_cheriot_enable = ^{cheriot_enable_i, cheriot_enable_cmp_i, cheriot_enable_shadow_cmp};
			end
			ibex_lockstep #(
				.PMPEnable(PMPEnable),
				.PMPGranularity(PMPGranularity),
				.PMPNumRegions(PMPNumRegions),
				.PMPRstCfg(PMPRstCfg),
				.PMPRstAddr(PMPRstAddr),
				.PMPRstMsecCfg(PMPRstMsecCfg),
				.CheriotRevBitmapAddrWidth(CheriotRevBitmapAddrWidth),
				.CheriotRevBitmapBaseAddr(CheriotRevBitmapBaseAddr),
				.TrvkNumOutstanding(MaxOutstandingDSideAccesses),
				.MHPMCounterNum(MHPMCounterNum),
				.MHPMCounterWidth(MHPMCounterWidth),
				.RV32E(RV32E),
				.RV32M(RV32M),
				.RV32B(RV32B),
				.RV32ZC(RV32ZC),
				.BranchTargetALU(BranchTargetALU),
				.ICache(ICache),
				.ICacheECC(ICacheECC),
				.ICacheTweakInfection(ICacheTweakInfection),
				.BusSizeECC(BusSizeECC),
				.TagSizeECC(TagSizeECC),
				.LineSizeECC(LineSizeECC),
				.BranchPredictor(BranchPredictor),
				.DbgTriggerEn(DbgTriggerEn),
				.DbgHwBreakNum(DbgHwBreakNum),
				.WritebackStage(WritebackStage),
				.ResetAll(ResetAll),
				.RndCnstLfsrSeed(RndCnstLfsrSeed),
				.RndCnstLfsrPerm(RndCnstLfsrPerm),
				.SecureIbex(SecureIbex),
				.LockstepOffset(LockstepOffset),
				.DummyInstructions(DummyInstructions),
				.RegFileECC(RegFileLockstepECC),
				.RegFileDataWidth(RegFileDataWidth),
				.RegFileDataEccWidth(RegFileDataEccWidth),
				.RegFileCapEccWidth(RegFileCapEccWidth),
				.RegFile(RegFile),
				.MemECC(MemECC),
				.DmBaseAddr(DmBaseAddr),
				.DmAddrMask(DmAddrMask),
				.DmHaltAddr(DmHaltAddr),
				.DmExceptionAddr(DmExceptionAddr),
				.CsrMvendorId(CsrMvendorId),
				.CsrMimpId(CsrMimpId),
				.BaseIsa(BaseIsa)
			) u_ibex_lockstep(
				.clk_i(clk),
				.rst_ni(rst_ni),
				.hart_id_i(hart_id_local),
				.boot_addr_i(boot_addr_local),
				.cheriot_enable_shadow_i(cheriot_enable_shadow_i),
				.trvk_heap_base_addr_i(trvk_heap_base_addr_local),
				.instr_req_i(instr_req_local),
				.instr_gnt_i(instr_gnt_local),
				.instr_rvalid_i(instr_rvalid_local),
				.instr_addr_i(instr_addr_local),
				.instr_rdata_i(instr_rdata_local),
				.instr_err_i(instr_err_local),
				.data_req_i(data_req_local),
				.data_gnt_i(data_gnt_local),
				.data_rvalid_i(data_rvalid_local),
				.data_we_i(data_we_local),
				.data_be_i(data_be_local),
				.data_addr_i(data_addr_local),
				.data_wdata_i(data_wdata_local),
				.data_tag_i(data_tag_local),
				.data_rdata_i(data_rdata_local),
				.data_rdata_tag_i(data_rdata_tag_local),
				.data_err_i(data_err_local),
				.trvk_revbm_req_i(trvk_revbm_req_local),
				.trvk_revbm_gnt_i(trvk_revbm_gnt_local),
				.trvk_revbm_rvalid_i(trvk_revbm_rvalid_local),
				.trvk_revbm_addr_i(trvk_revbm_addr_local),
				.trvk_revbm_rdata_i(trvk_revbm_rdata_local),
				.trvk_revbm_rdata_intg_i(trvk_revbm_rdata_intg_local),
				.trvk_revbm_err_i(trvk_revbm_err_local),
				.rf_raddr_a_i(rf_raddr_a_local),
				.rf_raddr_b_i(rf_raddr_b_local),
				.rf_waddr_wb_i(rf_waddr_wb_local),
				.rf_we_wb_i(rf_we_wb_local),
				.rf_wdata_wb_i(rf_wdata_wb_local),
				.rf_rdata_a_i(rf_rdata_a_local),
				.rf_rdata_b_i(rf_rdata_b_local),
				.rf_wcap_wb_i(rf_wcap_local),
				.rf_rcap_a_i(rf_rcap_a_local),
				.rf_rcap_b_i(rf_rcap_b_local),
				.ic_tag_req_i(ic_tag_req_local),
				.ic_tag_write_i(ic_tag_write_local),
				.ic_tag_addr_i(ic_tag_addr_local),
				.ic_tag_wdata_i(ic_tag_wdata_local),
				.ic_tag_rdata_i(ic_tag_rdata_local),
				.ic_data_req_i(ic_data_req_local),
				.ic_data_write_i(ic_data_write_local),
				.ic_data_addr_i(ic_data_addr_local),
				.ic_data_wdata_i(ic_data_wdata_local),
				.ic_data_rdata_i(ic_data_rdata_local),
				.ic_scr_key_valid_i(scramble_key_valid_local),
				.ic_scr_key_req_i(ic_scr_key_req_local),
				.irq_software_i(irq_software_local),
				.irq_timer_i(irq_timer_local),
				.irq_external_i(irq_external_local),
				.irq_fast_i(irq_fast_local),
				.irq_nm_i(irq_nm_local),
				.irq_pending_i(irq_pending_local),
				.debug_req_i(debug_req_local),
				.crash_dump_i(crash_dump_local),
				.double_fault_seen_i(double_fault_seen_local),
				.fetch_enable_i(fetch_enable_local),
				.mcounteren_writable_i(mcounteren_writable_local),
				.alert_minor_o(lockstep_alert_minor_local),
				.alert_major_internal_o(lockstep_alert_major_internal_local),
				.alert_major_bus_o(lockstep_alert_major_bus_local),
				.core_busy_i(core_busy_local),
				.test_en_i(test_en_i),
				.scan_rst_ni(scan_rst_ni),
				.lockstep_cmp_en_o(lockstep_cmp_en_o),
				.cheriot_enable_shadow_o(cheriot_enable_shadow_cmp),
				.data_req_shadow_o(data_req_shadow_o),
				.data_we_shadow_o(data_we_shadow_o),
				.data_be_shadow_o(data_be_shadow_o),
				.data_addr_shadow_o(data_addr_shadow_o),
				.data_wdata_shadow_o(data_wdata_shadow_o),
				.data_wdata_intg_shadow_o(data_wdata_intg_shadow_o),
				.instr_req_shadow_o(instr_req_shadow_o),
				.instr_addr_shadow_o(instr_addr_shadow_o),
				.trvk_revbm_req_shadow_o(trvk_revbm_req_shadow_o),
				.trvk_revbm_addr_shadow_o(trvk_revbm_addr_shadow_o)
			);
			prim_buf u_prim_buf_alert_minor(
				.in_i(lockstep_alert_minor_local),
				.out_o(lockstep_alert_minor)
			);
			prim_buf u_prim_buf_alert_major_internal(
				.in_i(lockstep_alert_major_internal_local | cheriot_enable_mismatch),
				.out_o(lockstep_alert_major_internal)
			);
			prim_buf u_prim_buf_alert_major_bus(
				.in_i(lockstep_alert_major_bus_local),
				.out_o(lockstep_alert_major_bus)
			);
		end
		else begin : gen_no_lockstep
			assign lockstep_alert_major_internal = 1'b0;
			assign lockstep_alert_major_bus = 1'b0;
			assign lockstep_alert_minor = 1'b0;
			assign core_busy_buf = ibex_pkg_IbexMuBiOff;
			assign debug_req_buf = 1'b0;
			assign irq_pending_buf = 1'b0;
			assign irq_nm_buf = 1'b0;
			assign lockstep_cmp_en_o = ibex_pkg_IbexMuBiOff;
			assign data_req_shadow_o = 1'b0;
			assign data_we_shadow_o = 1'b0;
			assign data_be_shadow_o = 1'sb0;
			assign data_addr_shadow_o = 1'sb0;
			assign data_wdata_shadow_o = 1'sb0;
			assign data_wdata_intg_shadow_o = 1'sb0;
			assign instr_req_shadow_o = 1'b0;
			assign instr_addr_shadow_o = 1'sb0;
			assign trvk_revbm_req_shadow_o = 1'b0;
			assign trvk_revbm_addr_shadow_o = 1'sb0;
			wire unused_scan;
			assign unused_scan = scan_rst_ni;
			if (BaseIsa == 32'sd1) begin : gen_cheriot_enable
				assign cheriot_enable_core = cheriot_enable_i;
				assign cheriot_enable_rf = cheriot_enable_i;
			end
			else begin : gen_no_cheriot_enable
				assign cheriot_enable_core = ibex_pkg_IbexMuBiOff;
				assign cheriot_enable_rf = ibex_pkg_IbexMuBiOff;
				wire unused_cheriot_enable;
				assign unused_cheriot_enable = ^cheriot_enable_i;
			end
			wire unused_cheriot_enable_shadow;
			assign unused_cheriot_enable_shadow = ^{cheriot_enable_shadow_i, cheriot_enable_cmp_i};
		end
		if (BaseIsa == 32'sd1) begin : gen_cheriot_trvk
			wire data_wtag;
			wire data_rtag;
			wire [3:0] data_wtag_enc;
			wire [3:0] data_rtag_buf;
			prim_mubi4_sender #(
				.AsyncOn(1'b0),
				.EnSecBuf(1'b1)
			) u_data_tag_sender(
				.clk_i(clk),
				.rst_ni(rst_ni),
				.mubi_i(sv2v_cast_EECFA((data_wtag ? ibex_pkg_IbexMuBiOn : ibex_pkg_IbexMuBiOff))),
				.mubi_o(data_wtag_enc)
			);
			assign data_tag_o = sv2v_cast_B7A9A(data_wtag_enc);
			prim_sec_anchor_buf #(.Width(ibex_pkg_IbexMuBiWidth)) u_data_tag_buf(
				.in_i(data_tag_i),
				.out_o(data_rtag_buf)
			);
			assign data_rtag = data_rtag_buf == ibex_pkg_IbexMuBiOn;
			ibex_trvk #(
				.NumOutstanding(MaxOutstandingDSideAccesses),
				.MemECC(MemECC),
				.RevBitmapAddrWidth(CheriotRevBitmapAddrWidth),
				.RevBitmapBaseAddr(CheriotRevBitmapBaseAddr)
			) i_ibex_trvk(
				.clk_i(clk),
				.rst_ni(rst_ni),
				.heap_base_addr_i(trvk_heap_base_addr_i),
				.upstream_req_i(trvk_req),
				.upstream_gnt_o(trvk_gnt),
				.upstream_rvalid_o(trvk_rvalid),
				.upstream_we_i(trvk_we),
				.upstream_be_i(trvk_be),
				.upstream_addr_i(trvk_addr),
				.upstream_wdata_i(trvk_wdata),
				.upstream_wdata_intg_i(trvk_wdata_intg),
				.upstream_rdata_o(trvk_rdata),
				.upstream_rdata_intg_o(trvk_rdata_intg),
				.upstream_err_o(trvk_err),
				.upstream_tag_i(trvk_wtag),
				.upstream_tag_o(trvk_rtag),
				.downstream_req_o(data_req_o),
				.downstream_gnt_i(data_gnt_i),
				.downstream_rvalid_i(data_rvalid_i),
				.downstream_we_o(data_we_o),
				.downstream_be_o(data_be_o),
				.downstream_addr_o(data_addr_o),
				.downstream_wdata_o(data_wdata_o),
				.downstream_wdata_intg_o(data_wdata_intg_o),
				.downstream_rdata_i(data_rdata_i),
				.downstream_rdata_intg_i(data_rdata_intg_i),
				.downstream_err_i(data_err_i),
				.downstream_tag_o(data_wtag),
				.downstream_tag_i(data_rtag),
				.revbm_req_o(trvk_revbm_req_o),
				.revbm_gnt_i(trvk_revbm_gnt_i),
				.revbm_rvalid_i(trvk_revbm_rvalid_i),
				.revbm_addr_o(trvk_revbm_addr_o),
				.revbm_rdata_i(trvk_revbm_rdata_i),
				.revbm_rdata_intg_i(trvk_revbm_rdata_intg_i),
				.revbm_err_i(trvk_revbm_err_i),
				.revbm_data_intg_error_o(trvk_revbm_data_intg_error),
				.revbm_device_error_o(trvk_revbm_device_error)
			);
		end
		else begin : gen_no_cheriot_trvk
			wire unused_trvk;
			assign trvk_revbm_req_o = 1'sb0;
			assign trvk_revbm_addr_o = 1'sb0;
			assign trvk_rtag = 1'b0;
			assign data_tag_o = ibex_pkg_IbexMuBiOff;
			assign trvk_revbm_data_intg_error = 1'b0;
			assign trvk_revbm_device_error = 1'b0;
			assign unused_trvk = ^{trvk_heap_base_addr_i, trvk_revbm_gnt_i, trvk_revbm_rvalid_i, trvk_revbm_rdata_i, trvk_revbm_rdata_intg_i, trvk_revbm_err_i, trvk_wtag, data_tag_i};
			assign data_req_o = trvk_req;
			assign trvk_gnt = data_gnt_i;
			assign trvk_rvalid = data_rvalid_i;
			assign data_we_o = trvk_we;
			assign data_be_o = trvk_be;
			assign data_addr_o = trvk_addr;
			assign data_wdata_o = trvk_wdata;
			assign data_wdata_intg_o = trvk_wdata_intg;
			assign trvk_rdata = data_rdata_i;
			assign trvk_rdata_intg = data_rdata_intg_i;
			assign trvk_err = data_err_i;
		end
	endgenerate
	wire icache_alert_major_internal;
	assign icache_alert_major_internal = |icache_tag_alert | (|icache_data_alert);
	assign alert_major_internal_o = ((core_alert_major_internal | lockstep_alert_major_internal) | icache_alert_major_internal) | clock_gate_err;
	assign alert_major_bus_o = ((core_alert_major_bus | lockstep_alert_major_bus) | trvk_revbm_data_intg_error) | trvk_revbm_device_error;
	assign alert_minor_o = core_alert_minor | lockstep_alert_minor;
endmodule
module sram22_probe (
	clk,
	rst_n,
	req_valid,
	req_write,
	req_addr,
	req_wmask,
	req_data,
	rsp_valid,
	rsp_data
);
	input wire clk;
	input wire rst_n;
	input wire req_valid;
	input wire req_write;
	input wire [7:0] req_addr;
	input wire [3:0] req_wmask;
	input wire [31:0] req_data;
	output reg rsp_valid;
	output reg [31:0] rsp_data;
	reg req_valid_q;
	reg req_write_q;
	reg [7:0] req_addr_q;
	reg [3:0] req_wmask_q;
	reg [31:0] req_data_q;
	reg read_pending;
	wire [31:0] sram_dout;
	reg macro_reset_n;
	always @(negedge clk) macro_reset_n <= rst_n;
	sram22_256x32m4w8 u_mem(
		.clk(clk),
		.rstb(macro_reset_n),
		.ce(rst_n && req_valid_q),
		.we(req_write_q),
		.wmask(req_wmask_q),
		.addr(req_addr_q),
		.din(req_data_q),
		.dout(sram_dout)
	);
	always @(posedge clk) begin
		req_write_q <= req_write;
		req_addr_q <= req_addr;
		req_wmask_q <= req_wmask;
		req_data_q <= req_data;
		if (!rst_n) begin
			req_valid_q <= 1'b0;
			read_pending <= 1'b0;
			rsp_valid <= 1'b0;
		end
		else begin
			req_valid_q <= req_valid;
			read_pending <= req_valid_q && !req_write_q;
			rsp_valid <= read_pending;
		end
		if (read_pending)
			rsp_data <= sram_dout;
	end
endmodule
module compute_brick (
	a,
	b,
	a_signed,
	b_signed,
	product
);
	input wire [3:0] a;
	input wire [3:0] b;
	input wire a_signed;
	input wire b_signed;
	output wire [7:0] product;
	wire [3:0] pp [0:3];
	genvar _gv_i_42;
	generate
		for (_gv_i_42 = 0; _gv_i_42 < 4; _gv_i_42 = _gv_i_42 + 1) begin : g_row
			localparam i = _gv_i_42;
			genvar _gv_j_10;
			for (_gv_j_10 = 0; _gv_j_10 < 4; _gv_j_10 = _gv_j_10 + 1) begin : g_col
				localparam j = _gv_j_10;
				assign pp[i][j] = ((a[i] & b[j]) ^ ((i == 3) & a_signed)) ^ ((j == 3) & b_signed);
			end
		end
	endgenerate
	function automatic [1:0] fa;
		input x;
		input y;
		input z;
		fa = {(x & y) | ((x | y) & z), (x ^ y) ^ z};
	endfunction
	function automatic [1:0] ha;
		input x;
		input y;
		ha = {x & y, x ^ y};
	endfunction
	wire h3;
	wire h4;
	wire h5;
	wire s3a;
	wire s4a;
	wire c4;
	wire c5;
	wire c6;
	wire s2;
	wire s3;
	wire s4;
	wire s5;
	assign {h3, s2} = ha(pp[0][2], pp[1][1]);
	assign {h4, s3a} = ha(pp[0][3], pp[3][0]);
	assign {h5, s4a} = ha(pp[1][3], pp[3][1]);
	assign {c4, s3} = fa(s3a, pp[1][2], pp[2][1]);
	assign {c5, s4} = fa(s4a, pp[2][2], h4);
	assign {c6, s5} = fa(pp[2][3], pp[3][2], h5);
	wire [6:0] ps = {pp[3][3], s5, s4, s3, s2, pp[0][1], pp[0][0]};
	wire [6:0] pc = {c6, c5, c4, h3, pp[2][0], pp[1][0], 1'b0};
	assign product = {1'b0, ps} + {1'b0, pc};
endmodule
module reconfigurable_pe_multicycle (
	clk,
	rst_n,
	in_valid,
	a,
	b,
	mode,
	in_ready,
	out_valid,
	result
);
	input wire clk;
	input wire rst_n;
	input wire in_valid;
	input wire [15:0] a;
	input wire [15:0] b;
	input wire [1:0] mode;
	output wire in_ready;
	output reg out_valid;
	output reg signed [31:0] result;
	reg busy_q;
	reg word_q;
	reg byte_q;
	reg dot_q;
	reg zero_q;
	reg [2:0] phase_q;
	reg [15:0] a_q;
	reg [15:0] b_q;
	reg [15:0] carry_q;
	reg [11:0] low_q;
	wire take = in_valid & in_ready;
	wire byte_in = mode == 2'b01;
	wire word_in = mode == 2'b10;
	wire last = phase_q[2];
	wire finish = busy_q & (~word_q | last);
	assign in_ready = rst_n & ~busy_q;
	wire [7:0] p [0:3];
	genvar _gv_j_11;
	generate
		for (_gv_j_11 = 0; _gv_j_11 < 4; _gv_j_11 = _gv_j_11 + 1) begin : g_brick
			localparam j = _gv_j_11;
			wire [3:0] aa = (j == 0 ? a_q[3:0] : (word_q ? a_q[3:0] : a_q[4 * j+:4]));
			wire sa = (dot_q | (word_q & last)) | (((j % 2) == 1) & byte_q);
			wire sb = (dot_q | ((j == 3) & word_q)) | ((j >= 2) & byte_q);
			compute_brick u_brick(
				.a(aa),
				.b(b_q[4 * j+:4]),
				.a_signed(sa),
				.b_signed(sb),
				.product(p[j])
			);
		end
	endgenerate
	wire [19:0] bias = {11'b00000000000, byte_q, 1'b0, dot_q, 1'b0, word_q & last, 4'b0000};
	wire [19:0] c = {4'b0000, carry_q & {16 {phase_q[0]}}};
	wire [19:0] t [0:3];
	genvar _gv_j_12;
	generate
		for (_gv_j_12 = 0; _gv_j_12 < 4; _gv_j_12 = _gv_j_12 + 1) begin : g_align
			localparam j = _gv_j_12;
			localparam integer BSHIFT = (j == 0 ? 0 : (j == 3 ? 8 : 4));
			if (j == 0) begin : g_fixed
				assign t[j] = {12'b000000000000, p[j]};
			end
			else begin : g_mux
				assign t[j] = (({20 {dot_q}} & {12'b000000000000, p[j]}) | ({20 {byte_q}} & ({12'b000000000000, p[j]} << BSHIFT))) | ({20 {word_q}} & ({12'b000000000000, p[j]} << (4 * j)));
			end
		end
	endgenerate
	wire [19:0] row = ((((t[0] + t[1]) + t[2]) + t[3]) + c) + bias;
	always @(posedge clk) begin
		a_q <= (busy_q ? {4'b0000, a_q[15:4]} : {(byte_in ? a[7:0] : a[15:8]), a[7:0]});
		if (!busy_q) begin
			b_q <= (byte_in ? {b[7:4], b[7:4], b[3:0], b[3:0]} : b);
			word_q <= word_in;
			byte_q <= byte_in;
			dot_q <= mode == 2'b00;
			zero_q <= mode == 2'b11;
		end
		phase_q <= {phase_q[1:0], word_q & busy_q} & {3 {busy_q}};
		carry_q <= row[19:4];
		low_q <= {row[3:0], low_q[11:4]};
		if (!rst_n) begin
			busy_q <= 1'b0;
			out_valid <= 1'b0;
			result <= 32'sd0;
		end
		else begin
			busy_q <= (busy_q & ~finish) | take;
			out_valid <= finish;
			if (finish)
				result <= (zero_q ? 32'sd0 : (word_q ? {~row[19], row[18:0], low_q} : (byte_q ? {{17 {~row[15]}}, row[14:0]} : {{23 {~row[9]}}, row[8:0]})));
		end
	end
endmodule
module morphcore_mac (
	clk,
	rst_n,
	start_valid,
	start_ready,
	start_mode,
	term_count,
	in_valid,
	in_ready,
	a,
	b,
	out_valid,
	result
);
	input wire clk;
	input wire rst_n;
	input wire start_valid;
	output wire start_ready;
	input wire [1:0] start_mode;
	input wire [4:0] term_count;
	input wire in_valid;
	output wire in_ready;
	input wire [15:0] a;
	input wire [15:0] b;
	output reg out_valid;
	output reg signed [35:0] result;
	reg active_q;
	reg [1:0] mode_q;
	reg [4:0] count_q;
	reg [4:0] sent_q;
	reg [4:0] completed_q;
	reg signed [35:0] acc_q;
	wire pe_ready;
	wire pe_out_valid;
	wire signed [31:0] pe_result;
	wire pe_accept_enabled = (rst_n && active_q) && (sent_q < count_q);
	wire pe_in_valid = pe_accept_enabled && in_valid;
	assign start_ready = (((rst_n && !active_q) && (start_mode != 2'b11)) && (term_count != 5'd0)) && (term_count <= 5'd16);
	assign in_ready = pe_accept_enabled && pe_ready;
	reconfigurable_pe_multicycle u_pe(
		.clk(clk),
		.rst_n(rst_n),
		.in_valid(pe_in_valid),
		.in_ready(pe_ready),
		.a(a),
		.b(b),
		.mode(mode_q),
		.out_valid(pe_out_valid),
		.result(pe_result)
	);
	wire signed [35:0] extended_product = {{4 {pe_result[31]}}, pe_result};
	wire signed [35:0] acc_next = acc_q + extended_product;
	wire [4:0] completed_next = completed_q + 5'd1;
	always @(posedge clk)
		if (!rst_n) begin
			active_q <= 1'b0;
			mode_q <= 2'b00;
			count_q <= 5'b00000;
			sent_q <= 5'b00000;
			completed_q <= 5'b00000;
			acc_q <= 36'sd0;
			result <= 36'sd0;
			out_valid <= 1'b0;
		end
		else begin
			out_valid <= 1'b0;
			if (start_valid && start_ready) begin
				active_q <= 1'b1;
				mode_q <= start_mode;
				count_q <= term_count;
				sent_q <= 5'd0;
				completed_q <= 5'd0;
				acc_q <= 36'sd0;
			end
			else if (active_q) begin
				if (in_valid && in_ready)
					sent_q <= sent_q + 5'd1;
				if (pe_out_valid) begin
					completed_q <= completed_next;
					acc_q <= acc_next;
					if (completed_next == count_q) begin
						result <= acc_next;
						out_valid <= 1'b1;
						active_q <= 1'b0;
					end
				end
			end
		end
endmodule
module morphcore_array (
	clk,
	rst_n,
	start_valid,
	start_ready,
	start_mode,
	k_elements,
	in_valid,
	in_ready,
	a_rows,
	b_cols,
	out_valid,
	out_ready,
	c_tile
);
	parameter integer DIM = 2;
	input wire clk;
	input wire rst_n;
	input wire start_valid;
	output wire start_ready;
	input wire [1:0] start_mode;
	input wire [6:0] k_elements;
	input wire in_valid;
	output wire in_ready;
	input wire [(DIM * 16) - 1:0] a_rows;
	input wire [(DIM * 16) - 1:0] b_cols;
	output reg out_valid;
	input wire out_ready;
	output reg [((DIM * DIM) * 36) - 1:0] c_tile;
	localparam [1:0] INT4 = 2'b00;
	reg active_q;
	reg [1:0] mode_q;
	reg [6:0] remaining_q;
	wire packed_start = start_mode == INT4;
	wire [7:0] rounded_k = {1'b0, k_elements} + 8'd3;
	wire [4:0] mac_terms = (packed_start ? rounded_k[6:2] : k_elements[4:0]);
	wire legal_start = ((start_mode != 2'b11) && (k_elements != 7'd0)) && (k_elements <= (packed_start ? 7'd64 : 7'd16));
	localparam integer CELLS = DIM * DIM;
	wire [CELLS - 1:0] mac_start_ready;
	wire [CELLS - 1:0] mac_in_ready;
	wire [CELLS - 1:0] mac_out_valid;
	wire [(CELLS * 36) - 1:0] mac_result;
	assign start_ready = (((rst_n && !active_q) && !out_valid) && legal_start) && &mac_start_ready;
	assign in_ready = ((rst_n && active_q) && (remaining_q != 7'd0)) && &mac_in_ready;
	wire start_fire = start_valid && start_ready;
	wire input_fire = in_valid && in_ready;
	wire packed_run = mode_q == INT4;
	wire [15:0] lane_mask;
	genvar _gv_l_1;
	function automatic signed [6:0] sv2v_cast_7_signed;
		input reg signed [6:0] inp;
		sv2v_cast_7_signed = inp;
	endfunction
	generate
		for (_gv_l_1 = 0; _gv_l_1 < 4; _gv_l_1 = _gv_l_1 + 1) begin : g_mask
			localparam l = _gv_l_1;
			localparam [6:0] LANE = sv2v_cast_7_signed(l);
			assign lane_mask[4 * l+:4] = {4 {!packed_run || (remaining_q > LANE)}};
		end
	endgenerate
	wire [(DIM * 16) - 1:0] a_masked = a_rows & {DIM {lane_mask}};
	wire [(DIM * 16) - 1:0] b_masked = b_cols & {DIM {lane_mask}};
	genvar _gv_p_1;
	generate
		for (_gv_p_1 = 0; _gv_p_1 < CELLS; _gv_p_1 = _gv_p_1 + 1) begin : g_cell
			localparam p = _gv_p_1;
			localparam integer CELL = p;
			localparam integer ROW = CELL / DIM;
			localparam integer COL = CELL % DIM;
			morphcore_mac u_mac(
				.clk(clk),
				.rst_n(rst_n),
				.start_valid(start_fire),
				.start_ready(mac_start_ready[CELL]),
				.start_mode(start_mode),
				.term_count(mac_terms),
				.in_valid(input_fire),
				.in_ready(mac_in_ready[CELL]),
				.a(a_masked[16 * ROW+:16]),
				.b(b_masked[16 * COL+:16]),
				.out_valid(mac_out_valid[CELL]),
				.result(mac_result[36 * CELL+:36])
			);
		end
	endgenerate
	always @(posedge clk)
		if (!rst_n) begin
			active_q <= 1'b0;
			mode_q <= 2'b00;
			remaining_q <= 7'd0;
			out_valid <= 1'b0;
			c_tile <= 1'sb0;
		end
		else begin
			if (start_fire) begin
				active_q <= 1'b1;
				mode_q <= start_mode;
				remaining_q <= k_elements;
			end
			else if (input_fire) begin
				if (!packed_run)
					remaining_q <= remaining_q - 7'd1;
				else if (remaining_q > 7'd4)
					remaining_q <= remaining_q - 7'd4;
				else
					remaining_q <= 7'd0;
			end
			if (active_q && &mac_out_valid) begin
				active_q <= 1'b0;
				out_valid <= 1'b1;
				c_tile <= mac_result;
			end
			else if (out_valid && out_ready)
				out_valid <= 1'b0;
		end
endmodule
module morphcore_array_4x4 (
	clk,
	rst_n,
	start_valid,
	start_ready,
	start_mode,
	k_elements,
	in_valid,
	in_ready,
	a_rows,
	b_cols,
	out_valid,
	out_ready,
	c_tile
);
	input wire clk;
	input wire rst_n;
	input wire start_valid;
	output wire start_ready;
	input wire [1:0] start_mode;
	input wire [6:0] k_elements;
	input wire in_valid;
	output wire in_ready;
	input wire [63:0] a_rows;
	input wire [63:0] b_cols;
	output wire out_valid;
	input wire out_ready;
	output wire [575:0] c_tile;
	morphcore_array #(.DIM(4)) u_array(
		.clk(clk),
		.rst_n(rst_n),
		.start_valid(start_valid),
		.start_ready(start_ready),
		.start_mode(start_mode),
		.k_elements(k_elements),
		.in_valid(in_valid),
		.in_ready(in_ready),
		.a_rows(a_rows),
		.b_cols(b_cols),
		.out_valid(out_valid),
		.out_ready(out_ready),
		.c_tile(c_tile)
	);
endmodule
module morphcore_sram_feeder (
	clk,
	rst_n,
	start,
	req_valid,
	req_addr,
	rsp_valid,
	rsp_data,
	in_valid,
	in_ready,
	a_rows,
	b_cols
);
	input wire clk;
	input wire rst_n;
	input wire start;
	output wire req_valid;
	output wire [7:0] req_addr;
	input wire rsp_valid;
	input wire [31:0] rsp_data;
	output wire in_valid;
	input wire in_ready;
	output reg [63:0] a_rows;
	output reg [63:0] b_cols;
	reg [2:0] state_q;
	reg k_q;
	assign req_valid = rst_n && ((state_q == 3'd1) || (state_q == 3'd3));
	assign req_addr = {6'b000000, k_q, state_q == 3'd3};
	assign in_valid = rst_n && (state_q == 3'd5);
	function automatic [63:0] expand;
		input [31:0] word;
		integer lane;
		for (lane = 0; lane < 4; lane = lane + 1)
			expand[16 * lane+:16] = {{8 {word[(8 * lane) + 7]}}, word[8 * lane+:8]};
	endfunction
	always @(posedge clk)
		if (!rst_n) begin
			state_q <= 3'd0;
			k_q <= 1'b0;
			a_rows <= 1'sb0;
			b_cols <= 1'sb0;
		end
		else
			case (state_q)
				3'd0:
					if (start) begin
						k_q <= 1'b0;
						state_q <= 3'd1;
					end
				3'd1: state_q <= 3'd2;
				3'd2:
					if (rsp_valid) begin
						a_rows <= expand(rsp_data);
						state_q <= 3'd3;
					end
				3'd3: state_q <= 3'd4;
				3'd4:
					if (rsp_valid) begin
						b_cols <= expand(rsp_data);
						state_q <= 3'd5;
					end
				3'd5:
					if (in_ready) begin
						k_q <= k_q + 1'b1;
						state_q <= (k_q ? 3'd0 : 3'd1);
					end
				default: state_q <= 3'd0;
			endcase
endmodule
module morphcore_sram_int8_k2_core (
	clk,
	rst_n,
	mem_wr_valid,
	mem_wr_ready,
	mem_wr_addr,
	mem_wr_data,
	mem_wr_mask,
	start_valid,
	start_bank,
	start_ready,
	out_valid,
	out_ready,
	c_tile,
	scratch_req_valid,
	scratch_req_write,
	scratch_req_word,
	scratch_req_data,
	scratch_req_strb,
	scratch_req_ready,
	scratch_rsp_valid,
	scratch_rsp_data
);
	parameter [0:0] DOUBLE_BUFFER = 1'b0;
	parameter [0:0] SCRATCH_PORT = 1'b0;
	parameter [0:0] RAW_TILE_VALID = 1'b0;
	input wire clk;
	input wire rst_n;
	input wire mem_wr_valid;
	output wire mem_wr_ready;
	input wire [7:0] mem_wr_addr;
	input wire [31:0] mem_wr_data;
	input wire [3:0] mem_wr_mask;
	input wire start_valid;
	input wire start_bank;
	output wire start_ready;
	output wire out_valid;
	input wire out_ready;
	output wire [767:0] c_tile;
	input wire scratch_req_valid;
	input wire scratch_req_write;
	input wire [7:0] scratch_req_word;
	input wire [31:0] scratch_req_data;
	input wire [3:0] scratch_req_strb;
	output wire scratch_req_ready;
	output wire scratch_rsp_valid;
	output wire [31:0] scratch_rsp_data;
	wire core_start_ready;
	wire core_out_valid;
	wire core_start_valid = (rst_n && start_valid) && !mem_wr_valid;
	wire req_valid;
	wire rsp_valid;
	wire in_valid;
	wire in_ready;
	wire [7:0] req_addr;
	wire [31:0] rsp_data;
	wire [63:0] a_rows;
	wire [63:0] b_cols;
	reg active_bank_q;
	wire [7:0] read_addr = (DOUBLE_BUFFER ? {5'b00000, active_bank_q, req_addr[1:0]} : req_addr);
	always @(posedge clk)
		if (!rst_n)
			active_bank_q <= 1'b0;
		else if (start_valid && start_ready)
			active_bank_q <= start_bank;
	wire can_stage_next = (DOUBLE_BUFFER && (mem_wr_addr[2] != active_bank_q)) && !req_valid;
	assign mem_wr_ready = rst_n && (core_start_ready || can_stage_next);
	assign start_ready = (rst_n && core_start_ready) && !mem_wr_valid;
	assign out_valid = (RAW_TILE_VALID ? core_out_valid : rst_n && core_out_valid);
	wire write_fire = mem_wr_valid && mem_wr_ready;
	assign scratch_req_ready = (SCRATCH_PORT && rst_n) && core_start_ready;
	wire scratch_fire = scratch_req_ready && scratch_req_valid;
	reg scratch_read_q;
	reg scratch_pending_q;
	reg scratch_delivered_q;
	always @(posedge clk)
		if (!rst_n) begin
			scratch_read_q <= 1'b0;
			scratch_pending_q <= 1'b0;
			scratch_delivered_q <= 1'b0;
		end
		else begin
			scratch_read_q <= scratch_fire && !scratch_req_write;
			scratch_pending_q <= scratch_read_q;
			scratch_delivered_q <= scratch_pending_q;
		end
	assign scratch_rsp_valid = scratch_delivered_q && rsp_valid;
	assign scratch_rsp_data = rsp_data;
	sram22_probe u_sram(
		.clk(clk),
		.rst_n(rst_n),
		.req_valid((write_fire || req_valid) || scratch_fire),
		.req_write(write_fire || (scratch_fire && scratch_req_write)),
		.req_addr((scratch_fire ? scratch_req_word : (write_fire ? mem_wr_addr : read_addr))),
		.req_wmask((scratch_fire ? scratch_req_strb : mem_wr_mask)),
		.req_data((scratch_fire ? scratch_req_data : mem_wr_data)),
		.rsp_valid(rsp_valid),
		.rsp_data(rsp_data)
	);
	morphcore_sram_feeder u_feeder(
		.clk(clk),
		.rst_n(rst_n),
		.start(start_valid && start_ready),
		.req_valid(req_valid),
		.req_addr(req_addr),
		.rsp_valid(rsp_valid),
		.rsp_data(rsp_data),
		.in_valid(in_valid),
		.in_ready(in_ready),
		.a_rows(a_rows),
		.b_cols(b_cols)
	);
	wire [575:0] core_tile;
	morphcore_array_4x4 u_core(
		.clk(clk),
		.rst_n(rst_n),
		.start_valid(core_start_valid),
		.start_ready(core_start_ready),
		.start_mode(2'b01),
		.k_elements(7'd2),
		.in_valid(in_valid),
		.in_ready(in_ready),
		.a_rows(a_rows),
		.b_cols(b_cols),
		.out_valid(core_out_valid),
		.out_ready(out_ready),
		.c_tile(core_tile)
	);
	genvar _gv_lane_1;
	generate
		for (_gv_lane_1 = 0; _gv_lane_1 < 16; _gv_lane_1 = _gv_lane_1 + 1) begin : g_result
			localparam lane = _gv_lane_1;
			assign c_tile[48 * lane+:48] = {{31 {core_tile[(36 * lane) + 16]}}, core_tile[36 * lane+:17]};
		end
	endgenerate
endmodule
module morphcore_sram_mmio (
	clk,
	rst_n,
	req_valid,
	req_ready,
	req_write,
	req_addr,
	req_wdata,
	req_wstrb,
	rsp_valid,
	rsp_ready,
	rsp_rdata,
	rsp_error
);
	parameter [0:0] DOUBLE_BUFFER = 1'b0;
	parameter [0:0] SCRATCH_PORT = 1'b0;
	input wire clk;
	input wire rst_n;
	input wire req_valid;
	output wire req_ready;
	input wire req_write;
	input wire [31:0] req_addr;
	input wire [31:0] req_wdata;
	input wire [3:0] req_wstrb;
	output wire rsp_valid;
	input wire rsp_ready;
	output reg [31:0] rsp_rdata;
	output reg rsp_error;
	localparam [31:0] CONTROL = 32'h00000010;
	localparam [31:0] STATUS = 32'h00000014;
	localparam [31:0] RESULT_FIRST = 32'h00000040;
	localparam [31:0] RESULT_LAST = 32'h0000007c;
	reg rsp_pending_q;
	reg busy_q;
	reg done_q;
	reg busy_bank_q;
	reg [511:0] result_q;
	wire mem_wr_ready;
	wire start_ready;
	wire tile_valid;
	wire [767:0] tile;
	reg scratch_wait_q;
	wire scratch_ready;
	wire scratch_read_valid;
	wire [31:0] scratch_read_data;
	wire scratch_access = ((SCRATCH_PORT && (req_addr[31:10] == 22'd1)) && (req_addr[9:5] != 0)) && (req_addr[1:0] == 2'b00);
	wire [7:0] scratch_word = req_addr[9:2];
	wire aligned = req_addr[1:0] == 2'b00;
	wire operand_bank1 = DOUBLE_BUFFER && (req_addr[31:4] == 28'h0000002);
	wire operand_address = (req_addr <= 32'h0000000c) || operand_bank1;
	wire operand_writable = (aligned && operand_address) && (!busy_q || (DOUBLE_BUFFER && (operand_bank1 != busy_bank_q)));
	assign req_ready = (((rst_n && !rsp_pending_q) && !scratch_wait_q) && ((!req_valid || !scratch_access) || scratch_ready)) && ((((!DOUBLE_BUFFER || !req_valid) || !req_write) || !operand_writable) || mem_wr_ready);
	assign rsp_valid = rst_n && rsp_pending_q;
	wire request_fire = req_valid && req_ready;
	wire result_address = (req_addr >= RESULT_FIRST) && (req_addr <= RESULT_LAST);
	wire start_requested = req_wdata[0] && req_wstrb[0];
	wire operand_write = (request_fire && req_write) && operand_writable;
	wire start_bank = DOUBLE_BUFFER && req_wdata[1];
	wire start = (((request_fire && req_write) && (req_addr == CONTROL)) && start_requested) && !busy_q;
	wire tile_ready = rst_n && busy_q;
	morphcore_sram_int8_k2_core #(
		.DOUBLE_BUFFER(DOUBLE_BUFFER),
		.SCRATCH_PORT(SCRATCH_PORT),
		.RAW_TILE_VALID(1'b1)
	) u_npu(
		.clk(clk),
		.rst_n(rst_n),
		.mem_wr_valid(operand_write),
		.mem_wr_ready(mem_wr_ready),
		.mem_wr_addr({5'b00000, operand_bank1, req_addr[3:2]}),
		.mem_wr_data(req_wdata),
		.mem_wr_mask(req_wstrb),
		.start_valid(start),
		.start_ready(start_ready),
		.start_bank(start_bank),
		.out_valid(tile_valid),
		.out_ready(tile_ready),
		.c_tile(tile),
		.scratch_req_valid(request_fire && scratch_access),
		.scratch_req_ready(scratch_ready),
		.scratch_req_write(req_write),
		.scratch_req_word(scratch_word),
		.scratch_req_data(req_wdata),
		.scratch_req_strb(req_wstrb),
		.scratch_rsp_valid(scratch_read_valid),
		.scratch_rsp_data(scratch_read_data)
	);
	always @(posedge clk)
		if (!rst_n) begin
			rsp_pending_q <= 1'b0;
			scratch_wait_q <= 1'b0;
			rsp_rdata <= 32'b00000000000000000000000000000000;
			rsp_error <= 1'b0;
			busy_q <= 1'b0;
			busy_bank_q <= 1'b0;
			done_q <= 1'b0;
		end
		else begin
			if (rsp_valid && rsp_ready)
				rsp_pending_q <= 1'b0;
			if (request_fire) begin
				rsp_pending_q <= 1'b1;
				rsp_rdata <= 32'b00000000000000000000000000000000;
				rsp_error <= 1'b0;
				if (scratch_access) begin
					if (!req_write) begin
						rsp_pending_q <= 1'b0;
						scratch_wait_q <= 1'b1;
					end
				end
				else if (!aligned)
					rsp_error <= 1'b1;
				else if (req_write) begin
					if (operand_address)
						rsp_error <= !operand_writable || !mem_wr_ready;
					else if (req_addr == CONTROL)
						rsp_error <= start_requested && (busy_q || !start_ready);
					else
						rsp_error <= 1'b1;
				end
				else if (req_addr == STATUS)
					rsp_rdata <= {30'b000000000000000000000000000000, done_q, busy_q};
				else if (result_address && done_q)
					rsp_rdata <= result_q[32 * req_addr[5:2]+:32];
				else
					rsp_error <= 1'b1;
			end
			if (scratch_wait_q && scratch_read_valid) begin
				scratch_wait_q <= 1'b0;
				rsp_pending_q <= 1'b1;
				rsp_rdata <= scratch_read_data;
			end
			if (start && start_ready) begin
				busy_q <= 1'b1;
				busy_bank_q <= start_bank;
				done_q <= 1'b0;
			end
			if (tile_valid && tile_ready) begin
				busy_q <= 1'b0;
				done_q <= 1'b1;
			end
		end
	genvar _gv_lane_2;
	generate
		for (_gv_lane_2 = 0; _gv_lane_2 < 16; _gv_lane_2 = _gv_lane_2 + 1) begin : g_result
			localparam lane = _gv_lane_2;
			always @(posedge clk)
				if (tile_valid && busy_q)
					result_q[32 * lane+:32] <= tile[48 * lane+:32];
		end
	endgenerate
endmodule
module morphcore_dma (
	clk,
	rst_n,
	start_valid,
	start_ready,
	cfg_src_addr,
	cfg_dst_addr,
	cfg_word_count,
	busy,
	done,
	error,
	rd_req_valid,
	rd_req_ready,
	rd_req_addr,
	rd_rsp_valid,
	rd_rsp_ready,
	rd_rsp_data,
	rd_rsp_error,
	wr_req_valid,
	wr_req_ready,
	wr_req_addr,
	wr_req_data,
	wr_req_strb,
	wr_rsp_valid,
	wr_rsp_ready,
	wr_rsp_error
);
	input wire clk;
	input wire rst_n;
	input wire start_valid;
	output wire start_ready;
	input wire [31:0] cfg_src_addr;
	input wire [31:0] cfg_dst_addr;
	input wire [31:0] cfg_word_count;
	output wire busy;
	output reg done;
	output reg error;
	output wire rd_req_valid;
	input wire rd_req_ready;
	output reg [31:0] rd_req_addr;
	input wire rd_rsp_valid;
	output wire rd_rsp_ready;
	input wire [31:0] rd_rsp_data;
	input wire rd_rsp_error;
	output wire wr_req_valid;
	input wire wr_req_ready;
	output reg [31:0] wr_req_addr;
	output reg [31:0] wr_req_data;
	output wire [3:0] wr_req_strb;
	input wire wr_rsp_valid;
	output wire wr_rsp_ready;
	input wire wr_rsp_error;
	reg [2:0] state_q;
	reg [31:0] remaining_q;
	assign start_ready = rst_n && (state_q == 3'd0);
	assign busy = rst_n && (state_q != 3'd0);
	assign rd_req_valid = rst_n && (state_q == 3'd1);
	assign rd_rsp_ready = rst_n && (state_q == 3'd2);
	assign wr_req_valid = rst_n && (state_q == 3'd3);
	assign wr_rsp_ready = rst_n && (state_q == 3'd4);
	assign wr_req_strb = 4'hf;
	wire [31:0] last_word_offset = cfg_word_count - 32'd1;
	wire command_valid = ((((cfg_word_count != 32'd0) && (cfg_src_addr[1:0] == 2'b00)) && (cfg_dst_addr[1:0] == 2'b00)) && (last_word_offset <= {2'b00, ~cfg_src_addr[31:2]})) && (last_word_offset <= {2'b00, ~cfg_dst_addr[31:2]});
	always @(posedge clk)
		if (!rst_n) begin
			state_q <= 3'd0;
			remaining_q <= 32'b00000000000000000000000000000000;
			rd_req_addr <= 32'b00000000000000000000000000000000;
			wr_req_addr <= 32'b00000000000000000000000000000000;
			wr_req_data <= 32'b00000000000000000000000000000000;
			done <= 1'b0;
			error <= 1'b0;
		end
		else
			case (state_q)
				3'd0:
					if (start_valid) begin
						done <= 1'b0;
						error <= !command_valid;
						if (command_valid) begin
							rd_req_addr <= cfg_src_addr;
							wr_req_addr <= cfg_dst_addr;
							remaining_q <= cfg_word_count;
							state_q <= 3'd1;
						end
					end
				3'd1:
					if (rd_req_ready)
						state_q <= 3'd2;
				3'd2:
					if (rd_rsp_valid) begin
						if (rd_rsp_error) begin
							error <= 1'b1;
							state_q <= 3'd0;
						end
						else begin
							wr_req_data <= rd_rsp_data;
							state_q <= 3'd3;
						end
					end
				3'd3:
					if (wr_req_ready)
						state_q <= 3'd4;
				3'd4:
					if (wr_rsp_valid) begin
						if (wr_rsp_error) begin
							error <= 1'b1;
							state_q <= 3'd0;
						end
						else if (remaining_q == 32'd1) begin
							remaining_q <= 32'd0;
							done <= 1'b1;
							state_q <= 3'd0;
						end
						else begin
							remaining_q <= remaining_q - 32'd1;
							rd_req_addr <= rd_req_addr + 32'd4;
							wr_req_addr <= wr_req_addr + 32'd4;
							state_q <= 3'd1;
						end
					end
				default: state_q <= 3'd0;
			endcase
endmodule
module morphcore_gemm_scheduler (
	clk,
	rst_n,
	job_valid,
	job_ready,
	job_busy,
	job_m,
	job_n,
	job_k,
	job_a_base,
	job_b_base,
	job_done,
	job_error,
	dma_start,
	dma_ready,
	dma_done,
	dma_error,
	load_a0,
	load_a1,
	load_b0,
	load_b1,
	load_bank,
	load_tail,
	row_mask,
	col_mask,
	ctrl_req_valid,
	ctrl_req_ready,
	ctrl_req_write,
	ctrl_req_addr,
	ctrl_req_data,
	ctrl_rsp_valid,
	ctrl_rsp_error,
	ctrl_rsp_data,
	ctrl_rsp_ready,
	result_valid,
	result_ready,
	result_row,
	result_col,
	result_data
);
	input wire clk;
	input wire rst_n;
	input wire job_valid;
	output wire job_ready;
	output wire job_busy;
	input wire [10:0] job_m;
	input wire [10:0] job_n;
	input wire [9:0] job_k;
	input wire [31:0] job_a_base;
	input wire [31:0] job_b_base;
	output reg job_done;
	output reg job_error;
	output wire dma_start;
	input wire dma_ready;
	input wire dma_done;
	input wire dma_error;
	output reg [32:0] load_a0;
	output reg [32:0] load_a1;
	output reg [32:0] load_b0;
	output reg [32:0] load_b1;
	output reg load_bank;
	output reg load_tail;
	output reg [3:0] row_mask;
	output reg [3:0] col_mask;
	output wire ctrl_req_valid;
	input wire ctrl_req_ready;
	output wire ctrl_req_write;
	output wire [31:0] ctrl_req_addr;
	output wire [31:0] ctrl_req_data;
	input wire ctrl_rsp_valid;
	input wire ctrl_rsp_error;
	input wire [31:0] ctrl_rsp_data;
	output wire ctrl_rsp_ready;
	output wire result_valid;
	input wire result_ready;
	output wire [10:0] result_row;
	output wire [10:0] result_col;
	output wire signed [47:0] result_data;
	reg [3:0] state_q;
	reg [10:0] m_q;
	reg [10:0] n_q;
	reg [10:0] row_base_q;
	reg [10:0] col_base_q;
	reg [9:0] k_q;
	reg [9:0] load_remaining_q;
	reg [9:0] active_remaining_q;
	reg [32:0] a_tile_q;
	reg [32:0] b_tile_q;
	reg [31:0] b_base_q;
	reg active_bank_q;
	reg first_block_q;
	reg ctrl_pending_q;
	reg [3:0] lane_q;
	reg signed [24:0] sums [0:15];
	reg signed [24:0] old_part_q;
	reg signed [24:0] new_part_q;
	wire signed [24:0] selected_sum = sums[lane_q];
	wire dimensions_ok = (((((((job_m != 0) && (job_m <= 11'd1024)) && (job_n != 0)) && (job_n <= 11'd1024)) && (job_k != 0)) && (job_k <= 10'd784)) && (job_a_base[1:0] == 0)) && (job_b_base[1:0] == 0);
	wire [10:0] rows_left = m_q - row_base_q;
	wire [10:0] cols_left = n_q - col_base_q;
	wire [10:0] next_row = row_base_q + 11'd4;
	wire [10:0] next_col = col_base_q + 11'd4;
	wire [32:0] tile_stride = {21'b000000000000000000000, k_q, 2'b00};
	wire last_row = (lane_q[3:2] == 2'd3) || (({9'b000000000, lane_q[3:2]} + 11'd1) == rows_left);
	wire last_col = (lane_q[1:0] == 2'd3) || (({9'b000000000, lane_q[1:0]} + 11'd1) == cols_left);
	assign job_ready = rst_n && (state_q == 4'd0);
	assign job_busy = rst_n && (state_q != 4'd0);
	assign dma_start = rst_n && ((state_q == 4'd2) || (state_q == 4'd5));
	assign ctrl_req_valid = (rst_n && !ctrl_pending_q) && (((state_q == 4'd4) || (state_q == 4'd6)) || (state_q == 4'd7));
	assign ctrl_req_write = state_q == 4'd4;
	assign ctrl_req_addr = (state_q == 4'd4 ? 32'h00000010 : (state_q == 4'd6 ? 32'h00000014 : {26'h0000001, lane_q, 2'b00}));
	assign ctrl_req_data = {30'b000000000000000000000000000000, active_bank_q, 1'b1};
	assign ctrl_rsp_ready = rst_n && ctrl_pending_q;
	assign result_valid = rst_n && (state_q == 4'd9);
	assign result_row = row_base_q + {9'b000000000, lane_q[3:2]};
	assign result_col = col_base_q + {9'b000000000, lane_q[1:0]};
	assign result_data = {{23 {selected_sum[24]}}, selected_sum};
	always @(posedge clk)
		if (rst_n && (state_q == 4'd8))
			sums[lane_q] <= old_part_q + new_part_q;
	function automatic signed [10:0] sv2v_cast_11_signed;
		input reg signed [10:0] inp;
		sv2v_cast_11_signed = inp;
	endfunction
	always @(posedge clk)
		if (!rst_n) begin
			state_q <= 4'd0;
			ctrl_pending_q <= 1'b0;
			job_done <= 1'b0;
			job_error <= 1'b0;
			lane_q <= 1'sb0;
			row_base_q <= 1'sb0;
			col_base_q <= 1'sb0;
			row_mask <= 1'sb0;
			col_mask <= 1'sb0;
			load_bank <= 1'b0;
			load_tail <= 1'b0;
		end
		else if (ctrl_req_valid && ctrl_req_ready)
			ctrl_pending_q <= 1'b1;
		else if (ctrl_rsp_valid && ctrl_rsp_ready) begin
			ctrl_pending_q <= 1'b0;
			if (ctrl_rsp_error) begin
				job_error <= 1'b1;
				state_q <= 4'd0;
			end
			else
				case (state_q)
					4'd4:
						if (active_remaining_q > 10'd2) begin
							load_a0 <= load_a0 + 33'd8;
							load_a1 <= load_a1 + 33'd8;
							load_b0 <= load_b0 + 33'd8;
							load_b1 <= load_b1 + 33'd8;
							load_remaining_q <= active_remaining_q - 10'd2;
							load_tail <= active_remaining_q == 10'd3;
							load_bank <= !active_bank_q;
							state_q <= 4'd5;
						end
						else
							state_q <= 4'd6;
					4'd6:
						if (ctrl_rsp_data[1]) begin
							lane_q <= 1'sb0;
							state_q <= 4'd7;
						end
					4'd7: begin
						old_part_q <= (first_block_q ? 25'sd0 : selected_sum);
						new_part_q <= ctrl_rsp_data[24:0];
						state_q <= 4'd8;
					end
					default: begin
						job_error <= 1'b1;
						state_q <= 4'd0;
					end
				endcase
		end
		else
			case (state_q)
				4'd0:
					if (job_valid && job_ready) begin
						job_done <= 1'b0;
						job_error <= !dimensions_ok;
						if (dimensions_ok) begin
							m_q <= job_m;
							n_q <= job_n;
							k_q <= job_k;
							b_base_q <= job_b_base;
							a_tile_q <= {1'b0, job_a_base};
							b_tile_q <= {1'b0, job_b_base};
							row_base_q <= 1'sb0;
							col_base_q <= 1'sb0;
							state_q <= 4'd1;
						end
					end
				4'd1: begin
					begin : sv2v_autoblock_1
						reg signed [31:0] lane;
						for (lane = 0; lane < 4; lane = lane + 1)
							begin
								row_mask[lane] <= rows_left > sv2v_cast_11_signed(lane);
								col_mask[lane] <= cols_left > sv2v_cast_11_signed(lane);
							end
					end
					first_block_q <= 1'b1;
					load_a0 <= a_tile_q;
					load_a1 <= a_tile_q + 33'd4;
					load_b0 <= b_tile_q;
					load_b1 <= b_tile_q + 33'd4;
					load_remaining_q <= k_q;
					load_tail <= k_q == 10'd1;
					load_bank <= 1'b0;
					state_q <= 4'd2;
				end
				4'd2:
					if (dma_ready)
						state_q <= 4'd3;
				4'd5:
					if (dma_ready)
						state_q <= 4'd6;
				4'd3:
					if (dma_error) begin
						job_error <= 1'b1;
						state_q <= 4'd0;
					end
					else if (dma_done) begin
						active_bank_q <= load_bank;
						active_remaining_q <= load_remaining_q;
						state_q <= 4'd4;
					end
				4'd8: begin
					lane_q <= lane_q + 4'd1;
					if (lane_q == 4'd15) begin
						first_block_q <= 1'b0;
						state_q <= (active_remaining_q > 10'd2 ? 4'd3 : 4'd9);
					end
					else
						state_q <= 4'd7;
				end
				4'd9:
					if (result_ready) begin
						if (last_col && last_row)
							state_q <= 4'd10;
						else if (last_col)
							lane_q <= {lane_q[3:2] + 2'd1, 2'b00};
						else
							lane_q <= lane_q + 4'd1;
					end
				4'd10:
					if (next_col < n_q) begin
						col_base_q <= next_col;
						b_tile_q <= b_tile_q + tile_stride;
						state_q <= 4'd1;
					end
					else if (next_row < m_q) begin
						col_base_q <= 1'sb0;
						row_base_q <= next_row;
						a_tile_q <= a_tile_q + tile_stride;
						b_tile_q <= {1'b0, b_base_q};
						state_q <= 4'd1;
					end
					else begin
						job_done <= 1'b1;
						state_q <= 4'd0;
					end
				default:
					;
			endcase
endmodule
module morphcore_npu_gemm_core (
	clk,
	rst_n,
	job_valid,
	job_ready,
	job_busy,
	job_m,
	job_n,
	job_k,
	job_a_base,
	job_b_base,
	job_done,
	job_error,
	mem_req_valid,
	mem_req_ready,
	mem_req_addr,
	mem_rsp_valid,
	mem_rsp_error,
	mem_rsp_data,
	mem_rsp_ready,
	result_valid,
	result_ready,
	result_row,
	result_col,
	result_data,
	scratch_req_valid,
	scratch_req_write,
	scratch_req_word,
	scratch_req_data,
	scratch_req_strb,
	scratch_req_ready,
	scratch_rsp_valid,
	scratch_rsp_data,
	scratch_rsp_ready,
	scratch_rsp_error
);
	reg _sv2v_0;
	parameter [0:0] SCRATCH_PORT = 1'b0;
	input wire clk;
	input wire rst_n;
	input wire job_valid;
	output wire job_ready;
	output wire job_busy;
	input wire [10:0] job_m;
	input wire [10:0] job_n;
	input wire [9:0] job_k;
	input wire [31:0] job_a_base;
	input wire [31:0] job_b_base;
	output wire job_done;
	output wire job_error;
	output wire mem_req_valid;
	input wire mem_req_ready;
	output wire [31:0] mem_req_addr;
	input wire mem_rsp_valid;
	input wire mem_rsp_error;
	input wire [31:0] mem_rsp_data;
	output wire mem_rsp_ready;
	output wire result_valid;
	input wire result_ready;
	output wire [10:0] result_row;
	output wire [10:0] result_col;
	output wire [47:0] result_data;
	input wire scratch_req_valid;
	input wire scratch_req_write;
	input wire [7:0] scratch_req_word;
	input wire [31:0] scratch_req_data;
	input wire [3:0] scratch_req_strb;
	output wire scratch_req_ready;
	output wire scratch_rsp_valid;
	output wire [31:0] scratch_rsp_data;
	input wire scratch_rsp_ready;
	output wire scratch_rsp_error;
	wire dma_start;
	wire dma_ready;
	wire dma_busy;
	wire dma_done;
	wire dma_error;
	wire load_bank;
	wire load_tail;
	wire [32:0] load_a0;
	wire [32:0] load_a1;
	wire [32:0] load_b0;
	wire [32:0] load_b1;
	wire [3:0] row_mask;
	wire [3:0] col_mask;
	wire ctrl_req_valid;
	wire ctrl_req_ready;
	wire ctrl_req_write;
	wire ctrl_rsp_valid;
	wire ctrl_rsp_ready;
	wire npu_rsp_error;
	wire [31:0] ctrl_req_addr;
	wire [31:0] ctrl_req_data;
	wire [31:0] npu_rsp_data;
	wire rd_req_valid;
	wire rd_req_ready;
	wire rd_rsp_valid;
	wire rd_rsp_ready;
	wire rd_rsp_error;
	wire wr_req_valid;
	wire wr_req_ready;
	wire wr_rsp_valid;
	wire wr_rsp_ready;
	wire [31:0] rd_req_addr;
	wire [31:0] wr_req_addr;
	wire [31:0] wr_req_data;
	wire [3:0] wr_req_strb;
	reg [31:0] masked_data;
	reg read_pending_q;
	reg padding_q;
	reg overflow_q;
	reg [3:0] lanes_q;
	wire [32:0] address = (rd_req_addr[3] ? (rd_req_addr[2] ? load_b1 : load_a1) : (rd_req_addr[2] ? load_b0 : load_a0));
	wire pad_term = load_tail && rd_req_addr[3];
	wire external_read = !pad_term && !address[32];
	assign mem_req_addr = address[31:0];
	assign mem_req_valid = (rd_req_valid && !read_pending_q) && external_read;
	assign rd_req_ready = (rst_n && !read_pending_q) && (!external_read || mem_req_ready);
	assign mem_rsp_ready = ((read_pending_q && !padding_q) && !overflow_q) && rd_rsp_ready;
	assign rd_rsp_valid = read_pending_q && ((padding_q || overflow_q) || mem_rsp_valid);
	assign rd_rsp_error = overflow_q || (!padding_q && mem_rsp_error);
	always @(*) begin : sv2v_autoblock_1
		reg signed [31:0] lane;
		if (_sv2v_0)
			;
		for (lane = 0; lane < 4; lane = lane + 1)
			masked_data[8 * lane+:8] = (!padding_q && lanes_q[lane] ? mem_rsp_data[8 * lane+:8] : 8'b00000000);
	end
	always @(posedge clk)
		if (!rst_n) begin
			read_pending_q <= 1'b0;
			padding_q <= 1'b0;
			overflow_q <= 1'b0;
			lanes_q <= 1'sb0;
		end
		else if (rd_req_valid && rd_req_ready) begin
			read_pending_q <= 1'b1;
			padding_q <= pad_term;
			overflow_q <= !pad_term && address[32];
			lanes_q <= (rd_req_addr[2] ? col_mask : row_mask);
		end
		else if (rd_rsp_valid && rd_rsp_ready)
			read_pending_q <= 1'b0;
	morphcore_dma u_dma(
		.clk(clk),
		.rst_n(rst_n),
		.start_valid(dma_start),
		.start_ready(dma_ready),
		.cfg_src_addr(32'b00000000000000000000000000000000),
		.cfg_dst_addr((load_bank ? 32'h00000020 : 32'b00000000000000000000000000000000)),
		.cfg_word_count(32'd4),
		.busy(dma_busy),
		.done(dma_done),
		.error(dma_error),
		.rd_req_valid(rd_req_valid),
		.rd_req_ready(rd_req_ready),
		.rd_req_addr(rd_req_addr),
		.rd_rsp_valid(rd_rsp_valid),
		.rd_rsp_ready(rd_rsp_ready),
		.rd_rsp_data(masked_data),
		.rd_rsp_error(rd_rsp_error),
		.wr_req_valid(wr_req_valid),
		.wr_req_ready(wr_req_ready),
		.wr_req_addr(wr_req_addr),
		.wr_req_data(wr_req_data),
		.wr_req_strb(wr_req_strb),
		.wr_rsp_valid(wr_rsp_valid),
		.wr_rsp_ready(wr_rsp_ready),
		.wr_rsp_error(npu_rsp_error)
	);
	reg npu_pending_q;
	reg owner_dma_q;
	reg owner_scratch_q;
	wire scratch_selected = ((SCRATCH_PORT && !wr_req_valid) && !ctrl_req_valid) && scratch_req_valid;
	wire npu_req_valid = !npu_pending_q && ((wr_req_valid || ctrl_req_valid) || scratch_selected);
	wire npu_req_ready;
	wire npu_rsp_valid;
	wire npu_rsp_ready = npu_pending_q && (owner_dma_q ? wr_rsp_ready : (owner_scratch_q ? scratch_rsp_ready : ctrl_rsp_ready));
	assign wr_req_ready = !npu_pending_q && npu_req_ready;
	assign ctrl_req_ready = wr_req_ready && !wr_req_valid;
	assign scratch_req_ready = (SCRATCH_PORT && ctrl_req_ready) && !ctrl_req_valid;
	assign wr_rsp_valid = (npu_pending_q && owner_dma_q) && npu_rsp_valid;
	assign ctrl_rsp_valid = ((npu_pending_q && !owner_dma_q) && !owner_scratch_q) && npu_rsp_valid;
	assign scratch_rsp_valid = (npu_pending_q && owner_scratch_q) && npu_rsp_valid;
	assign scratch_rsp_error = npu_rsp_error;
	assign scratch_rsp_data = npu_rsp_data;
	always @(posedge clk)
		if (!rst_n) begin
			npu_pending_q <= 1'b0;
			owner_dma_q <= 1'b0;
			owner_scratch_q <= 1'b0;
		end
		else if (npu_req_valid && npu_req_ready) begin
			npu_pending_q <= 1'b1;
			owner_dma_q <= wr_req_valid;
			owner_scratch_q <= scratch_selected;
		end
		else if (npu_rsp_valid && npu_rsp_ready)
			npu_pending_q <= 1'b0;
	morphcore_sram_mmio #(
		.DOUBLE_BUFFER(1'b1),
		.SCRATCH_PORT(SCRATCH_PORT)
	) u_npu(
		.clk(clk),
		.rst_n(rst_n),
		.req_valid(npu_req_valid),
		.req_ready(npu_req_ready),
		.req_write(wr_req_valid || (scratch_selected ? scratch_req_write : ctrl_req_write)),
		.req_addr((wr_req_valid ? wr_req_addr : (scratch_selected ? {22'd1, scratch_req_word, 2'b00} : ctrl_req_addr))),
		.req_wdata((wr_req_valid ? wr_req_data : (scratch_selected ? scratch_req_data : ctrl_req_data))),
		.req_wstrb((wr_req_valid ? wr_req_strb : (scratch_selected ? scratch_req_strb : 4'hf))),
		.rsp_valid(npu_rsp_valid),
		.rsp_ready(npu_rsp_ready),
		.rsp_rdata(npu_rsp_data),
		.rsp_error(npu_rsp_error)
	);
	morphcore_gemm_scheduler u_scheduler(
		.clk(clk),
		.rst_n(rst_n),
		.job_valid(job_valid),
		.job_ready(job_ready),
		.job_busy(job_busy),
		.job_m(job_m),
		.job_n(job_n),
		.job_k(job_k),
		.job_a_base(job_a_base),
		.job_b_base(job_b_base),
		.job_done(job_done),
		.job_error(job_error),
		.dma_start(dma_start),
		.dma_ready(dma_ready),
		.dma_done(dma_done),
		.dma_error(dma_error),
		.load_a0(load_a0),
		.load_a1(load_a1),
		.load_b0(load_b0),
		.load_b1(load_b1),
		.load_bank(load_bank),
		.load_tail(load_tail),
		.row_mask(row_mask),
		.col_mask(col_mask),
		.ctrl_req_valid(ctrl_req_valid),
		.ctrl_req_ready(ctrl_req_ready),
		.ctrl_req_write(ctrl_req_write),
		.ctrl_req_addr(ctrl_req_addr),
		.ctrl_req_data(ctrl_req_data),
		.ctrl_rsp_valid(ctrl_rsp_valid),
		.ctrl_rsp_error(npu_rsp_error),
		.ctrl_rsp_data(npu_rsp_data),
		.ctrl_rsp_ready(ctrl_rsp_ready),
		.result_valid(result_valid),
		.result_ready(result_ready),
		.result_row(result_row),
		.result_col(result_col),
		.result_data(result_data)
	);
	initial _sv2v_0 = 0;
endmodule
module morphcore_argmax (
	clk,
	rst_n,
	clear,
	update,
	score,
	index,
	best_valid,
	best_index
);
	input wire clk;
	input wire rst_n;
	input wire clear;
	input wire update;
	input wire [48:0] score;
	input wire [10:0] index;
	output reg best_valid;
	output reg [10:0] best_index;
	reg [48:0] best_score_q;
	wire higher = ($signed(score[48:24]) > $signed(best_score_q[48:24])) || ((score[48:24] == best_score_q[48:24]) && (score[23:0] > best_score_q[23:0]));
	always @(posedge clk)
		if (!rst_n || clear) begin
			best_valid <= 1'b0;
			best_index <= 1'sb0;
		end
		else if (update && ((!best_valid || higher) || ((score == best_score_q) && (index < best_index)))) begin
			best_valid <= 1'b1;
			best_index <= index;
			best_score_q <= score;
		end
endmodule
module morphcore_requant (
	clk,
	rst_n,
	in_valid,
	in_ready,
	in_acc,
	in_bias,
	in_relu,
	in_multiplier,
	in_shift,
	in_precision,
	out_valid,
	out_ready,
	out_score,
	out_data
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	input wire in_valid;
	output wire in_ready;
	input wire [47:0] in_acc;
	input wire [31:0] in_bias;
	input wire in_relu;
	input wire [15:0] in_multiplier;
	input wire [5:0] in_shift;
	input wire [1:0] in_precision;
	output wire out_valid;
	input wire out_ready;
	output reg [48:0] out_score;
	output reg [15:0] out_data;
	reg [3:0] state_q;
	reg [48:0] acc_q;
	reg [48:0] bias_q;
	reg [48:0] biased_q;
	reg [48:0] magnitude_q;
	reg [64:0] product_q;
	reg [64:0] shifted_q;
	reg [23:0] add_low_q;
	reg carry_q;
	reg relu_q;
	reg negative_q;
	reg round_q;
	reg large_q;
	reg [5:0] shift_guard_q;
	reg [3:0] multiply_bit_q;
	reg [1:0] precision_q;
	reg [16:0] rounded_q;
	wire relu_zero = relu_q && biased_q[48];
	wire [48:0] magnitude_bits = (relu_zero ? 49'b0000000000000000000000000000000000000000000000000 : (biased_q[48] ? ~biased_q : biased_q));
	wire [24:0] bias_low = {1'b0, acc_q[23:0]} + {1'b0, bias_q[23:0]};
	wire [24:0] magnitude_low = {1'b0, magnitude_bits[23:0]} + {24'b000000000000000000000000, biased_q[48] && !relu_zero};
	wire [48:0] addend = (product_q[0] ? magnitude_q : 49'b0000000000000000000000000000000000000000000000000);
	wire [24:0] product_low = {1'b0, product_q[39:16]} + {1'b0, addend[23:0]};
	wire [25:0] product_high = ({1'b0, product_q[64:40]} + {1'b0, addend[48:24]}) + {25'b0000000000000000000000000, carry_q};
	wire [64:0] truncated = (round_q ? shifted_q >> 1 : shifted_q);
	reg [15:0] limit;
	always @(*) begin
		if (_sv2v_0)
			;
		case (precision_q)
			2'd0: limit = (negative_q ? 16'd8 : 16'd7);
			2'd1: limit = (negative_q ? 16'd128 : 16'd127);
			default: limit = (negative_q ? 16'd32768 : 16'd32767);
		endcase
	end
	wire [15:0] clamped = (large_q || (rounded_q > {1'b0, limit}) ? limit : rounded_q[15:0]);
	assign in_ready = rst_n && (state_q == 4'd0);
	assign out_valid = rst_n && (state_q == 4'd11);
	always @(posedge clk)
		if (!rst_n)
			state_q <= 4'd0;
		else
			case (state_q)
				4'd0:
					if (in_valid) begin
						acc_q <= {in_acc[47], in_acc};
						bias_q <= {{17 {in_bias[31]}}, in_bias};
						product_q <= {49'b0000000000000000000000000000000000000000000000000, in_multiplier};
						relu_q <= in_relu;
						precision_q <= in_precision;
						round_q <= in_shift != 0;
						shift_guard_q <= (in_shift == 0 ? 6'd0 : in_shift - 6'd1);
						state_q <= 4'd1;
					end
				4'd1: begin
					{carry_q, biased_q[23:0]} <= bias_low;
					state_q <= 4'd2;
				end
				4'd2: begin
					biased_q[48:24] <= (acc_q[48:24] + bias_q[48:24]) + {24'b000000000000000000000000, carry_q};
					state_q <= 4'd3;
				end
				4'd3: begin
					negative_q <= biased_q[48] && !relu_zero;
					out_score <= (relu_zero ? 49'b0000000000000000000000000000000000000000000000000 : biased_q);
					{carry_q, magnitude_q[23:0]} <= magnitude_low;
					state_q <= 4'd4;
				end
				4'd4: begin
					magnitude_q[48:24] <= magnitude_bits[48:24] + {24'b000000000000000000000000, carry_q};
					multiply_bit_q <= 4'b0000;
					state_q <= 4'd5;
				end
				4'd5: begin
					{carry_q, add_low_q} <= product_low;
					state_q <= 4'd6;
				end
				4'd6: begin
					product_q <= {product_high, add_low_q, product_q[15:1]};
					multiply_bit_q <= multiply_bit_q + 4'd1;
					state_q <= (multiply_bit_q == 4'd15 ? 4'd7 : 4'd5);
				end
				4'd7: begin
					shifted_q <= product_q >> shift_guard_q[2:0];
					state_q <= 4'd8;
				end
				4'd8: begin
					shifted_q <= shifted_q >> {shift_guard_q[5:3], 3'b000};
					state_q <= 4'd9;
				end
				4'd9: begin
					rounded_q <= {1'b0, truncated[15:0]} + {16'b0000000000000000, round_q && shifted_q[0]};
					large_q <= |truncated[64:16];
					state_q <= 4'd10;
				end
				4'd10: begin
					out_data <= (negative_q ? -clamped : clamped);
					state_q <= 4'd11;
				end
				4'd11:
					if (out_ready)
						state_q <= 4'd0;
				default: state_q <= 4'd0;
			endcase
	initial _sv2v_0 = 0;
endmodule
module morphcore_npu_post (
	clk,
	rst_n,
	job_valid,
	job_ready,
	job_busy,
	job_m,
	job_n,
	job_k,
	job_a_base,
	job_b_base,
	job_precision,
	job_multiplier,
	job_shift,
	job_bias,
	job_relu,
	job_argmax,
	job_done,
	job_error,
	class_valid,
	class_index,
	mem_req_valid,
	mem_req_ready,
	mem_req_addr,
	mem_rsp_valid,
	mem_rsp_error,
	mem_rsp_data,
	mem_rsp_ready,
	host_req_valid,
	host_req_write,
	host_req_addr,
	host_req_wdata,
	host_req_wstrb,
	host_req_ready,
	host_rsp_valid,
	host_rsp_ready,
	host_rsp_error,
	host_rsp_rdata
);
	input wire clk;
	input wire rst_n;
	input wire job_valid;
	output wire job_ready;
	output wire job_busy;
	input wire [10:0] job_m;
	input wire [10:0] job_n;
	input wire [9:0] job_k;
	input wire [31:0] job_a_base;
	input wire [31:0] job_b_base;
	input wire [1:0] job_precision;
	input wire [15:0] job_multiplier;
	input wire [5:0] job_shift;
	input wire job_bias;
	input wire job_relu;
	input wire job_argmax;
	output reg job_done;
	output reg job_error;
	output wire class_valid;
	output wire [10:0] class_index;
	output wire mem_req_valid;
	input wire mem_req_ready;
	output wire [31:0] mem_req_addr;
	input wire mem_rsp_valid;
	input wire mem_rsp_error;
	input wire [31:0] mem_rsp_data;
	output wire mem_rsp_ready;
	input wire host_req_valid;
	input wire host_req_write;
	input wire [7:0] host_req_addr;
	input wire [31:0] host_req_wdata;
	input wire [3:0] host_req_wstrb;
	output wire host_req_ready;
	output wire host_rsp_valid;
	input wire host_rsp_ready;
	output reg host_rsp_error;
	output reg [31:0] host_rsp_rdata;
	reg [3:0] state_q;
	reg [10:0] m_q;
	reg [10:0] n_q;
	reg [9:0] k_q;
	reg [31:0] a_base_q;
	reg [31:0] b_base_q;
	reg [1:0] precision_q;
	reg [15:0] multiplier_q;
	reg [5:0] shift_q;
	reg bias_enable_q;
	reg relu_q;
	reg argmax_q;
	reg [31:0] bias_q;
	reg [7:0] rows_remaining_q;
	reg [7:0] words_used_q;
	reg [7:0] row_words_q;
	reg [7:0] output_word_q;
	reg [7:0] stride_scan_q;
	reg [7:0] row_scan_q;
	reg [3:0] address_steps_q;
	reg [3:0] low_nibble_q;
	reg [3:0] write_mask_q;
	reg [31:0] write_data_q;
	wire gemm_job_ready;
	wire gemm_job_done;
	wire gemm_job_error;
	wire raw_valid;
	wire [10:0] raw_row;
	wire [10:0] raw_col;
	wire [47:0] raw_data;
	wire scratch_req_ready;
	wire scratch_rsp_valid;
	wire scratch_rsp_error;
	wire [31:0] scratch_rsp_data;
	wire quant_in_ready;
	wire quant_out_valid;
	wire [48:0] quant_score;
	wire [15:0] quant_data;
	wire gemm_start_valid = state_q == 4'd3;
	wire quant_start_valid = state_q == 4'd7;
	wire quant_result_ready = (state_q == 4'd8) && (address_steps_q == 0);
	wire best_valid;
	wire [10:0] best_index;
	wire is_int4 = precision_q == 2'd0;
	wire is_int8 = precision_q == 2'd1;
	wire [10:0] last_col = n_q - 11'd1;
	wire [9:0] words_per_row = (is_int4 ? {2'b00, last_col[10:3]} : (is_int8 ? {1'b0, last_col[10:2]} : last_col[10:1])) + 10'd1;
	wire [8:0] next_words_used = {1'b0, words_used_q} + {1'b0, row_words_q};
	wire [7:0] col_word = (is_int4 ? raw_col[10:3] : (is_int8 ? raw_col[9:2] : raw_col[8:1]));
	wire save_nibble = (is_int4 && !raw_col[0]) && (raw_col != last_col);
	wire [7:0] int4_pair = (raw_col[0] ? {quant_data[3:0], low_nibble_q} : {4'b0000, quant_data[3:0]});
	wire [1:0] byte_lane = (is_int4 ? raw_col[2:1] : raw_col[1:0]);
	wire store_done = (state_q == 4'd10) && scratch_rsp_valid;
	wire quant_fire = ((state_q == 4'd8) && quant_out_valid) && (address_steps_q == 0);
	wire raw_ready = ((state_q == 4'd11) || store_done) || (quant_fire && save_nibble);
	wire host_address_ok = host_req_addr >= 8'd8;
	wire host_select = (((state_q == 4'd0) && !job_valid) && host_req_valid) && host_address_ok;
	wire scratch_req_valid = (host_select || (state_q == 4'd5)) || (state_q == 4'd9);
	wire scratch_req_write = (host_select && host_req_write) || (state_q == 4'd9);
	wire [7:0] scratch_req_word = (host_select ? host_req_addr : (state_q == 4'd5 ? 8'hff - raw_col[7:0] : output_word_q));
	wire [31:0] scratch_req_data = (host_select ? host_req_wdata : write_data_q);
	wire [3:0] scratch_req_strb = (host_select ? host_req_wstrb : write_mask_q);
	wire scratch_rsp_ready = ((state_q == 4'd12) || (state_q == 4'd6)) || (state_q == 4'd10);
	assign job_ready = rst_n && (state_q == 4'd0);
	assign job_busy = rst_n && !(((state_q == 4'd0) || (state_q == 4'd12)) || (state_q == 4'd13));
	assign class_valid = (job_done && argmax_q) && best_valid;
	assign class_index = (class_valid ? best_index : 11'b00000000000);
	assign host_req_ready = ((rst_n && (state_q == 4'd0)) && !job_valid) && (!host_address_ok || scratch_req_ready);
	assign host_rsp_valid = rst_n && (state_q == 4'd13);
	morphcore_npu_gemm_core #(.SCRATCH_PORT(1'b1)) u_gemm(
		.clk(clk),
		.rst_n(rst_n),
		.job_valid(gemm_start_valid),
		.job_ready(gemm_job_ready),
		.job_busy(),
		.job_m(m_q),
		.job_n(n_q),
		.job_k(k_q),
		.job_a_base(a_base_q),
		.job_b_base(b_base_q),
		.job_done(gemm_job_done),
		.job_error(gemm_job_error),
		.mem_req_valid(mem_req_valid),
		.mem_req_ready(mem_req_ready),
		.mem_req_addr(mem_req_addr),
		.mem_rsp_valid(mem_rsp_valid),
		.mem_rsp_error(mem_rsp_error),
		.mem_rsp_data(mem_rsp_data),
		.mem_rsp_ready(mem_rsp_ready),
		.result_valid(raw_valid),
		.result_ready(raw_ready),
		.result_row(raw_row),
		.result_col(raw_col),
		.result_data(raw_data),
		.scratch_req_valid(scratch_req_valid),
		.scratch_req_ready(scratch_req_ready),
		.scratch_req_write(scratch_req_write),
		.scratch_req_word(scratch_req_word),
		.scratch_req_data(scratch_req_data),
		.scratch_req_strb(scratch_req_strb),
		.scratch_rsp_valid(scratch_rsp_valid),
		.scratch_rsp_data(scratch_rsp_data),
		.scratch_rsp_ready(scratch_rsp_ready),
		.scratch_rsp_error(scratch_rsp_error)
	);
	morphcore_requant u_requant(
		.clk(clk),
		.rst_n(rst_n),
		.in_valid(quant_start_valid),
		.in_ready(quant_in_ready),
		.in_acc(raw_data),
		.in_bias(bias_q),
		.in_relu(relu_q),
		.in_multiplier(multiplier_q),
		.in_shift(shift_q),
		.in_precision(precision_q),
		.out_valid(quant_out_valid),
		.out_ready(quant_result_ready),
		.out_score(quant_score),
		.out_data(quant_data)
	);
	morphcore_argmax u_argmax(
		.clk(clk),
		.rst_n(rst_n),
		.clear(job_ready && job_valid),
		.update(quant_fire && argmax_q),
		.score(quant_score),
		.index(raw_col),
		.best_valid(best_valid),
		.best_index(best_index)
	);
	always @(posedge clk)
		if (!rst_n) begin
			state_q <= 4'd0;
			job_done <= 1'b0;
			job_error <= 1'b0;
			argmax_q <= 1'b0;
			address_steps_q <= 4'b0000;
		end
		else begin
			if (address_steps_q != 0) begin
				if (row_scan_q[0])
					output_word_q <= output_word_q + stride_scan_q;
				stride_scan_q <= stride_scan_q << 1;
				row_scan_q <= row_scan_q >> 1;
				address_steps_q <= address_steps_q - 4'd1;
			end
			case (state_q)
				4'd0:
					if (job_valid) begin
						m_q <= job_m;
						n_q <= job_n;
						k_q <= job_k;
						a_base_q <= job_a_base;
						b_base_q <= job_b_base;
						precision_q <= job_precision;
						multiplier_q <= job_multiplier;
						shift_q <= job_shift;
						bias_enable_q <= job_bias;
						relu_q <= job_relu;
						argmax_q <= job_argmax;
						job_done <= 1'b0;
						job_error <= 1'b0;
						state_q <= 4'd1;
					end
					else if (host_req_valid && host_req_ready) begin
						if (host_address_ok)
							state_q <= 4'd12;
						else begin
							host_rsp_rdata <= 1'sb0;
							host_rsp_error <= 1'b1;
							state_q <= 4'd13;
						end
					end
				4'd1:
					if ((((((((((((m_q == 0) || (m_q > 11'd248)) || (n_q == 0)) || (n_q > 11'd1024)) || (k_q == 0)) || (k_q > 10'd784)) || (a_base_q[1:0] != 0)) || (b_base_q[1:0] != 0)) || (precision_q == 2'd3)) || (words_per_row > 10'd248)) || (bias_enable_q && (n_q >= 11'd248))) || (argmax_q && (m_q != 1))) begin
						job_error <= 1'b1;
						state_q <= 4'd0;
					end
					else begin
						rows_remaining_q <= m_q[7:0];
						words_used_q <= (bias_enable_q ? n_q[7:0] : 8'b00000000);
						row_words_q <= words_per_row[7:0];
						state_q <= 4'd2;
					end
				4'd2:
					if (next_words_used > 9'd248) begin
						job_error <= 1'b1;
						state_q <= 4'd0;
					end
					else begin
						words_used_q <= next_words_used[7:0];
						rows_remaining_q <= rows_remaining_q - 8'd1;
						if (rows_remaining_q == 8'd1)
							state_q <= 4'd3;
					end
				4'd3:
					if (gemm_job_ready)
						state_q <= 4'd4;
				4'd4:
					if (gemm_job_error || gemm_job_done) begin
						job_error <= gemm_job_error;
						job_done <= gemm_job_done;
						state_q <= 4'd0;
					end
					else if (raw_valid) begin
						output_word_q <= 8'd8 + col_word;
						stride_scan_q <= row_words_q;
						row_scan_q <= raw_row[7:0];
						address_steps_q <= 4'd8;
						bias_q <= 1'sb0;
						state_q <= (bias_enable_q ? 4'd5 : 4'd7);
					end
				4'd5:
					if (scratch_req_ready)
						state_q <= 4'd6;
				4'd6:
					if (scratch_rsp_valid) begin
						bias_q <= scratch_rsp_data;
						state_q <= (scratch_rsp_error ? 4'd11 : 4'd7);
					end
				4'd7:
					if (quant_in_ready)
						state_q <= 4'd8;
				4'd8:
					if (quant_fire) begin
						if (save_nibble) begin
							low_nibble_q <= quant_data[3:0];
							state_q <= 4'd4;
						end
						else begin
							if (is_int4 || is_int8) begin
								write_data_q <= {24'b000000000000000000000000, (is_int4 ? int4_pair : quant_data[7:0])} << {byte_lane, 3'b000};
								write_mask_q <= (byte_lane == 0 ? 4'b1111 : 4'b0001 << byte_lane);
							end
							else begin
								write_data_q <= (raw_col[0] ? {quant_data, 16'b0000000000000000} : {16'b0000000000000000, quant_data});
								write_mask_q <= (raw_col[0] ? 4'b1100 : 4'b1111);
							end
							state_q <= 4'd9;
						end
					end
				4'd9:
					if (scratch_req_ready)
						state_q <= 4'd10;
				4'd10:
					if (scratch_rsp_valid)
						state_q <= (scratch_rsp_error ? 4'd11 : 4'd4);
				4'd11:
					if (gemm_job_done || gemm_job_error) begin
						job_error <= 1'b1;
						state_q <= 4'd0;
					end
				4'd12:
					if (scratch_rsp_valid) begin
						host_rsp_rdata <= scratch_rsp_data;
						host_rsp_error <= scratch_rsp_error;
						state_q <= 4'd13;
					end
				4'd13:
					if (host_rsp_ready)
						state_q <= 4'd0;
				default: state_q <= 4'd0;
			endcase
		end
endmodule
module morphcore_conv_fetch (
	clk,
	rst_n,
	kernel3,
	stride2,
	pad,
	height,
	width,
	out_width,
	cin,
	terms,
	cout,
	positions,
	input_base,
	weight_base,
	gemm_req_valid,
	gemm_req_ready,
	gemm_req_addr,
	gemm_rsp_valid,
	gemm_rsp_ready,
	gemm_rsp_data,
	gemm_rsp_error,
	mem_req_valid,
	mem_req_ready,
	mem_req_addr,
	mem_rsp_valid,
	mem_rsp_error,
	mem_rsp_data,
	mem_rsp_ready
);
	input wire clk;
	input wire rst_n;
	input wire kernel3;
	input wire stride2;
	input wire pad;
	input wire [7:0] height;
	input wire [7:0] width;
	input wire [7:0] out_width;
	input wire [9:0] cin;
	input wire [9:0] terms;
	input wire [10:0] cout;
	input wire [10:0] positions;
	input wire [31:0] input_base;
	input wire [31:0] weight_base;
	input wire gemm_req_valid;
	output wire gemm_req_ready;
	input wire [31:0] gemm_req_addr;
	output wire gemm_rsp_valid;
	input wire gemm_rsp_ready;
	output reg [31:0] gemm_rsp_data;
	output reg gemm_rsp_error;
	output wire mem_req_valid;
	input wire mem_req_ready;
	output wire [31:0] mem_req_addr;
	input wire mem_rsp_valid;
	input wire mem_rsp_error;
	input wire [31:0] mem_rsp_data;
	output wire mem_rsp_ready;
	reg [3:0] state_q;
	reg weight_q;
	reg [1:0] lane_q;
	reg [1:0] ky_q;
	reg [1:0] kx_q;
	reg [10:0] first_index_q;
	reg [9:0] term_q;
	reg [9:0] channel_q;
	reg [31:0] byte_address_q;
	reg [17:0] division_q;
	reg [9:0] rem_q;
	reg [9:0] divisor_q;
	reg [4:0] remaining_q;
	wire [10:0] trial = {rem_q, division_q[17]};
	wire quotient_bit = trial >= {1'b0, divisor_q};
	function automatic [9:0] sv2v_cast_10;
		input reg [9:0] inp;
		sv2v_cast_10 = inp;
	endfunction
	wire [9:0] remainder_next = (quotient_bit ? sv2v_cast_10(trial - {1'b0, divisor_q}) : trial[9:0]);
	wire [17:0] quotient_next = {division_q[16:0], quotient_bit};
	wire [10:0] index = first_index_q + {9'b000000000, lane_q};
	wire signed [10:0] output_y = $signed({1'b0, division_q[9:0]});
	wire signed [10:0] output_x = $signed({1'b0, rem_q});
	wire signed [10:0] input_y = ((stride2 ? output_y <<< 1 : output_y) + $signed({9'b000000000, ky_q})) - $signed({10'b0000000000, pad});
	wire signed [10:0] input_x = ((stride2 ? output_x <<< 1 : output_x) + $signed({9'b000000000, kx_q})) - $signed({10'b0000000000, pad});
	wire inside_image = (((input_y >= 0) && (input_y < $signed({3'b000, height}))) && (input_x >= 0)) && (input_x < $signed({3'b000, width}));
	reg [7:0] pixel_y_q;
	reg [7:0] pixel_x_q;
	reg [15:0] row_offset_q;
	reg [15:0] position_q;
	reg [25:0] product_q;
	reg [25:0] offset_q;
	assign gemm_req_ready = rst_n && (state_q == 4'd0);
	assign gemm_rsp_valid = rst_n && (state_q == 4'd13);
	assign mem_req_valid = rst_n && (state_q == 4'd11);
	assign mem_req_addr = {byte_address_q[31:2], 2'b00};
	assign mem_rsp_ready = rst_n && (state_q == 4'd12);
	task automatic divide;
		input [17:0] numerator;
		input [9:0] denominator;
		begin
			division_q <= numerator;
			divisor_q <= denominator;
			rem_q <= 1'sb0;
			remaining_q <= 5'd18;
		end
	endtask
	task automatic next_lane;
		begin
			lane_q <= lane_q + 2'd1;
			state_q <= (lane_q == 2'd3 ? 4'd13 : 4'd3);
		end
	endtask
	function automatic [1:0] sv2v_cast_2;
		input reg [1:0] inp;
		sv2v_cast_2 = inp;
	endfunction
	function automatic [15:0] sv2v_cast_16;
		input reg [15:0] inp;
		sv2v_cast_16 = inp;
	endfunction
	function automatic [25:0] sv2v_cast_26;
		input reg [25:0] inp;
		sv2v_cast_26 = inp;
	endfunction
	always @(posedge clk)
		if (!rst_n)
			state_q <= 4'd0;
		else
			case (state_q)
				4'd0:
					if (gemm_req_valid) begin
						weight_q <= gemm_req_addr[31];
						lane_q <= 1'sb0;
						gemm_rsp_data <= 1'sb0;
						gemm_rsp_error <= 1'b0;
						divide(gemm_req_addr[19:2], terms);
						state_q <= 4'd1;
					end
				4'd1, 4'd2, 4'd4: begin
					division_q <= quotient_next;
					rem_q <= remainder_next;
					remaining_q <= remaining_q - 5'd1;
					if (remaining_q == 5'd1)
						case (state_q)
							4'd1: begin
								first_index_q <= {quotient_next[8:0], 2'b00};
								term_q <= remainder_next;
								if (!weight_q && kernel3) begin
									divide({8'b00000000, remainder_next}, cin);
									state_q <= 4'd2;
								end
								else begin
									ky_q <= 0;
									kx_q <= 0;
									channel_q <= remainder_next;
									state_q <= 4'd3;
								end
							end
							4'd2: begin
								ky_q <= sv2v_cast_2(quotient_next[3:0] / 4'd3);
								kx_q <= sv2v_cast_2(quotient_next[3:0] % 4'd3);
								channel_q <= remainder_next;
								state_q <= 4'd3;
							end
							default: state_q <= 4'd5;
						endcase
				end
				4'd3:
					if (weight_q && (index < cout)) begin
						position_q <= {6'd0, term_q};
						state_q <= 4'd8;
					end
					else if (!weight_q && (index < positions)) begin
						divide({7'b0000000, index}, {2'b00, out_width});
						state_q <= 4'd4;
					end
					else
						next_lane;
				4'd5:
					if (inside_image) begin
						pixel_y_q <= input_y[7:0];
						pixel_x_q <= input_x[7:0];
						state_q <= 4'd6;
					end
					else
						next_lane;
				4'd6: begin
					row_offset_q <= sv2v_cast_16(pixel_y_q) * width;
					state_q <= 4'd7;
				end
				4'd7: begin
					position_q <= row_offset_q + {8'd0, pixel_x_q};
					state_q <= 4'd8;
				end
				4'd8: begin
					product_q <= sv2v_cast_26(position_q) * (weight_q ? cout : {1'b0, cin});
					state_q <= 4'd9;
				end
				4'd9: begin
					offset_q <= product_q + (weight_q ? {15'd0, index} : {16'd0, channel_q});
					state_q <= 4'd10;
				end
				4'd10: begin
					byte_address_q <= (weight_q ? weight_base : input_base) + {6'd0, offset_q};
					state_q <= 4'd11;
				end
				4'd11:
					if (mem_req_ready)
						state_q <= 4'd12;
				4'd12:
					if (mem_rsp_valid) begin
						if (mem_rsp_error) begin
							gemm_rsp_error <= 1'b1;
							state_q <= 4'd13;
						end
						else begin
							gemm_rsp_data[8 * lane_q+:8] <= mem_rsp_data[8 * byte_address_q[1:0]+:8];
							next_lane;
						end
					end
				4'd13:
					if (gemm_rsp_ready)
						state_q <= 4'd0;
				default: state_q <= 4'd0;
			endcase
endmodule
module morphcore_pool2d (
	clk,
	rst_n,
	start,
	average,
	width,
	out_height,
	out_width,
	channels,
	input_base,
	done,
	error,
	mem_req_valid,
	mem_req_ready,
	mem_req_addr,
	mem_rsp_valid,
	mem_rsp_error,
	mem_rsp_data,
	mem_rsp_ready,
	store_valid,
	store_ready,
	store_word,
	store_data,
	store_rsp_valid,
	store_rsp_error,
	store_rsp_ready
);
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire average;
	input wire [7:0] width;
	input wire [7:0] out_height;
	input wire [7:0] out_width;
	input wire [9:0] channels;
	input wire [31:0] input_base;
	output reg done;
	output reg error;
	output wire mem_req_valid;
	input wire mem_req_ready;
	output wire [31:0] mem_req_addr;
	input wire mem_rsp_valid;
	input wire mem_rsp_error;
	input wire [31:0] mem_rsp_data;
	output wire mem_rsp_ready;
	output wire store_valid;
	input wire store_ready;
	output reg [7:0] store_word;
	output reg [31:0] store_data;
	input wire store_rsp_valid;
	input wire store_rsp_error;
	output wire store_rsp_ready;
	reg [2:0] state_q;
	reg [7:0] row_q;
	reg [7:0] col_q;
	reg [9:0] channel_q;
	reg [1:0] tap_q;
	reg [31:0] address_q;
	reg signed [9:0] sum_q;
	reg signed [7:0] max_q;
	reg [17:0] row_stride_q;
	reg [31:0] row_base_q;
	reg [31:0] pixel_base_q;
	reg [31:0] tap_x_q;
	reg [31:0] tap_base_q;
	wire [31:0] next_row_base = row_base_q + {13'd0, row_stride_q, 1'b0};
	wire signed [7:0] sample = mem_rsp_data[8 * address_q[1:0]+:8];
	wire signed [9:0] next_sum = sum_q + {{2 {sample[7]}}, sample};
	wire signed [7:0] next_max = (sample > max_q ? sample : max_q);
	wire [9:0] magnitude = (next_sum[9] ? -next_sum : next_sum);
	function automatic [7:0] sv2v_cast_8;
		input reg [7:0] inp;
		sv2v_cast_8 = inp;
	endfunction
	wire [7:0] mean_magnitude = sv2v_cast_8((magnitude + 10'd2) >> 2);
	wire [7:0] result = (average ? (next_sum[9] ? -mean_magnitude : mean_magnitude) : next_max);
	wire last_channel = (channel_q + 10'd1) == channels;
	wire last_pixel = ((col_q + 8'd1) == out_width) && ((row_q + 8'd1) == out_height);
	assign mem_req_valid = rst_n && (state_q == 3'd4);
	assign mem_req_addr = {address_q[31:2], 2'b00};
	assign mem_rsp_ready = rst_n && (state_q == 3'd5);
	assign store_valid = rst_n && (state_q == 3'd6);
	assign store_rsp_ready = rst_n && (state_q == 3'd7);
	function automatic [17:0] sv2v_cast_18;
		input reg [17:0] inp;
		sv2v_cast_18 = inp;
	endfunction
	always @(posedge clk) begin
		done <= 1'b0;
		error <= 1'b0;
		if (!rst_n)
			state_q <= 3'd0;
		else
			case (state_q)
				3'd0:
					if (start) begin
						row_base_q <= input_base;
						pixel_base_q <= input_base;
						row_stride_q <= sv2v_cast_18(width) * channels;
						row_q <= 0;
						col_q <= 0;
						channel_q <= 0;
						tap_q <= 0;
						sum_q <= 0;
						max_q <= 8'sh80;
						store_word <= 8'd8;
						store_data <= 0;
						state_q <= 3'd1;
					end
				3'd1: begin
					tap_x_q <= pixel_base_q + (tap_q[0] ? {22'd0, channels} : 32'd0);
					state_q <= 3'd2;
				end
				3'd2: begin
					tap_base_q <= tap_x_q + (tap_q[1] ? {14'd0, row_stride_q} : 32'd0);
					state_q <= 3'd3;
				end
				3'd3: begin
					address_q <= tap_base_q + {22'd0, channel_q};
					state_q <= 3'd4;
				end
				3'd4:
					if (mem_req_ready)
						state_q <= 3'd5;
				3'd5:
					if (mem_rsp_valid) begin
						if (mem_rsp_error) begin
							error <= 1'b1;
							state_q <= 3'd0;
						end
						else begin
							tap_q <= tap_q + 2'd1;
							if (tap_q == 2'd3) begin
								sum_q <= 0;
								max_q <= 8'sh80;
								store_data[8 * channel_q[1:0]+:8] <= result;
								if ((channel_q[1:0] == 2'd3) || last_channel)
									state_q <= 3'd6;
								else begin
									channel_q <= channel_q + 10'd1;
									state_q <= 3'd1;
								end
							end
							else begin
								sum_q <= next_sum;
								max_q <= next_max;
								state_q <= 3'd1;
							end
						end
					end
				3'd6:
					if (store_ready)
						state_q <= 3'd7;
				3'd7:
					if (store_rsp_valid) begin
						if (store_rsp_error || (last_channel && last_pixel)) begin
							error <= store_rsp_error;
							done <= !store_rsp_error;
							state_q <= 3'd0;
						end
						else begin
							store_word <= store_word + 8'd1;
							store_data <= 0;
							if (last_channel) begin
								channel_q <= 0;
								if ((col_q + 8'd1) == out_width) begin
									col_q <= 0;
									row_q <= row_q + 8'd1;
									row_base_q <= next_row_base;
									pixel_base_q <= next_row_base;
								end
								else begin
									col_q <= col_q + 8'd1;
									pixel_base_q <= pixel_base_q + {21'd0, channels, 1'b0};
								end
							end
							else
								channel_q <= channel_q + 10'd1;
							state_q <= 3'd1;
						end
					end
				default: state_q <= 3'd0;
			endcase
	end
endmodule
module morphcore_npu_operator (
	clk,
	rst_n,
	job_valid,
	job_ready,
	job_busy,
	job_done,
	job_error,
	job_op,
	job_precision,
	job_m,
	job_n,
	job_k,
	job_argmax,
	class_valid,
	class_index,
	job_h,
	job_w,
	job_cin,
	job_cout,
	job_stride2,
	job_pad,
	job_bias,
	job_relu,
	job_multiplier,
	job_shift,
	job_input_base,
	job_weight_base,
	output_h,
	output_w,
	mem_req_valid,
	mem_req_ready,
	mem_req_addr,
	mem_rsp_valid,
	mem_rsp_error,
	mem_rsp_data,
	mem_rsp_ready,
	host_req_valid,
	host_req_write,
	host_req_addr,
	host_req_wdata,
	host_req_wstrb,
	host_req_ready,
	host_rsp_valid,
	host_rsp_error,
	host_rsp_ready,
	host_rsp_rdata
);
	input wire clk;
	input wire rst_n;
	input wire job_valid;
	output wire job_ready;
	output wire job_busy;
	output reg job_done;
	output reg job_error;
	input wire [2:0] job_op;
	input wire [1:0] job_precision;
	input wire [10:0] job_m;
	input wire [10:0] job_n;
	input wire [9:0] job_k;
	input wire job_argmax;
	output wire class_valid;
	output wire [10:0] class_index;
	input wire [7:0] job_h;
	input wire [7:0] job_w;
	input wire [9:0] job_cin;
	input wire [10:0] job_cout;
	input wire job_stride2;
	input wire job_pad;
	input wire job_bias;
	input wire job_relu;
	input wire [15:0] job_multiplier;
	input wire [5:0] job_shift;
	input wire [31:0] job_input_base;
	input wire [31:0] job_weight_base;
	output reg [10:0] output_h;
	output reg [10:0] output_w;
	output wire mem_req_valid;
	input wire mem_req_ready;
	output wire [31:0] mem_req_addr;
	input wire mem_rsp_valid;
	input wire mem_rsp_error;
	input wire [31:0] mem_rsp_data;
	output wire mem_rsp_ready;
	input wire host_req_valid;
	input wire host_req_write;
	input wire [7:0] host_req_addr;
	input wire [31:0] host_req_wdata;
	input wire [3:0] host_req_wstrb;
	output wire host_req_ready;
	output wire host_rsp_valid;
	output wire host_rsp_error;
	input wire host_rsp_ready;
	output wire [31:0] host_rsp_rdata;
	reg [3:0] state_q;
	reg [2:0] op_q;
	reg [1:0] precision_q;
	reg [10:0] m_q;
	reg [10:0] n_q;
	reg [9:0] k_q;
	reg argmax_q;
	reg [7:0] height_q;
	reg [7:0] width_q;
	reg [9:0] cin_q;
	reg [9:0] terms_q;
	reg [10:0] cout_q;
	reg [10:0] positions_q;
	reg stride2_q;
	reg pad_q;
	reg bias_q;
	reg relu_q;
	reg [15:0] multiplier_q;
	reg [5:0] shift_q;
	reg [31:0] input_base_q;
	reg [31:0] weight_base_q;
	wire gemm = op_q == 3'd4;
	wire pooling = !op_q[2] && op_q[1];
	wire kernel3 = op_q == 3'd1;
	wire average = op_q == 3'd3;
	wire [9:0] kernel_width = (pooling ? 10'd2 : (kernel3 ? 10'd3 : 10'd1));
	wire [9:0] padding = (pad_q ? 10'd2 : 10'd0);
	wire [9:0] height_with_pad = {2'b00, height_q} + padding;
	wire [9:0] width_with_pad = {2'b00, width_q} + padding;
	wire [9:0] h_extent = height_with_pad - kernel_width;
	wire [9:0] w_extent = width_with_pad - kernel_width;
	function automatic [7:0] sv2v_cast_8;
		input reg [7:0] inp;
		sv2v_cast_8 = inp;
	endfunction
	wire [7:0] result_height = sv2v_cast_8((stride2_q ? h_extent >> 1 : h_extent) + 10'd1);
	wire [7:0] result_width = sv2v_cast_8((stride2_q ? w_extent >> 1 : w_extent) + 10'd1);
	reg [7:0] result_height_q;
	reg [7:0] result_width_q;
	reg [15:0] spatial_size_q;
	reg [15:0] positions_full_q;
	reg [13:0] term_count_q;
	reg [25:0] input_bytes_q;
	reg [24:0] weight_bytes_q;
	reg [26:0] output_words_q;
	reg input_overflow_q;
	reg weight_overflow_q;
	wire [13:0] term_count = (kernel3 ? ({4'b0000, cin_q} << 3) + {4'b0000, cin_q} : {4'b0000, cin_q});
	wire [10:0] words_per_position = (precision_q == 2'd0 ? (cout_q + 11'd7) >> 3 : (precision_q == 2'd1 ? (cout_q + 11'd3) >> 2 : (cout_q + 11'd1) >> 1));
	wire [32:0] input_end = ({1'b0, input_base_q} + {7'b0000000, input_bytes_q}) - 33'd1;
	wire [32:0] weight_end = ({1'b0, weight_base_q} + {8'b00000000, weight_bytes_q}) - 33'd1;
	wire pool_config_ok = ((((stride2_q && !pad_q) && !bias_q) && !relu_q) && (precision_q == 2'd1)) && (cout_q == {1'b0, cin_q});
	wire conv_config_ok = (((kernel3 || !pad_q) && (precision_q < 2'd3)) && (term_count_q <= 14'd784)) && !weight_overflow_q;
	wire cnn_ok = (((((((((((!op_q[2] && !argmax_q) && (height_q != 0)) && (width_q != 0)) && (cin_q != 0)) && (cout_q != 0)) && (cout_q <= 11'd1024)) && (height_with_pad >= kernel_width)) && (width_with_pad >= kernel_width)) && (positions_full_q != 0)) && (output_words_q <= 27'd248)) && !input_overflow_q) && (pooling ? pool_config_ok : conv_config_ok);
	wire task_ok = (gemm ? !stride2_q && !pad_q : cnn_ok);
	wire start_conv = state_q == 4'd5;
	wire [10:0] post_m = (gemm ? m_q : positions_q);
	wire [10:0] post_n = (gemm ? n_q : cout_q);
	wire [9:0] post_k = (gemm ? k_q : terms_q);
	wire [31:0] post_a_base = (gemm ? input_base_q : 32'd0);
	wire [31:0] post_b_base = (gemm ? weight_base_q : 32'h80000000);
	wire post_argmax = gemm && argmax_q;
	wire start_pool = state_q == 4'd7;
	wire pool_active = state_q == 4'd8;
	wire host_active = (state_q == 4'd0) && !job_valid;
	wire post_ready;
	wire post_done;
	wire post_error;
	wire post_class_valid;
	wire [10:0] post_class_index;
	wire post_req_valid;
	wire post_req_ready;
	wire post_rsp_valid;
	wire post_rsp_ready;
	wire post_rsp_error;
	wire [31:0] post_req_addr;
	wire [31:0] post_rsp_data;
	wire fetch_gemm_req_ready;
	wire fetch_gemm_rsp_valid;
	wire fetch_gemm_rsp_error;
	wire [31:0] fetch_gemm_rsp_data;
	wire fetch_gemm_req_valid = !gemm && post_req_valid;
	wire fetch_gemm_rsp_ready = !gemm && post_rsp_ready;
	wire fetch_req_valid;
	wire fetch_rsp_ready;
	wire [31:0] fetch_addr;
	wire pool_mem_valid;
	wire pool_mem_rsp_ready;
	wire pool_done;
	wire pool_error;
	wire [31:0] pool_addr;
	wire pool_store_valid;
	wire pool_store_rsp_ready;
	wire [7:0] pool_store_word;
	wire [31:0] pool_store_data;
	wire sram_req_ready;
	wire sram_rsp_valid;
	wire post_host_valid = (pool_active ? pool_store_valid : host_active && host_req_valid);
	wire post_host_write = (pool_active ? 1'b1 : host_req_write);
	wire [7:0] post_host_addr = (pool_active ? pool_store_word : host_req_addr);
	wire [31:0] post_host_wdata = (pool_active ? pool_store_data : host_req_wdata);
	wire [3:0] post_host_strb = (pool_active ? 4'hf : host_req_wstrb);
	wire post_host_rsp_ready = (pool_active ? pool_store_rsp_ready : (state_q == 4'd0) && host_rsp_ready);
	assign job_ready = (state_q == 4'd0) && post_ready;
	assign job_busy = rst_n && (state_q != 4'd0);
	assign host_req_ready = host_active && sram_req_ready;
	assign host_rsp_valid = (state_q == 4'd0) && sram_rsp_valid;
	assign mem_req_valid = (pool_active ? pool_mem_valid : (gemm ? post_req_valid : fetch_req_valid));
	assign mem_req_addr = (pool_active ? pool_addr : (gemm ? post_req_addr : fetch_addr));
	assign mem_rsp_ready = (pool_active ? pool_mem_rsp_ready : (gemm ? post_rsp_ready : fetch_rsp_ready));
	assign post_req_ready = (gemm ? mem_req_ready : fetch_gemm_req_ready);
	assign post_rsp_valid = (gemm ? mem_rsp_valid : fetch_gemm_rsp_valid);
	assign post_rsp_data = (gemm ? mem_rsp_data : fetch_gemm_rsp_data);
	assign post_rsp_error = (gemm ? mem_rsp_error : fetch_gemm_rsp_error);
	assign class_valid = (job_done && gemm) && post_class_valid;
	assign class_index = (class_valid ? post_class_index : 11'b00000000000);
	morphcore_npu_post u_post(
		.clk(clk),
		.rst_n(rst_n),
		.job_valid(start_conv),
		.job_ready(post_ready),
		.job_busy(),
		.job_m(post_m),
		.job_n(post_n),
		.job_k(post_k),
		.job_a_base(post_a_base),
		.job_b_base(post_b_base),
		.job_precision(precision_q),
		.job_multiplier(multiplier_q),
		.job_shift(shift_q),
		.job_bias(bias_q),
		.job_relu(relu_q),
		.job_argmax(post_argmax),
		.job_done(post_done),
		.job_error(post_error),
		.class_valid(post_class_valid),
		.class_index(post_class_index),
		.mem_req_valid(post_req_valid),
		.mem_req_ready(post_req_ready),
		.mem_req_addr(post_req_addr),
		.mem_rsp_valid(post_rsp_valid),
		.mem_rsp_error(post_rsp_error),
		.mem_rsp_data(post_rsp_data),
		.mem_rsp_ready(post_rsp_ready),
		.host_req_valid(post_host_valid),
		.host_req_write(post_host_write),
		.host_req_addr(post_host_addr),
		.host_req_wdata(post_host_wdata),
		.host_req_wstrb(post_host_strb),
		.host_req_ready(sram_req_ready),
		.host_rsp_valid(sram_rsp_valid),
		.host_rsp_ready(post_host_rsp_ready),
		.host_rsp_error(host_rsp_error),
		.host_rsp_rdata(host_rsp_rdata)
	);
	morphcore_conv_fetch u_fetch(
		.clk(clk),
		.rst_n(rst_n),
		.kernel3(kernel3),
		.stride2(stride2_q),
		.pad(pad_q),
		.height(height_q),
		.width(width_q),
		.out_width(output_w[7:0]),
		.cin(cin_q),
		.terms(terms_q),
		.cout(cout_q),
		.positions(positions_q),
		.input_base(input_base_q),
		.weight_base(weight_base_q),
		.gemm_req_valid(fetch_gemm_req_valid),
		.gemm_req_ready(fetch_gemm_req_ready),
		.gemm_req_addr(post_req_addr),
		.gemm_rsp_valid(fetch_gemm_rsp_valid),
		.gemm_rsp_ready(fetch_gemm_rsp_ready),
		.gemm_rsp_data(fetch_gemm_rsp_data),
		.gemm_rsp_error(fetch_gemm_rsp_error),
		.mem_req_valid(fetch_req_valid),
		.mem_req_ready(mem_req_ready),
		.mem_req_addr(fetch_addr),
		.mem_rsp_valid(mem_rsp_valid),
		.mem_rsp_error(mem_rsp_error),
		.mem_rsp_data(mem_rsp_data),
		.mem_rsp_ready(fetch_rsp_ready)
	);
	morphcore_pool2d u_pool(
		.clk(clk),
		.rst_n(rst_n),
		.start(start_pool),
		.average(average),
		.width(width_q),
		.out_height(output_h[7:0]),
		.out_width(output_w[7:0]),
		.channels(cin_q),
		.input_base(input_base_q),
		.done(pool_done),
		.error(pool_error),
		.mem_req_valid(pool_mem_valid),
		.mem_req_ready(mem_req_ready),
		.mem_req_addr(pool_addr),
		.mem_rsp_valid(mem_rsp_valid),
		.mem_rsp_error(mem_rsp_error),
		.mem_rsp_data(mem_rsp_data),
		.mem_rsp_ready(pool_mem_rsp_ready),
		.store_valid(pool_store_valid),
		.store_ready(sram_req_ready),
		.store_word(pool_store_word),
		.store_data(pool_store_data),
		.store_rsp_valid(sram_rsp_valid),
		.store_rsp_error(host_rsp_error),
		.store_rsp_ready(pool_store_rsp_ready)
	);
	function automatic [15:0] sv2v_cast_16;
		input reg [15:0] inp;
		sv2v_cast_16 = inp;
	endfunction
	function automatic [25:0] sv2v_cast_26;
		input reg [25:0] inp;
		sv2v_cast_26 = inp;
	endfunction
	function automatic [24:0] sv2v_cast_25;
		input reg [24:0] inp;
		sv2v_cast_25 = inp;
	endfunction
	function automatic [26:0] sv2v_cast_27;
		input reg [26:0] inp;
		sv2v_cast_27 = inp;
	endfunction
	always @(posedge clk)
		if (!rst_n) begin
			state_q <= 4'd0;
			job_done <= 1'b0;
			job_error <= 1'b0;
			output_h <= 0;
			output_w <= 0;
		end
		else
			case (state_q)
				4'd0:
					if (job_valid && job_ready) begin
						op_q <= job_op;
						precision_q <= job_precision;
						m_q <= job_m;
						n_q <= job_n;
						k_q <= job_k;
						argmax_q <= job_argmax;
						height_q <= job_h;
						width_q <= job_w;
						cin_q <= job_cin;
						cout_q <= job_cout;
						stride2_q <= job_stride2;
						pad_q <= job_pad;
						bias_q <= job_bias;
						relu_q <= job_relu;
						multiplier_q <= job_multiplier;
						shift_q <= job_shift;
						input_base_q <= job_input_base;
						weight_base_q <= job_weight_base;
						output_h <= 0;
						output_w <= 0;
						job_done <= 1'b0;
						job_error <= 1'b0;
						state_q <= (job_op == 3'd4 ? 4'd4 : 4'd1);
					end
				4'd1: begin
					result_height_q <= result_height;
					result_width_q <= result_width;
					spatial_size_q <= sv2v_cast_16(height_q) * width_q;
					term_count_q <= term_count;
					state_q <= 4'd2;
				end
				4'd2: begin
					positions_full_q <= sv2v_cast_16(result_height_q) * result_width_q;
					input_bytes_q <= sv2v_cast_26(spatial_size_q) * cin_q;
					weight_bytes_q <= sv2v_cast_25(term_count_q) * cout_q;
					state_q <= 4'd3;
				end
				4'd3: begin
					output_words_q <= (sv2v_cast_27(positions_full_q) * words_per_position) + (bias_q ? sv2v_cast_27(cout_q) : 27'd0);
					input_overflow_q <= input_end[32];
					weight_overflow_q <= weight_end[32];
					state_q <= 4'd4;
				end
				4'd4:
					if (task_ok) begin
						output_h <= (gemm ? m_q : {3'b000, result_height_q});
						output_w <= (gemm ? n_q : {3'b000, result_width_q});
						if (!gemm) begin
							positions_q <= positions_full_q[10:0];
							terms_q <= term_count_q[9:0];
						end
						state_q <= (pooling ? 4'd7 : 4'd5);
					end
					else begin
						job_error <= 1'b1;
						state_q <= 4'd0;
					end
				4'd5:
					if (post_ready)
						state_q <= 4'd6;
				4'd6:
					if (post_done || post_error) begin
						job_done <= post_done;
						job_error <= post_error;
						state_q <= 4'd0;
					end
				4'd7: state_q <= 4'd8;
				4'd8:
					if (pool_done || pool_error) begin
						job_done <= pool_done;
						job_error <= pool_error;
						state_q <= 4'd0;
					end
				default: state_q <= 4'd0;
			endcase
endmodule
module morphcore_npu_command_observed (
	clk,
	rst_n,
	req_valid,
	req_write,
	req_addr,
	req_wdata,
	req_wstrb,
	req_ready,
	rsp_valid,
	rsp_ready,
	rsp_error,
	rsp_rdata,
	mem_req_valid,
	mem_req_ready,
	mem_req_addr,
	mem_rsp_valid,
	mem_rsp_error,
	mem_rsp_data,
	mem_rsp_ready,
	busy_o,
	retire_ok_o,
	retire_err_o,
	gemm_o,
	m_o,
	n_o,
	k_o
);
	input wire clk;
	input wire rst_n;
	input wire req_valid;
	input wire req_write;
	input wire [31:0] req_addr;
	input wire [31:0] req_wdata;
	input wire [3:0] req_wstrb;
	output wire req_ready;
	output wire rsp_valid;
	input wire rsp_ready;
	output reg rsp_error;
	output reg [31:0] rsp_rdata;
	output wire mem_req_valid;
	input wire mem_req_ready;
	output wire [31:0] mem_req_addr;
	input wire mem_rsp_valid;
	input wire mem_rsp_error;
	input wire [31:0] mem_rsp_data;
	output wire mem_rsp_ready;
	output wire busy_o;
	output wire retire_ok_o;
	output wire retire_err_o;
	output wire gemm_o;
	output wire [10:0] m_o;
	output wire [10:0] n_o;
	output wire [9:0] k_o;
	localparam [31:0] CONTROL = 32'h00000000;
	localparam [31:0] STATUS = 32'h00000004;
	localparam [31:0] MODE = 32'h00000008;
	localparam [31:0] QUANT = 32'h00000024;
	localparam [31:0] RESULT_DIMS = 32'h00000028;
	localparam [31:0] CLASS = 32'h0000002c;
	localparam [31:0] OUTPUT_OFFSET = 32'h00000030;
	localparam [31:0] BIAS_TOP_OFFSET = 32'h00000034;
	localparam [31:0] OUTPUT_FIRST = 32'h00000420;
	localparam [31:0] BIAS_TOP = 32'h000007fc;
	reg [1:0] command_q;
	reg [255:0] config_q;
	wire [31:0] mode = config_q[0+:32];
	wire [31:0] input_base = config_q[32+:32];
	wire [31:0] weight_base = config_q[64+:32];
	wire [31:0] matrix = config_q[96+:32];
	wire [31:0] kernel = config_q[128+:32];
	wire [31:0] spatial = config_q[160+:32];
	wire [31:0] channels = config_q[192+:32];
	wire [31:0] quant = config_q[224+:32];
	reg done_q;
	reg error_q;
	reg class_valid_q;
	reg [10:0] rows_q;
	reg [10:0] cols_q;
	reg [10:0] class_index_q;
	reg response_q;
	reg scratch_pending_q;
	wire engine_ready;
	wire engine_done;
	wire engine_error;
	wire engine_class_valid;
	wire [10:0] engine_rows;
	wire [10:0] engine_cols;
	wire [10:0] engine_class_index;
	wire scratch_req_ready;
	wire scratch_rsp_valid;
	wire scratch_rsp_error;
	wire [31:0] scratch_rsp_data;
	wire engine_start = command_q == 2'd1;
	wire busy = command_q != 2'd0;
	wire aligned = req_addr[1:0] == 0;
	wire config_access = (aligned && (req_addr >= MODE)) && (req_addr <= QUANT);
	wire [2:0] config_index = req_addr[4:2] - 3'd2;
	wire [7:0] config_bit = {config_index, 5'b00000};
	wire [31:0] config_word = config_q[config_bit+:32];
	wire scratch_address = (aligned && (req_addr >= OUTPUT_FIRST)) && (req_addr <= BIAS_TOP);
	wire scratch_forward = scratch_address && !busy;
	wire scratch_req_valid = (((rst_n && req_valid) && !response_q) && !scratch_pending_q) && scratch_forward;
	wire [31:0] write_mask = {{8 {req_wstrb[3]}}, {8 {req_wstrb[2]}}, {8 {req_wstrb[1]}}, {8 {req_wstrb[0]}}};
	wire [31:0] masked_data = req_wdata & write_mask;
	wire request_fire = req_valid && req_ready;
	assign busy_o = busy;
	assign retire_ok_o = ((command_q == 2'd2) && engine_done) && !engine_error;
	assign retire_err_o = (command_q == 2'd2) && engine_error;
	assign gemm_o = mode[2:0] == 3'd4;
	assign m_o = matrix[10:0];
	assign n_o = matrix[26:16];
	assign k_o = kernel[9:0];
	assign req_ready = ((rst_n && !response_q) && !scratch_pending_q) && ((!req_valid || !scratch_forward) || scratch_req_ready);
	assign rsp_valid = rst_n && response_q;
	morphcore_npu_operator u_engine(
		.clk(clk),
		.rst_n(rst_n),
		.job_valid(engine_start),
		.job_ready(engine_ready),
		.job_busy(),
		.job_done(engine_done),
		.job_error(engine_error),
		.job_op(mode[2:0]),
		.job_precision(mode[5:4]),
		.job_m(matrix[10:0]),
		.job_n(matrix[26:16]),
		.job_k(kernel[9:0]),
		.job_argmax(mode[12]),
		.job_h(spatial[7:0]),
		.job_w(spatial[23:16]),
		.job_cin(channels[9:0]),
		.job_cout(channels[26:16]),
		.job_stride2(mode[10]),
		.job_pad(mode[11]),
		.job_bias(mode[8]),
		.job_relu(mode[9]),
		.job_multiplier(quant[15:0]),
		.job_shift(quant[21:16]),
		.job_input_base(input_base),
		.job_weight_base(weight_base),
		.output_h(engine_rows),
		.output_w(engine_cols),
		.class_valid(engine_class_valid),
		.class_index(engine_class_index),
		.mem_req_valid(mem_req_valid),
		.mem_req_ready(mem_req_ready),
		.mem_req_addr(mem_req_addr),
		.mem_rsp_valid(mem_rsp_valid),
		.mem_rsp_error(mem_rsp_error),
		.mem_rsp_data(mem_rsp_data),
		.mem_rsp_ready(mem_rsp_ready),
		.host_req_valid(scratch_req_valid),
		.host_req_write(req_write),
		.host_req_addr(req_addr[9:2]),
		.host_req_wdata(req_wdata),
		.host_req_wstrb(req_wstrb),
		.host_req_ready(scratch_req_ready),
		.host_rsp_valid(scratch_rsp_valid),
		.host_rsp_ready(scratch_pending_q),
		.host_rsp_error(scratch_rsp_error),
		.host_rsp_rdata(scratch_rsp_data)
	);
	always @(posedge clk)
		if (!rst_n) begin
			command_q <= 2'd0;
			response_q <= 1'b0;
			scratch_pending_q <= 1'b0;
			rsp_rdata <= 1'sb0;
			rsp_error <= 1'b0;
			done_q <= 1'b0;
			error_q <= 1'b0;
			class_valid_q <= 1'b0;
			class_index_q <= 1'sb0;
			rows_q <= 1'sb0;
			cols_q <= 1'sb0;
			config_q <= 1'sb0;
		end
		else begin
			if (rsp_valid && rsp_ready)
				response_q <= 1'b0;
			if (scratch_pending_q && scratch_rsp_valid) begin
				scratch_pending_q <= 1'b0;
				response_q <= 1'b1;
				rsp_rdata <= scratch_rsp_data;
				rsp_error <= scratch_rsp_error;
			end
			if (engine_start && engine_ready)
				command_q <= 2'd2;
			if ((command_q == 2'd2) && (engine_done || engine_error)) begin
				command_q <= 2'd0;
				done_q <= engine_done && !engine_error;
				error_q <= engine_error;
				if (!engine_error) begin
					rows_q <= engine_rows;
					cols_q <= engine_cols;
					class_valid_q <= engine_class_valid;
					class_index_q <= engine_class_index;
				end
			end
			if (request_fire) begin
				rsp_rdata <= 1'sb0;
				rsp_error <= 1'b0;
				response_q <= !scratch_forward;
				if (scratch_forward)
					scratch_pending_q <= 1'b1;
				else if (!aligned || scratch_address)
					rsp_error <= 1'b1;
				else if (req_write) begin
					if (req_addr == CONTROL) begin
						if ((masked_data[31:1] != 0) || (masked_data[0] && busy))
							rsp_error <= 1'b1;
						else if (masked_data[0]) begin
							command_q <= 2'd1;
							done_q <= 1'b0;
							error_q <= 1'b0;
							rows_q <= 1'sb0;
							cols_q <= 1'sb0;
							class_valid_q <= 1'b0;
							class_index_q <= 1'sb0;
						end
					end
					else if (config_access && !busy)
						config_q[config_bit+:32] <= (config_word & ~write_mask) | masked_data;
					else
						rsp_error <= 1'b1;
				end
				else if (config_access)
					rsp_rdata <= config_word;
				else
					case (req_addr)
						STATUS: rsp_rdata <= {29'b00000000000000000000000000000, error_q, done_q, busy};
						RESULT_DIMS: rsp_rdata <= {5'b00000, cols_q, 5'b00000, rows_q};
						CLASS: rsp_rdata <= {class_valid_q, 20'b00000000000000000000, class_index_q};
						OUTPUT_OFFSET: rsp_rdata <= OUTPUT_FIRST;
						BIAS_TOP_OFFSET: rsp_rdata <= BIAS_TOP;
						default: rsp_error <= 1'b1;
					endcase
			end
		end
endmodule
module precision_dot_mmio (
	clk_i,
	rst_ni,
	req_i,
	we_i,
	addr_i,
	wdata_i,
	be_i,
	gnt_o,
	valid_o,
	err_o,
	rdata_o
);
	input wire clk_i;
	input wire rst_ni;
	input wire req_i;
	input wire we_i;
	input wire [31:0] addr_i;
	input wire [31:0] wdata_i;
	input wire [3:0] be_i;
	output wire gnt_o;
	output reg valid_o;
	output reg err_o;
	output reg [31:0] rdata_o;
	localparam [31:0] CFG = 0;
	localparam [31:0] TERM = 4;
	localparam [31:0] STATUS = 8;
	localparam [31:0] ACC_LO = 12;
	localparam [31:0] ACC_HI = 16;
	localparam [31:0] TERMS = 20;
	reg [1:0] state_q;
	reg [1:0] mode_q;
	reg [1:0] limb_q;
	reg [63:0] accumulator_q;
	reg carry_q;
	reg [31:0] terms_q;
	wire pe_ready;
	wire pe_valid;
	wire signed [31:0] product;
	wire idle = state_q == 2'd0;
	wire accepted = req_i && gnt_o;
	assign gnt_o = rst_ni && req_i;
	wire [31:0] enabled_data = wdata_i & {{8 {be_i[3]}}, {8 {be_i[2]}}, {8 {be_i[1]}}, {8 {be_i[0]}}};
	wire clear = ((((accepted && we_i) && (addr_i == CFG)) && be_i[0]) && (enabled_data < 3)) && idle;
	wire issue = ((((accepted && we_i) && (addr_i == TERM)) && &be_i) && idle) && pe_ready;
	reconfigurable_pe_multicycle u_pe(
		.clk(clk_i),
		.rst_n(rst_ni),
		.in_valid(issue),
		.in_ready(pe_ready),
		.mode(mode_q),
		.a(wdata_i[15:0]),
		.b(wdata_i[31:16]),
		.out_valid(pe_valid),
		.result(product)
	);
	wire [15:0] addend = (limb_q == 0 ? product[15:0] : (limb_q == 1 ? product[31:16] : {16 {product[31]}}));
	wire [16:0] limb_sum = ({1'b0, accumulator_q[15:0]} + {1'b0, addend}) + {16'b0000000000000000, carry_q};
	always @(posedge clk_i)
		if (!rst_ni) begin
			mode_q <= 0;
			state_q <= 2'd0;
			accumulator_q <= 0;
			terms_q <= 0;
			limb_q <= 0;
			carry_q <= 0;
			valid_o <= 0;
			err_o <= 0;
			rdata_o <= 0;
		end
		else begin
			valid_o <= accepted;
			err_o <= 0;
			rdata_o <= 0;
			if (accepted) begin
				if (we_i) begin
					if (!(issue || clear))
						err_o <= 1;
				end
				else
					case (addr_i)
						CFG: rdata_o <= {30'b000000000000000000000000000000, mode_q};
						STATUS: rdata_o <= {31'b0000000000000000000000000000000, !idle};
						ACC_LO:
							if (idle)
								rdata_o <= accumulator_q[31:0];
							else
								err_o <= 1;
						ACC_HI:
							if (idle)
								rdata_o <= accumulator_q[63:32];
							else
								err_o <= 1;
						TERMS:
							if (idle)
								rdata_o <= terms_q;
							else
								err_o <= 1;
						default: err_o <= 1;
					endcase
			end
			case (state_q)
				2'd0:
					if (clear) begin
						mode_q <= wdata_i[1:0];
						accumulator_q <= 0;
						terms_q <= 0;
					end
					else if (issue)
						state_q <= 2'd1;
				2'd1:
					if (pe_valid) begin
						limb_q <= 0;
						carry_q <= 0;
						state_q <= 2'd2;
					end
				2'd2: begin
					accumulator_q <= {limb_sum[15:0], accumulator_q[63:16]};
					carry_q <= limb_sum[16];
					limb_q <= limb_q + 1'b1;
					if (limb_q == 3) begin
						terms_q <= terms_q + 1'b1;
						state_q <= 2'd0;
					end
				end
				default: state_q <= 2'd0;
			endcase
		end
endmodule
module morphcore_peripherals (
	clk_i,
	rst_ni,
	req_i,
	we_i,
	addr_i,
	wdata_i,
	be_i,
	gnt_o,
	valid_o,
	err_o,
	rdata_o,
	uart_rx_i,
	uart_tx_o,
	gpio_i,
	gpio_o,
	timer_irq_o,
	external_irq_o,
	npu_done_i,
	dma_ready_i,
	dma_busy_i,
	dma_done_i,
	dma_error_i,
	dma_start_o,
	dma_src_o,
	dma_dst_o,
	dma_words_o
);
	input wire clk_i;
	input wire rst_ni;
	input wire req_i;
	input wire we_i;
	input wire [31:0] addr_i;
	input wire [31:0] wdata_i;
	input wire [3:0] be_i;
	output wire gnt_o;
	output reg valid_o;
	output reg err_o;
	output reg [31:0] rdata_o;
	input wire uart_rx_i;
	output wire uart_tx_o;
	input wire [7:0] gpio_i;
	output reg [7:0] gpio_o;
	output wire timer_irq_o;
	output wire external_irq_o;
	input wire npu_done_i;
	input wire dma_ready_i;
	input wire dma_busy_i;
	input wire dma_done_i;
	input wire dma_error_i;
	output reg dma_start_o;
	output reg [31:0] dma_src_o;
	output reg [31:0] dma_dst_o;
	output reg [31:0] dma_words_o;
	localparam [31:0] morphcore_map_pkg_UART_BASE = 32'h20000000;
	localparam [31:0] UART = morphcore_map_pkg_UART_BASE;
	localparam [31:0] morphcore_map_pkg_GPIO_BASE = 32'h20001000;
	localparam [31:0] GPIO = morphcore_map_pkg_GPIO_BASE;
	localparam [31:0] morphcore_map_pkg_TIMER_BASE = 32'h20002000;
	localparam [31:0] TIMER = morphcore_map_pkg_TIMER_BASE;
	localparam [31:0] morphcore_map_pkg_IRQ_BASE = 32'h20003000;
	localparam [31:0] IRQ = morphcore_map_pkg_IRQ_BASE;
	localparam [31:0] morphcore_map_pkg_DMA_BASE = 32'h30000000;
	localparam [31:0] DMA = morphcore_map_pkg_DMA_BASE;
	wire [31:0] mask = {{8 {be_i[3]}}, {8 {be_i[2]}}, {8 {be_i[1]}}, {8 {be_i[0]}}};
	wire [31:0] masked_write = wdata_i & mask;
	assign gnt_o = (rst_ni && req_i) && !valid_o;
	wire write_fire = gnt_o && we_i;
	wire read_fire = gnt_o && !we_i;
	reg [15:0] uart_div;
	reg [15:0] tx_count;
	reg [15:0] rx_count;
	reg [9:0] tx_shift;
	reg [3:0] tx_left;
	wire tx_idle = tx_left == 0;
	assign uart_tx_o = tx_idle || tx_shift[0];
	reg [1:0] rx_state;
	reg rx_meta;
	reg rx_sync;
	reg rx_valid;
	reg rx_overrun;
	reg rx_frame;
	reg [2:0] rx_bit;
	reg [7:0] rx_shift;
	reg [7:0] rx_data;
	wire rx_pop = ((read_fire && (addr_i == 536870916)) && rx_valid) && be_i[0];
	wire rx_finish = (rx_state == 2'd3) && (rx_count == 0);
	wire [31:0] div_new = ({16'b0000000000000000, uart_div} & ~mask) | masked_write;
	wire div_ok = (((tx_idle && (rx_state == 2'd0)) && rx_sync) && (div_new[31:16] == 0)) && (div_new[15:0] >= 16'd4);
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			uart_div <= 16'd868;
			tx_count <= 0;
			tx_shift <= 1'sb1;
			tx_left <= 0;
			rx_meta <= 1;
			rx_sync <= 1;
			rx_state <= 2'd0;
			rx_count <= 0;
			rx_bit <= 0;
			rx_shift <= 0;
			rx_data <= 0;
			rx_valid <= 0;
			rx_overrun <= 0;
			rx_frame <= 0;
		end
		else begin
			rx_meta <= uart_rx_i;
			rx_sync <= rx_meta;
			if ((write_fire && (addr_i == 536870924)) && div_ok)
				uart_div <= div_new[15:0];
			if (((write_fire && (addr_i == UART)) && be_i[0]) && tx_idle) begin
				tx_shift <= {1'b1, wdata_i[7:0], 1'b0};
				tx_count <= uart_div - 16'd1;
				tx_left <= 10;
			end
			else if (!tx_idle) begin
				if (tx_count == 0) begin
					tx_count <= uart_div - 16'd1;
					tx_shift <= {1'b1, tx_shift[9:1]};
					tx_left <= tx_left - 1'b1;
				end
				else
					tx_count <= tx_count - 1'b1;
			end
			if (rx_pop)
				rx_valid <= 0;
			if ((write_fire && (addr_i == 536870920)) && ((masked_write & ~32'h0000000c) == 0)) begin
				if (masked_write[2])
					rx_overrun <= 0;
				if (masked_write[3])
					rx_frame <= 0;
			end
			if (rx_state == 2'd0) begin
				if (!rx_sync) begin
					rx_state <= 2'd1;
					rx_count <= (uart_div >> 1) - 1'b1;
				end
			end
			else if (rx_count != 0)
				rx_count <= rx_count - 1'b1;
			else begin
				rx_count <= uart_div - 1'b1;
				case (rx_state)
					2'd1: begin
						rx_bit <= 0;
						rx_state <= (rx_sync ? 2'd0 : 2'd2);
					end
					2'd2: begin
						rx_shift[rx_bit] <= rx_sync;
						rx_bit <= rx_bit + 1'b1;
						if (rx_bit == 7)
							rx_state <= 2'd3;
					end
					2'd3: rx_state <= 2'd0;
					default: rx_state <= 2'd0;
				endcase
			end
			if (rx_finish) begin
				if (!rx_sync)
					rx_frame <= 1;
				else if (!rx_valid || rx_pop) begin
					rx_data <= rx_shift;
					rx_valid <= 1;
				end
				else
					rx_overrun <= 1;
			end
		end
	reg [7:0] gpio_meta;
	reg [7:0] gpio_sync;
	reg [31:0] timer_count;
	reg [31:0] timer_compare;
	reg [1:0] timer_ctrl;
	reg timer_pending;
	wire [31:0] next_count = timer_count + 1'b1;
	wire timer_matches = (timer_ctrl[0] && (next_count == timer_compare)) && !(write_fire && (addr_i == TIMER));
	assign timer_irq_o = timer_pending && timer_ctrl[1];
	reg [2:0] irq_last;
	reg [2:0] irq_pending;
	reg [2:0] irq_enable;
	wire [2:0] irq_sources = {npu_done_i, dma_error_i, dma_done_i};
	wire [2:0] irq_clear = ((write_fire && (addr_i == IRQ)) && (masked_write[31:3] == 0) ? masked_write[2:0] : 3'b000);
	assign external_irq_o = |(irq_pending & irq_enable);
	wire dma_idle = (dma_ready_i && !dma_busy_i) && !dma_start_o;
	reg [31:0] read_value;
	reg bad;
	always @(*) begin
		read_value = 0;
		bad = 0;
		case (addr_i)
			UART: bad = (!we_i || !be_i[0]) || !tx_idle;
			536870916: begin
				bad = (we_i || !be_i[0]) || !rx_valid;
				read_value = {24'd0, rx_data};
			end
			536870920: begin
				bad = we_i && ((masked_write & ~32'h0000000c) != 0);
				read_value = {27'd0, (rx_state != 2'd0) || !rx_sync, rx_frame, rx_overrun, rx_valid, tx_idle};
			end
			536870924: begin
				bad = we_i && !div_ok;
				read_value = {16'd0, uart_div};
			end
			GPIO: read_value = {24'd0, gpio_o};
			536875012: begin
				bad = we_i;
				read_value = {24'd0, gpio_sync};
			end
			TIMER: read_value = timer_count;
			536879108: read_value = timer_compare;
			536879112: begin
				bad = we_i && (masked_write[31:2] != 0);
				read_value = {30'd0, timer_ctrl};
			end
			536879116: begin
				bad = we_i && (masked_write[31:1] != 0);
				read_value = {31'd0, timer_pending};
			end
			IRQ: begin
				bad = we_i && (masked_write[31:3] != 0);
				read_value = {29'd0, irq_pending};
			end
			536883204: begin
				bad = we_i && (masked_write[31:3] != 0);
				read_value = {29'd0, irq_enable};
			end
			DMA: begin
				bad = we_i && !dma_idle;
				read_value = dma_src_o;
			end
			805306372: begin
				bad = we_i && !dma_idle;
				read_value = dma_dst_o;
			end
			805306376: begin
				bad = we_i && !dma_idle;
				read_value = dma_words_o;
			end
			805306380: bad = (!we_i || (masked_write[31:1] != 0)) || (masked_write[0] && !dma_idle);
			805306384: begin
				bad = we_i;
				read_value = {29'd0, dma_error_i, dma_done_i, dma_busy_i};
			end
			default: bad = 1;
		endcase
	end
	always @(posedge clk_i or negedge rst_ni)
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
		end
		else begin
			valid_o <= gnt_o;
			err_o <= gnt_o && bad;
			rdata_o <= (read_fire && !bad ? read_value : 32'd0);
			gpio_meta <= gpio_i;
			gpio_sync <= gpio_meta;
			if (timer_ctrl[0])
				timer_count <= next_count;
			irq_last <= irq_sources;
			irq_pending <= (irq_pending & ~irq_clear) | (irq_sources & ~irq_last);
			dma_start_o <= 0;
			if (write_fire && !bad)
				case (addr_i)
					GPIO:
						if (be_i[0])
							gpio_o <= wdata_i[7:0];
					TIMER: timer_count <= (timer_count & ~mask) | masked_write;
					536879108: timer_compare <= (timer_compare & ~mask) | masked_write;
					536879112:
						if (be_i[0])
							timer_ctrl <= wdata_i[1:0];
					536879116:
						if (masked_write[0])
							timer_pending <= 0;
					536883204:
						if (be_i[0])
							irq_enable <= wdata_i[2:0];
					DMA: dma_src_o <= (dma_src_o & ~mask) | masked_write;
					805306372: dma_dst_o <= (dma_dst_o & ~mask) | masked_write;
					805306376: dma_words_o <= (dma_words_o & ~mask) | masked_write;
					805306380: dma_start_o <= masked_write[0];
					default:
						;
				endcase
			if (timer_matches)
				timer_pending <= 1;
		end
endmodule
module morphcore_system_bus (
	clk_i,
	rst_ni,
	h_req_i,
	h_we_i,
	h_addr_i,
	h_wdata_i,
	h_be_i,
	h_gnt_o,
	h_valid_o,
	h_err_o,
	h_rdata_o,
	d_req_o,
	d_we_o,
	d_addr_o,
	d_wdata_o,
	d_be_o,
	d_gnt_i,
	d_valid_i,
	d_err_i,
	d_rdata_i
);
	parameter [31:0] ROM_BASE = 32'h00000000;
	parameter [31:0] RAM_BASE = 32'h10000000;
	parameter [31:0] IO_BASE = 32'h20000000;
	parameter [31:0] ROM_BYTES = 4096;
	parameter [31:0] RAM_BYTES = 4096;
	parameter signed [31:0] IO_COUNT = 1;
	parameter [(IO_COUNT * 32) - 1:0] IO_BASES = IO_BASE;
	parameter [(IO_COUNT * 32) - 1:0] IO_SIZES = 32'd4096;
	input wire clk_i;
	input wire rst_ni;
	input wire [2:0] h_req_i;
	input wire [2:0] h_we_i;
	input wire [95:0] h_addr_i;
	input wire [95:0] h_wdata_i;
	input wire [11:0] h_be_i;
	output wire [2:0] h_gnt_o;
	output wire [2:0] h_valid_o;
	output wire [2:0] h_err_o;
	output wire [95:0] h_rdata_o;
	output wire [2:0] d_req_o;
	output reg d_we_o;
	output reg [31:0] d_addr_o;
	output reg [31:0] d_wdata_o;
	output reg [3:0] d_be_o;
	input wire [2:0] d_gnt_i;
	input wire [2:0] d_valid_i;
	input wire [2:0] d_err_i;
	input wire [95:0] d_rdata_i;
	localparam [1:0] Rom = 0;
	localparam [1:0] Ram = 1;
	localparam [1:0] Io = 2;
	localparam [1:0] Invalid = 3;
	reg [1:0] state_q;
	reg [1:0] first_q;
	reg [1:0] owner_q;
	reg [1:0] target_q;
	wire [1:0] selected;
	wire [1:0] decoded;
	function automatic [1:0] next_host;
		input reg [1:0] h;
		next_host = (h == 2 ? 0 : h + 1'b1);
	endfunction
	assign selected = (h_req_i[first_q] ? first_q : (h_req_i[next_host(first_q)] ? next_host(first_q) : next_host(next_host(first_q))));
	wire [31:0] addr = h_addr_i[selected * 32+:32];
	function automatic [1:0] decode_target;
		input reg [31:0] a;
		input reg wr;
		input reg fetch;
		reg [0:1] _sv2v_jump;
		begin
			_sv2v_jump = 2'b00;
			if (a[1:0] != 0) begin
				decode_target = Invalid;
				_sv2v_jump = 2'b11;
			end
			if (_sv2v_jump == 2'b00) begin
				if ((a - ROM_BASE) < ROM_BYTES) begin
					decode_target = (wr ? Invalid : Rom);
					_sv2v_jump = 2'b11;
				end
				if (_sv2v_jump == 2'b00) begin
					if ((a - RAM_BASE) < RAM_BYTES) begin
						decode_target = (fetch && wr ? Invalid : Ram);
						_sv2v_jump = 2'b11;
					end
					if (_sv2v_jump == 2'b00) begin
						begin : sv2v_autoblock_1
							reg signed [31:0] i;
							begin : sv2v_autoblock_2
								reg signed [31:0] _sv2v_value_on_break;
								for (i = 0; i < IO_COUNT; i = i + 1)
									if (_sv2v_jump < 2'b10) begin
										_sv2v_jump = 2'b00;
										if ((a - IO_BASES[32 * i+:32]) < IO_SIZES[32 * i+:32]) begin
											decode_target = (fetch ? Invalid : Io);
											_sv2v_jump = 2'b11;
										end
										_sv2v_value_on_break = i;
									end
								if (!(_sv2v_jump < 2'b10))
									i = _sv2v_value_on_break;
								if (_sv2v_jump != 2'b11)
									_sv2v_jump = 2'b00;
							end
						end
						if (_sv2v_jump == 2'b00) begin
							decode_target = Invalid;
							_sv2v_jump = 2'b11;
						end
					end
				end
			end
		end
	endfunction
	assign decoded = decode_target(addr, h_we_i[selected], selected == 0);
	wire accepted = (rst_ni && (state_q == 2'd0)) && |h_req_i;
	assign h_gnt_o = (accepted ? 3'b001 << selected : {3 {1'sb0}});
	assign d_req_o = (rst_ni && (state_q == 2'd1) ? 3'b001 << target_q : {3 {1'sb0}});
	wire issued = (state_q == 2'd1) && d_gnt_i[target_q];
	wire returned = ((state_q == 2'd2) || issued) && d_valid_i[target_q];
	wire responding = rst_ni && ((state_q == 2'd3) || returned);
	wire failed = (state_q == 2'd3) || d_err_i[target_q];
	assign h_valid_o = (responding ? 3'b001 << owner_q : {3 {1'sb0}});
	assign h_err_o = (failed ? h_valid_o : {3 {1'sb0}});
	genvar _gv_h_1;
	generate
		for (_gv_h_1 = 0; _gv_h_1 < 3; _gv_h_1 = _gv_h_1 + 1) begin : gen_return
			localparam h = _gv_h_1;
			assign h_rdata_o[h * 32+:32] = (h_valid_o[h] && !failed ? d_rdata_i[target_q * 32+:32] : {32 {1'sb0}});
		end
	endgenerate
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			state_q <= 2'd0;
			first_q <= 0;
			owner_q <= 0;
			target_q <= 0;
			d_addr_o <= 0;
			d_wdata_o <= 0;
			d_we_o <= 0;
			d_be_o <= 0;
		end
		else
			case (state_q)
				2'd0:
					if (accepted) begin
						owner_q <= selected;
						first_q <= next_host(selected);
						target_q <= decoded;
						d_addr_o <= addr;
						d_wdata_o <= h_wdata_i[selected * 32+:32];
						d_be_o <= h_be_i[selected * 4+:4];
						d_we_o <= h_we_i[selected];
						state_q <= (decoded == Invalid ? 2'd3 : 2'd1);
					end
				2'd1:
					if (issued) begin
						if (returned)
							state_q <= 2'd0;
						else
							state_q <= 2'd2;
					end
				2'd2:
					if (returned)
						state_q <= 2'd0;
				2'd3: state_q <= 2'd0;
			endcase
endmodule
module morphcore_dma_bus_host (
	clk_i,
	rst_ni,
	start_i,
	ready_o,
	src_i,
	dst_i,
	words_i,
	busy_o,
	done_o,
	error_o,
	req_o,
	we_o,
	addr_o,
	wdata_o,
	be_o,
	gnt_i,
	valid_i,
	err_i,
	rdata_i
);
	input wire clk_i;
	input wire rst_ni;
	input wire start_i;
	output wire ready_o;
	input wire [31:0] src_i;
	input wire [31:0] dst_i;
	input wire [31:0] words_i;
	output wire busy_o;
	output wire done_o;
	output wire error_o;
	output wire req_o;
	output wire we_o;
	output wire [31:0] addr_o;
	output wire [31:0] wdata_o;
	output wire [3:0] be_o;
	input wire gnt_i;
	input wire valid_i;
	input wire err_i;
	input wire [31:0] rdata_i;
	wire rd_req;
	wire wr_req;
	wire rd_ready;
	wire wr_ready;
	wire [31:0] rd_addr;
	wire [31:0] wr_addr;
	wire [3:0] wr_be;
	assign req_o = rd_req || wr_req;
	assign we_o = wr_req;
	assign addr_o = (wr_req ? wr_addr : rd_addr);
	assign be_o = (wr_req ? wr_be : 4'hf);
	morphcore_dma dma(
		.clk(clk_i),
		.rst_n(rst_ni),
		.start_valid(start_i),
		.start_ready(ready_o),
		.cfg_src_addr(src_i),
		.cfg_dst_addr(dst_i),
		.cfg_word_count(words_i),
		.busy(busy_o),
		.done(done_o),
		.error(error_o),
		.rd_req_valid(rd_req),
		.rd_req_ready(gnt_i && !we_o),
		.rd_req_addr(rd_addr),
		.rd_rsp_valid(valid_i && rd_ready),
		.rd_rsp_ready(rd_ready),
		.rd_rsp_data(rdata_i),
		.rd_rsp_error(err_i),
		.wr_req_valid(wr_req),
		.wr_req_ready(gnt_i && we_o),
		.wr_req_addr(wr_addr),
		.wr_req_data(wdata_o),
		.wr_req_strb(wr_be),
		.wr_rsp_valid(valid_i && wr_ready),
		.wr_rsp_ready(wr_ready),
		.wr_rsp_error(err_i)
	);
endmodule
module morphcore_npu_device (
	clk_i,
	rst_ni,
	req_i,
	we_i,
	addr_i,
	wdata_i,
	be_i,
	gnt_o,
	valid_o,
	err_o,
	rdata_o,
	total_cycles_i,
	dma_bytes_i,
	bus_wait_i,
	npu_done_o,
	mem_req_o,
	mem_addr_o,
	mem_gnt_i,
	mem_valid_i,
	mem_err_i,
	mem_rdata_i
);
	input wire clk_i;
	input wire rst_ni;
	input wire req_i;
	input wire we_i;
	input wire [31:0] addr_i;
	input wire [31:0] wdata_i;
	input wire [3:0] be_i;
	output wire gnt_o;
	output wire valid_o;
	output wire err_o;
	output wire [31:0] rdata_o;
	input wire [31:0] total_cycles_i;
	input wire [31:0] dma_bytes_i;
	input wire [31:0] bus_wait_i;
	output wire npu_done_o;
	output wire mem_req_o;
	output wire [31:0] mem_addr_o;
	input wire mem_gnt_i;
	input wire mem_valid_i;
	input wire mem_err_i;
	input wire [31:0] mem_rdata_i;
	reg [1:0] owner_q;
	wire aligned = addr_i[1:0] == 0;
	localparam [31:0] morphcore_map_pkg_NPU_BASE = 32'h40000000;
	localparam [31:0] morphcore_map_pkg_NPU_SIZE = 32'd2048;
	wire command_window = (addr_i >= morphcore_map_pkg_NPU_BASE) && (addr_i < (morphcore_map_pkg_NPU_BASE + morphcore_map_pkg_NPU_SIZE));
	localparam [31:0] morphcore_map_pkg_OUTPUT_BASE = 32'h52000000;
	localparam [31:0] morphcore_map_pkg_OUTPUT_SIZE = 32'd992;
	wire result_window = (addr_i >= morphcore_map_pkg_OUTPUT_BASE) && (addr_i < (morphcore_map_pkg_OUTPUT_BASE + morphcore_map_pkg_OUTPUT_SIZE));
	wire [31:0] offset = addr_i - morphcore_map_pkg_NPU_BASE;
	wire dot_window = command_window && (offset[10:6] == 5'h04);
	wire counter_window = command_window && (offset[10:5] == 6'h10);
	wire command_select = aligned && (result_window || ((command_window && !dot_window) && !counter_window));
	wire dot_select = aligned && dot_window;
	wire allowed = (rst_ni && req_i) && (owner_q == 2'd0);
	wire cmd_ready;
	wire cmd_valid;
	wire cmd_error;
	wire dot_grant;
	wire dot_valid;
	wire dot_error;
	wire [31:0] cmd_rdata;
	wire [31:0] dot_rdata;
	wire job_busy;
	wire retire_ok;
	wire retire_err;
	wire gemm;
	wire [10:0] m;
	wire [10:0] n;
	wire [9:0] k;
	wire retire_gemm = retire_ok && gemm;
	assign npu_done_o = rst_ni && (retire_ok || retire_err);
	reg [31:0] busy_cycles_q;
	reg [31:0] memory_wait_q;
	reg [31:0] retired_macs_q;
	reg [31:0] good_q;
	reg [31:0] bad_q;
	reg [1:0] multiply_q;
	reg [31:0] partial_q;
	reg [31:0] multiplicand_q;
	reg [10:0] multiplier_q;
	reg [9:0] saved_k_q;
	wire [31:0] next_partial = partial_q + (multiplier_q[0] ? multiplicand_q : 32'b00000000000000000000000000000000);
	wire accounting = (multiply_q != 2'd0) || retire_gemm;
	wire stall_accounting = (accounting && command_window) && ((!we_i && (offset == 32'h0000020c)) || (((we_i && (offset == 0)) && be_i[0]) && wdata_i[0]));
	wire offer = allowed && !stall_accounting;
	wire cmd_offer = offer && command_select;
	wire [31:0] cmd_offset = (result_window ? 32'h00000420 + (addr_i - morphcore_map_pkg_OUTPUT_BASE) : offset);
	wire cmd_mem_req;
	wire cmd_mem_grant;
	wire cmd_mem_ready;
	reg mem_pending_q;
	reg hold_valid_q;
	reg hold_err_q;
	reg [31:0] hold_data_q;
	assign mem_req_o = (cmd_mem_req && !mem_pending_q) && !hold_valid_q;
	assign cmd_mem_grant = mem_req_o && mem_gnt_i;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			mem_pending_q <= 0;
			hold_valid_q <= 0;
			hold_err_q <= 0;
			hold_data_q <= 0;
		end
		else begin
			if (cmd_mem_grant)
				mem_pending_q <= 1;
			if (hold_valid_q && cmd_mem_ready)
				hold_valid_q <= 0;
			if (mem_valid_i && (mem_pending_q || cmd_mem_grant)) begin
				mem_pending_q <= 0;
				hold_valid_q <= 1;
				hold_err_q <= mem_err_i;
				hold_data_q <= mem_rdata_i;
			end
		end
	wire command_response_ready = owner_q == 2'd1;
	morphcore_npu_command_observed cmd(
		.clk(clk_i),
		.rst_n(rst_ni),
		.req_valid(cmd_offer),
		.req_write(we_i),
		.req_addr(cmd_offset),
		.req_wdata(wdata_i),
		.req_wstrb(be_i),
		.req_ready(cmd_ready),
		.rsp_valid(cmd_valid),
		.rsp_ready(command_response_ready),
		.rsp_error(cmd_error),
		.rsp_rdata(cmd_rdata),
		.mem_req_valid(cmd_mem_req),
		.mem_req_ready(cmd_mem_grant),
		.mem_req_addr(mem_addr_o),
		.mem_rsp_valid(hold_valid_q),
		.mem_rsp_error(hold_err_q),
		.mem_rsp_data(hold_data_q),
		.mem_rsp_ready(cmd_mem_ready),
		.busy_o(job_busy),
		.retire_ok_o(retire_ok),
		.retire_err_o(retire_err),
		.gemm_o(gemm),
		.m_o(m),
		.n_o(n),
		.k_o(k)
	);
	precision_dot_mmio dot(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.req_i(offer && dot_select),
		.we_i(we_i),
		.addr_i({26'b00000000000000000000000000, addr_i[5:0]}),
		.wdata_i(wdata_i),
		.be_i(be_i),
		.gnt_o(dot_grant),
		.valid_o(dot_valid),
		.err_o(dot_error),
		.rdata_o(dot_rdata)
	);
	reg [31:0] counter_value;
	reg [31:0] local_data_q;
	reg local_err_q;
	always @(*)
		case (addr_i[4:2])
			0: counter_value = total_cycles_i;
			1: counter_value = busy_cycles_q;
			2: counter_value = memory_wait_q;
			3: counter_value = retired_macs_q;
			4: counter_value = dma_bytes_i;
			5: counter_value = bus_wait_i;
			6: counter_value = good_q;
			7: counter_value = bad_q;
		endcase
	assign gnt_o = offer && (command_select ? cmd_ready : (dot_select ? dot_grant : 1'b1));
	assign valid_o = rst_ni && (((owner_q == 2'd3) || ((owner_q == 2'd1) && cmd_valid)) || ((owner_q == 2'd2) && dot_valid));
	assign err_o = valid_o && (owner_q == 2'd3 ? local_err_q : (owner_q == 2'd1 ? cmd_error : dot_error));
	assign rdata_o = (!valid_o || err_o ? 32'b00000000000000000000000000000000 : (owner_q == 2'd3 ? local_data_q : (owner_q == 2'd1 ? cmd_rdata : dot_rdata)));
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni) begin
			owner_q <= 2'd0;
			local_data_q <= 0;
			local_err_q <= 0;
			busy_cycles_q <= 0;
			memory_wait_q <= 0;
			good_q <= 0;
			bad_q <= 0;
			retired_macs_q <= 0;
			multiply_q <= 2'd0;
			partial_q <= 0;
			multiplicand_q <= 0;
			multiplier_q <= 0;
			saved_k_q <= 0;
		end
		else begin
			if (valid_o)
				owner_q <= 2'd0;
			if (gnt_o) begin
				if (command_select)
					owner_q <= 2'd1;
				else if (dot_select)
					owner_q <= 2'd2;
				else begin
					owner_q <= 2'd3;
					local_err_q <= (!aligned || !counter_window) || we_i;
					local_data_q <= counter_value;
				end
			end
			if (job_busy)
				busy_cycles_q <= busy_cycles_q + 1'b1;
			if ((mem_req_o && !mem_gnt_i) || (mem_pending_q && !mem_valid_i))
				memory_wait_q <= memory_wait_q + 1'b1;
			if (retire_ok)
				good_q <= good_q + 1'b1;
			if (retire_err)
				bad_q <= bad_q + 1'b1;
			case (multiply_q)
				2'd0:
					if (retire_gemm) begin
						multiplicand_q <= {21'd0, m};
						multiplier_q <= n;
						saved_k_q <= k;
						partial_q <= 0;
						multiply_q <= 2'd1;
					end
				2'd1, 2'd2: begin
					partial_q <= next_partial;
					multiplicand_q <= multiplicand_q << 1;
					multiplier_q <= multiplier_q >> 1;
					if (multiplier_q[10:1] == 0) begin
						if (multiply_q == 2'd1) begin
							multiplicand_q <= next_partial;
							multiplier_q <= {1'b0, saved_k_q};
							partial_q <= 0;
							multiply_q <= 2'd2;
						end
						else
							multiply_q <= 2'd3;
					end
				end
				2'd3: begin
					retired_macs_q <= retired_macs_q + partial_q;
					multiply_q <= 2'd0;
				end
			endcase
		end
endmodule
module morphcore_soc_memory (
	clk_i,
	rst_ni,
	sys_req_i,
	sys_we_i,
	sys_addr_i,
	sys_wdata_i,
	sys_be_i,
	sys_gnt_o,
	sys_valid_o,
	sys_rdata_o,
	npu_req_i,
	npu_addr_i,
	npu_gnt_o,
	npu_valid_o,
	npu_err_o,
	npu_rdata_o
);
	input wire clk_i;
	input wire rst_ni;
	input wire sys_req_i;
	input wire sys_we_i;
	input wire [31:0] sys_addr_i;
	input wire [31:0] sys_wdata_i;
	input wire [3:0] sys_be_i;
	output wire sys_gnt_o;
	output wire sys_valid_o;
	output wire [31:0] sys_rdata_o;
	input wire npu_req_i;
	input wire [31:0] npu_addr_i;
	output wire npu_gnt_o;
	output wire npu_valid_o;
	output wire npu_err_o;
	output wire [31:0] npu_rdata_o;
	reg prefer_npu_q;
	reg owner_q;
	reg failed_q;
	reg write_q;
	reg [1:0] age_q;
	reg [3:0] bank_q;
	reg [7:0] word_q;
	reg [31:0] wdata_q;
	reg [3:0] be_q;
	wire choose_npu = npu_req_i && (!sys_req_i || prefer_npu_q);
	wire free_port = rst_ni && (age_q == 0);
	assign npu_gnt_o = free_port && choose_npu;
	assign sys_gnt_o = (free_port && sys_req_i) && !choose_npu;
	wire accepted = sys_gnt_o || npu_gnt_o;
	wire [31:0] a = (choose_npu ? npu_addr_i : sys_addr_i);
	localparam [31:0] morphcore_map_pkg_ACT_BASE = 32'h50000000;
	wire act = a[31:12] == morphcore_map_pkg_ACT_BASE[31:12];
	localparam [31:0] morphcore_map_pkg_WEIGHT_BASE = 32'h51000000;
	wire weight = a[31:12] == morphcore_map_pkg_WEIGHT_BASE[31:12];
	localparam [31:0] morphcore_map_pkg_RAM_BASE = 32'h10000000;
	wire system = a[31:12] == morphcore_map_pkg_RAM_BASE[31:12];
	wire legal = (a[1:0] == 0) && ((act || weight) || (!choose_npu && system));
	wire [31:0] outputs [0:11];
	reg macro_reset_n;
	always @(negedge clk_i) macro_reset_n <= rst_ni;
	genvar _gv_b_4;
	function automatic signed [3:0] sv2v_cast_4_signed;
		input reg signed [3:0] inp;
		sv2v_cast_4_signed = inp;
	endfunction
	generate
		for (_gv_b_4 = 0; _gv_b_4 < 12; _gv_b_4 = _gv_b_4 + 1) begin : g_bank
			localparam b = _gv_b_4;
			sram22_256x32m4w8 u_mem(
				.clk(clk_i),
				.rstb(macro_reset_n),
				.ce(((rst_ni && (age_q == 1)) && (bank_q == sv2v_cast_4_signed(b))) && !failed_q),
				.we(write_q),
				.wmask(be_q),
				.addr(word_q),
				.din(wdata_q),
				.dout(outputs[b])
			);
		end
	endgenerate
	reg [31:0] payload_q;
	assign sys_valid_o = (rst_ni && (age_q == 3)) && !owner_q;
	assign npu_valid_o = (rst_ni && (age_q == 3)) && owner_q;
	assign npu_err_o = npu_valid_o && failed_q;
	assign sys_rdata_o = payload_q;
	assign npu_rdata_o = payload_q;
	always @(posedge clk_i) begin
		if (!rst_ni) begin
			age_q <= 0;
			prefer_npu_q <= 0;
		end
		else if (accepted) begin
			owner_q <= choose_npu;
			prefer_npu_q <= !choose_npu;
			failed_q <= !legal;
			write_q <= !choose_npu && sys_we_i;
			be_q <= sys_be_i;
			wdata_q <= sys_wdata_i;
			bank_q <= {(weight ? 2'd2 : (act ? 2'd1 : 2'd0)), a[11:10]};
			word_q <= a[9:2];
			age_q <= 1;
		end
		else if (age_q != 0)
			age_q <= age_q + 1'b1;
		if (age_q == 2)
			payload_q <= (!failed_q && !write_q ? outputs[bank_q] : 32'd0);
	end
endmodule
module morphcore_boot_rom (
	clk_i,
	en_i,
	word_i,
	data_o
);
	input wire clk_i;
	input wire en_i;
	input wire [11:0] word_i;
	output reg [31:0] data_o;
	always @(posedge clk_i)
		if (en_i)
			case (word_i)
				12'd0: data_o <= 32'h4800006f;
				12'd1: data_o <= 32'h47c0006f;
				12'd2: data_o <= 32'h4780006f;
				12'd3: data_o <= 32'h4740006f;
				12'd4: data_o <= 32'h4700006f;
				12'd5: data_o <= 32'h46c0006f;
				12'd6: data_o <= 32'h4680006f;
				12'd7: data_o <= 32'h4640006f;
				12'd8: data_o <= 32'h4600006f;
				12'd9: data_o <= 32'h45c0006f;
				12'd10: data_o <= 32'h4580006f;
				12'd11: data_o <= 32'h4540006f;
				12'd12: data_o <= 32'h4500006f;
				12'd13: data_o <= 32'h44c0006f;
				12'd14: data_o <= 32'h4480006f;
				12'd15: data_o <= 32'h4440006f;
				12'd16: data_o <= 32'h4400006f;
				12'd17: data_o <= 32'h43c0006f;
				12'd18: data_o <= 32'h4380006f;
				12'd19: data_o <= 32'h4340006f;
				12'd20: data_o <= 32'h4300006f;
				12'd21: data_o <= 32'h42c0006f;
				12'd22: data_o <= 32'h4280006f;
				12'd23: data_o <= 32'h4240006f;
				12'd24: data_o <= 32'h4200006f;
				12'd25: data_o <= 32'h41c0006f;
				12'd26: data_o <= 32'h4180006f;
				12'd27: data_o <= 32'h4140006f;
				12'd28: data_o <= 32'h4100006f;
				12'd29: data_o <= 32'h40c0006f;
				12'd30: data_o <= 32'h4080006f;
				12'd31: data_o <= 32'h4040006f;
				12'd32: data_o <= 32'h10001117;
				12'd33: data_o <= 32'hf8010113;
				12'd34: data_o <= 32'h00100293;
				12'd35: data_o <= 32'h30529073;
				12'd36: data_o <= 32'h00001297;
				12'd37: data_o <= 32'h02c28293;
				12'd38: data_o <= 32'h10000317;
				12'd39: data_o <= 32'hf6830313;
				12'd40: data_o <= 32'h10000397;
				12'd41: data_o <= 32'hf6438393;
				12'd42: data_o <= 32'h00737c63;
				12'd43: data_o <= 32'h0002ae03;
				12'd44: data_o <= 32'h01c32023;
				12'd45: data_o <= 32'h00428293;
				12'd46: data_o <= 32'h00430313;
				12'd47: data_o <= 32'hfedff06f;
				12'd48: data_o <= 32'h10000317;
				12'd49: data_o <= 32'hf4430313;
				12'd50: data_o <= 32'h10001397;
				12'd51: data_o <= 32'hc0038393;
				12'd52: data_o <= 32'h00737863;
				12'd53: data_o <= 32'h00032023;
				12'd54: data_o <= 32'h00430313;
				12'd55: data_o <= 32'hff5ff06f;
				12'd56: data_o <= 32'h00000097;
				12'd57: data_o <= 32'h47c080e7;
				12'd58: data_o <= 32'h10500073;
				12'd59: data_o <= 32'hffdff06f;
				12'd60: data_o <= 32'h87aa470d;
				12'd61: data_o <= 32'h02a77063;
				12'd62: data_o <= 32'h20000737;
				12'd63: data_o <= 32'h43180721;
				12'd64: data_o <= 32'h55754685;
				12'd65: data_o <= 32'h18638b45;
				12'd66: data_o <= 32'h073700d7;
				12'd67: data_o <= 32'hc75c2000;
				12'd68: data_o <= 32'h80824501;
				12'd69: data_o <= 32'h80825579;
				12'd70: data_o <= 32'h200007b7;
				12'd71: data_o <= 32'he19907a1;
				12'd72: data_o <= 32'h8082557d;
				12'd73: data_o <= 32'h15fd4398;
				12'd74: data_o <= 32'hdb758b05;
				12'd75: data_o <= 32'h200007b7;
				12'd76: data_o <= 32'h4501c388;
				12'd77: data_o <= 32'h17b78082;
				12'd78: data_o <= 32'hc3882000;
				12'd79: data_o <= 32'h17b78082;
				12'd80: data_o <= 32'h43c82000;
				12'd81: data_o <= 32'h0ff57513;
				12'd82: data_o <= 32'h27b78082;
				12'd83: data_o <= 32'ha4232000;
				12'd84: data_o <= 32'h27370007;
				12'd85: data_o <= 32'h20232000;
				12'd86: data_o <= 32'hc3480007;
				12'd87: data_o <= 32'h27374685;
				12'd88: data_o <= 32'hc7542000;
				12'd89: data_o <= 32'hc798470d;
				12'd90: data_o <= 32'h27b78082;
				12'd91: data_o <= 32'ha4232000;
				12'd92: data_o <= 32'h80820007;
				12'd93: data_o <= 32'h200027b7;
				12'd94: data_o <= 32'hc7d84705;
				12'd95: data_o <= 32'h37b78082;
				12'd96: data_o <= 32'h43882000;
				12'd97: data_o <= 32'h891d8082;
				12'd98: data_o <= 32'h200037b7;
				12'd99: data_o <= 32'h8082c3c8;
				12'd100: data_o <= 32'h37b7891d;
				12'd101: data_o <= 32'hc3882000;
				12'd102: data_o <= 32'h87aa8082;
				12'd103: data_o <= 32'h6733ca21;
				12'd104: data_o <= 32'h8b0d00b5;
				12'd105: data_o <= 32'he7215579;
				12'd106: data_o <= 32'hfff7c713;
				12'd107: data_o <= 32'hfff60693;
				12'd108: data_o <= 32'h6e638309;
				12'd109: data_o <= 32'hc71302d7;
				12'd110: data_o <= 32'h8309fff5;
				12'd111: data_o <= 32'h02d76963;
				12'd112: data_o <= 32'h30000737;
				12'd113: data_o <= 32'h43180741;
				12'd114: data_o <= 32'h8b055575;
				12'd115: data_o <= 32'h0737e30d;
				12'd116: data_o <= 32'hc31c3000;
				12'd117: data_o <= 32'h300007b7;
				12'd118: data_o <= 32'h07b7c3cc;
				12'd119: data_o <= 32'hc7903000;
				12'd120: data_o <= 32'h07b74705;
				12'd121: data_o <= 32'hc7d83000;
				12'd122: data_o <= 32'h80824501;
				12'd123: data_o <= 32'h80825579;
				12'd124: data_o <= 32'h30000737;
				12'd125: data_o <= 32'he1190741;
				12'd126: data_o <= 32'h8082557d;
				12'd127: data_o <= 32'hf693431c;
				12'd128: data_o <= 32'he6910047;
				12'd129: data_o <= 32'h157d8b89;
				12'd130: data_o <= 32'h4501d7fd;
				12'd131: data_o <= 32'h55718082;
				12'd132: data_o <= 32'h832a8082;
				12'd133: data_o <= 32'h3ff00e13;
				12'd134: data_o <= 32'hfff60513;
				12'd135: data_o <= 32'h0aae6363;
				12'd136: data_o <= 32'hfff68893;
				12'd137: data_o <= 32'h6f635579;
				12'd138: data_o <= 32'h0893091e;
				12'd139: data_o <= 32'h0e13fff7;
				12'd140: data_o <= 32'h696330f0;
				12'd141: data_o <= 32'h68b3091e;
				12'd142: data_o <= 32'hf89300b3;
				12'd143: data_o <= 32'h93630038;
				12'd144: data_o <= 32'h78fd0808;
				12'd145: data_o <= 32'hccf88893;
				12'd146: data_o <= 32'h0117f8b3;
				12'd147: data_o <= 32'h9b634e11;
				12'd148: data_o <= 32'hf89307c8;
				12'd149: data_o <= 32'h0e130307;
				12'd150: data_o <= 32'h85630300;
				12'd151: data_o <= 32'h951307c8;
				12'd152: data_o <= 32'h56630137;
				12'd153: data_o <= 32'h48850005;
				12'd154: data_o <= 32'h1d635579;
				12'd155: data_o <= 32'h08b70516;
				12'd156: data_o <= 32'h55790040;
				12'd157: data_o <= 32'h05187863;
				12'd158: data_o <= 32'h40000537;
				12'd159: data_o <= 32'h00452883;
				12'd160: data_o <= 32'hf8935575;
				12'd161: data_o <= 32'h9f630018;
				12'd162: data_o <= 32'h05370208;
				12'd163: data_o <= 32'hc51c4000;
				12'd164: data_o <= 32'h400007b7;
				12'd165: data_o <= 32'h0067a623;
				12'd166: data_o <= 32'h07b706c2;
				12'd167: data_o <= 32'hcb8c4000;
				12'd168: data_o <= 32'h07b78e55;
				12'd169: data_o <= 32'hcbd04000;
				12'd170: data_o <= 32'h400007b7;
				12'd171: data_o <= 32'h07b7cf98;
				12'd172: data_o <= 32'ha2234000;
				12'd173: data_o <= 32'h47050307;
				12'd174: data_o <= 32'h400007b7;
				12'd175: data_o <= 32'h4501c398;
				12'd176: data_o <= 32'h55798082;
				12'd177: data_o <= 32'h07378082;
				12'd178: data_o <= 32'h07114000;
				12'd179: data_o <= 32'h557de119;
				12'd180: data_o <= 32'h431c8082;
				12'd181: data_o <= 32'h0047f693;
				12'd182: data_o <= 32'h8b89e691;
				12'd183: data_o <= 32'hd7fd157d;
				12'd184: data_o <= 32'h80824501;
				12'd185: data_o <= 32'h80825571;
				12'd186: data_o <= 32'h148007b7;
				12'd187: data_o <= 32'h050a953e;
				12'd188: data_o <= 32'h80824108;
				12'd189: data_o <= 32'h400007b7;
				12'd190: data_o <= 32'h4108953e;
				12'd191: data_o <= 32'h85b78082;
				12'd192: data_o <= 32'h1141001e;
				12'd193: data_o <= 32'h48058593;
				12'd194: data_o <= 32'h0097c606;
				12'd195: data_o <= 32'h80e70000;
				12'd196: data_o <= 32'hc901e0e0;
				12'd197: data_o <= 32'h0ee00513;
				12'd198: data_o <= 32'h00000097;
				12'd199: data_o <= 32'he1e080e7;
				12'd200: data_o <= 32'h40b2a001;
				12'd201: data_o <= 32'h80820141;
				12'd202: data_o <= 32'hc4221141;
				12'd203: data_o <= 32'h842ac606;
				12'd204: data_o <= 32'h00044503;
				12'd205: data_o <= 32'h40b2e509;
				12'd206: data_o <= 32'h01414422;
				12'd207: data_o <= 32'h04058082;
				12'd208: data_o <= 32'h00000097;
				12'd209: data_o <= 32'hfbe080e7;
				12'd210: data_o <= 32'h1101b7e5;
				12'd211: data_o <= 32'h14b7ca26;
				12'd212: data_o <= 32'hcc220000;
				12'd213: data_o <= 32'hc64ec84a;
				12'd214: data_o <= 32'h892ace06;
				12'd215: data_o <= 32'h84934471;
				12'd216: data_o <= 32'h59f10904;
				12'd217: data_o <= 32'h008957b3;
				12'd218: data_o <= 32'h97a68bbd;
				12'd219: data_o <= 32'h0007c503;
				12'd220: data_o <= 32'h00971471;
				12'd221: data_o <= 32'h80e70000;
				12'd222: data_o <= 32'h15e3f8c0;
				12'd223: data_o <= 32'h40f2ff34;
				12'd224: data_o <= 32'h44d24462;
				12'd225: data_o <= 32'h49b24942;
				12'd226: data_o <= 32'h80826105;
				12'd227: data_o <= 32'hc4221141;
				12'd228: data_o <= 32'h1537842a;
				12'd229: data_o <= 32'h05130000;
				12'd230: data_o <= 32'hc606fe85;
				12'd231: data_o <= 32'h00000097;
				12'd232: data_o <= 32'hf8c080e7;
				12'd233: data_o <= 32'h00978522;
				12'd234: data_o <= 32'h80e70000;
				12'd235: data_o <= 32'h4529fa40;
				12'd236: data_o <= 32'h00000097;
				12'd237: data_o <= 32'hf4e080e7;
				12'd238: data_o <= 32'h0ee00513;
				12'd239: data_o <= 32'h00000097;
				12'd240: data_o <= 32'hd7a080e7;
				12'd241: data_o <= 32'h07b7a001;
				12'd242: data_o <= 32'h47151000;
				12'd243: data_o <= 32'h00e7a423;
				12'd244: data_o <= 32'h00052003;
				12'd245: data_o <= 32'h0087a783;
				12'd246: data_o <= 32'h1141cb89;
				12'd247: data_o <= 32'h0f500513;
				12'd248: data_o <= 32'h0097c606;
				12'd249: data_o <= 32'h80e70000;
				12'd250: data_o <= 32'h8082faa0;
				12'd251: data_o <= 32'h400007b7;
				12'd252: data_o <= 32'h10078793;
				12'd253: data_o <= 32'h07b7c388;
				12'd254: data_o <= 32'h87934000;
				12'd255: data_o <= 32'h07371047;
				12'd256: data_o <= 32'hc38c4000;
				12'd257: data_o <= 32'h10870713;
				12'd258: data_o <= 32'h8b85431c;
				12'd259: data_o <= 32'h07b7fff5;
				12'd260: data_o <= 32'h87934000;
				12'd261: data_o <= 32'h439c10c7;
				12'd262: data_o <= 32'h02c79263;
				12'd263: data_o <= 32'h400007b7;
				12'd264: data_o <= 32'h11078793;
				12'd265: data_o <= 32'h867d439c;
				12'd266: data_o <= 32'h00c79a63;
				12'd267: data_o <= 32'h400007b7;
				12'd268: data_o <= 32'h11478793;
				12'd269: data_o <= 32'h47854398;
				12'd270: data_o <= 32'h00f70a63;
				12'd271: data_o <= 32'h05131141;
				12'd272: data_o <= 32'hc6060405;
				12'd273: data_o <= 32'h00000097;
				12'd274: data_o <= 32'hf48080e7;
				12'd275: data_o <= 32'h11418082;
				12'd276: data_o <= 32'h0097c606;
				12'd277: data_o <= 32'h80e70000;
				12'd278: data_o <= 32'hc519d480;
				12'd279: data_o <= 32'h0d100513;
				12'd280: data_o <= 32'h00000097;
				12'd281: data_o <= 32'hf2c080e7;
				12'd282: data_o <= 32'h001e8537;
				12'd283: data_o <= 32'h48050513;
				12'd284: data_o <= 32'h00000097;
				12'd285: data_o <= 32'hd80080e7;
				12'd286: data_o <= 32'h40b2f175;
				12'd287: data_o <= 32'h80820141;
				12'd288: data_o <= 32'hde067139;
				12'd289: data_o <= 32'hda1adc16;
				12'd290: data_o <= 32'hd62ad81e;
				12'd291: data_o <= 32'hd232d42e;
				12'd292: data_o <= 32'hce3ad036;
				12'd293: data_o <= 32'hca42cc3e;
				12'd294: data_o <= 32'hc672c846;
				12'd295: data_o <= 32'hc27ac476;
				12'd296: data_o <= 32'h27f3c07e;
				12'd297: data_o <= 32'h07373420;
				12'd298: data_o <= 32'h071d8000;
				12'd299: data_o <= 32'h04e79463;
				12'd300: data_o <= 32'h00000097;
				12'd301: data_o <= 32'hcba080e7;
				12'd302: data_o <= 32'h00000097;
				12'd303: data_o <= 32'hcbc080e7;
				12'd304: data_o <= 32'h10000737;
				12'd305: data_o <= 32'h01072783;
				12'd306: data_o <= 32'h28230785;
				12'd307: data_o <= 32'h50f200f7;
				12'd308: data_o <= 32'h535252e2;
				12'd309: data_o <= 32'h553253c2;
				12'd310: data_o <= 32'h561255a2;
				12'd311: data_o <= 32'h47725682;
				12'd312: data_o <= 32'h485247e2;
				12'd313: data_o <= 32'h4e3248c2;
				12'd314: data_o <= 32'h4f124ea2;
				12'd315: data_o <= 32'h61214f82;
				12'd316: data_o <= 32'h30200073;
				12'd317: data_o <= 32'h80000737;
				12'd318: data_o <= 32'h9263072d;
				12'd319: data_o <= 32'h009702e7;
				12'd320: data_o <= 32'h80e70000;
				12'd321: data_o <= 32'h0737c800;
				12'd322: data_o <= 32'h27831000;
				12'd323: data_o <= 32'h8fc900c7;
				12'd324: data_o <= 32'h00f72623;
				12'd325: data_o <= 32'h00000097;
				12'd326: data_o <= 32'hc7c080e7;
				12'd327: data_o <= 32'h0737bf4d;
				12'd328: data_o <= 32'h26831000;
				12'd329: data_o <= 32'hc6850087;
				12'd330: data_o <= 32'h00872683;
				12'd331: data_o <= 32'h02f69163;
				12'd332: data_o <= 32'h341027f3;
				12'd333: data_o <= 32'h90730791;
				12'd334: data_o <= 32'h24233417;
				12'd335: data_o <= 32'h07370007;
				12'd336: data_o <= 32'h27831000;
				12'd337: data_o <= 32'h07850047;
				12'd338: data_o <= 32'h00f72223;
				12'd339: data_o <= 32'h0537b749;
				12'd340: data_o <= 32'h8d5df000;
				12'd341: data_o <= 32'h00000097;
				12'd342: data_o <= 32'he38080e7;
				12'd343: data_o <= 32'h05137139;
				12'd344: data_o <= 32'hde060200;
				12'd345: data_o <= 32'hda26dc22;
				12'd346: data_o <= 32'hd64ed84a;
				12'd347: data_o <= 32'hd256d452;
				12'd348: data_o <= 32'hce5ed05a;
				12'd349: data_o <= 32'h0097cc62;
				12'd350: data_o <= 32'h80e70000;
				12'd351: data_o <= 32'hc111b7a0;
				12'd352: data_o <= 32'h0513a001;
				12'd353: data_o <= 32'h00970510;
				12'd354: data_o <= 32'h80e70000;
				12'd355: data_o <= 32'h1537bb00;
				12'd356: data_o <= 32'h05130000;
				12'd357: data_o <= 32'h0097ff05;
				12'd358: data_o <= 32'h80e70000;
				12'd359: data_o <= 32'h0097d920;
				12'd360: data_o <= 32'h80e70000;
				12'd361: data_o <= 32'h0097ba00;
				12'd362: data_o <= 32'h80e70000;
				12'd363: data_o <= 32'h4529da40;
				12'd364: data_o <= 32'h00000097;
				12'd365: data_o <= 32'hd4e080e7;
				12'd366: data_o <= 32'h10000437;
				12'd367: data_o <= 32'h112237b7;
				12'd368: data_o <= 32'h01440913;
				12'd369: data_o <= 32'h34478793;
				12'd370: data_o <= 32'h00f92023;
				12'd371: data_o <= 32'hfa500793;
				12'd372: data_o <= 32'h00f900a3;
				12'd373: data_o <= 32'h879377f1;
				12'd374: data_o <= 32'h1537eef7;
				12'd375: data_o <= 32'h11231000;
				12'd376: data_o <= 32'h009700f9;
				12'd377: data_o <= 32'h80e70000;
				12'd378: data_o <= 32'h1537de40;
				12'd379: data_o <= 32'h00975000;
				12'd380: data_o <= 32'h80e70000;
				12'd381: data_o <= 32'h1537dd80;
				12'd382: data_o <= 32'h00975100;
				12'd383: data_o <= 32'h80e70000;
				12'd384: data_o <= 32'h0537dcc0;
				12'd385: data_o <= 32'h05135200;
				12'd386: data_o <= 32'h00973e05;
				12'd387: data_o <= 32'h80e70000;
				12'd388: data_o <= 32'h0537dbc0;
				12'd389: data_o <= 32'h05134000;
				12'd390: data_o <= 32'h00970385;
				12'd391: data_o <= 32'h80e70000;
				12'd392: data_o <= 32'h0537dac0;
				12'd393: data_o <= 32'h05412000;
				12'd394: data_o <= 32'h00000097;
				12'd395: data_o <= 32'hd9e080e7;
				12'd396: data_o <= 32'h100007b7;
				12'd397: data_o <= 32'ha4234709;
				12'd398: data_o <= 32'hffff00e7;
				12'd399: data_o <= 32'ha483ffff;
				12'd400: data_o <= 32'h04130087;
				12'd401: data_o <= 32'he8810144;
				12'd402: data_o <= 32'h100007b7;
				12'd403: data_o <= 32'h0047a703;
				12'd404: data_o <= 32'h0763479d;
				12'd405: data_o <= 32'h450900f7;
				12'd406: data_o <= 32'h00000097;
				12'd407: data_o <= 32'hd34080e7;
				12'd408: data_o <= 32'h87936785;
				12'd409: data_o <= 32'ha0738807;
				12'd410: data_o <= 32'h60733047;
				12'd411: data_o <= 32'h05133004;
				12'd412: data_o <= 32'h00971000;
				12'd413: data_o <= 32'h80e70000;
				12'd414: data_o <= 32'h6789ad80;
				12'd415: data_o <= 32'h71178793;
				12'd416: data_o <= 32'h10000737;
				12'd417: data_o <= 32'h01072683;
				12'd418: data_o <= 32'h17fde299;
				12'd419: data_o <= 32'h2a03eb81;
				12'd420: data_o <= 32'h47850107;
				12'd421: data_o <= 32'h00fa0663;
				12'd422: data_o <= 32'hbf7d450d;
				12'd423: data_o <= 32'hb7dd0001;
				12'd424: data_o <= 32'h0097451d;
				12'd425: data_o <= 32'h80e70000;
				12'd426: data_o <= 32'h4515aee0;
				12'd427: data_o <= 32'h00000097;
				12'd428: data_o <= 32'hada080e7;
				12'd429: data_o <= 32'h879367c1;
				12'd430: data_o <= 32'hc01cc017;
				12'd431: data_o <= 32'h0793460d;
				12'd432: data_o <= 32'h05b75fe0;
				12'd433: data_o <= 32'h854a5000;
				12'd434: data_o <= 32'h60300993;
				12'd435: data_o <= 32'h2423c05c;
				12'd436: data_o <= 32'h00970134;
				12'd437: data_o <= 32'h80e70000;
				12'd438: data_o <= 32'h07b7d7c0;
				12'd439: data_o <= 32'h879304fd;
				12'd440: data_o <= 32'hc01c2017;
				12'd441: data_o <= 32'h879367c1;
				12'd442: data_o <= 32'hc05c0ff7;
				12'd443: data_o <= 32'h010307b7;
				12'd444: data_o <= 32'h10278793;
				12'd445: data_o <= 32'h4795c41c;
				12'd446: data_o <= 32'h4619c45c;
				12'd447: data_o <= 32'h0fe00793;
				12'd448: data_o <= 32'h510005b7;
				12'd449: data_o <= 32'hc81c854a;
				12'd450: data_o <= 32'h01442a23;
				12'd451: data_o <= 32'h10000ab7;
				12'd452: data_o <= 32'h00000097;
				12'd453: data_o <= 32'hd3e080e7;
				12'd454: data_o <= 32'h00caa783;
				12'd455: data_o <= 32'hc7998b85;
				12'd456: data_o <= 32'h500007b7;
				12'd457: data_o <= 32'h439c07a1;
				12'd458: data_o <= 32'h01378463;
				12'd459: data_o <= 32'hb72d4511;
				12'd460: data_o <= 32'h47d14805;
				12'd461: data_o <= 32'h4695470d;
				12'd462: data_o <= 32'h05b74609;
				12'd463: data_o <= 32'h05375100;
				12'd464: data_o <= 32'h00975000;
				12'd465: data_o <= 32'h80e70000;
				12'd466: data_o <= 32'hc119ad00;
				12'd467: data_o <= 32'hb7294515;
				12'd468: data_o <= 32'h4741c602;
				12'd469: data_o <= 32'h97a647b2;
				12'd470: data_o <= 32'h0485c63e;
				12'd471: data_o <= 32'hfee49ce3;
				12'd472: data_o <= 32'h07934732;
				12'd473: data_o <= 32'h04630780;
				12'd474: data_o <= 32'h451900f7;
				12'd475: data_o <= 32'h8537b5f5;
				12'd476: data_o <= 32'h0513001e;
				12'd477: data_o <= 32'h00974805;
				12'd478: data_o <= 32'h80e70000;
				12'd479: data_o <= 32'hf575b500;
				12'd480: data_o <= 32'h00001537;
				12'd481: data_o <= 32'hff850513;
				12'd482: data_o <= 32'h000014b7;
				12'd483: data_o <= 32'h00000097;
				12'd484: data_o <= 32'hb9c080e7;
				12'd485: data_o <= 32'h07848493;
				12'd486: data_o <= 32'h1b374401;
				12'd487: data_o <= 32'h4c150000;
				12'd488: data_o <= 32'h00141b93;
				12'd489: data_o <= 32'h03cb0a13;
				12'd490: data_o <= 32'ha0054901;
				12'd491: data_o <= 32'h02000513;
				12'd492: data_o <= 32'h00000097;
				12'd493: data_o <= 32'hb4e080e7;
				12'd494: data_o <= 32'h0905854e;
				12'd495: data_o <= 32'h00000097;
				12'd496: data_o <= 32'hb8e080e7;
				12'd497: data_o <= 32'h0b630a11;
				12'd498: data_o <= 32'h40d80589;
				12'd499: data_o <= 32'h014a2783;
				12'd500: data_o <= 32'h000a2683;
				12'd501: data_o <= 32'h0084a983;
				12'd502: data_o <= 32'h02e787b3;
				12'd503: data_o <= 32'h55134098;
				12'd504: data_o <= 32'h955e4029;
				12'd505: data_o <= 32'h02d70733;
				12'd506: data_o <= 32'h270397ba;
				12'd507: data_o <= 32'h89b3028a;
				12'd508: data_o <= 32'h99be02e9;
				12'd509: data_o <= 32'h00000097;
				12'd510: data_o <= 32'haf4080e7;
				12'd511: data_o <= 32'h00397793;
				12'd512: data_o <= 32'h5533078e;
				12'd513: data_o <= 32'h056200f5;
				12'd514: data_o <= 32'h81e38561;
				12'd515: data_o <= 32'h0533faa9;
				12'd516: data_o <= 32'h89154080;
				12'd517: data_o <= 32'h10050513;
				12'd518: data_o <= 32'hbd3d954a;
				12'd519: data_o <= 32'he01904b1;
				12'd520: data_o <= 32'hbfbd4405;
				12'd521: data_o <= 32'h00974529;
				12'd522: data_o <= 32'h80e70000;
				12'd523: data_o <= 32'ha783ad80;
				12'd524: data_o <= 32'h8b9100ca;
				12'd525: data_o <= 32'h451de399;
				12'd526: data_o <= 32'h0513b505;
				12'd527: data_o <= 32'h009720c0;
				12'd528: data_o <= 32'h80e70000;
				12'd529: data_o <= 32'h47f9ab60;
				12'd530: data_o <= 32'hfef517e3;
				12'd531: data_o <= 32'h1111f5b7;
				12'd532: data_o <= 32'h85934615;
				12'd533: data_o <= 32'h45013215;
				12'd534: data_o <= 32'h00000097;
				12'd535: data_o <= 32'hb94080e7;
				12'd536: data_o <= 32'h000a05b7;
				12'd537: data_o <= 32'hb8000613;
				12'd538: data_o <= 32'hf8058593;
				12'd539: data_o <= 32'h00974505;
				12'd540: data_o <= 32'h80e70000;
				12'd541: data_o <= 32'h7641b7e0;
				12'd542: data_o <= 32'h060975a1;
				12'd543: data_o <= 32'h450915fd;
				12'd544: data_o <= 32'h00000097;
				12'd545: data_o <= 32'hb6c080e7;
				12'd546: data_o <= 32'h00974501;
				12'd547: data_o <= 32'h80e70000;
				12'd548: data_o <= 32'h451d8fc0;
				12'd549: data_o <= 32'h00000097;
				12'd550: data_o <= 32'h8fc080e7;
				12'd551: data_o <= 32'h00001537;
				12'd552: data_o <= 32'h00050513;
				12'd553: data_o <= 32'h00000097;
				12'd554: data_o <= 32'ha84080e7;
				12'd555: data_o <= 32'h00000097;
				12'd556: data_o <= 32'h42c080e7;
				12'd557: data_o <= 32'h1101bfe5;
				12'd558: data_o <= 32'h0437cc22;
				12'd559: data_o <= 32'h27031000;
				12'd560: data_o <= 32'hce060004;
				12'd561: data_o <= 32'hc84aca26;
				12'd562: data_o <= 32'hc452c64e;
				12'd563: data_o <= 32'h0793c256;
				12'd564: data_o <= 32'h1d630200;
				12'd565: data_o <= 32'h051304f7;
				12'd566: data_o <= 32'h0a370e10;
				12'd567: data_o <= 32'h09b72000;
				12'd568: data_o <= 32'h19372000;
				12'd569: data_o <= 32'h00971000;
				12'd570: data_o <= 32'h80e70000;
				12'd571: data_o <= 32'h4481a180;
				12'd572: data_o <= 32'h09910a21;
				12'd573: data_o <= 32'hca890913;
				12'd574: data_o <= 32'h02000a93;
				12'd575: data_o <= 32'h000a2783;
				12'd576: data_o <= 32'h0027f713;
				12'd577: data_o <= 32'h8bb1df65;
				12'd578: data_o <= 32'h0513c799;
				12'd579: data_o <= 32'h00970810;
				12'd580: data_o <= 32'h80e70000;
				12'd581: data_o <= 32'ha703a7e0;
				12'd582: data_o <= 32'h87b30009;
				12'd583: data_o <= 32'h04850124;
				12'd584: data_o <= 32'h00e78023;
				12'd585: data_o <= 32'hfd549ce3;
				12'd586: data_o <= 32'h00042023;
				12'd587: data_o <= 32'h00042703;
				12'd588: data_o <= 32'h44d240f2;
				12'd589: data_o <= 32'h00170793;
				12'd590: data_o <= 32'h00f42023;
				12'd591: data_o <= 32'h17b74462;
				12'd592: data_o <= 32'h87931000;
				12'd593: data_o <= 32'h97baca87;
				12'd594: data_o <= 32'h0007c503;
				12'd595: data_o <= 32'h49b24942;
				12'd596: data_o <= 32'h4a924a22;
				12'd597: data_o <= 32'h80826105;
				12'd598: data_o <= 32'hcaa6711d;
				12'd599: data_o <= 32'hc2d6c8ca;
				12'd600: data_o <= 32'h8aae84aa;
				12'd601: data_o <= 32'h45058932;
				12'd602: data_o <= 32'hfff70613;
				12'd603: data_o <= 32'hcca24581;
				12'd604: data_o <= 32'hc4d2c6ce;
				12'd605: data_o <= 32'hde5ec0da;
				12'd606: data_o <= 32'hc43edc62;
				12'd607: data_o <= 32'h0a868442;
				12'd608: data_o <= 32'hda66ce86;
				12'd609: data_o <= 32'hd66ed86a;
				12'd610: data_o <= 32'h89ba8a36;
				12'd611: data_o <= 32'h00000097;
				12'd612: data_o <= 32'h624080e7;
				12'd613: data_o <= 32'h015407b3;
				12'd614: data_o <= 32'h67c1c23e;
				12'd615: data_o <= 32'h40000b37;
				12'd616: data_o <= 32'h0ab717fd;
				12'd617: data_o <= 32'h0bb74000;
				12'd618: data_o <= 32'hc62a4000;
				12'd619: data_o <= 32'h0b13c82e;
				12'd620: data_o <= 32'h0c37100b;
				12'd621: data_o <= 32'hca3e5000;
				12'd622: data_o <= 32'h108a8a93;
				12'd623: data_o <= 32'h104b8b93;
				12'd624: data_o <= 32'h012b2023;
				12'd625: data_o <= 32'h4d314701;
				12'd626: data_o <= 32'h10091963;
				12'd627: data_o <= 32'h14975a63;
				12'd628: data_o <= 32'h47814d81;
				12'd629: data_o <= 32'h16134c81;
				12'd630: data_o <= 32'h96620027;
				12'd631: data_o <= 32'hce3e4210;
				12'd632: data_o <= 32'h8a3dcc3a;
				12'd633: data_o <= 32'h01b61633;
				12'd634: data_o <= 32'h00ccecb3;
				12'd635: data_o <= 32'h00000097;
				12'd636: data_o <= 32'heca080e7;
				12'd637: data_o <= 32'h476247f2;
				12'd638: data_o <= 32'h1533893d;
				12'd639: data_o <= 32'h8fc901b5;
				12'd640: data_o <= 32'h85630705;
				12'd641: data_o <= 32'h0d9101ad;
				12'd642: data_o <= 32'hfce497e3;
				12'd643: data_o <= 32'h000aa603;
				12'd644: data_o <= 32'hfe6d8a05;
				12'd645: data_o <= 32'he7b307c2;
				12'd646: data_o <= 32'ha0230197;
				12'd647: data_o <= 32'h45e300fb;
				12'd648: data_o <= 32'ha783fa97;
				12'd649: data_o <= 32'h8b85000a;
				12'd650: data_o <= 32'h07b7ffed;
				12'd651: data_o <= 32'h87934000;
				12'd652: data_o <= 32'h439810c7;
				12'd653: data_o <= 32'h400007b7;
				12'd654: data_o <= 32'h11078793;
				12'd655: data_o <= 32'h0007ac83;
				12'd656: data_o <= 32'hc78147a2;
				12'd657: data_o <= 32'hc5634781;
				12'd658: data_o <= 32'hd793060c;
				12'd659: data_o <= 32'h8f3d41fc;
				12'd660: data_o <= 32'h40f706b3;
				12'd661: data_o <= 32'h0197c5b3;
				12'd662: data_o <= 32'h00d73633;
				12'd663: data_o <= 32'h87368d9d;
				12'd664: data_o <= 32'h80638d91;
				12'd665: data_o <= 32'h47b20209;
				12'd666: data_o <= 32'h8533864e;
				12'd667: data_o <= 32'h47c200f6;
				12'd668: data_o <= 32'h00d53733;
				12'd669: data_o <= 32'h95ba95be;
				12'd670: data_o <= 32'h00000097;
				12'd671: data_o <= 32'h500080e7;
				12'd672: data_o <= 32'h47a1872a;
				12'd673: data_o <= 32'h000a0863;
				12'd674: data_o <= 32'h67a14685;
				12'd675: data_o <= 32'h00da1463;
				12'd676: data_o <= 32'h08000793;
				12'd677: data_o <= 32'hfffcc693;
				12'd678: data_o <= 32'h8f9582fd;
				12'd679: data_o <= 32'he363e581;
				12'd680: data_o <= 32'h87ba00e7;
				12'd681: data_o <= 32'h000cd463;
				12'd682: data_o <= 32'h40f007b3;
				12'd683: data_o <= 32'h87c107c2;
				12'd684: data_o <= 32'h00f41023;
				12'd685: data_o <= 32'h04094792;
				12'd686: data_o <= 32'hf0f414e3;
				12'd687: data_o <= 32'h446640f6;
				12'd688: data_o <= 32'h494644d6;
				12'd689: data_o <= 32'h4a2649b6;
				12'd690: data_o <= 32'h4b064a96;
				12'd691: data_o <= 32'h5c625bf2;
				12'd692: data_o <= 32'h5d425cd2;
				12'd693: data_o <= 32'h61255db2;
				12'd694: data_o <= 32'h0d938082;
				12'd695: data_o <= 32'h070a0017;
				12'd696: data_o <= 32'h43149762;
				12'd697: data_o <= 32'hfcb347d2;
				12'd698: data_o <= 32'h009700f6;
				12'd699: data_o <= 32'h80e70000;
				12'd700: data_o <= 32'h4709dcc0;
				12'd701: data_o <= 32'h02e91163;
				12'd702: data_o <= 32'h0097cc2a;
				12'd703: data_o <= 32'h80e70000;
				12'd704: data_o <= 32'h47e2dbc0;
				12'd705: data_o <= 32'h8d5d0522;
				12'd706: data_o <= 32'h01051793;
				12'd707: data_o <= 32'h07c287c1;
				12'd708: data_o <= 32'h876e83c1;
				12'd709: data_o <= 32'h1793bde5;
				12'd710: data_o <= 32'h87e10185;
				12'd711: data_o <= 32'hb7fd07c2;
				12'd712: data_o <= 32'h4c814781;
				12'd713: data_o <= 32'h1141b5e5;
				12'd714: data_o <= 32'h84b2c226;
				12'd715: data_o <= 32'h0486c422;
				12'd716: data_o <= 32'hc606842e;
				12'd717: data_o <= 32'hf09794a2;
				12'd718: data_o <= 32'h80e7ffff;
				12'd719: data_o <= 32'h05137f20;
				12'd720: data_o <= 32'hf0970200;
				12'd721: data_o <= 32'h80e7ffff;
				12'd722: data_o <= 32'h15037bc0;
				12'd723: data_o <= 32'h04090004;
				12'd724: data_o <= 32'hfffff097;
				12'd725: data_o <= 32'h7fa080e7;
				12'd726: data_o <= 32'hfe9413e3;
				12'd727: data_o <= 32'h40b24422;
				12'd728: data_o <= 32'h45294492;
				12'd729: data_o <= 32'hf3170141;
				12'd730: data_o <= 32'h0067ffff;
				12'd731: data_o <= 32'h711d7983;
				12'd732: data_o <= 32'h0726de5e;
				12'd733: data_o <= 32'h17938bbe;
				12'd734: data_o <= 32'h8fd90046;
				12'd735: data_o <= 32'h0047e793;
				12'd736: data_o <= 32'h06c2cca2;
				12'd737: data_o <= 32'h10000437;
				12'd738: data_o <= 32'hdc62c0da;
				12'd739: data_o <= 32'h0413c63e;
				12'd740: data_o <= 32'he7930144;
				12'd741: data_o <= 32'h1b130016;
				12'd742: data_o <= 32'h8c370025;
				12'd743: data_o <= 32'hcaa6001e;
				12'd744: data_o <= 32'hc6cec8ca;
				12'd745: data_o <= 32'hda66c4d2;
				12'd746: data_o <= 32'hd66ed86a;
				12'd747: data_o <= 32'hc2d6ce86;
				12'd748: data_o <= 32'h8a2e892a;
				12'd749: data_o <= 32'hc43e89b2;
				12'd750: data_o <= 32'h44819b22;
				12'd751: data_o <= 32'h02000c93;
				12'd752: data_o <= 32'h0c134d11;
				12'd753: data_o <= 32'h5dfd480c;
				12'd754: data_o <= 32'ha0258aa2;
				12'd755: data_o <= 32'hc83eca3a;
				12'd756: data_o <= 32'h00000097;
				12'd757: data_o <= 32'hce6080e7;
				12'd758: data_o <= 32'h475247c2;
				12'd759: data_o <= 32'h00f51533;
				12'd760: data_o <= 32'h8f4907a1;
				12'd761: data_o <= 32'hff9794e3;
				12'd762: data_o <= 32'h00eaa023;
				12'd763: data_o <= 32'h85630a91;
				12'd764: data_o <= 32'h4781016a;
				12'd765: data_o <= 32'hbfd94701;
				12'd766: data_o <= 32'h05b7864a;
				12'd767: data_o <= 32'h85225100;
				12'd768: data_o <= 32'h409a0ab3;
				12'd769: data_o <= 32'h00000097;
				12'd770: data_o <= 32'h84a080e7;
				12'd771: data_o <= 32'h015d5363;
				12'd772: data_o <= 32'h48224a91;
				12'd773: data_o <= 32'h874a47b2;
				12'd774: data_o <= 32'h460586d6;
				12'd775: data_o <= 32'h510005b7;
				12'd776: data_o <= 32'h50000537;
				12'd777: data_o <= 32'hfffff097;
				12'd778: data_o <= 32'h5ee080e7;
				12'd779: data_o <= 32'h0513cd59;
				12'd780: data_o <= 32'hf0970820;
				12'd781: data_o <= 32'h80e7ffff;
				12'd782: data_o <= 32'h961375a0;
				12'd783: data_o <= 32'h965e0014;
				12'd784: data_o <= 32'h45854681;
				12'd785: data_o <= 32'h86634791;
				12'd786: data_o <= 32'h47c10009;
				12'd787: data_o <= 32'h00b99363;
				12'd788: data_o <= 32'hd83347a1;
				12'd789: data_o <= 32'hce3202fc;
				12'd790: data_o <= 32'hc836cc3e;
				12'd791: data_o <= 32'h0306d533;
				12'd792: data_o <= 32'hf097ca42;
				12'd793: data_o <= 32'h80e7ffff;
				12'd794: data_o <= 32'h46c26860;
				12'd795: data_o <= 32'h47e24852;
				12'd796: data_o <= 32'hf8334585;
				12'd797: data_o <= 32'h87130306;
				12'd798: data_o <= 32'h9733fff7;
				12'd799: data_o <= 32'h074200e5;
				12'd800: data_o <= 32'h83414672;
				12'd801: data_o <= 32'h06090685;
				12'd802: data_o <= 32'h02f80833;
				12'd803: data_o <= 32'h00fd97b3;
				12'd804: data_o <= 32'hfff7c793;
				12'd805: data_o <= 32'h01055533;
				12'd806: data_o <= 32'h8fb98fe9;
				12'd807: data_o <= 32'h1f238f99;
				12'd808: data_o <= 32'h91e3fef6;
				12'd809: data_o <= 32'h0491fada;
				12'd810: data_o <= 32'hf344c0e3;
				12'd811: data_o <= 32'h446640f6;
				12'd812: data_o <= 32'h494644d6;
				12'd813: data_o <= 32'h4a2649b6;
				12'd814: data_o <= 32'h4b064a96;
				12'd815: data_o <= 32'h5c625bf2;
				12'd816: data_o <= 32'h5d425cd2;
				12'd817: data_o <= 32'h61255db2;
				12'd818: data_o <= 32'h85628082;
				12'd819: data_o <= 32'hfffff097;
				12'd820: data_o <= 32'h5fa080e7;
				12'd821: data_o <= 32'hb795fd29;
				12'd822: data_o <= 32'h07b7711d;
				12'd823: data_o <= 32'h07131000;
				12'd824: data_o <= 32'ha0230200;
				12'd825: data_o <= 32'hce8600e7;
				12'd826: data_o <= 32'hcaa6cca2;
				12'd827: data_o <= 32'hc6cec8ca;
				12'd828: data_o <= 32'hc2d6c4d2;
				12'd829: data_o <= 32'hde5ec0da;
				12'd830: data_o <= 32'h0097dc62;
				12'd831: data_o <= 32'h80e70000;
				12'd832: data_o <= 32'h0793bbc0;
				12'd833: data_o <= 32'h076304d0;
				12'd834: data_o <= 32'h051320f5;
				12'd835: data_o <= 32'hf0970830;
				12'd836: data_o <= 32'h80e7ffff;
				12'd837: data_o <= 32'h009767e0;
				12'd838: data_o <= 32'h80e70000;
				12'd839: data_o <= 32'h842aba00;
				12'd840: data_o <= 32'h0097892a;
				12'd841: data_o <= 32'h80e70000;
				12'd842: data_o <= 32'h8a2ab940;
				12'd843: data_o <= 32'h00000097;
				12'd844: data_o <= 32'hb8a080e7;
				12'd845: data_o <= 32'h89aa478d;
				12'd846: data_o <= 32'h0087c763;
				12'd847: data_o <= 32'hc46347fd;
				12'd848: data_o <= 32'hd8630147;
				12'd849: data_o <= 32'h051300a7;
				12'd850: data_o <= 32'hf0970840;
				12'd851: data_o <= 32'h80e7ffff;
				12'd852: data_o <= 32'h478d6420;
				12'd853: data_o <= 32'h00f41463;
				12'd854: data_o <= 32'h49014405;
				12'd855: data_o <= 32'h00001ab7;
				12'd856: data_o <= 32'h8a934481;
				12'd857: data_o <= 32'h4b610a4a;
				12'd858: data_o <= 32'h015487b3;
				12'd859: data_o <= 32'hf0974388;
				12'd860: data_o <= 32'h80e7ffff;
				12'd861: data_o <= 32'h07b35860;
				12'd862: data_o <= 32'hc3880091;
				12'd863: data_o <= 32'h95e30491;
				12'd864: data_o <= 32'h1c37ff64;
				12'd865: data_o <= 32'h0bb75000;
				12'd866: data_o <= 32'h4b095000;
				12'd867: data_o <= 32'hc40c0c13;
				12'd868: data_o <= 32'h00000097;
				12'd869: data_o <= 32'hb26080e7;
				12'd870: data_o <= 32'h1d6384aa;
				12'd871: data_o <= 32'h00971964;
				12'd872: data_o <= 32'h80e70000;
				12'd873: data_o <= 32'h0522b180;
				12'd874: data_o <= 32'h14938d45;
				12'd875: data_o <= 32'h84c10105;
				12'd876: data_o <= 32'h80c104c2;
				12'd877: data_o <= 32'h009ba023;
				12'd878: data_o <= 32'h9be30b91;
				12'd879: data_o <= 32'h4785fd8b;
				12'd880: data_o <= 32'h10001b37;
				12'd881: data_o <= 32'h16f41d63;
				12'd882: data_o <= 32'hc68b0793;
				12'd883: data_o <= 32'h86d24705;
				12'd884: data_o <= 32'h0593864a;
				12'd885: data_o <= 32'h05130200;
				12'd886: data_o <= 32'h00973100;
				12'd887: data_o <= 32'h80e70000;
				12'd888: data_o <= 32'h0737d940;
				12'd889: data_o <= 32'h06935000;
				12'd890: data_o <= 32'h07b7c68b;
				12'd891: data_o <= 32'h07135000;
				12'd892: data_o <= 32'hd6030807;
				12'd893: data_o <= 32'h06890006;
				12'd894: data_o <= 32'h0791c390;
				12'd895: data_o <= 32'hfee79be3;
				12'd896: data_o <= 32'h14b74785;
				12'd897: data_o <= 32'h1b631000;
				12'd898: data_o <= 32'h879314f9;
				12'd899: data_o <= 32'h4701c544;
				12'd900: data_o <= 32'h460986ce;
				12'd901: data_o <= 32'h051345a9;
				12'd902: data_o <= 32'h00970200;
				12'd903: data_o <= 32'h80e70000;
				12'd904: data_o <= 32'h4401d540;
				12'd905: data_o <= 32'h87b34961;
				12'd906: data_o <= 32'h4388008a;
				12'd907: data_o <= 32'hfffff097;
				12'd908: data_o <= 32'h4c8080e7;
				12'd909: data_o <= 32'h00810733;
				12'd910: data_o <= 32'h083c4318;
				12'd911: data_o <= 32'h8d1997a2;
				12'd912: data_o <= 32'h0411c388;
				12'd913: data_o <= 32'hff2411e3;
				12'd914: data_o <= 32'h100016b7;
				12'd915: data_o <= 32'hc5448713;
				12'd916: data_o <= 32'h44014785;
				12'd917: data_o <= 32'hc5468693;
				12'd918: data_o <= 32'h161345a9;
				12'd919: data_o <= 32'h96360014;
				12'd920: data_o <= 32'h00271503;
				12'd921: data_o <= 32'h00061603;
				12'd922: data_o <= 32'h00a65363;
				12'd923: data_o <= 32'h0785843e;
				12'd924: data_o <= 32'h94e30709;
				12'd925: data_o <= 32'h1537feb7;
				12'd926: data_o <= 32'h06130000;
				12'd927: data_o <= 32'h05930200;
				12'd928: data_o <= 32'h0513c68b;
				12'd929: data_o <= 32'h009700c5;
				12'd930: data_o <= 32'h80e70000;
				12'd931: data_o <= 32'h1537ca00;
				12'd932: data_o <= 32'h46290000;
				12'd933: data_o <= 32'hc5448593;
				12'd934: data_o <= 32'h01450513;
				12'd935: data_o <= 32'h00000097;
				12'd936: data_o <= 32'hc8a080e7;
				12'd937: data_o <= 32'h00001537;
				12'd938: data_o <= 32'h01c50513;
				12'd939: data_o <= 32'hfffff097;
				12'd940: data_o <= 32'h47c080e7;
				12'd941: data_o <= 32'hf0978522;
				12'd942: data_o <= 32'h80e7ffff;
				12'd943: data_o <= 32'h15374940;
				12'd944: data_o <= 32'h05130000;
				12'd945: data_o <= 32'hf0970245;
				12'd946: data_o <= 32'h80e7ffff;
				12'd947: data_o <= 32'h08204620;
				12'd948: data_o <= 32'h02000513;
				12'd949: data_o <= 32'hfffff097;
				12'd950: data_o <= 32'h42a080e7;
				12'd951: data_o <= 32'h04114008;
				12'd952: data_o <= 32'hfffff097;
				12'd953: data_o <= 32'h46a080e7;
				12'd954: data_o <= 32'h93e3181c;
				12'd955: data_o <= 32'h4466fe87;
				12'd956: data_o <= 32'h44d640f6;
				12'd957: data_o <= 32'h49b64946;
				12'd958: data_o <= 32'h4a964a26;
				12'd959: data_o <= 32'h5bf24b06;
				12'd960: data_o <= 32'h15375c62;
				12'd961: data_o <= 32'h05130000;
				12'd962: data_o <= 32'h61250305;
				12'd963: data_o <= 32'hfffff317;
				12'd964: data_o <= 32'h41c30067;
				12'd965: data_o <= 32'h00000097;
				12'd966: data_o <= 32'h9a2080e7;
				12'd967: data_o <= 32'h04300793;
				12'd968: data_o <= 32'hdef515e3;
				12'd969: data_o <= 32'h00000097;
				12'd970: data_o <= 32'h992080e7;
				12'd971: data_o <= 32'h1ee34785;
				12'd972: data_o <= 32'hb3d5dcf5;
				12'd973: data_o <= 32'h01851493;
				12'd974: data_o <= 32'h04c284e1;
				12'd975: data_o <= 32'h0813bd8d;
				12'd976: data_o <= 32'h4785c68b;
				12'd977: data_o <= 32'h86ca8752;
				12'd978: data_o <= 32'h05938622;
				12'd979: data_o <= 32'h05130200;
				12'd980: data_o <= 32'h00973100;
				12'd981: data_o <= 32'h80e70000;
				12'd982: data_o <= 32'hb561a060;
				12'd983: data_o <= 32'hc5448813;
				12'd984: data_o <= 32'h874e4781;
				12'd985: data_o <= 32'h864a4689;
				12'd986: data_o <= 32'h051345a9;
				12'd987: data_o <= 32'h00970200;
				12'd988: data_o <= 32'h80e70000;
				12'd989: data_o <= 32'hb5759ea0;
				12'd990: data_o <= 32'h02060063;
				12'd991: data_o <= 32'h02000793;
				12'd992: data_o <= 32'h40c787b3;
				12'd993: data_o <= 32'h00f04c63;
				12'd994: data_o <= 32'hfe060613;
				12'd995: data_o <= 32'h00c5d533;
				12'd996: data_o <= 32'h00000713;
				12'd997: data_o <= 32'h00070593;
				12'd998: data_o <= 32'h00008067;
				12'd999: data_o <= 32'h00c5d733;
				12'd1000: data_o <= 32'h00c55533;
				12'd1001: data_o <= 32'h00f595b3;
				12'd1002: data_o <= 32'h00b56533;
				12'd1003: data_o <= 32'hfe9ff06f;
				12'd1004: data_o <= 32'h02060063;
				12'd1005: data_o <= 32'h02000793;
				12'd1006: data_o <= 32'h40c787b3;
				12'd1007: data_o <= 32'h00f04c63;
				12'd1008: data_o <= 32'hfe060613;
				12'd1009: data_o <= 32'h00c515b3;
				12'd1010: data_o <= 32'h00000713;
				12'd1011: data_o <= 32'h00070513;
				12'd1012: data_o <= 32'h00008067;
				12'd1013: data_o <= 32'h00c51733;
				12'd1014: data_o <= 32'h00c595b3;
				12'd1015: data_o <= 32'h00f55533;
				12'd1016: data_o <= 32'h00a5e5b3;
				12'd1017: data_o <= 32'hfe9ff06f;
				12'd1018: data_o <= 32'h4c494146;
				12'd1019: data_o <= 32'h00000020;
				12'd1020: data_o <= 32'h4f495047;
				12'd1021: data_o <= 32'h00000020;
				12'd1022: data_o <= 32'h4d4d4547;
				12'd1024: data_o <= 32'h544f4f42;
				12'd1025: data_o <= 32'h0a4b4f20;
				12'd1027: data_o <= 32'h44444948;
				12'd1028: data_o <= 32'h00004e45;
				12'd1029: data_o <= 32'h524f4353;
				12'd1030: data_o <= 32'h00005345;
				12'd1031: data_o <= 32'h53414c43;
				12'd1032: data_o <= 32'h00002053;
				12'd1033: data_o <= 32'h54454d0a;
				12'd1034: data_o <= 32'h53434952;
				12'd1036: data_o <= 32'h464e490a;
				12'd1037: data_o <= 32'h4f205245;
				12'd1038: data_o <= 32'h00000a4b;
				12'd1039: data_o <= 32'h00000001;
				12'd1040: data_o <= 32'h00000002;
				12'd1041: data_o <= 32'hfffffffd;
				12'd1042: data_o <= 32'h00000004;
				12'd1043: data_o <= 32'h00000005;
				12'd1044: data_o <= 32'hffffffff;
				12'd1046: data_o <= 32'h00000001;
				12'd1048: data_o <= 32'hfffffffe;
				12'd1049: data_o <= 32'h00000002;
				12'd1050: data_o <= 32'h00000001;
				12'd1051: data_o <= 32'h00000003;
				12'd1052: data_o <= 32'h00000001;
				12'd1053: data_o <= 32'h00000001;
				12'd1054: data_o <= 32'h00000001;
				12'd1055: data_o <= 32'hfffffffe;
				12'd1056: data_o <= 32'h00000003;
				12'd1057: data_o <= 32'hfffffffc;
				12'd1058: data_o <= 32'h00000005;
				12'd1059: data_o <= 32'h00000006;
				12'd1060: data_o <= 32'h33323130;
				12'd1061: data_o <= 32'h37363534;
				12'd1062: data_o <= 32'h62613938;
				12'd1063: data_o <= 32'h66656463;
				12'd1065: data_o <= 32'h00000200;
				12'd1066: data_o <= 32'h00000204;
				12'd1067: data_o <= 32'h00000208;
				12'd1068: data_o <= 32'h0000020c;
				12'd1069: data_o <= 32'h00000210;
				12'd1070: data_o <= 32'h00000214;
				12'd1071: data_o <= 32'h00000020;
				default: data_o <= 0;
			endcase
endmodule
module morphcore_soc (
	clk_i,
	rst_ni,
	uart_rx_i,
	uart_tx_o,
	gpio_i,
	gpio_o
);
	input wire clk_i;
	input wire rst_ni;
	input wire uart_rx_i;
	output wire uart_tx_o;
	input wire [7:0] gpio_i;
	output wire [7:0] gpio_o;
	wire [2:0] hreq;
	wire [2:0] hgnt;
	wire [2:0] hvalid;
	wire [2:0] herr;
	wire [2:0] hwe;
	wire [2:0] dreq;
	wire [2:0] dgnt;
	reg [2:0] dvalid;
	wire [2:0] derr;
	wire [95:0] haddr;
	wire [95:0] hwdata;
	wire [95:0] hrdata;
	wire [95:0] drdata;
	wire [11:0] hbe;
	wire [31:0] addr;
	wire [31:0] wdata;
	wire [3:0] be;
	wire we;
	assign hwe[0] = 0;
	assign hbe[0+:4] = 4'hf;
	assign hwdata[0+:32] = 0;
	localparam [31:0] morphcore_map_pkg_ACT_BASE = 32'h50000000;
	localparam [31:0] morphcore_map_pkg_DMA_BASE = 32'h30000000;
	localparam [31:0] morphcore_map_pkg_GPIO_BASE = 32'h20001000;
	localparam signed [31:0] morphcore_map_pkg_IO_COUNT = 9;
	localparam [31:0] morphcore_map_pkg_IRQ_BASE = 32'h20003000;
	localparam [31:0] morphcore_map_pkg_NPU_BASE = 32'h40000000;
	localparam [31:0] morphcore_map_pkg_OUTPUT_BASE = 32'h52000000;
	localparam [31:0] morphcore_map_pkg_TIMER_BASE = 32'h20002000;
	localparam [31:0] morphcore_map_pkg_UART_BASE = 32'h20000000;
	localparam [31:0] morphcore_map_pkg_WEIGHT_BASE = 32'h51000000;
	localparam [287:0] morphcore_map_pkg_IO_BASES = {morphcore_map_pkg_OUTPUT_BASE, morphcore_map_pkg_WEIGHT_BASE, morphcore_map_pkg_ACT_BASE, morphcore_map_pkg_NPU_BASE, morphcore_map_pkg_DMA_BASE, morphcore_map_pkg_IRQ_BASE, morphcore_map_pkg_TIMER_BASE, morphcore_map_pkg_GPIO_BASE, morphcore_map_pkg_UART_BASE};
	localparam [31:0] morphcore_map_pkg_ACT_SIZE = 32'd4096;
	localparam [31:0] morphcore_map_pkg_DMA_SIZE = 32'd20;
	localparam [31:0] morphcore_map_pkg_GPIO_SIZE = 32'd8;
	localparam [31:0] morphcore_map_pkg_IRQ_SIZE = 32'd8;
	localparam [31:0] morphcore_map_pkg_NPU_SIZE = 32'd2048;
	localparam [31:0] morphcore_map_pkg_OUTPUT_SIZE = 32'd992;
	localparam [31:0] morphcore_map_pkg_TIMER_SIZE = 32'd16;
	localparam [31:0] morphcore_map_pkg_UART_SIZE = 32'd16;
	localparam [31:0] morphcore_map_pkg_WEIGHT_SIZE = 32'd4096;
	localparam [287:0] morphcore_map_pkg_IO_SIZES = {morphcore_map_pkg_OUTPUT_SIZE, morphcore_map_pkg_WEIGHT_SIZE, morphcore_map_pkg_ACT_SIZE, morphcore_map_pkg_NPU_SIZE, morphcore_map_pkg_DMA_SIZE, morphcore_map_pkg_IRQ_SIZE, morphcore_map_pkg_TIMER_SIZE, morphcore_map_pkg_GPIO_SIZE, morphcore_map_pkg_UART_SIZE};
	localparam [31:0] morphcore_map_pkg_RAM_BASE = 32'h10000000;
	localparam [31:0] morphcore_map_pkg_RAM_SIZE = 32'd4096;
	localparam [31:0] morphcore_map_pkg_ROM_BASE = 32'h00000000;
	localparam [31:0] morphcore_map_pkg_ROM_SIZE = 32'd16384;
	morphcore_system_bus #(
		.ROM_BASE(morphcore_map_pkg_ROM_BASE),
		.RAM_BASE(morphcore_map_pkg_RAM_BASE),
		.ROM_BYTES(morphcore_map_pkg_ROM_SIZE),
		.RAM_BYTES(morphcore_map_pkg_RAM_SIZE),
		.IO_COUNT(morphcore_map_pkg_IO_COUNT),
		.IO_BASES(morphcore_map_pkg_IO_BASES),
		.IO_SIZES(morphcore_map_pkg_IO_SIZES)
	) fabric(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.h_req_i(hreq),
		.h_we_i(hwe),
		.h_addr_i(haddr),
		.h_wdata_i(hwdata),
		.h_be_i(hbe),
		.h_gnt_o(hgnt),
		.h_valid_o(hvalid),
		.h_err_o(herr),
		.h_rdata_o(hrdata),
		.d_req_o(dreq),
		.d_addr_o(addr),
		.d_wdata_o(wdata),
		.d_be_o(be),
		.d_we_o(we),
		.d_gnt_i(dgnt),
		.d_valid_i(dvalid),
		.d_err_i(derr),
		.d_rdata_i(drdata)
	);
	assign dgnt[0] = dreq[0];
	assign derr[0] = 0;
	always @(posedge clk_i) dvalid[0] <= rst_ni && dreq[0];
	morphcore_boot_rom boot(
		.clk_i(clk_i),
		.en_i(dreq[0]),
		.word_i(addr[13:2]),
		.data_o(drdata[0+:32])
	);
	wire sys_gnt;
	wire sys_valid;
	wire nmem_req;
	wire nmem_gnt;
	wire nmem_valid;
	wire nmem_err;
	wire [31:0] sys_rdata;
	wire [31:0] nmem_addr;
	wire [31:0] nmem_rdata;
	wire bank_window = (addr[31:12] == morphcore_map_pkg_ACT_BASE[31:12]) || (addr[31:12] == morphcore_map_pkg_WEIGHT_BASE[31:12]);
	reg io_bank_q;
	always @(posedge clk_i)
		if (sys_gnt)
			io_bank_q <= dreq[2];
	morphcore_soc_memory memory(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.sys_req_i(dreq[1] || (dreq[2] && bank_window)),
		.sys_we_i(we),
		.sys_addr_i(addr),
		.sys_wdata_i(wdata),
		.sys_be_i(be),
		.sys_gnt_o(sys_gnt),
		.sys_valid_o(sys_valid),
		.sys_rdata_o(sys_rdata),
		.npu_req_i(nmem_req),
		.npu_addr_i(nmem_addr),
		.npu_gnt_o(nmem_gnt),
		.npu_valid_o(nmem_valid),
		.npu_err_o(nmem_err),
		.npu_rdata_o(nmem_rdata)
	);
	assign dgnt[1] = sys_gnt && dreq[1];
	wire [1:1] sv2v_tmp_A4ADE;
	assign sv2v_tmp_A4ADE = sys_valid && !io_bank_q;
	always @(*) dvalid[1] = sv2v_tmp_A4ADE;
	assign drdata[32+:32] = sys_rdata;
	assign derr[1] = 0;
	wire dready;
	wire dbusy;
	wire ddone;
	wire derror;
	wire dstart;
	wire [31:0] dsrc;
	wire [31:0] ddst;
	wire [31:0] dwords;
	morphcore_dma_bus_host dma_host(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.start_i(dstart),
		.ready_o(dready),
		.src_i(dsrc),
		.dst_i(ddst),
		.words_i(dwords),
		.busy_o(dbusy),
		.done_o(ddone),
		.error_o(derror),
		.req_o(hreq[2]),
		.we_o(hwe[2]),
		.addr_o(haddr[64+:32]),
		.wdata_o(hwdata[64+:32]),
		.be_o(hbe[8+:4]),
		.gnt_i(hgnt[2]),
		.valid_i(hvalid[2]),
		.err_i(herr[2]),
		.rdata_i(hrdata[64+:32])
	);
	reg [31:0] cycles_q;
	reg [31:0] dma_bytes_q;
	reg [31:0] wait_q;
	reg dma_write_q;
	always @(posedge clk_i)
		if (!rst_ni) begin
			cycles_q <= 0;
			dma_bytes_q <= 0;
			wait_q <= 0;
			dma_write_q <= 0;
		end
		else begin
			cycles_q <= cycles_q + 1;
			if (|(hreq & ~hgnt))
				wait_q <= wait_q + 1;
			if (hgnt[2])
				dma_write_q <= hwe[2];
			if ((hvalid[2] && !herr[2]) && dma_write_q)
				dma_bytes_q <= dma_bytes_q + 4;
		end
	wire pgnt;
	wire pvalid;
	wire perr;
	wire ngnt;
	wire nvalid;
	wire nerr;
	wire ndone;
	wire timer_irq;
	wire external_irq;
	wire [31:0] pdata;
	wire [31:0] ndata;
	wire n_window = (addr[31:12] == morphcore_map_pkg_NPU_BASE[31:12]) || (addr[31:12] == morphcore_map_pkg_OUTPUT_BASE[31:12]);
	morphcore_peripherals io(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.req_i((dreq[2] && !bank_window) && !n_window),
		.we_i(we),
		.addr_i(addr),
		.wdata_i(wdata),
		.be_i(be),
		.gnt_o(pgnt),
		.valid_o(pvalid),
		.err_o(perr),
		.rdata_o(pdata),
		.uart_rx_i(uart_rx_i),
		.uart_tx_o(uart_tx_o),
		.gpio_i(gpio_i),
		.gpio_o(gpio_o),
		.timer_irq_o(timer_irq),
		.external_irq_o(external_irq),
		.npu_done_i(ndone),
		.dma_ready_i(dready),
		.dma_busy_i(dbusy),
		.dma_done_i(ddone),
		.dma_error_i(derror),
		.dma_start_o(dstart),
		.dma_src_o(dsrc),
		.dma_dst_o(ddst),
		.dma_words_o(dwords)
	);
	morphcore_npu_device npu(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.req_i(dreq[2] && n_window),
		.we_i(we),
		.addr_i(addr),
		.wdata_i(wdata),
		.be_i(be),
		.gnt_o(ngnt),
		.valid_o(nvalid),
		.err_o(nerr),
		.rdata_o(ndata),
		.total_cycles_i(cycles_q),
		.dma_bytes_i(dma_bytes_q),
		.bus_wait_i(wait_q),
		.npu_done_o(ndone),
		.mem_req_o(nmem_req),
		.mem_addr_o(nmem_addr),
		.mem_gnt_i(nmem_gnt),
		.mem_valid_i(nmem_valid),
		.mem_err_i(nmem_err),
		.mem_rdata_i(nmem_rdata)
	);
	assign dgnt[2] = dreq[2] && (bank_window ? sys_gnt : (n_window ? ngnt : pgnt));
	wire [1:1] sv2v_tmp_B7D1B;
	assign sv2v_tmp_B7D1B = ((sys_valid && io_bank_q) || pvalid) || nvalid;
	always @(*) dvalid[2] = sv2v_tmp_B7D1B;
	assign derr[2] = (pvalid && perr) || (nvalid && nerr);
	assign drdata[64+:32] = (nvalid ? ndata : (pvalid ? pdata : sys_rdata));
	localparam [31:0] ibex_pkg_IC_NUM_WAYS = 2;
	localparam signed [31:0] ibex_pkg_IbexMuBiWidth = 4;
	localparam [3:0] ibex_pkg_IbexMuBiOff = 4'b1010;
	localparam [3:0] ibex_pkg_IbexMuBiOn = 4'b0101;
	localparam [31:0] prim_ram_1p_pkg_Ram1pReqWidth = 32'd13;
	localparam [12:0] prim_ram_1p_pkg_RAM_1P_CFG_REQ_DEFAULT = 1'sb0;
	localparam [31:0] sv2v_uu_cpu_ext_hart_id_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_cpu_ext_boot_addr_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_cpu_ext_trvk_heap_base_addr_i_0 = 1'sb0;
	localparam [6:0] sv2v_uu_cpu_ext_instr_rdata_intg_i_0 = 1'sb0;
	localparam [6:0] sv2v_uu_cpu_ext_data_rdata_intg_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_cpu_ext_trvk_revbm_rdata_i_0 = 1'sb0;
	localparam [6:0] sv2v_uu_cpu_ext_trvk_revbm_rdata_intg_i_0 = 1'sb0;
	localparam [14:0] sv2v_uu_cpu_ext_irq_fast_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_cpu_ibex_pkg_SCRAMBLE_KEY_W = 128;
	localparam [127:0] sv2v_uu_cpu_ext_scramble_key_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_cpu_ibex_pkg_SCRAMBLE_NONCE_W = 64;
	localparam [63:0] sv2v_uu_cpu_ext_scramble_nonce_i_0 = 1'sb0;
	ibex_top #(
		.WritebackStage(1'b1),
		.BranchTargetALU(1'b1),
		.RV32M(32'sd1),
		.BaseIsa(32'sd0),
		.RV32ZC(32'sd0)
	) cpu(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.test_en_i(1'b0),
		.scan_rst_ni(1'b1),
		.ram_cfg_icache_tag_i({ibex_pkg_IC_NUM_WAYS {prim_ram_1p_pkg_RAM_1P_CFG_REQ_DEFAULT}}),
		.ram_cfg_icache_data_i({ibex_pkg_IC_NUM_WAYS {prim_ram_1p_pkg_RAM_1P_CFG_REQ_DEFAULT}}),
		.ram_cfg_icache_tag_o(),
		.ram_cfg_icache_data_o(),
		.hart_id_i(sv2v_uu_cpu_ext_hart_id_i_0),
		.boot_addr_i(sv2v_uu_cpu_ext_boot_addr_i_0),
		.trvk_heap_base_addr_i(sv2v_uu_cpu_ext_trvk_heap_base_addr_i_0),
		.instr_req_o(hreq[0]),
		.instr_gnt_i(hgnt[0]),
		.instr_rvalid_i(hvalid[0]),
		.instr_addr_o(haddr[0+:32]),
		.instr_rdata_i(hrdata[0+:32]),
		.instr_rdata_intg_i(sv2v_uu_cpu_ext_instr_rdata_intg_i_0),
		.instr_err_i(herr[0]),
		.data_req_o(hreq[1]),
		.data_gnt_i(hgnt[1]),
		.data_rvalid_i(hvalid[1]),
		.data_we_o(hwe[1]),
		.data_be_o(hbe[4+:4]),
		.data_addr_o(haddr[32+:32]),
		.data_wdata_o(hwdata[32+:32]),
		.data_wdata_intg_o(),
		.data_tag_o(),
		.data_rdata_i(hrdata[32+:32]),
		.data_rdata_intg_i(sv2v_uu_cpu_ext_data_rdata_intg_i_0),
		.data_tag_i(ibex_pkg_IbexMuBiOff),
		.data_err_i(herr[1]),
		.trvk_revbm_req_o(),
		.trvk_revbm_gnt_i(1'b0),
		.trvk_revbm_rvalid_i(1'b0),
		.trvk_revbm_addr_o(),
		.trvk_revbm_rdata_i(sv2v_uu_cpu_ext_trvk_revbm_rdata_i_0),
		.trvk_revbm_rdata_intg_i(sv2v_uu_cpu_ext_trvk_revbm_rdata_intg_i_0),
		.trvk_revbm_err_i(1'b0),
		.irq_software_i(1'b0),
		.irq_timer_i(timer_irq),
		.irq_external_i(external_irq),
		.irq_fast_i(sv2v_uu_cpu_ext_irq_fast_i_0),
		.irq_nm_i(1'b0),
		.scramble_key_valid_i(1'b0),
		.scramble_key_i(sv2v_uu_cpu_ext_scramble_key_i_0),
		.scramble_nonce_i(sv2v_uu_cpu_ext_scramble_nonce_i_0),
		.scramble_req_o(),
		.debug_req_i(1'b0),
		.crash_dump_o(),
		.double_fault_seen_o(),
		.fetch_enable_i(ibex_pkg_IbexMuBiOn),
		.mcounteren_writable_i(ibex_pkg_IbexMuBiOn),
		.alert_minor_o(),
		.alert_major_internal_o(),
		.alert_major_bus_o(),
		.core_sleep_o(),
		.lockstep_cmp_en_o(),
		.data_req_shadow_o(),
		.data_we_shadow_o(),
		.data_be_shadow_o(),
		.data_addr_shadow_o(),
		.data_wdata_shadow_o(),
		.data_wdata_intg_shadow_o(),
		.instr_req_shadow_o(),
		.instr_addr_shadow_o(),
		.trvk_revbm_req_shadow_o(),
		.trvk_revbm_addr_shadow_o(),
		.cheriot_enable_i(ibex_pkg_IbexMuBiOff),
		.cheriot_enable_shadow_i(ibex_pkg_IbexMuBiOff),
		.cheriot_enable_cmp_i(ibex_pkg_IbexMuBiOff)
	);
endmodule
