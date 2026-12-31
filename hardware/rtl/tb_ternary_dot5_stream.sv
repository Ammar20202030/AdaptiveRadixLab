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
    integer prng;
    ternary_dot5_stream dut(.*);
    always #5 clk=~clk;

    task automatic run_case(input integer seed);
        begin
            expected=0;
            prng=seed | 1;
            for (k=0;k<320;k=k+1) begin
                // Deterministic xorshift32 stream: reproducible randomized weights/activations.
                prng=prng ^ (prng << 13);
                prng=prng ^ (prng >> 17);
                prng=prng ^ (prng << 5);
                case (prng % 3)
                    0: w[k]=0;
                    1: w[k]=1;
                    default: w[k]=-1;
                endcase
                prng=prng ^ (prng << 13);
                prng=prng ^ (prng >> 17);
                prng=prng ^ (prng << 5);
                x[k]=(prng & 255);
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
        // Directed seeds plus 256 deterministic randomized blocks.
        run_case(1);
        run_case(2);
        run_case(7);
        for (integer s=11;s<267;s=s+1) run_case(s);
        $display("RTL_RANDOMIZED_CASES=259");
        $display("RTL_TEST_PASS");
        $finish;
    end
endmodule
