module cpu (
    input clk, input reset
    
);

reg [7:0] memory [0:127];

//cpu regs
reg [31:0] pc;
reg [31:0] instruction;
reg [31:0] registers [0:31];
reg[31:0] curr_pc;
//cpu regs







//initialization
initial begin
    pc = 0;
    registers[0] = 32'b0;
end
//initialization






//base instruction fields

localparam OP      = 7'b0110011;
localparam OP_IMM  = 7'b0010011;
localparam LOAD    = 7'b0000011;
localparam STORE   = 7'b0100011;
localparam BRANCHJAL  = 7'b1100011;

wire [6:0] opcode = instruction[6:0];
wire [6:0] funct7 = instruction[31:25];
wire [2:0] funct3 = instruction[14:12];
wire [4:0] rs1 = instruction[19:15];
wire [4:0] rs2 = instruction[24:20];
wire [4:0] rd = instruction[11:7];
wire [31:0] source1 = registers[rs1];
wire [31:0] source2 = (opcode == OP || opcode == STORE) ? registers[rs2] : 
(opcode == OP_IMM || opcode == LOAD ) ? {{20{instruction[31]}}, instruction[31:20]} : 32'b0;

wire [31:0] imm_s = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
wire [31:0] imm_b = {
    {19{instruction[31]}}, 
    instruction[31],       
    instruction[7],        
    instruction[30:25],    
    instruction[11:8],     
    1'b0                   
};

wire branch_LT_GE = $signed(source1) < $signed(source2);
wire branch_LTU_GEU = (source1) < (source2);
wire branch_E = source1 == source2;


always @(posedge clk) begin

    if (reset) begin
        pc <= 0;
        curr_pc <= 0;
        instruction <= 0;
    end else begin
        instruction <= {memory[pc+3], memory[pc+2], memory[pc+1], memory[pc]};
        curr_pc <= pc;
        pc <= pc + 4;
    

    //instruction decoding
    case(opcode) 

        OP, OP_IMM: begin
            if(rd != 0) begin

                case(funct3) 
                    3'b000: begin // add/sub, addi
                        if(opcode == OP) begin
                            if(funct7 == 7'b0000000)
                                registers[rd] <= source1 + source2; //ADD
                            else if(funct7 == 7'b0100000)
                                registers[rd] <= source1 - source2; //SUB
                        end
                        else begin
                            registers[rd] <= source1 + source2; //ADDI
                        end
                    end
                    3'b001: begin // sll, slli
                        if(funct7 == 7'b0000000)
                            registers[rd] <= source1 << source2[4:0];
                    end
                    3'b010: begin // slt, slti
                        registers[rd] <= 
                            $signed(source1) < $signed(source2) ? 32'd1 : 32'd0;

                    end
                    3'b011: begin // sltu, sltiu
                        registers[rd] <= 
                            source1 < source2 ? 32'd1 : 32'd0;
                    end
                    3'b100: begin // xor, xori
                        registers[rd] <= source1 ^ source2;
                    end
                    3'b101: begin // srl/sra, srli/srai
                        if(funct7 == 7'b0000000)
                            registers[rd] <= source1 >> source2[4:0];

                        else if(funct7 == 7'b0100000)
                            registers[rd] <= $signed(source1) >>> source2[4:0];
                    end
                    3'b110: begin // or, ori
                        registers[rd] <= source1 | source2;
                    end
                    3'b111: begin // and, andi
                        registers[rd] <= source1 & source2;
                    end
                    default: begin
                        // illegal funct3
                    end
                endcase
            end
        end // OP, OP_IMM
        
        LOAD: begin 
        if (rd != 0) begin 
            case(funct3)
                3'b000: begin //LB
                    registers[rd] <= {{24{memory[source1+source2][7]}}, memory[source1+source2]};
                end
                3'b001: begin //LH
                    registers[rd] <= {{16{memory[source1+source2+1][7]}}, 
                                    memory[source1+source2+1], memory[source1+source2]};
                end
                3'b010: begin //LW
                    registers[rd] <= {memory[source1+source2+3], memory[source1+source2+2], 
                                    memory[source1+source2+1], memory[source1+source2]};
                end
                3'b100: begin //LBU
                    registers[rd] <= {24'b0, memory[source1+source2]};
                end
                3'b101: begin //LHU
                    registers[rd] <= {16'b0, memory[source1+source2+1], memory[source1+source2]};
                end
                default: begin end
            endcase
        end
    end // LOAD

    STORE: begin 
        case(funct3)
            3'b000: begin //SB
                memory[source1+imm_s] <= source2[7:0];
            end 
            3'b001: begin //SH
                memory[source1+imm_s]   <= source2[7:0];
                memory[source1+imm_s+1] <= source2[15:8];
            end
            3'b010: begin //SW
                memory[source1+imm_s]   <= source2[7:0];
                memory[source1+imm_s+1] <= source2[15:8];
                memory[source1+imm_s+2] <= source2[23:16];
                memory[source1+imm_s+3] <= source2[31:24];
            end
            default: begin end
        endcase
    end // STORE
        BRANCHJAL: begin 
            case(funct3)
                3'b000: begin //BEQ
                    if (branch_E) begin 
                        pc <= curr_pc + imm_b;
                    end
                end
                3'b001: begin //BNE
                    if (!branch_E) begin 
                        pc <= curr_pc + imm_b;
                    end
                end
                3'b100: begin //BLT
                    if (branch_LT_GE) begin 
                        pc <= curr_pc + imm_b;
                    end
                end
                3'b101: begin //BGE
                    if (!branch_LT_GE) begin 
                        pc <= curr_pc + imm_b;
                    end
                end
                3'b110: begin //BLTU
                    if (branch_LTU_GEU) begin 
                        pc <= curr_pc + imm_b;
                    end
                end
                3'b111: begin //BGEU
                    if (!branch_LTU_GEU) begin 
                        pc <= curr_pc + imm_b;
                    end
                end
                default: begin 

                end
            endcase
        end // BRANCH
        default: begin end
    endcase
    //instruction decoding
    end

end


endmodule
