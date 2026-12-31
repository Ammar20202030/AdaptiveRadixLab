// Streaming exact dot product for one 320-weight Base-3 packed block.
// One byte encodes five ternary weights at positions j+64*g.
// Five signed int8 activations accompany each byte; 64 beats complete a block.
// The 48-bit input beat keeps the module suitable for a narrow streaming bus.
module ternary_dot5_stream (
    input  logic               clk,
    input  logic               rst_n,
    input  logic               start,
    input  logic               in_valid,
    input  logic [7:0]         packed_byte,
    input  logic [39:0]        activations,
    output logic               busy,
    output logic               valid,
    output logic signed [31:0] result
);
    logic [5:0] byte_count;
    logic signed [31:0] accumulator;
    logic signed [31:0] group_sum;
    logic [7:0] digit_code;
    integer i;

    always_comb begin
        digit_code = packed_byte;
        group_sum = 32'sd0;
        for (i = 0; i < 5; i = i + 1) begin
            logic signed [7:0] act;
            act = $signed(activations[i*8 +: 8]);
            if (digit_code >= 8'd171)
                group_sum = group_sum + {{24{act[7]}}, act};
            else if (digit_code < 8'd86)
                group_sum = group_sum - {{24{act[7]}}, act};
            digit_code = digit_code + (digit_code << 1);
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            byte_count  <= 6'd0;
            accumulator <= 32'sd0;
            result      <= 32'sd0;
            busy        <= 1'b0;
            valid       <= 1'b0;
        end else begin
            valid <= 1'b0;
            if (!busy) begin
                if (start) begin
                    byte_count  <= 6'd0;
                    accumulator <= 32'sd0;
                    busy        <= 1'b1;
                end
            end else if (in_valid) begin
                if (byte_count == 6'd63) begin
                    result <= accumulator + group_sum;
                    valid  <= 1'b1;
                    busy   <= 1'b0;
                    byte_count <= 6'd0;
                end else begin
                    accumulator <= accumulator + group_sum;
                    byte_count <= byte_count + 1'b1;
                end
            end
        end
    end
endmodule
