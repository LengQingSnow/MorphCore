// Full-frame mode. All stimuli enter the top chip through its external pins.
reg power_3v3 = 0;
reg power_1v8 = 0;
wire hi_3v3 = power_3v3;
wire hi_1v8 = power_1v8;
wire reset_pin = rst_n;
initial begin
    #30 power_3v3 = 1;
    #30 power_1v8 = 1;
end
caravel_openframe frame (
    .vddio(hi_3v3), .vddio_2(hi_3v3), .vssio(gnd), .vssio_2(gnd),
    .vdda(hi_3v3), .vssa(gnd), .vccd(hi_1v8), .vssd(gnd),
    .vdda1(hi_3v3), .vdda1_2(hi_3v3), .vdda2(hi_3v3),
    .vssa1(gnd), .vssa1_2(gnd), .vssa2(gnd),
    .vccd1(hi_1v8), .vccd2(hi_1v8), .vssd1(gnd), .vssd2(gnd),
    .gpio(external_pad), .resetb(reset_pin)
);
`define CORE frame.user_project.mprj
assign pads_in = frame.user_project.gpio_in;
assign pads_out = frame.user_project.gpio_out;
assign oeb = frame.user_project.gpio_oeb;
assign inp_dis = frame.user_project.gpio_inp_dis;
assign ib_mode = frame.user_project.gpio_ib_mode_sel;
assign vtrip = frame.user_project.gpio_vtrip_sel;
assign slow = frame.user_project.gpio_slow_sel;
assign holdover = frame.user_project.gpio_holdover;
assign analog_en = frame.user_project.gpio_analog_en;
assign analog_sel = frame.user_project.gpio_analog_sel;
assign analog_pol = frame.user_project.gpio_analog_pol;
assign dm2 = frame.user_project.gpio_dm2;
assign dm1 = frame.user_project.gpio_dm1;
assign dm0 = frame.user_project.gpio_dm0;
initial begin
    @(posedge frame.user_project.porb_l);
    $display("FRAME_POR ns=%0.3f",$realtime);
    @(posedge rst_n);
    repeat (5) @(negedge clk);
    if ({frame.user_project.porb_h, frame.user_project.porb_l, frame.user_project.por_l,
         frame.user_project.resetb_h, frame.user_project.resetb_l,
         frame.user_project.vccd1, frame.user_project.vssd1} !== 7'b1101110)
        $fatal(1,"Unexpected OpenFrame POR, XRES or power levels");
    $display("FRAME_PASS user_vccd1=1 user_vssd1=0 porb_l=1 resetb_l=1");
end
