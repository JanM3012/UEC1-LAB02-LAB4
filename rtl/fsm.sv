/* Copyright (C) 2025 AGH University of Krakow */

module fsm #(
    parameter logic [7:0] MAX_COUNT = 8'hB
) (
    input logic clk,
    input logic rst_n,
    output logic done,
    input logic trigger,
    output logic led
);


/* User defined types and constants */

typedef enum logic [1:0] {
    IDLE,
    ACTIVE,
    DONE
} state_t;


/* Local variables and signals */

state_t state, state_nxt;
logic [7:0] counter, counter_nxt;


/* Module internal logic */

/* State Sequencer Logic */
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
        counter <= 'b0;
    end else begin
        state <= state_nxt;
        counter <= counter_nxt;
    end
end

/* Next State Decode Logic */
always_comb begin
    state_nxt = state;
    counter_nxt = counter;

    case (state)
        IDLE: begin
            if (trigger) begin
                state_nxt = ACTIVE;
            end
        end
        ACTIVE: begin
            if (counter == MAX_COUNT) begin
                counter_nxt = 8'b0;
                state_nxt = DONE;
            end else begin
                counter_nxt = counter + 1;
            end
        end
        DONE: begin
            if (counter >= 5*8) begin
                state_nxt = IDLE;
                counter_nxt = 8'b0;
            end
            else begin
                counter_nxt = counter + 1;
            end
        end
    endcase
end

/* Output Decode Logic */
always_comb begin
    done = 1'b0;
    led = 1'b0;

    case (state)
        IDLE: ;
        ACTIVE: ;
        DONE: begin
            if (counter > 35) begin
                done = 1'b1;
            end
            led = counter[2];
        end
    endcase
end

endmodule
