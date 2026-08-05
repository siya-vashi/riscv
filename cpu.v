module cpu (
    input clk, input reset, 
    reg [31:0] memory [31:0];
);



//cpu regs
reg [31:0] pc;
reg [31:0] instruction;
reg [31:0] registers [0:31];
//cpu regs







//initialization
initial begin
    pc = 0;
    registers[0] = 32'b0;
end
//initialization






//base instruction fields
wire [6:0] opcode = instruction[6:0];
localparam OP      = 7'b0110011;
localparam OP_IMM  = 7'b0010011;
localparam LOAD    = 7'b0000011;
localparam STORE   = 7'b0100011;
localparam BRANCH  = 7'b1100011;

wire [6:0] funct7 = instruction[31:25];
wire [2:0] funct3 = instruction[14:12];
wire [4:0] rs1 = instruction[19:15];
wire [4:0] rs2 = instruction[24:20];
wire [4:0] rd = instruction[11:7];
wire [31:0] rs1val = registers[rs1];
wire [31:0] rs2val = opcode == OP ? registers[rs2] : opcode == OP_IMM ? {{20{instruction[31]}}, instruction[31:20]} : 32'b0;


//instruction decoding
case(opcode) 

    OP, OP_IMM: begin
        if(rd != 0) begin

            case(funct3) 
                3'b000: begin // add/sub, addi
                    if(opcode == OP) begin
                        if(funct7 == 7'b0000000)
                            registers[rd] <= rs1val + rs2val; //ADD
                        else if(funct7 == 7'b0100000)
                            registers[rd] <= rs1val - rs2val; //SUB
                    end
                    else begin
                        registers[rd] <= rs1val + rs2val; //ADDI
                    end
                end
                3'b001: begin // sll, slli
                    if(funct7 == 7'b0000000)
                        registers[rd] <= rs1val << rs2val[4:0];
                end
                3'b010: begin // slt, slti
                    registers[rd] <= 
                        $signed(rs1val) < $signed(rs2val) ? 32'd1 : 32'd0;

                end
                3'b011: begin // sltu, sltiu
                    registers[rd] <= 
                        rs1val < rs2val ? 32'd1 : 32'd0;
                end
                3'b100: begin // xor, xori
                    registers[rd] <= rs1val ^ rs2val;
                end
                3'b101: begin // srl/sra, srli/srai
                    if(funct7 == 7'b0000000)
                        registers[rd] <= rs1val >> rs2val[4:0];

                    else if(funct7 == 7'b0100000)
                        registers[rd] <= $signed(rs1val) >>> rs2val[4:0];
                end
                3'b110: begin // or, ori
                    registers[rd] <= rs1val | rs2val;
                end
                3'b111: begin // and, andi
                    registers[rd] <= rs1val & rs2val;
                end
                default: begin
                    // illegal funct3
                end
            endcase
        end
    end // OP, OP_IMM
    default: begin
        // unsupported opcode
    end
    7'b0000011: begin end // LOAD
    7'b0100011: begin end // STORE
    7'b1100011: begin end // BRANCH
endcase
//instruction decoding







//program counter
always @(clk) begin
    if (reset) begin
        pc <= 0;
    end else begin
        instruction <= memory[pc];
        pc <= pc + 4;
    end
end
//program counter

endmodule
