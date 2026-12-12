`timescale 1ns / 1ps
module tb_lock;

    reg rst;
    reg enter;
    reg [3:0] userID;
    reg [3:0] code;

    wire door_open;
    wire invalid;
    wire locked;

    lock uut (
        .rst(rst),
        .enter(enter),
        .userID(userID),
        .code(code),
        .door_open(door_open),
        .invalid(invalid),
        .locked(locked)
    );


    task press_enter;
        begin
            #10 enter = 1'b1;
            #10 enter = 1'b0;
            #10;
        end
    endtask

    initial begin
        
        rst = 1'b1;
        enter = 1'b0;
        userID = 4'b0000;
        code = 4'b0000;

        #20 rst = 1'b0;

        
        userID = 4'b0001; code = 4'b0000;
        press_enter();

        
        code = 4'b0001;
        press_enter();

        
        code = 4'b0010;
        press_enter();

        
        userID = 4'b0010; code = 4'b1100;
        press_enter();

        
        userID = 4'b0001; code = 4'b1010;
        press_enter();

        #50 $finish;
    end

endmodule
