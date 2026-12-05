`default_nettype none

module tt_um_zero_mult_ai (
    input  wire [7:0] ui_in,    // act[7:0]
    output wire [7:0] uo_out,   // acc[7:0]
    input  wire [7:0] uio_in,   // [1:0]=weight, [2]=en
    output wire [7:0] uio_out,  // [7]=zero_gated, [6:0]=acc[14:8]
    output wire [7:0] uio_oe,   // Output enable
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
    wire rst = !rst_n;
    wire [1:0] weight = uio_in[1:0];
    wire en = uio_in[2] & ena;
    wire zero_gated = (weight == 2'b00);
    reg signed [15:0] acc;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            acc <= 16'sd0;
        end else if (en && !zero_gated) begin
            case (weight)
                2'b01:   acc <= acc + {{8{ui_in[7]}}, ui_in}; // +1: Add
                2'b10:   acc <= acc - {{8{ui_in[7]}}, ui_in}; // -1: Subtract
                default: acc <= acc;
            endcase
        end
    end

    assign uo_out  = acc[7:0];
    assign uio_out = {zero_gated, acc[14:8]};
    assign uio_oe  = 8'b1111_1000;

    wire _unused = &{ena, uio_in[7:3], 1'b0};
endmodule
