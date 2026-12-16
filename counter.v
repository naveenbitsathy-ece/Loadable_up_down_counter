module counter (
    input clock,
    input [3:0] din,
    input load,
    input up_down, 
    input resetn,
    output reg[3:0] count
       );

always @(posedge clock)
begin
    if (!resetn)
        count <= 4'b0000;
    else if (load)
        count <= din;
    else if (up_down == 1'b0) begin
        if (count > 4'd12)
            count <= 4'd0;
        else
            count <= count + 1'b1;
    end
    else begin
        if ((count > 4'd10) || (count < 4'd2))
            count <= 4'd10;
        else
            count <= count - 1'b1;
    end
end
endmodule