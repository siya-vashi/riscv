module register_file (
    input clk,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rd,
    input [31:0] write_data,
    input write_enable,

    output [31:0] source1,
    output [31:0] source2
);

    reg [31:0] registers [0:31];

    assign source1 = (rs1 == 0) ? 32'b0 : registers[rs1];
    assign source2 = (rs2 == 0) ? 32'b0 : registers[rs2];

    always @(posedge clk) begin
        if (write_enable && rd != 0)
            registers[rd] <= write_data;
    end

endmodule