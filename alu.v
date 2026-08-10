module alu (
    input [31:0] source1,
    input [31:0] source2,
    input [3:0] operation,
    output reg [31:0] result
);

    localparam ADD = 4'd0;
    localparam SUB = 4'd1;
    localparam SLL = 4'd2;
    localparam SLT = 4'd3;
    localparam SLTU = 4'd4;
    localparam XOR_op = 4'd5;
    localparam SRL = 4'd6;
    localparam SRA = 4'd7;
    localparam OR_OP = 4'd8;
    localparam AND_OP = 4'd9;

    always @(*) begin

        case (operation)

            ADD:
                result = source1 + source2;

            SUB:
                result = source1 - source2;

            SLL:
                result = source1 << source2[4:0];

            SLT:
                result = $signed(source1) < $signed(source2);

            SLTU:
                result = source1 < source2;

            XOR_OP:
                result = source1 ^ source2;

            SRL:
                result = source1 >> source2[4:0];

            SRA:
                result = $signed(source1) >>> source2[4:0];

            OR_OP:
                result = source1 | source2;

            AND_OP:
                result = source1 & source2;

            default:
                result = 0;

        endcase

    end

endmodule