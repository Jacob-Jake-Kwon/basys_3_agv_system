module agv_top (
    input  wire clk,
    input  wire reset,

    // Upgraded to a 3-channel IR sensor bus
    input  wire ir_left,
    input  wire ir_mid,
    input  wire ir_right,

    input  wire echo,
    output reg  trigger,

    output wire ena,
    output reg  in1,
    output reg  in2,

    output wire enb,
    output reg  in3,
    output reg  in4
);

    //---------------------------------------------------------
    // 1. Ultrasonic Sensor
    //---------------------------------------------------------
    reg [21:0] trigger_counter;
    reg [21:0] echo_counter;
    reg echo_sync1, echo_sync2;
    reg [15:0] distance_cm;

    localparam OBSTACLE_LIMIT = 16'd20;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            echo_sync1 <= 0;
            echo_sync2 <= 0;
        end else begin
            echo_sync1 <= echo;
            echo_sync2 <= echo_sync1;
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            trigger_counter <= 0;
            trigger <= 0;
        end else begin
            if (trigger_counter >= 22'd6_000_000)
                trigger_counter <= 0;
            else
                trigger_counter <= trigger_counter + 1;

            if (trigger_counter > 0 && trigger_counter <= 22'd1000)
                trigger <= 1;
            else
                trigger <= 0;
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            echo_counter <= 0;
            distance_cm <= 16'd999;
        end else begin
            if (echo_sync1 && !echo_sync2) begin
                echo_counter <= 0;
            end else if (echo_sync1 && echo_sync2) begin
                echo_counter <= echo_counter + 1;
            end else if (!echo_sync1 && echo_sync2) begin
                distance_cm <= echo_counter / 5800;
            end
        end
    end

    //---------------------------------------------------------
    // 2. PWM Generator
    //---------------------------------------------------------
    reg [15:0] clk_div;
    reg pwm_tick;

    reg [7:0] pwm_counter;
    reg [7:0] duty_left;
    reg [7:0] duty_right;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            clk_div <= 0;
            pwm_tick <= 0;
        end else begin
            if (clk_div >= 16'd390) begin
                clk_div <= 0;
                pwm_tick <= 1;
            end else begin
                clk_div <= clk_div + 1;
                pwm_tick <= 0;
            end
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset)
            pwm_counter <= 0;
        else if (pwm_tick)
            pwm_counter <= pwm_counter + 1;
    end

    assign ena = (pwm_counter < duty_left);
    assign enb = (pwm_counter < duty_right);

    //---------------------------------------------------------
    // 3. 3-IR PWM Line Tracking Control
    //---------------------------------------------------------
    wire [2:0] ir_sensors = {ir_left, ir_mid, ir_right};

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            in1 <= 0; in2 <= 0;
            in3 <= 0; in4 <= 0;
            duty_left <= 0;
            duty_right <= 0;
        end else begin

            if (distance_cm <= OBSTACLE_LIMIT) begin
                // Obstacle detected: Emergency brake
                in1 <= 0; in2 <= 0;
                in3 <= 0; in4 <= 0;
                duty_left <= 0;
                duty_right <= 0;
            end else begin
                // Standard running state: H-Bridge set to Forward Drive direction
                in1 <= 0; in2 <= 1; // Left Motor Forward
                in3 <= 1; in4 <= 0; // Right Motor Forward

                case (ir_sensors)
                    // 1. Center aligned: Cruise Straight
                    3'b010: begin // 101

                        duty_left  <= 8'd90;
                        duty_right <= 8'd90;
                    end

                    // 2. Off-center to the Right (Line is under the Left sensor): Turn Left
                    3'b100, 3'b110: begin // 011 001
                        duty_left  <= 8'd95; // Slow down inner wheel
                        duty_right <= 8'd000; // Speed up outer wheel
                    end

                    // 3. Off-center to the Left (Line is under the Right sensor): Turn Right
                    3'b001, 3'b011: begin // 011 100
                        duty_left  <= 8'd000; // Speed up outer wheel
                        duty_right <= 8'd95; // Slow down inner wheel
                    end

                    // 4. Critical cases (All sensors see line or completely out of track bounds)
                    3'b111: begin // 000
                        // Slow search speed forward
                        duty_left  <= 8'd90;
                        duty_right <= 8'd90;
                    end

                    3'b000: begin // 111
                        // Slow search speed forward
                        duty_left  <= 8'd000;
                        duty_right <= 8'd000;
                    end

                    default: begin
                        duty_left  <= 8'd000;
                        duty_right <= 8'd000;
                    end
                endcase
            end
        end
    end

endmodule