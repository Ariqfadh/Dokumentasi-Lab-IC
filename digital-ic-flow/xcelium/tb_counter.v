module tb_counter;

    reg clk;
    reg rst_n;
    wire [3:0] count;

    // DUT instantiation
    counter dut (
        .clk(clk),
        .rst_n(rst_n),
        .count(count)
    );

    // Clock generation: period = 10 ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin
        rst_n = 0;

        #12;
        rst_n = 1;

        #100;
        $finish;
    end

    // Monitor output
    initial begin
        $monitor("Time=%0t | rst_n=%b | count=%d",
                 $time, rst_n, count);
    end

endmodule

