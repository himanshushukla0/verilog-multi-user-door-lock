module lock(
    input wire rst, enter,
	input wire [3:0]userID, 
	input wire [3:0]code,
	output reg door_open, invalid, locked
);

		reg [1:0] attempts_1, attempts_2, attempts_3, attempts_4;
		reg locked_1, locked_2, locked_3, locked_4;
		reg match;
		reg valid_user;
		
		always@(*) begin
			match= 1'b0;
			valid_user = 1'b1;
			case (userID)
				4'b0001: if (code == 4'b1010) match = 1'b1;
				4'b0010: if (code == 4'b1100) match = 1'b1;
				4'b0011: if (code == 4'b1011) match = 1'b1;
				4'b0100: if (code == 4'b1001) match = 1'b1;
				default: begin 
					valid_user = 1'b0;
					match = 1'b0;
				end
			endcase
		end
		
		always@(posedge enter or posedge rst) begin
			if (rst) begin
				door_open <= 1'b0;  
				invalid   <= 1'b0;
				locked    <= 1'b0;
				  
				attempts_1 <= 2'b00;
				attempts_2 <= 2'b00;
				attempts_3 <= 2'b00;
				attempts_4 <= 2'b00;
				  
				locked_1 <= 1'b0;
				locked_2 <= 1'b0;
				locked_3 <= 1'b0;
				locked_4 <= 1'b0;
			end else begin
				door_open <= 1'b0;  
				invalid   <= 1'b0;
				locked    <= 1'b0;
				
				if (!valid_user) begin
					invalid <= 1'b1;
				end else begin
					case(userID)
						4'b0001: begin
							if (locked_1) begin
								locked <= 1'b1;
							end else if(match) begin
								door_open <= 1'b1;
								attempts_1 <= 2'b00;
							end else begin
								if (attempts_1 == 2'd2) begin
									locked_1 <= 1'b1;
									locked <= 1'b1;
								end else begin 
									invalid <= 1'b1;
									attempts_1 <= attempts_1 + 1'b1;
								end
							end
						end
						
						4'b0010: begin
							if (locked_2) begin
								locked <= 1'b1;
							end else if(match) begin
								door_open <= 1'b1;
								attempts_2 <= 2'b00;
							end else begin
								if (attempts_2 == 2'd2) begin
									locked_2 <= 1'b1;
									locked <= 1'b1;
								end else begin 
									invalid <= 1'b1;
									attempts_2 <= attempts_2 + 1'b1;
								end
							end
						end
						
						4'b0011: begin
							if (locked_3) begin
								locked <= 1'b1;
							end else if(match) begin
								door_open <= 1'b1;
								attempts_3 <= 2'b00;
							end else begin
								if (attempts_3 == 2'd2) begin
									locked_3 <= 1'b1;
									locked <= 1'b1;
								end else begin 
									invalid <= 1'b1;
									attempts_3 <= attempts_3 + 1'b1;
								end
							end
						end
						
								
						4'b0100: begin
							if (locked_4) begin
								locked <= 1'b1;
							end else if(match) begin
								door_open <= 1'b1;
								attempts_4 <= 2'b00;
							end else begin
								if (attempts_4 == 2'd2) begin
									locked_4 <= 1'b1;
									locked <= 1'b1;
								end else begin 
									invalid <= 1'b1;
									attempts_4 <= attempts_4 + 1'b1;
								end
							end
						end
					endcase
				end
			end
		end

		 
		  
endmodule

