module cpu (
    input clk,
    input reset
);

    localparam ADD = 4'd0;
    localparam SUB = 4'd1;
    localparam SLL = 4'd2;
    localparam SLT = 4'd3;
    localparam SLTU = 4'd4;
    localparam XOR_OP = 4'd5;
    localparam SRL = 4'd6;
    localparam SRA = 4'd7;
    localparam OR_OP = 4'd8;
    localparam AND_OP = 4'd9;

    reg [31:0] pc;
    reg [31:0] instruction;

    wire [6:0] opcode = instruction[6:0];
    wire [6:0] funct7 = instruction[31:25];
    wire [2:0] funct3 = instruction[14:12];

    wire [4:0] rs1 = instruction[19:15];
    wire [4:0] rs2 = instruction[24:20];
    wire [4:0] rd  = instruction[11:7];

    localparam OP     = 7'b0110011;
    localparam OP_IMM = 7'b0010011;
    localparam LOAD   = 7'b0000011;
    localparam STORE  = 7'b0100011;
    localparam BRANCH = 7'b1100011;
    localparam JALR   = 7'b1100111;
    localparam JAL    = 7'b1101111;
    localparam LUI    = 7'b0110111;
    localparam AUIPC  = 7'b0010111;

    wire [31:0] imm_i =
        {{20{instruction[31]}},
         instruction[31:20]};

    wire [31:0] imm_s =
        {{20{instruction[31]}},
         instruction[31:25],
         instruction[11:7]};

    wire [31:0] imm_b =
        {{19{instruction[31]}},
         instruction[31],
         instruction[7],
         instruction[30:25],
         instruction[11:8],
         1'b0};

    wire [31:0] imm_u =
        {instruction[31:12], 12'b0};

    wire [31:0] imm_j =
        {{11{instruction[31]}},
         instruction[31],
         instruction[19:12],
         instruction[20],
         instruction[30:21],
         1'b0};

    wire [31:0] source1;
    wire [31:0] source2;

    reg [31:0] write_data;
    reg write_enable;

    register_file regs (
        .clk(clk),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(write_data),
        .write_enable(write_enable),
        .source1(source1),
        .source2(source2)
    );

    reg [3:0] alu_operation;
    wire [31:0] alu_result;

    alu arithmetic_logic_unit (
        .source1(source1),
        .source2(source2),
        .operation(alu_operation),
        .result(alu_result)
    );

    wire [31:0] instruction_data;
    wire [31:0] load_data;

    reg [31:0] memory_address;
    reg [31:0] memory_write_data;
    reg [3:0] memory_write_enable;

    memory mem (
        .clk(clk),
        .instruction_address(pc),
        .instruction_data(instruction_data),
        .data_address(memory_address),
        .data_write_data(memory_write_data),
        .data_write_enable(memory_write_enable),
        .data_read_data(load_data)
    );

    always @(*) begin

        write_enable = 1'b0;
        write_data = 32'b0;

        alu_operation = 4'd0;

        memory_address = 32'b0;
        memory_write_data = 32'b0;
        memory_write_enable = 4'b0000;

        case (opcode)

            OP, OP_IMM: begin

                if (opcode == OP_IMM)
                    alu_source2 = imm_i;
                else
                    alu_source2 = source2;

                case (funct3)

                    3'b000: begin
                        if (opcode == OP && funct7 == 7'b0100000)
                            alu_operation = SUB;
                        else
                            alu_operation = ADD;
                    end

                    3'b001:
                        alu_operation = SLL;

                    3'b010:
                        alu_operation = SLT;

                    3'b011:
                        alu_operation = SLTU;

                    3'b100:
                        alu_operation = XOR_OP;

                    3'b101: begin
                        if (opcode == OP && funct7 == 7'b0100000)
                            alu_operation = SRA;
                        else
                            alu_operation = SRL;
                    end

                    3'b110:
                        alu_operation = OR_OP;

                    3'b111:
                        alu_operation = AND_OP;

                    default:
                        alu_operation = ADD;

                endcase

                write_enable = 1'b1;
                write_data = alu_result;

            end

            LOAD: begin

                memory_address = source1 + imm_i;

                write_enable = 1'b1;
                write_data = load_data;

            end

            STORE: begin

                memory_address = source1 + imm_s;
                memory_write_data = source2;

                case (funct3)

                    3'b000:
                        memory_write_enable = 4'b0001;

                    3'b001:
                        memory_write_enable = 4'b0011;

                    3'b010:
                        memory_write_enable = 4'b1111;

                    default:
                        memory_write_enable = 4'b0000;

                endcase

            end

            BRANCH: begin

            end

            JAL: begin

            end

            JALR: begin

            end

            LUI: begin

                write_enable = 1'b1;
                write_data = imm_u;

            end

            AUIPC: begin

                write_enable = 1'b1;
                write_data = pc + imm_u;

            end

            default: begin

            end

        endcase

    end

    always @(posedge clk) begin

        if (reset) begin
            pc <= 32'b0;
            instruction <= 32'b0;
        end

        else begin
            instruction <= instruction_data;
            pc <= pc + 4;
        end

    end

endmodule