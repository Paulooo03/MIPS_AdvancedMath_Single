module DRAP_ControlUnit_Single (
    input [5:0] opcode,
    input [5:0] funct,
    output reg RegDst, ALUSrc, memtoReg, RegWrite, 
    output reg memRead, memWrite, Branch, Jump,
    output reg BranchNotEqual, JumpReg, JumpAndLink,
    output reg mfhi, mflo
);
    always @(*) begin
        // Default values (mostly 0)
        RegDst = 0; ALUSrc = 0; memtoReg = 0; RegWrite = 0;
        memRead = 0; memWrite = 0; Branch = 0; Jump = 0;
        BranchNotEqual = 0; JumpReg = 0; JumpAndLink = 0;
        mfhi = 0; mflo = 0;

        case (opcode)
            6'h00: begin // R-Type
                RegDst = 1; RegWrite = 1;
                if (funct == 6'h08) begin // JR
                    JumpReg = 1; RegWrite = 0;
                end else if (funct == 6'h10) mfhi = 1; // mfhi
                else if (funct == 6'h12) mflo = 1; // mflo
            end
            6'h23: begin // LW
                ALUSrc = 1; memtoReg = 1; RegWrite = 1; memRead = 1;
            end
            6'h2B: begin // SW
                ALUSrc = 1; memWrite = 1;
            end
            6'h04: begin // BEQ
                Branch = 1;
            end
            6'h05: begin // BNE
                Branch = 1; BranchNotEqual = 1;
            end
            6'h08: begin // ADDI
                ALUSrc = 1; RegWrite = 1;
            end
            6'h02: begin // Jump
                Jump = 1;
            end
            6'h03: begin // JAL
                Jump = 1; JumpAndLink = 1; RegWrite = 1;
            end
            default: ; 
        endcase
    end
endmodule