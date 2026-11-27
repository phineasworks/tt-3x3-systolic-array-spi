// mac_int8_int4.v -- precision-scalable multiplier
//
//   a = aH*16 + aL   (aH = a[7:4] signed, aL = a[3:0])
//   INT8 (mode=0): prod = (aH*bH)<<8 + (aH*bL + aL*bH)<<4 + aL*bL,  aL/bL unsigned
//   INT4 (mode=1): prod = aH*bH + aL*bL,                            aL/bL signed,
//                  cross multipliers get zero operands (operand isolation)
//
// Every 4-bit operand is extended to 5 bits (sign bit for signed, 0 for unsigned)
// so one 5x5 signed multiplier handles both cases.
//
// mode comes as 4 identical copies (one register each, see systolic_array.v), so that no single
// register drives all ~45 mode loads (after synthesis): [0] the low-nibble sign bits, [1] / [2] the
// operand isolation of the two cross multipliers, [3] the INT8 / INT4 shift select. The cross terms
// exist only in INT8, where the low nibble is unsigned, so their low-nibble operands are written as
// {0, nibble} directly: they do not depend on the sign bit (copy [0]), and the copies can be split
// without losing logic sharing (~2 % area). mode is quasi-static: it changes only at a header.

`default_nettype none

module mac_int8_int4 (
    input  wire        [3:0] mode,     // 4 copies of: 0 = INT8, 1 = INT4
    input  wire        [7:0] a,
    input  wire        [7:0] b,
    output wire signed [16:0] prod
);

    wire [4:0] aH = {a[7], a[7:4]};
    wire [4:0] bH = {b[7], b[7:4]};
    wire [4:0] aL = {mode[0] & a[3], a[3:0]};
    wire [4:0] bL = {mode[0] & b[3], b[3:0]};

    // operand isolation for the cross terms in INT4
    wire [4:0] aH_x = mode[1] ? 5'd0 : aH;
    wire [4:0] bL_x = mode[1] ? 5'd0 : {1'b0, b[3:0]};   // cross terms only exist in INT8: low nibble unsigned
    wire [4:0] aL_x = mode[2] ? 5'd0 : {1'b0, a[3:0]};
    wire [4:0] bH_x = mode[2] ? 5'd0 : bH;

    (* keep *) wire signed [9:0] pHH;
    (* keep *) wire signed [9:0] pLL;
    (* keep *) wire signed [9:0] pHL;
    (* keep *) wire signed [9:0] pLH;

    mul5s u_hh (.a(aH),   .b(bH),   .p(pHH));
    mul5s u_ll (.a(aL),   .b(bL),   .p(pLL));
    mul5s u_hl (.a(aH_x), .b(bL_x), .p(pHL));
    mul5s u_lh (.a(aL_x), .b(bH_x), .p(pLH));

    wire signed [16:0] hh_ext = {{7{pHH[9]}}, pHH};
    wire signed [16:0] ll_ext = {{7{pLL[9]}}, pLL};
    wire signed [10:0] px     = pHL + pLH;                  // [-240, 210]
    wire signed [16:0] px_ext = {{6{px[10]}}, px};

    wire signed [16:0] t_hh = mode[3] ? hh_ext : (hh_ext <<< 8);
    wire signed [16:0] t_x  = px_ext <<< 4;                 // 0 in INT4

    assign prod = t_hh + t_x + ll_ext;

endmodule

`default_nettype wire
