`timescale 1ns / 1ps
/**
 * 
 * READ THIS DESCRIPTION:
 *
 * This is the Wrapper module that will serve as the header file combining your processor, 
 * RegFile and Memory elements together.
 *
 * This file will be used to generate the bitstream to upload to the FPGA.
 * We have provided a sibling file, Wrapper_tb.v so that you can test your processor's functionality.
 * 
 * We will be using our own separate Wrapper_tb.v to test your code. You are allowed to make changes to the Wrapper files 
 * for your own individual testing, but we expect your final processor.v and memory modules to work with the 
 * provided Wrapper interface.
 * 
 * Refer to Lab 5 documents for detailed instructions on how to interface 
 * with the memory elements. Each imem and dmem modules will take 12-bit 
 * addresses and will allow for storing of 32-bit values at each address. 
 * Each memory module should receive a single clock. At which edges, is 
 * purely a design choice (and thereby up to you). 
 * 
 * You must change line 36 to add the memory file of the test you created using the assembler
 * For example, you would add sample inside of the quotes on line 38 after assembling sample.s
 *
 **/

module Wrapper (
    input clk_100mhz,
    input BTNU, 
    input [15:0] SW,
    output reg [15:0] LED, output servo1);
    wire clock, reset;
    assign reset = BTNU; 
	wire rwe, mwe;
	wire[4:0] rd, rs1, rs2;
	wire[31:0] instAddr, instData,
		rData, regA, regB,
		memAddr, memDataIn, memDataOut, data;
	wire[31:0] ram_dataOut;
    reg [15:0] SW_Q, SW_M;

    // ms timer MMIO: read address 4100 returns free-running ms counter
    localparam CYCLES_PER_MS = 25000; // 25 MHz clock
    reg [31:0] ms_counter;
    reg [14:0] ms_prescale;
    always @(posedge clock) begin
        if (reset) begin
            ms_counter  <= 32'd0;
            ms_prescale <= 15'd0;
        end else if (ms_prescale == CYCLES_PER_MS - 1) begin
            ms_prescale <= 15'd0;
            ms_counter  <= ms_counter + 32'd1;
        end else begin
            ms_prescale <= ms_prescale + 15'd1;
        end
    end
    assign memDataOut = (memAddr == 32'd4100) ? ms_counter : ram_dataOut;
    
    clk_wiz_0 pll (.clk_out1(clock),.reset(reset),.locked(),.clk_in1(clk_100mhz));
    
    reg [9:0] duty_cycle;
    always @(posedge clock) begin
        if(memAddr == 32'd4096 && mwe)
            duty_cycle <= memDataIn[9:0];
    end
    
    PWMSerializer #(.PERIOD_WIDTH_NS(20000000), .SYS_FREQ_MHZ(25)) ServoSerializer(clock,1'b0,duty_cycle,servo1);

	// ADD YOUR MEMORY FILE HERE
	localparam INSTR_FILE = "guitar";
	
	// Main Processing Unit
	processor CPU(.clock(clock), .reset(reset), 
								
		// ROM
		.address_imem(instAddr), .q_imem(instData),
									
		// Regfile
		.ctrl_writeEnable(rwe),     .ctrl_writeReg(rd),
		.ctrl_readRegA(rs1),     .ctrl_readRegB(rs2), 
		.data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB),
									
		// RAM
		.wren(mwe), .address_dmem(memAddr), 
		.data(memDataIn), .q_dmem(memDataOut)); 
	
	// Instruction Memory (ROM)
	ROM #(.MEMFILE({INSTR_FILE, ".mem"}))
	InstMem(.clk(clock), 
		.addr(instAddr[11:0]), 
		.dataOut(instData));
	
	// Register File
	regfile RegisterFile(.clock(clock), 
		.ctrl_writeEnable(rwe), .ctrl_reset(reset), 
		.ctrl_writeReg(rd),
		.ctrl_readRegA(rs1), .ctrl_readRegB(rs2), 
		.data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB));
						
	// Processor Memory (RAM)
	// Gate wEn so MMIO writes (addr >= 4096) don't alias into RAM.
	wire ram_wEn = mwe & (memAddr[31:12] == 20'd0);
	RAM #(.MEMFILE("song.mem"))
	ProcMem(.clk(clock),
		.wEn(ram_wEn),
		.addr(memAddr[11:0]),
		.dataIn(memDataIn),
		.dataOut(ram_dataOut));
		
	

endmodule
