`timescale 1ns/1ps
module tb_ternary_dot5_stream;
    logic clk=0, rst_n=0, start=0, in_valid=0;
    logic [7:0] packed_byte;
    logic [39:0] activations;
    logic busy, valid;
    logic signed [31:0] result;
    integer w[0:319];
    integer x[0:319];
    integer expected;
    integer j,g,code,byte_code,k;
    integer count_neg=0, count_zero=0, count_pos=0;
    ternary_dot5_stream dut(.*);
    always #5 clk=~clk;

    task automatic run_case(input logic [31:0] seed);
        logic [31:0] rng;
        begin
            expected=0;
            // Preserve every seed. Use a nonzero fallback only for xorshift's
            // absorbing all-zero state; do not collapse adjacent seed values.
            rng = (seed == 32'd0) ? 32'h6D2B79F5 : seed;
            for (k=0;k<320;k=k+1) begin
                // Unsigned xorshift32 avoids signed remainder bias.
                rng = rng ^ (rng << 13);
                rng = rng ^ (rng >> 17);
                rng = rng ^ (rng << 5);
                case (rng % 32'd3)
                    0: begin w[k]=0;  count_zero=count_zero+1; end
                    1: begin w[k]=1;  count_pos=count_pos+1; end
                    default: begin w[k]=-1; count_neg=count_neg+1; end
                endcase
                rng = rng ^ (rng << 13);
                rng = rng ^ (rng >> 17);
                rng = rng ^ (rng << 5);
                x[k]=(rng & 32'd255);
                if (x[k] > 127) x[k]=x[k]-256;
                expected=expected+w[k]*x[k];
            end
            @(negedge clk);
            start=1;
            @(negedge clk);
            start=0;
            in_valid=1;
            for (j=0;j<64;j=j+1) begin
                code=0;
                for (g=0;g<5;g=g+1)
                    code=code*3+(w[g*64+j]+1);
                byte_code=(code*256+242)/243;
                packed_byte=byte_code[7:0];
                for (g=0;g<5;g=g+1)
                    activations[g*8 +: 8]=x[g*64+j][7:0];
                @(negedge clk);
            end
            in_valid=0;
            wait(valid===1'b1);
            if (result !== expected) begin
                $display("FAIL seed=%0d got=%0d expected=%0d",seed,result,expected);
                $fatal(1);
            end
            $display("PASS seed=%0d result=%0d",seed,result);
            @(negedge clk);
        end
    endtask

    initial begin
        packed_byte='0;
        activations='0;
        repeat(3) @(negedge clk);
        rst_n=1;
        // Three directed seeds plus 256 distinct deterministic seeds.
        run_case(32'd1);
        run_case(32'd2);
        run_case(32'd7);
        for (integer s=11;s<267;s=s+1) run_case(s);
        if (count_neg == 0 || count_zero == 0 || count_pos == 0) begin
            $display("FAIL ternary coverage neg=%0d zero=%0d pos=%0d",
                     count_neg,count_zero,count_pos);
            $fatal(1);
        end
        $display("TERNARY_COUNTS neg=%0d zero=%0d pos=%0d",
                 count_neg,count_zero,count_pos);
        $display("RTL_RANDOMIZED_CASES=259");
        $display("RTL_TEST_PASS");
        $finish;
    end
endmodule
