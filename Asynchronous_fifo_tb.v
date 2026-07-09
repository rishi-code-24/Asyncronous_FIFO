// Code your testbench here

`timescale 1ns/1ps

module async_fifo_tb;

parameter DATA_WIDTH = 8;
parameter ADDR_WIDTH = 4;

reg wr_clk;
reg rd_clk;
reg rst;
reg wr_en;
reg rd_en;
reg [DATA_WIDTH-1:0] din;

wire [DATA_WIDTH-1:0] dout;
wire full;
wire empty;

//----------------------------------------------------
// DUT
//----------------------------------------------------
async_fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH)
) dut (
    .wr_clk(wr_clk),
    .rd_clk(rd_clk),
    .rst(rst),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .din(din),
    .dout(dout),
    .full(full),
    .empty(empty)
);

//----------------------------------------------------
// Clock Generation
//----------------------------------------------------
initial begin
    wr_clk = 0;
    forever #5 wr_clk = ~wr_clk;
end

initial begin
    rd_clk = 0;
    forever #7 rd_clk = ~rd_clk;
end

//----------------------------------------------------
// VCD
//----------------------------------------------------
initial begin
    $dumpfile("async_fifo.vcd");
    $dumpvars(0, async_fifo_tb);
end

//----------------------------------------------------
// Reset Task
//----------------------------------------------------
task reset_fifo;
begin
    $display("\n==============================");
    $display("RESET TEST");
    $display("==============================");

    rst   = 1;
    wr_en = 0;
    rd_en = 0;
    din   = 0;

    #30;

    rst = 0;

    #20;

    $display("EMPTY = %b", empty);
    $display("FULL  = %b", full);
end
endtask

//----------------------------------------------------
// Write Task
//----------------------------------------------------
task write_fifo(input [7:0] data);
begin
    @(negedge wr_clk);

    if(!full) begin
        wr_en = 1;
        din   = data;

        @(posedge wr_clk);

        #1;

        $display("[%0t] WRITE : %0d", $time, data);

        wr_en = 0;
    end
    else begin
        $display("[%0t] FIFO FULL, WRITE BLOCKED", $time);
    end
end
endtask

//----------------------------------------------------
// Read Task
//----------------------------------------------------
task read_fifo;
begin
    @(negedge rd_clk);

    if(!empty) begin

        rd_en = 1;

        @(posedge rd_clk);

        #1;

        $display("[%0t] READ  : %0d", $time, dout);

        rd_en = 0;
    end
    else begin
        $display("[%0t] FIFO EMPTY", $time);
    end
end
endtask

//----------------------------------------------------
// Test 1 : Sequential Write
//----------------------------------------------------
task write_test;
integer i;
begin

    $display("\n==============================");
    $display("WRITE TEST");
    $display("==============================");

    for(i=0;i<16;i=i+1)
        write_fifo(i);

end
endtask

//----------------------------------------------------
// Test 2 : Sequential Read
//----------------------------------------------------
task read_test;
integer i;
begin

    $display("\n==============================");
    $display("READ TEST");
    $display("==============================");

    for(i=0;i<16;i=i+1)
        read_fifo();

end
endtask

//----------------------------------------------------
// Overflow Test
//----------------------------------------------------
task overflow_test;
integer i;
begin

    $display("\n==============================");
    $display("OVERFLOW TEST");
    $display("==============================");

    for(i=0;i<18;i=i+1)
        write_fifo(i);

end
endtask

//----------------------------------------------------
// Underflow Test
//----------------------------------------------------
task underflow_test;
integer i;
begin

    $display("\n==============================");
    $display("UNDERFLOW TEST");
    $display("==============================");

    for(i=0;i<18;i=i+1)
        read_fifo();

end
endtask

//----------------------------------------------------
// Wraparound Test
//----------------------------------------------------
task wraparound_test;
integer i;
begin

    $display("\n==============================");
    $display("WRAPAROUND TEST");
    $display("==============================");

    // Fill FIFO

    for(i=0;i<16;i=i+1)
        write_fifo(i);

    // Read half

    for(i=0;i<8;i=i+1)
        read_fifo();

    // Write again

    for(i=100;i<108;i=i+1)
        write_fifo(i);

    // Read remaining data

    while(!empty)
        read_fifo();

end
endtask

//---------------------------------------------------
// Main Test
//----------------------------------------------------
initial begin

    wr_en = 0;
    rd_en = 0;
    rst   = 0;
    din   = 0;

    reset_fifo();

    write_test();

    read_test();

    overflow_test();

    underflow_test();

    wraparound_test();

    #100;

    $display("\n==============================");
    $display("SIMULATION FINISHED");
    $display("==============================");

    $finish;

end

endmodule
