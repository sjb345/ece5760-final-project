//`default_nettype none

module DE1_SoC_Computer (
	////////////////////////////////////
	// FPGA Pins
	////////////////////////////////////

	// Clock pins
	CLOCK_50,
	CLOCK2_50,
	CLOCK3_50,
	CLOCK4_50,

	// ADC
	ADC_CS_N,
	ADC_DIN,
	ADC_DOUT,
	ADC_SCLK,

	// Audio
	AUD_ADCDAT,
	AUD_ADCLRCK,
	AUD_BCLK,
	AUD_DACDAT,
	AUD_DACLRCK,
	AUD_XCK,

	// SDRAM
	DRAM_ADDR,
	DRAM_BA,
	DRAM_CAS_N,
	DRAM_CKE,
	DRAM_CLK,
	DRAM_CS_N,
	DRAM_DQ,
	DRAM_LDQM,
	DRAM_RAS_N,
	DRAM_UDQM,
	DRAM_WE_N,

	// I2C Bus for Configuration of the Audio and Video-In Chips
	FPGA_I2C_SCLK,
	FPGA_I2C_SDAT,

	// 40-Pin Headers
	GPIO_0,
	GPIO_1,
	
	// Seven Segment Displays
	HEX0,
	HEX1,
	HEX2,
	HEX3,
	HEX4,
	HEX5,

	// IR
	IRDA_RXD,
	IRDA_TXD,

	// Pushbuttons
	KEY,

	// LEDs
	LEDR,

	// PS2 Ports
	PS2_CLK,
	PS2_DAT,
	
	PS2_CLK2,
	PS2_DAT2,

	// Slider Switches
	SW,

	// Video-In
	TD_CLK27,
	TD_DATA,
	TD_HS,
	TD_RESET_N,
	TD_VS,

	// VGA
	VGA_B,
	VGA_BLANK_N,
	VGA_CLK,
	VGA_G,
	VGA_HS,
	VGA_R,
	VGA_SYNC_N,
	VGA_VS,

	////////////////////////////////////
	// HPS Pins
	////////////////////////////////////
	
	// DDR3 SDRAM
	HPS_DDR3_ADDR,
	HPS_DDR3_BA,
	HPS_DDR3_CAS_N,
	HPS_DDR3_CKE,
	HPS_DDR3_CK_N,
	HPS_DDR3_CK_P,
	HPS_DDR3_CS_N,
	HPS_DDR3_DM,
	HPS_DDR3_DQ,
	HPS_DDR3_DQS_N,
	HPS_DDR3_DQS_P,
	HPS_DDR3_ODT,
	HPS_DDR3_RAS_N,
	HPS_DDR3_RESET_N,
	HPS_DDR3_RZQ,
	HPS_DDR3_WE_N,

	// Ethernet
	HPS_ENET_GTX_CLK,
	HPS_ENET_INT_N,
	HPS_ENET_MDC,
	HPS_ENET_MDIO,
	HPS_ENET_RX_CLK,
	HPS_ENET_RX_DATA,
	HPS_ENET_RX_DV,
	HPS_ENET_TX_DATA,
	HPS_ENET_TX_EN,

	// Flash
	HPS_FLASH_DATA,
	HPS_FLASH_DCLK,
	HPS_FLASH_NCSO,

	// Accelerometer
	HPS_GSENSOR_INT,
		
	// General Purpose I/O
	HPS_GPIO,
		
	// I2C
	HPS_I2C_CONTROL,
	HPS_I2C1_SCLK,
	HPS_I2C1_SDAT,
	HPS_I2C2_SCLK,
	HPS_I2C2_SDAT,

	// Pushbutton
	HPS_KEY,

	// LED
	HPS_LED,
		
	// SD Card
	HPS_SD_CLK,
	HPS_SD_CMD,
	HPS_SD_DATA,

	// SPI
	HPS_SPIM_CLK,
	HPS_SPIM_MISO,
	HPS_SPIM_MOSI,
	HPS_SPIM_SS,

	// UART
	HPS_UART_RX,
	HPS_UART_TX,

	// USB
	HPS_CONV_USB_N,
	HPS_USB_CLKOUT,
	HPS_USB_DATA,
	HPS_USB_DIR,
	HPS_USB_NXT,
	HPS_USB_STP
);

//=======================================================
//  PARAMETER declarations
//=======================================================

localparam [1:0] select_triangle   = 2'b00,
                 select_billboard  = 2'b01,
				 select_text       = 2'b10;



//=======================================================
//  PORT declarations
//=======================================================

////////////////////////////////////
// FPGA Pins
////////////////////////////////////

// Clock pins
input						CLOCK_50;
input						CLOCK2_50;
input						CLOCK3_50;
input						CLOCK4_50;

// ADC
inout						ADC_CS_N;
output					ADC_DIN;
input						ADC_DOUT;
output					ADC_SCLK;

// Audio
input						AUD_ADCDAT;
inout						AUD_ADCLRCK;
inout						AUD_BCLK;
output					AUD_DACDAT;
inout						AUD_DACLRCK;
output					AUD_XCK;

// SDRAM
output 		[12: 0]	DRAM_ADDR;
output		[ 1: 0]	DRAM_BA;
output					DRAM_CAS_N;
output					DRAM_CKE;
output					DRAM_CLK;
output					DRAM_CS_N;
inout			[15: 0]	DRAM_DQ;
output					DRAM_LDQM;
output					DRAM_RAS_N;
output					DRAM_UDQM;
output					DRAM_WE_N;

// I2C Bus for Configuration of the Audio and Video-In Chips
output					FPGA_I2C_SCLK;
inout						FPGA_I2C_SDAT;

// 40-pin headers
inout			[35: 0]	GPIO_0;
inout			[35: 0]	GPIO_1;

// Seven Segment Displays
output		[ 6: 0]	HEX0;
output		[ 6: 0]	HEX1;
output		[ 6: 0]	HEX2;
output		[ 6: 0]	HEX3;
output		[ 6: 0]	HEX4;
output		[ 6: 0]	HEX5;

// IR
input						IRDA_RXD;
output					IRDA_TXD;

// Pushbuttons
input			[ 3: 0]	KEY;

// LEDs
output		[ 9: 0]	LEDR;

// PS2 Ports
inout						PS2_CLK;
inout						PS2_DAT;

inout						PS2_CLK2;
inout						PS2_DAT2;

// Slider Switches
input			[ 9: 0]	SW;

// Video-In
input						TD_CLK27;
input			[ 7: 0]	TD_DATA;
input						TD_HS;
output					TD_RESET_N;
input						TD_VS;

// VGA
output		[ 7: 0]	VGA_B;
output					VGA_BLANK_N;
output					VGA_CLK;
output		[ 7: 0]	VGA_G;
output					VGA_HS;
output		[ 7: 0]	VGA_R;
output					VGA_SYNC_N;
output					VGA_VS;



////////////////////////////////////
// HPS Pins
////////////////////////////////////
	
// DDR3 SDRAM
output		[14: 0]	HPS_DDR3_ADDR;
output		[ 2: 0]  HPS_DDR3_BA;
output					HPS_DDR3_CAS_N;
output					HPS_DDR3_CKE;
output					HPS_DDR3_CK_N;
output					HPS_DDR3_CK_P;
output					HPS_DDR3_CS_N;
output		[ 3: 0]	HPS_DDR3_DM;
inout			[31: 0]	HPS_DDR3_DQ;
inout			[ 3: 0]	HPS_DDR3_DQS_N;
inout			[ 3: 0]	HPS_DDR3_DQS_P;
output					HPS_DDR3_ODT;
output					HPS_DDR3_RAS_N;
output					HPS_DDR3_RESET_N;
input						HPS_DDR3_RZQ;
output					HPS_DDR3_WE_N;

// Ethernet
output					HPS_ENET_GTX_CLK;
inout						HPS_ENET_INT_N;
output					HPS_ENET_MDC;
inout						HPS_ENET_MDIO;
input						HPS_ENET_RX_CLK;
input			[ 3: 0]	HPS_ENET_RX_DATA;
input						HPS_ENET_RX_DV;
output		[ 3: 0]	HPS_ENET_TX_DATA;
output					HPS_ENET_TX_EN;

// Flash
inout			[ 3: 0]	HPS_FLASH_DATA;
output					HPS_FLASH_DCLK;
output					HPS_FLASH_NCSO;

// Accelerometer
inout						HPS_GSENSOR_INT;

// General Purpose I/O
inout			[ 1: 0]	HPS_GPIO;

// I2C
inout						HPS_I2C_CONTROL;
inout						HPS_I2C1_SCLK;
inout						HPS_I2C1_SDAT;
inout						HPS_I2C2_SCLK;
inout						HPS_I2C2_SDAT;

// Pushbutton
inout						HPS_KEY;

// LED
inout						HPS_LED;

// SD Card
output					HPS_SD_CLK;
inout						HPS_SD_CMD;
inout			[ 3: 0]	HPS_SD_DATA;

// SPI
output					HPS_SPIM_CLK;
input						HPS_SPIM_MISO;
output					HPS_SPIM_MOSI;
inout						HPS_SPIM_SS;

// UART
input						HPS_UART_RX;
output					HPS_UART_TX;

// USB
inout						HPS_CONV_USB_N;
input						HPS_USB_CLKOUT;
inout			[ 7: 0]	HPS_USB_DATA;
input						HPS_USB_DIR;
input						HPS_USB_NXT;
output					HPS_USB_STP;

//=======================================================
// Bus controller for AVALON bus-master
//=======================================================
// computes DDS for sine wave and fills audio FIFO
// reads audio FIFO and loops it back
// MUST configure (in Qsys) Audio Config module
// -- Line in to ADC
// -- uncheck both bypass options

reg [31:0] bus_addr ; // Avalon address
// see 
// ftp://ftp.altera.com/up/pub/Altera_Material/15.1/University_Program_IP_Cores/Audio_Video/Audio.pdf
// for addresses
wire [31:0] audio_base_address = 32'h00003040 ;  // Avalon address
wire [31:0] audio_fifo_address = 32'h00003044 ;  // Avalon address +4 offset
wire [31:0] audio_data_left_address = 32'h00003048 ;  // Avalon address +8
wire [31:0] audio_data_right_address = 32'h0000304c ;  // Avalon address +12
reg [3:0] bus_byte_enable ; // four bit byte read/write mask
reg bus_read  ;       // high when requesting data
reg bus_write ;      //  high when writing data
reg [31:0] bus_write_data ; //  data to send to Avalog bus
wire bus_ack  ;       //  Avalon bus raises this when done
wire [31:0] bus_read_data ; // data from Avalon bus
reg [30:0] timer ;
reg [3:0] state ;
wire state_clock ;

reg signed [17:0] sound_out;
reg next_timestep;
reg [5:0] square_wave_counter; //increments to count square wave pulses
// we want to flip sound out signal each 50 cycles
// period is 100 cycles, so 44100 / 100 = 441 hZ square wae
reg square_wave_sign;

always @(posedge clk_100) begin
    if (next_timestep) begin
        if (square_wave_counter < 50) square_wave_counter <= square_wave_counter + 1;
        else begin
            square_wave_counter <= 0;
            square_wave_sign <= ~square_wave_sign;
        end
    end
end


// --- audio looper ---
// set these to where your .wav PCM data sits in SDRAM
// (written from C via mmap at SDRAM_BASE + offset)
wire [24:0] AUDIO_START = 25'h08000;  // tune to match C-side write offset
wire [24:0] AUDIO_END   = 25'h11FBEB2;  // start + num_samples

reg [24:0] audio_play_addr = 25'h08000;
reg        audio_rd_enable_r;

// assign LEDR = sound_out[9:0];



reg rd_ready_seen;
reg rd_enable_seen;
reg readdatavalid_seen;
reg busy_seen;

always @(posedge clk_100) begin
    if (audio_rd_ready)       rd_ready_seen       <= 1;
    if (audio_rd_enable)      rd_enable_seen      <= 1;
    if (sdram_readdatavalid)  readdatavalid_seen  <= 1;
    if (audio_rd_busy)        busy_seen           <= 1;
end


assign LEDR[0] = audio_rd_enable;
assign LEDR[1] = audio_rd_busy;
assign LEDR[2] = sdram_readdatavalid;
assign LEDR[3] = audio_rd_ready;




assign audio_rd_addr   = audio_play_addr;
assign audio_rd_enable = audio_rd_enable_r;



always @(posedge clk_100) begin
    audio_rd_enable_r <= 0;

    if (next_timestep && !audio_rd_busy) begin  // SW[1] gates audio
        audio_rd_enable_r <= 1;
        audio_play_addr   <= audio_play_addr + 1;
        if (audio_play_addr >= AUDIO_END)
            audio_play_addr <= AUDIO_START;
    end

    if (audio_rd_ready)
        sound_out <= {{2{audio_rd_data[15]}}, audio_rd_data};
end





// current free words in audio interface
reg [7:0] fifo_space ;
// debug check of space
//assign LEDR = fifo_space ;
// assign LEDR[0] = CLOCK_50;
// assign LEDR[1] = bus_ack;

// use 4-byte-wide bus-master	 
//assign bus_byte_enable = 4'b1111;

// DDS signals
reg [31:0] dds_accum ;
// DDS LUT
wire [15:0] sine_out ;
// audio input from audio module FIFO
reg [31:0] right_audio_input, left_audio_input ;

// get some signals exposed
// connect bus master signals to i/o for probes
assign GPIO_0[0] = bus_write ;
assign GPIO_0[1] = bus_read ;
assign GPIO_0[2] = bus_ack ;
//assign GPIO_0[3] = ??? ;

always @(posedge CLOCK_50) begin //CLOCK_50

	// reset state machine and read/write controls
	if (~KEY[0]) begin
		state <= 0 ;
		bus_read <= 0 ; // set to one if a read opeation from bus
		bus_write <= 0 ; // set to one if a write operation to bus
		timer <= 0;
	end
	else begin
		// timer just for deubgging
		timer <= timer + 1;
	end
	
	// === writing stereo to the audio FIFO ==========

	// set up read FIFO available space
	if (state==4'd0) begin
		bus_addr <= audio_fifo_address ;
		bus_read <= 1'b1 ;
		bus_byte_enable <= 4'b1111;
		state <= 4'd1 ; // wait for read ACK
	end
	
	// wait for read ACK and read the fifo available
	// bus ACK is high when data is available
	if (state==4'd1 && bus_ack==1) begin
		state <= 4'd2 ; //4'd2
		// FIFO write space is in high byte
		fifo_space <= (bus_read_data>>24) ;
		// end the read
		bus_read <= 1'b0 ;
	end
	
	// When there is room in the FIFO
	// -- compute next DDS sine sample
	// -- start write to fifo for each channel
	// -- first the left channel
	if (state==4'd2 && fifo_space>8'd2) begin // 
		state <= 4'd3;	

		//adjusted to 14 bits for the shift, and using sound_out now
		bus_write_data <= (sound_out << 14);
		bus_addr <= audio_data_left_address ;
		bus_byte_enable <= 4'b1111;
		bus_write <= 1'b1 ;

		//lastly this is for us: we want to flash next_cycle for one frame - next timestep
		//so that our process works.
		//ONLY if we are not initializing!!
		next_timestep <=  1; //(initial_signal == 0);
	end	
	// if no space, try again later
	else if (state==4'd2 && fifo_space<=8'd2) begin
		state <= 4'b0 ;
	end

	if(state==4'd3) begin
		next_timestep <= 0;
	end
	// detect bus-transaction-complete ACK 
	// for left channel write
	// You MUST do this check
	if (state==4'd3 && bus_ack==1) begin
		state <= 4'd4 ; // include right channel
		//state <= 4'd0 ; // left channel only!
		bus_write <= 0;
	end
	
	// -- now the right channel
	if (state==4'd4) begin // 
		state <= 4'd5;	
		// loop back audio input data
		bus_write_data <= right_audio_input ;
		bus_addr <= audio_data_right_address ;
		bus_write <= 1'b1 ;
	end	
	
	// detect bus-transaction-complete ACK
	// for right channel write
	// You MUST do this check
	if (state==4'd5 && bus_ack==1) begin
		// state <= 4'd0 ; // for write only function
		state <= 4'd6 ; // for read/write  function
		bus_write <= 0;
	end
	
	// === reading stereo from the audio FIFO ==========

	// set up read FIFO for available read values
	if (state==4'd6 ) begin
		bus_addr <= audio_fifo_address ;
		bus_read <= 1'b1 ;
		bus_byte_enable <= 4'b1111;
		state <= 4'd7 ; // wait for read ACK
	end
	
	// wait for read ACK and read the fifo available
	// bus ACK is high when data is available
	if (state==4'd7 && bus_ack==1) begin
		state <= 4'd8 ; //4'dxx
		// FIFO read space is in low byte
		// which is zero when empty
		fifo_space <= bus_read_data & 8'hff ;
		// end the read
		bus_read <= 1'b0 ;
	end
	
	// When there is data in the read FIFO
	// -- read it from both channels
	// -- first the left channel
	if (state==4'd8 && fifo_space>8'd0) begin // 
		state <= 4'd9;	
		bus_addr <= audio_data_left_address ;
		bus_byte_enable <= 4'b1111;
		bus_read <= 1'b1 ;
	end	
	// if no space, try again later
	else if (state==4'd8 && fifo_space<=8'd0) begin
		state <= 4'b0 ;
	end
	
	// detect bus-transaction-complete ACK 
	// for left channel read
	// You MUST do this check
	if (state==4'd9 && bus_ack==1) begin
		state <= 4'd10 ; // include right channel
		left_audio_input <= bus_read_data ;
		bus_read <= 0;
	end
	
	// When there is data in the read FIFO
	// -- read it from both channels
	// -- now right channel
	if (state==4'd10) begin // 
		state <= 4'd11;	
		bus_addr <= audio_data_right_address ;
		bus_byte_enable <= 4'b1111;
		bus_read <= 1'b1 ;
	end	
	
	// detect bus-transaction-complete ACK 
	// for left channel read
	// You MUST do this check
	if (state==4'd11 && bus_ack==1) begin
		state <= 4'd0 ; // back to beginning
		right_audio_input <= bus_read_data ;
		bus_read <= 0;
	end
end // always @(posedge state_clock)

//END OF AUDIO BUS MASTER STUFF----------------------------------------------------------------------------------------

//=======================================================
//  REG/WIRE declarations
//=======================================================

wire			[15: 0]	hex3_hex0;
assign HEX4 = 7'b1111111;
assign HEX5 = 7'b1111111;

HexDigit Digit0(HEX0, hex3_hex0[3:0]);
HexDigit Digit1(HEX1, hex3_hex0[7:4]);
HexDigit Digit2(HEX2, hex3_hex0[11:8]);
HexDigit Digit3(HEX3, hex3_hex0[15:12]);

// VGA clock and reset lines
wire vga_pll_lock ;
wire vga_pll ;
reg  vga_reset ;

// M10k memory control and data
wire 		[7:0] 	M10k_out ;
reg 		[7:0] 	write_data ;
reg 		[18:0] 	write_address ;
reg 		[18:0] 	read_address ;
reg 					write_enable ;

// M10k memory clock
wire 					M10k_pll ;
wire 					M10k_pll_locked ;

// Memory writing control registers
reg 		[7:0] 	arbiter_state ;

// Wires for connecting VGA driver to memory
wire 		[9:0]		next_x ;
wire 		[9:0] 	next_y ;

// Instantiate VGA driver					
vga_driver DUT   (	.clock(vga_pll), 
							.reset(vga_reset),
							.color_in(color),	// Pixel color (8-bit) from memory
							.next_x(next_x),		// This (and next_y) used to specify memory read address
							.next_y(next_y),		// This (and next_x) used to specify memory read address
							.hsync(VGA_HS),
							.vsync(VGA_VS),
							.red(VGA_R),
							.green(VGA_G),
							.blue(VGA_B),
							.sync(VGA_SYNC_N),
							.clk(VGA_CLK),
							.blank(VGA_BLANK_N)
);


//quick user input

reg key_0_pressed; //for lock
reg key_1_pressed;
reg key_3_pressed;
reg key_2_pressed;




//wires for rasterizer
wire [3:0] framebuffer_we;
wire [7:0] color_w; //intermediate wire
wire [7:0] color; //intermediate wire
wire [14:0] framebuffer_addr; //where to send color vals in the fb
wire rasterizer_done;


//HPS Connection wires / regs
wire [7:0] opcode;
wire [31:0] v0;
wire [31:0] v1;
wire [31:0] v2;
wire [31:0] extra;
reg [7:0] frame_sync;


//FIFO

Instruction_FIFO fifo
(
	.clk(clk_100),

	.opcode(opcode), //7:0
	.v0(v0), //31:0
	.v1(v1), //31:0
	.v2(v2), //31:0
	.extra(extra), //31:0

	.task_complete(task_complete), //0

	.frame_sync(frame_sync), //0

	.v0_out(v0_fifo_out), //31:0
	.v1_out(v1_fifo_out), //31:0
	.v2_out(v2_fifo_out), //31:0
	.extra_out(extra_fifo_out), //31:0

	.raster_type_select(raster_type_select), //2:0
	.start_computation(start_computation)

);

wire start_computation;

wire start_computation_triangle;
wire start_computation_billboard;
wire start_computation_text;

assign start_computation_triangle = (raster_type_select == select_triangle) & start_computation;
assign start_computation_billboard = (raster_type_select == select_billboard) & start_computation;
assign start_computation_text = (raster_type_select == select_text) & start_computation;

//Renderer -> FIFO response signal

wire task_complete = (raster_type_select == select_triangle) ? done_triangle : (raster_type_select == select_billboard) ? done_billboard : done_text;

//FIFO -> Renderer Wires

wire [2:0] raster_type_select;

wire [31:0] v0_fifo_out;
wire [31:0] v1_fifo_out;
wire [31:0] v2_fifo_out;
wire [31:0] extra_fifo_out;
wire valid_fifo_out;

//FIFO -> triangle rasterizer

wire [15:0] v0_x_triangle;
wire [15:0] v0_y_triangle;

wire [15:0] v1_x_triangle;
wire [15:0] v1_y_triangle;

wire [15:0] v2_x_triangle;
wire [15:0] v2_y_triangle;

assign v0_x_triangle = v0_fifo_out[31:16];
assign v0_y_triangle = v0_fifo_out[15:0];

assign v1_x_triangle = v1_fifo_out[31:16];
assign v1_y_triangle = v1_fifo_out[15:0];

assign v2_x_triangle = v2_fifo_out[31:16];
assign v2_y_triangle = v2_fifo_out[15:0];

wire [15:0] v0_x_billboard;
wire [15:0] v0_y_billboard;

wire [15:0] v1_x_billboard;
wire [15:0] v1_y_billboard;

assign v0_x_billboard = v0_fifo_out[31:16];
assign v0_y_billboard = v0_fifo_out[15:0];

assign v1_x_billboard = v1_fifo_out[31:16];
assign v1_y_billboard = v1_fifo_out[15:0];


wire [15:0] v0_x_text;
wire [15:0] v0_y_text;

assign v0_x_text = v0_fifo_out[31:16];
assign v0_y_text = v0_fifo_out[15:0];

wire [63:0] ascii_text;
assign ascii_text = {v2_fifo_out, v1_fifo_out};

//TRIANGLE EXTRA SETUP:
//31:24 = tag
// 23:16 = color

wire [7:0] tag_triangle;
wire [7:0] color_triangle;

assign tag_triangle = extra_fifo_out[31:24];
assign color_triangle = extra_fifo_out[23:16];

//BILLBOARD EXTRA SETUP:
//31:24 = tag
// 23:16 = image select

wire [7:0] tag_billboard;
wire [7:0] image_select_billboard;

assign tag_billboard = extra_fifo_out[31:24];
assign image_select_billboard = extra_fifo_out[23:16];

//TEXT EXTRA SETUP:
//31:24 = tag
// 23:16 = color
// 15:8 = size

wire [7:0] tag_text;
wire [7:0] color_text;
wire [7:0] size_text;

assign tag_text = extra_fifo_out[31:24];
assign color_text = extra_fifo_out[23:16];
assign size_text = extra_fifo_out[15:8];

//Muxes


//Rasterizers

billboard_rasterizer billboard(
	.clk(clk_100),
	.start_computation(start_computation_billboard),
    .tag(tag_billboard), //7:0
    .image_select(image_select_billboard), //7:0
    .v0_x(v0_x_billboard), //15:0
    .v0_y(v0_y_billboard), //15:0
    .v1_x(v1_x_billboard), //15:0
    .v1_y(v1_y_billboard), //15:0

    .framebuffer_addr(framebuffer_addr_billboard),  //14:0

    .framebuffer_we(framebuffer_we_billboard),  //3:0

    .color_out(color_out_billboard),  //7:0
	.done(done_billboard), //0
);

//stub module. This will be filled out once we are working on the billboard section



text_rasterizer text(
	.clk(clk_100),
	.start_computation(start_computation_text),
    .tag(tag_text), //7:0
	.color_in(color_text), //7:0
	.size(size_text), //7:0

	.v0_x(v0_x_text), //15:0
    .v0_y(v0_y_text), //15:0
    .ascii(ascii_text), //63:0

    .framebuffer_addr(framebuffer_addr_text), //14:0

    .framebuffer_we(framebuffer_we_text), //3:0

    .color_out(color_out_text), //7:0
	.done(done_text)
);


//instantiate rasterizer
triangle_rasterizer t_raster(
    .clk(clk_100),
	.start_computation(start_computation_triangle),
    .triangle_tag(tag_triangle), //7:0
    .color_in(color_triangle), //7:0
    .v0_x(v0_x_triangle), //15:0
    .v0_y(v0_y_triangle), //15:0
    .v1_x(v1_x_triangle), //15:0
    .v1_y(v1_y_triangle), //15:0
    .v2_x(v2_x_triangle), //15:0
    .v2_y(v2_y_triangle), //15:0

    .framebuffer_addr(framebuffer_addr_triangle), //14:0

    .framebuffer_we(framebuffer_we_triangle), //3:0

    .color(color_out_triangle), // 7:0
	.done(done_triangle)
);

//renderer -> mux wires

wire [14:0] framebuffer_addr_triangle;
wire [3:0] framebuffer_we_triangle;
wire [7:0] color_out_triangle;
wire done_triangle;

wire [14:0] framebuffer_addr_billboard;
wire [3:0] framebuffer_we_billboard;
wire [7:0] color_out_billboard;
wire done_billboard;

wire [14:0] framebuffer_addr_text;
wire [3:0] framebuffer_we_text;
wire [7:0] color_out_text;
wire done_text;

//muxes



wire [14:0] fb_input_addr;
wire [3:0] fb_input_we;
wire [7:0] fb_input_color;

//muxing
assign fb_input_addr = (raster_type_select == select_triangle) ? framebuffer_addr_triangle : (raster_type_select == select_billboard) ? framebuffer_addr_billboard : framebuffer_addr_text;
assign fb_input_we = (raster_type_select == select_triangle) ? framebuffer_we_triangle : (raster_type_select == select_billboard) ? framebuffer_we_billboard : framebuffer_we_text;
assign fb_input_color = (raster_type_select == select_triangle) ? color_out_triangle : (raster_type_select == select_billboard) ? color_out_billboard : color_out_text;



//Instantiate framebuffers module

framebuffers framebuffs(
    .clk(clk_100),
	.VGA_VS(VGA_VS),
    .framebuffer_addr(fb_input_addr), //14:0
    .we(fb_input_we), //3:0
    .color(fb_input_color), //7:0

    .next_x(next_x), //8:0
    .next_y(next_y), //8:0
    .color_out(color) //7:0
);


//AI-generated CDC sync method. Checks if vsync changes

reg vsync_r, vsync_rr;

always @(posedge clk_100) begin

	//AI-generated CDC sync method. Checks if vsync changes
    vsync_r  <= VGA_VS;
    vsync_rr <= vsync_r;
    if (vsync_rr & ~vsync_r) begin  // falling edge of vsync

	//update frame sync
		frame_sync <= frame_sync + 1;
	end

end
//ps2 section 

//assign LEDR = keys_out;

wire [6:0] keys_out;

ps2 ps2_input(
    .clk(clk_100),
    .rst_n(1),
    .ps2_clk(PS2_CLK),
    .ps2_data(PS2_DAT),    //data sent from the keyboard
    .keys(keys_out)
);

wire [24:0] audio_rd_addr;
wire audio_rd_enable;
wire [15:0] audio_rd_data;
wire audio_rd_ready;
wire audio_rd_busy;

wire [24:0] sdram_address;
wire        sdram_chipselect;
wire        sdram_read_n;
wire        sdram_write_n;
wire [1:0]  sdram_byteenable_n;
wire [15:0] sdram_writedata;
wire [15:0] sdram_readdata;
wire        sdram_readdatavalid;
wire        sdram_waitrequest;


sdram_reader audio_sdram_reader (
    .clk(clk_100),
    .rst_n(KEY[0]),

    .rd_addr(audio_rd_addr),
    .rd_enable(audio_rd_enable),
    .rd_data(audio_rd_data),
    .rd_ready(audio_rd_ready),
    .busy(audio_rd_busy),

    .sdram_address(sdram_address),
    .sdram_chipselect(sdram_chipselect),
    .sdram_read_n(sdram_read_n),
    .sdram_write_n(sdram_write_n),
    .sdram_byteenable_n(sdram_byteenable_n),
    .sdram_writedata(sdram_writedata),
    .sdram_readdata(sdram_readdata),
    .sdram_readdatavalid(sdram_readdatavalid),
    .sdram_waitrequest(sdram_waitrequest)
);

//=======================================================
//  Structural coding
//=======================================================
// From Qsys

// wire clk_75;
// wire clk_100;

wire dram_clk_pin;
assign DRAM_CLK = dram_clk_pin;


Computer_System The_System (

	//added
	.ps2_input_external_connection_export(keys_out),
	.triangle_info_external_connection_export(extra),
	.v0_external_connection_export(v0),
	.v1_external_connection_export(v1),
	.v2_external_connection_export(v2),
	.frame_sync_external_connection_export(frame_sync),

	////////////////////////////////////
	// FPGA Side
	////////////////////////////////////
	.vga_pio_locked_export			(vga_pll_lock),           //       vga_pio_locked.export
	.vga_pio_outclk0_clk				(vga_pll),              //      vga_pio_outclk0.clk
	.m10k_pll_locked_export			(M10k_pll_locked),          //      m10k_pll_locked.export
	.m10k_pll_outclk0_clk			(M10k_pll),            //     m10k_pll_outclk0.clk

	// Global signals
	.system_pll_ref_clk_clk					(CLOCK_50),
	.system_pll_ref_reset_reset			(1'b0),

	//added
	.pll_75_outclk0_clk					(clk_75),
	.pll_100_outclk0_clk				(clk_100),

	////////////////////////////////////
	// HPS Side
	////////////////////////////////////
	// DDR3 SDRAM
	.memory_mem_a			(HPS_DDR3_ADDR),
	.memory_mem_ba			(HPS_DDR3_BA),
	.memory_mem_ck			(HPS_DDR3_CK_P),
	.memory_mem_ck_n		(HPS_DDR3_CK_N),
	.memory_mem_cke		(HPS_DDR3_CKE),
	.memory_mem_cs_n		(HPS_DDR3_CS_N),
	.memory_mem_ras_n		(HPS_DDR3_RAS_N),
	.memory_mem_cas_n		(HPS_DDR3_CAS_N),
	.memory_mem_we_n		(HPS_DDR3_WE_N),
	.memory_mem_reset_n	(HPS_DDR3_RESET_N),
	.memory_mem_dq			(HPS_DDR3_DQ),
	.memory_mem_dqs		(HPS_DDR3_DQS_P),
	.memory_mem_dqs_n		(HPS_DDR3_DQS_N),
	.memory_mem_odt		(HPS_DDR3_ODT),
	.memory_mem_dm			(HPS_DDR3_DM),
	.memory_oct_rzqin		(HPS_DDR3_RZQ),

    //SDRAM WIRE

    .new_sdram_controller_0_wire_addr(DRAM_ADDR),
    .new_sdram_controller_0_wire_ba(DRAM_BA),
    .new_sdram_controller_0_wire_cas_n(DRAM_CAS_N),
    .new_sdram_controller_0_wire_cke(DRAM_CKE),
    .new_sdram_controller_0_wire_cs_n(DRAM_CS_N),
    .new_sdram_controller_0_wire_dq(DRAM_DQ),
    .new_sdram_controller_0_wire_dqm({DRAM_UDQM, DRAM_LDQM}),
    .new_sdram_controller_0_wire_ras_n(DRAM_RAS_N),
    .new_sdram_controller_0_wire_we_n(DRAM_WE_N),

    //SDRAM S1
    .mm_bridge_0_s0_address(sdram_address),
    .mm_bridge_0_s0_read(~sdram_read_n),
    .mm_bridge_0_s0_write(~sdram_write_n),
    .mm_bridge_0_s0_debugaccess(1'b0),
    .mm_bridge_0_s0_writedata(sdram_writedata),
    .mm_bridge_0_s0_readdata(sdram_readdata),
    .mm_bridge_0_s0_readdatavalid(sdram_readdatavalid),
    .mm_bridge_0_s0_waitrequest(sdram_waitrequest),
    .mm_bridge_0_s0_byteenable(~sdram_byteenable_n),
    .mm_bridge_0_s0_burstcount(1'b1),    

    .system_pll_sdram_clk_clk(dram_clk_pin),        

    //Added Audio Stuff from Lab 3

    	// Audio Subsystem
	.audio_pll_ref_clk_clk					(CLOCK3_50),
	.audio_pll_ref_reset_reset				(1'b0),
	.audio_clk_clk								(AUD_XCK),
	.audio_ADCDAT								(AUD_ADCDAT),
	.audio_ADCLRCK								(AUD_ADCLRCK),
	.audio_BCLK									(AUD_BCLK),
	.audio_DACDAT								(AUD_DACDAT),
	.audio_DACLRCK								(AUD_DACLRCK),

    // AV Config
	.av_config_SCLK							(FPGA_I2C_SCLK),
	.av_config_SDAT							(FPGA_I2C_SDAT),

	// bus-master state machine interface
	.bus_master_audio_external_interface_address     (bus_addr),     
	.bus_master_audio_external_interface_byte_enable (bus_byte_enable), 
	.bus_master_audio_external_interface_read        (bus_read),        
	.bus_master_audio_external_interface_write       (bus_write),       
	.bus_master_audio_external_interface_write_data  (bus_write_data),  
	.bus_master_audio_external_interface_acknowledge (bus_ack),                                  
	.bus_master_audio_external_interface_read_data   (bus_read_data),   
		  
	// Ethernet
	.hps_io_hps_io_gpio_inst_GPIO35	(HPS_ENET_INT_N),
	.hps_io_hps_io_emac1_inst_TX_CLK	(HPS_ENET_GTX_CLK),
	.hps_io_hps_io_emac1_inst_TXD0	(HPS_ENET_TX_DATA[0]),
	.hps_io_hps_io_emac1_inst_TXD1	(HPS_ENET_TX_DATA[1]),
	.hps_io_hps_io_emac1_inst_TXD2	(HPS_ENET_TX_DATA[2]),
	.hps_io_hps_io_emac1_inst_TXD3	(HPS_ENET_TX_DATA[3]),
	.hps_io_hps_io_emac1_inst_RXD0	(HPS_ENET_RX_DATA[0]),
	.hps_io_hps_io_emac1_inst_MDIO	(HPS_ENET_MDIO),
	.hps_io_hps_io_emac1_inst_MDC		(HPS_ENET_MDC),
	.hps_io_hps_io_emac1_inst_RX_CTL	(HPS_ENET_RX_DV),
	.hps_io_hps_io_emac1_inst_TX_CTL	(HPS_ENET_TX_EN),
	.hps_io_hps_io_emac1_inst_RX_CLK	(HPS_ENET_RX_CLK),
	.hps_io_hps_io_emac1_inst_RXD1	(HPS_ENET_RX_DATA[1]),
	.hps_io_hps_io_emac1_inst_RXD2	(HPS_ENET_RX_DATA[2]),
	.hps_io_hps_io_emac1_inst_RXD3	(HPS_ENET_RX_DATA[3]),

	// Flash
	.hps_io_hps_io_qspi_inst_IO0	(HPS_FLASH_DATA[0]),
	.hps_io_hps_io_qspi_inst_IO1	(HPS_FLASH_DATA[1]),
	.hps_io_hps_io_qspi_inst_IO2	(HPS_FLASH_DATA[2]),
	.hps_io_hps_io_qspi_inst_IO3	(HPS_FLASH_DATA[3]),
	.hps_io_hps_io_qspi_inst_SS0	(HPS_FLASH_NCSO),
	.hps_io_hps_io_qspi_inst_CLK	(HPS_FLASH_DCLK),

	// Accelerometer
	.hps_io_hps_io_gpio_inst_GPIO61	(HPS_GSENSOR_INT),

	//.adc_sclk                        (ADC_SCLK),
	//.adc_cs_n                        (ADC_CS_N),
	//.adc_dout                        (ADC_DOUT),
	//.adc_din                         (ADC_DIN),

	// General Purpose I/O
	.hps_io_hps_io_gpio_inst_GPIO40	(HPS_GPIO[0]),
	.hps_io_hps_io_gpio_inst_GPIO41	(HPS_GPIO[1]),

	// I2C
	.hps_io_hps_io_gpio_inst_GPIO48	(HPS_I2C_CONTROL),
	.hps_io_hps_io_i2c0_inst_SDA		(HPS_I2C1_SDAT),
	.hps_io_hps_io_i2c0_inst_SCL		(HPS_I2C1_SCLK),
	.hps_io_hps_io_i2c1_inst_SDA		(HPS_I2C2_SDAT),
	.hps_io_hps_io_i2c1_inst_SCL		(HPS_I2C2_SCLK),

	// Pushbutton
	.hps_io_hps_io_gpio_inst_GPIO54	(HPS_KEY),

	// LED
	.hps_io_hps_io_gpio_inst_GPIO53	(HPS_LED),

	// SD Card
	.hps_io_hps_io_sdio_inst_CMD	(HPS_SD_CMD),
	.hps_io_hps_io_sdio_inst_D0	(HPS_SD_DATA[0]),
	.hps_io_hps_io_sdio_inst_D1	(HPS_SD_DATA[1]),
	.hps_io_hps_io_sdio_inst_CLK	(HPS_SD_CLK),
	.hps_io_hps_io_sdio_inst_D2	(HPS_SD_DATA[2]),
	.hps_io_hps_io_sdio_inst_D3	(HPS_SD_DATA[3]),

	// SPI
	.hps_io_hps_io_spim1_inst_CLK		(HPS_SPIM_CLK),
	.hps_io_hps_io_spim1_inst_MOSI	(HPS_SPIM_MOSI),
	.hps_io_hps_io_spim1_inst_MISO	(HPS_SPIM_MISO),
	.hps_io_hps_io_spim1_inst_SS0		(HPS_SPIM_SS),

	// UART
	.hps_io_hps_io_uart0_inst_RX	(HPS_UART_RX),
	.hps_io_hps_io_uart0_inst_TX	(HPS_UART_TX),

	// USB
	.hps_io_hps_io_gpio_inst_GPIO09	(HPS_CONV_USB_N),
	.hps_io_hps_io_usb1_inst_D0		(HPS_USB_DATA[0]),
	.hps_io_hps_io_usb1_inst_D1		(HPS_USB_DATA[1]),
	.hps_io_hps_io_usb1_inst_D2		(HPS_USB_DATA[2]),
	.hps_io_hps_io_usb1_inst_D3		(HPS_USB_DATA[3]),
	.hps_io_hps_io_usb1_inst_D4		(HPS_USB_DATA[4]),
	.hps_io_hps_io_usb1_inst_D5		(HPS_USB_DATA[5]),
	.hps_io_hps_io_usb1_inst_D6		(HPS_USB_DATA[6]),
	.hps_io_hps_io_usb1_inst_D7		(HPS_USB_DATA[7]),
	.hps_io_hps_io_usb1_inst_CLK		(HPS_USB_CLKOUT),
	.hps_io_hps_io_usb1_inst_STP		(HPS_USB_STP),
	.hps_io_hps_io_usb1_inst_DIR		(HPS_USB_DIR),
	.hps_io_hps_io_usb1_inst_NXT		(HPS_USB_NXT)
);
endmodule // end top level

// Declaration of module, include width and signedness of each input/output
module vga_driver (
	input wire clock,
	input wire reset,
	input [7:0] color_in,
	output [9:0] next_x,
	output [9:0] next_y,
	output wire hsync,
	output wire vsync,
	output [7:0] red,
	output [7:0] green,
	output [7:0] blue,
	output sync,
	output clk,
	output blank
);
	
	// Horizontal parameters (measured in clock cycles)
	parameter [9:0] H_ACTIVE  	=  10'd_639 ;
	parameter [9:0] H_FRONT 	=  10'd_15 ;
	parameter [9:0] H_PULSE		=  10'd_95 ;
	parameter [9:0] H_BACK 		=  10'd_47 ;

	// Vertical parameters (measured in lines)
	parameter [9:0] V_ACTIVE  	=  10'd_479 ;
	parameter [9:0] V_FRONT 	=  10'd_9 ;
	parameter [9:0] V_PULSE		=  10'd_1 ;
	parameter [9:0] V_BACK 		=  10'd_32 ;


	// Parameters for readability
	parameter 	LOW 	= 1'b_0 ;
	parameter 	HIGH	= 1'b_1 ;

	// States (more readable)
	parameter 	[7:0]	H_ACTIVE_STATE 		= 8'd_0 ;
	parameter 	[7:0] 	H_FRONT_STATE		= 8'd_1 ;
	parameter 	[7:0] 	H_PULSE_STATE 		= 8'd_2 ;
	parameter 	[7:0] 	H_BACK_STATE 		= 8'd_3 ;

	parameter 	[7:0]	V_ACTIVE_STATE 		= 8'd_0 ;
	parameter 	[7:0] 	V_FRONT_STATE		= 8'd_1 ;
	parameter 	[7:0] 	V_PULSE_STATE 		= 8'd_2 ;
	parameter 	[7:0] 	V_BACK_STATE 		= 8'd_3 ;

	// Clocked registers
	reg 		hysnc_reg ;
	reg 		vsync_reg ;
	reg 	[7:0]	red_reg ;
	reg 	[7:0]	green_reg ;
	reg 	[7:0]	blue_reg ;
	reg 		line_done ;

	// Control registers
	reg 	[9:0] 	h_counter ;
	reg 	[9:0] 	v_counter ;

	reg 	[7:0]	h_state ;
	reg 	[7:0]	v_state ;

	// State machine
	always@(posedge clock) begin
		// At reset . . .
  		if (reset) begin
			// Zero the counters
			h_counter 	<= 10'd_0 ;
			v_counter 	<= 10'd_0 ;
			// States to ACTIVE
			h_state 	<= H_ACTIVE_STATE  ;
			v_state 	<= V_ACTIVE_STATE  ;
			// Deassert line done
			line_done 	<= LOW ;
  		end
  		else begin
			//////////////////////////////////////////////////////////////////////////
			///////////////////////// HORIZONTAL /////////////////////////////////////
			//////////////////////////////////////////////////////////////////////////
			if (h_state == H_ACTIVE_STATE) begin
				// Iterate horizontal counter, zero at end of ACTIVE mode
				h_counter <= (h_counter==H_ACTIVE)?10'd_0:(h_counter + 10'd_1) ;
				// Set hsync
				hysnc_reg <= HIGH ;
				// Deassert line done
				line_done <= LOW ;
				// State transition
				h_state <= (h_counter == H_ACTIVE)?H_FRONT_STATE:H_ACTIVE_STATE ;
			end
			// Assert done flag, wait here for reset
			if (h_state == H_FRONT_STATE) begin
				// Iterate horizontal counter, zero at end of H_FRONT mode
				h_counter <= (h_counter==H_FRONT)?10'd_0:(h_counter + 10'd_1) ;
				// Set hsync
				hysnc_reg <= HIGH ;
				// State transition
				h_state <= (h_counter == H_FRONT)?H_PULSE_STATE:H_FRONT_STATE ;
			end
			if (h_state == H_PULSE_STATE) begin
				// Iterate horizontal counter, zero at end of H_FRONT mode
				h_counter <= (h_counter==H_PULSE)?10'd_0:(h_counter + 10'd_1) ;
				// Set hsync
				hysnc_reg <= LOW ;
				// State transition
				h_state <= (h_counter == H_PULSE)?H_BACK_STATE:H_PULSE_STATE ;
			end
			if (h_state == H_BACK_STATE) begin
				// Iterate horizontal counter, zero at end of H_FRONT mode
				h_counter <= (h_counter==H_BACK)?10'd_0:(h_counter + 10'd_1) ;
				// Set hsync
				hysnc_reg <= HIGH ;
				// State transition
				h_state <= (h_counter == H_BACK)?H_ACTIVE_STATE:H_BACK_STATE ;
				// Signal line complete at state transition (offset by 1 for synchronous state transition)
				line_done <= (h_counter == (H_BACK-1))?HIGH:LOW ;
			end
			//////////////////////////////////////////////////////////////////////////
			///////////////////////// VERTICAL ///////////////////////////////////////
			//////////////////////////////////////////////////////////////////////////
			if (v_state == V_ACTIVE_STATE) begin
				// increment vertical counter at end of line, zero on state transition
				v_counter <= (line_done==HIGH)?((v_counter==V_ACTIVE)?10'd_0:(v_counter + 10'd_1)):v_counter ;
				// set vsync in active mode
				vsync_reg <= HIGH ;
				// state transition - only on end of lines
				v_state <= (line_done==HIGH)?((v_counter==V_ACTIVE)?V_FRONT_STATE:V_ACTIVE_STATE):V_ACTIVE_STATE ;
			end
			if (v_state == V_FRONT_STATE) begin
				// increment vertical counter at end of line, zero on state transition
				v_counter <= (line_done==HIGH)?((v_counter==V_FRONT)?10'd_0:(v_counter + 10'd_1)):v_counter ;
				// set vsync in front porch
				vsync_reg <= HIGH ;
				// state transition
				v_state <= (line_done==HIGH)?((v_counter==V_FRONT)?V_PULSE_STATE:V_FRONT_STATE):V_FRONT_STATE ;
			end
			if (v_state == V_PULSE_STATE) begin
				// increment vertical counter at end of line, zero on state transition
				v_counter <= (line_done==HIGH)?((v_counter==V_PULSE)?10'd_0:(v_counter + 10'd_1)):v_counter ;
				// clear vsync in pulse
				vsync_reg <= LOW ;
				// state transition
				v_state <= (line_done==HIGH)?((v_counter==V_PULSE)?V_BACK_STATE:V_PULSE_STATE):V_PULSE_STATE ;
			end
			if (v_state == V_BACK_STATE) begin
				// increment vertical counter at end of line, zero on state transition
				v_counter <= (line_done==HIGH)?((v_counter==V_BACK)?10'd_0:(v_counter + 10'd_1)):v_counter ;
				// set vsync in back porch
				vsync_reg <= HIGH ;
				// state transition
				v_state <= (line_done==HIGH)?((v_counter==V_BACK)?V_ACTIVE_STATE:V_BACK_STATE):V_BACK_STATE ;
			end

			//////////////////////////////////////////////////////////////////////////
			//////////////////////////////// COLOR OUT ///////////////////////////////
			//////////////////////////////////////////////////////////////////////////
			red_reg 		<= (h_state==H_ACTIVE_STATE)?((v_state==V_ACTIVE_STATE)?{color_in[7:5],5'd_0}:8'd_0):8'd_0 ;
			green_reg 	<= (h_state==H_ACTIVE_STATE)?((v_state==V_ACTIVE_STATE)?{color_in[4:2],5'd_0}:8'd_0):8'd_0 ;
			blue_reg 	<= (h_state==H_ACTIVE_STATE)?((v_state==V_ACTIVE_STATE)?{color_in[1:0],6'd_0}:8'd_0):8'd_0 ;
			
 	 	end
	end
	// Assign output values
	assign hsync = hysnc_reg ;
	assign vsync = vsync_reg ;
	assign red = red_reg ;
	assign green = green_reg ;
	assign blue = blue_reg ;
	assign clk = clock ;
	assign sync = 1'b_0 ;
	assign blank = hysnc_reg & vsync_reg ;
	// The x/y coordinates that should be available on the NEXT cycle
	assign next_x = (h_state==H_ACTIVE_STATE)?h_counter:10'd_0 ;
	assign next_y = (v_state==V_ACTIVE_STATE)?v_counter:10'd_0 ;

endmodule




//============================================================
// M10K module for testing
//============================================================
// See example 12-16 in 
// http://people.ece.cornell.edu/land/courses/ece5760/DE1_SOC/HDL_style_qts_qii51007.pdf
//============================================================

module M10K_1000_8( 
    output reg [7:0] q,
    input [7:0] d,
    input [18:0] write_address, read_address,
    input we, clk
);
	 // force M10K ram style
	 // 307200 words of 8 bits
    reg [7:0] mem [307200:0]  /* synthesis ramstyle = "no_rw_check, M10K" */;
	 
    always @ (posedge clk) begin
        if (we) begin
            mem[write_address] <= d;
		  end
        q <= mem[read_address]; // q doesn't get d in this clock cycle
    end
endmodule


module rasterization_core (
    //vertice inputs
    input signed [15:0] v0_x,
    input signed [15:0] v0_y,
    input signed [15:0] v1_x,
    input signed [15:0] v1_y,
    input signed [15:0] v2_x,
    input signed [15:0] v2_y,

    //point input
    input signed [15:0] p_x,
    input signed [15:0] p_y,

    output in_triangle
);


wire signed [17:0] E0_1;
wire signed [17:0] E0_2;

wire signed [17:0] E1_1;
wire signed [17:0] E1_2;

wire signed [17:0] E2_1;
wire signed [17:0] E2_2;
// AI - GEN  : CLEANED UP THIS CODE, ADDED INTERMEDIATES
wire signed [15:0] e0_dx, e0_dy;
wire signed [15:0] e1_dx, e1_dy;
wire signed [15:0] e2_dx, e2_dy;
wire signed [15:0] px0, py0, px1, py1, px2, py2;

assign e0_dx = v1_x - v0_x;   assign e0_dy = p_y - v0_y;
assign e1_dx = v2_x - v1_x;   assign e1_dy = p_y - v1_y;
assign e2_dx = v0_x - v2_x;   assign e2_dy = p_y - v2_y;

assign px0 = p_x - v0_x;
assign px1 = p_x - v1_x;
assign px2 = p_x - v2_x;

assign py0 = v1_y - v0_y;
assign py1 = v2_y - v1_y;
assign py2 = v0_y - v2_y;


// //END OF AI-GEN


wire signed [31:0] E0 = ($signed(e0_dx) * $signed(e0_dy)) - ($signed(py0) * $signed(px0));
wire signed [31:0] E1 = ($signed(e1_dx) * $signed(e1_dy)) - ($signed(py1) * $signed(px1));
wire signed [31:0] E2 = ($signed(e2_dx) * $signed(e2_dy)) - ($signed(py2) * $signed(px2));

assign in_triangle = (E0 >= 0) & (E1 >= 0) & (E2 >= 0);



endmodule

module billboard_rasterizer (
	input clk,
	input start_computation,
    input [7:0] tag,
    input [7:0] image_select, //maps to what image we want to display
    input signed [15:0] v0_x,
    input signed [15:0] v0_y,
    input signed [15:0] v1_x,
    input signed [15:0] v1_y,

    output [14:0] framebuffer_addr,

    output [3:0] framebuffer_we,

    output [7:0] color_out, //only 1 color for all - just enable we to send
	output done //sends for 1 clock cycle when the triangle is written
);

//stub module. This will be filled out once we are working on the billboard section

endmodule


module text_rasterizer (
	input clk,
	input start_computation,
    input [7:0] tag,
    input [7:0] size, // what size text
	input [7:0] color_in, //what color to make text

	input signed [15:0] v0_x, //start position for text, top left corner
    input signed [15:0] v0_y,
    input signed [63:0] ascii, //16 ascii characters to draw

    output [14:0] framebuffer_addr,

    output [3:0] framebuffer_we,

    output [7:0] color_out, //only 1 color for all - just enable we to send
	output done //sends for 1 clock cycle when the triangle is written
);

//stub module. This will be filled out once we get to text generation

endmodule

module triangle_rasterizer (
    input clk,
	input start_computation,
    input [7:0] triangle_tag,
    input [7:0] color_in,
    input signed [15:0] v0_x,
    input signed [15:0] v0_y,
    input signed [15:0] v1_x,
    input signed [15:0] v1_y,
    input signed [15:0] v2_x,
    input signed [15:0] v2_y,

    output [14:0] framebuffer_addr,

    output [3:0] framebuffer_we,

    output [7:0] color, //only 1 color for all - just enable we to send
	output done //sends for 1 clock cycle when the triangle is written
);
//takes in triangles and writes them to external
// framebuffer

reg [9:0] x_counter;
reg [9:0] y_counter;

reg signed [15:0] x_min;
reg signed [15:0] x_max;

reg signed [15:0] y_min;
reg signed [15:0] y_max;

wire signed [9:0] x_min_adjusted;
wire signed [9:0] x_max_adjusted;

wire [3:0] next_framebuffer_we;

reg [3:0] framebuffer_we_r;
reg [7:0] color_r;
reg [14:0] framebuffer_addr_r;

assign framebuffer_addr = framebuffer_addr_r;
assign framebuffer_we[0] = framebuffer_we_r[0];
assign framebuffer_we[1] = framebuffer_we_r[1];
assign framebuffer_we[2] = framebuffer_we_r[2];
assign framebuffer_we[3] = framebuffer_we_r[3];
assign color = color_r;

wire [9:0] y_min_adjusted;
wire [9:0] y_max_adjusted;

//get signed integer parts of mins / maxes
wire signed [15:0] y_min_s = y_min >>> 5;
wire signed [15:0] x_min_s = x_min >>> 5;
wire signed [15:0] y_max_s = y_max >>> 5;
wire signed [15:0] x_max_s = x_max >>> 5;


//adjust bounds to fix neatly inside our 4-memory block banks

assign x_min_adjusted = x_min_s < 0   ? 0   : 
                        x_min_s > 316  ? 316  : 
                        x_min_s & ~10'h0003;  //rounding down to nearest mult of 4



assign y_min_adjusted = y_min_s < 0 ? 0 : y_min_s;


assign x_max_adjusted = x_max_s > 320 ? 320 : 
                        x_max_s < 0   ? 0   : 
                        (x_max_s + 10'd3) & ~10'h0003; //rounding up to nearest mult of 4


assign y_max_adjusted = y_max_s > 240 ? 240 : y_max_s;

reg [7:0] current_triangle_tag; //determines which triangle we are calculating

reg [1:0] state = 0;
reg done_r = 0;

assign done = done_r;
localparam [1:0] calculate   = 2'b000,
                 idle        = 2'b001;

//combinational logic

always @(*) begin
    //calculate minimums and maximums
    if((v0_x < v1_x & v0_x < v2_x)) x_min = v0_x;
    else if((v1_x < v0_x & v1_x < v2_x)) x_min = v1_x;
    else  x_min = v2_x;

    if((v0_x > v1_x & v0_x > v2_x)) x_max = v0_x;
    else if((v1_x > v0_x & v1_x > v2_x)) x_max = v1_x;
    else  x_max = v2_x;

    if((v0_y < v1_y & v0_y < v2_y)) y_min = v0_y;
    else if((v1_y < v0_y & v1_y < v2_y)) y_min = v1_y;
    else  y_min = v2_y;

    if((v0_y > v1_y & v0_y > v2_y)) y_max = v0_y;
    else if((v1_y > v0_y & v1_y > v2_y)) y_max = v1_y;
    else  y_max = v2_y;

end

integer j;
always @(posedge clk) begin
    //clock the combinational outputs for critical pathing
    framebuffer_addr_r <= y_counter * 80 + (x_counter >> 2); 

    //need to do this because it does not like packed arrays
    for (j = 0; j < 4; j = j + 1)
        framebuffer_we_r[j] <= (state == calculate) ? next_framebuffer_we[j] : 1'b0;
    
    color_r <= color_in;
    current_triangle_tag <= triangle_tag;

    if((state == idle) & (start_computation)) begin
        //new tag. so we must start the counter
        x_counter <= x_min_adjusted; // adjusted to get only whole numbers
        y_counter <= y_min_adjusted;
        //set state
        state <= calculate;
    end
    else if (state == calculate) begin
        //standard calculation stuff: if over edge, just wrap
        if(x_counter + 4 >= x_max_adjusted) begin
            //check if at end of box
            if(y_counter + 1 == y_max_adjusted) begin
                //handle 'done' condition here
                state <= idle;
				done_r <= 1;
            end
            else begin
                //reset x value and increment y
                x_counter <= x_min_adjusted;
                y_counter <= y_counter + 1;
            end
        end
        else begin
        x_counter <= x_counter + 4;
        end
    end
	if(state == idle) done_r <= 0; //make sure done is high for 1 cycle only

end

//instantiate rasterization_core:

genvar i;
generate
    for(i = 0; i < 4; i = i + 1) begin : RASTERIZE_GEN
        rasterization_core rasterize(
    .v0_x(v0_x),
    .v0_y(v0_y),
    .v1_x(v1_x),
    .v1_y(v1_y),
    .v2_x(v2_x),
    .v2_y(v2_y),

    //point input
    .p_x({x_counter + i[3:0], 5'b0}), //have to take top and then shift up
    .p_y({y_counter,          5'b0}), //have to shift up to match scale

    .in_triangle(next_framebuffer_we[i])
        );

    end
endgenerate

endmodule

module signed_mult (
    output  signed  [17:0]  out,
    input   signed  [17:0]  a,
    input   signed  [17:0]  b
    );
    // intermediate full bit length
    wire    signed  [35:0]  mult_out;
    assign mult_out = a * b;
    // select bits for 7.20 fixed point
    assign out = {mult_out[35], mult_out[31:15]};
endmodule

//taken from website
//will choose the 20bit x 512 configuration
//because that is the closest to 18 bits
module M10K_512_20(
    output reg [19:0] q,
    input [19:0] d,
    input [8:0] write_address, read_address,
    input we, clk
);
     // force M10K ram style
    reg [19:0] mem [511:0]  /* synthesis ramstyle = "M10K" */;
     
    always @ (posedge clk) begin
        if (we) begin
            mem[write_address] <= d;
        end
        q <= mem[read_address]; // q doesn't get d in this clock cycle
    end
endmodule


module framebuffers(
    input clk,
	input VGA_VS,
    input [14:0] framebuffer_addr,
    input [3:0] we,
    input [7:0] color,
    input [9:0] next_x,
    input [9:0] next_y,
    output [7:0] color_out
);
//instantiate 2 separate framebuffer modules,
// each containing 4 80 * 240 8-bit pixel color holders
//It will alternate between filling one up and displaying the other every frame.

// 320 * 240, so we want to divide next x and next y by 2
reg buffer_sel = 0; //which buffer is being output to the VGA

wire [7:0] fb_0_col_out [3:0];
wire [7:0] fb_1_col_out [3:0];

wire [7:0] mux_0_col_out;
wire [7:0] mux_1_col_out;

wire [14:0] read_addr;
wire [1:0] vga_sel;

assign read_addr = ((next_y >> 1) * 80) + (next_x >> 3);
assign vga_sel = (next_x >> 1) % 4;

//framebuffer 0
genvar i;
generate
    for(i = 0; i < 4; i = i + 1) begin : FRAMEBUFFER_GEN_0
        fb_memory mem0(
				  .q(fb_0_col_out[i]),
				  .d(color),
                  .write_address(framebuffer_addr),
                  .read_address(read_addr),
                  .write_enable(we[i] & buffer_sel),
                  .clk(clk)
					  );

    end
endgenerate

//framebuffer 1
genvar j;
generate
    for(j = 0; j < 4; j = j + 1) begin : FRAMEBUFFER_GEN_1
        fb_memory mem1(
				  .q(fb_1_col_out[j]),
				  .d(color),
                  .write_address(framebuffer_addr),
                  .read_address(read_addr),
                  .write_enable(we[j] & ~buffer_sel),
                  .clk(clk)
					  );

    end
endgenerate

//output muxes AI WRITTEN:
assign mux_0_col_out = (vga_sel == 2'd0) ? fb_0_col_out[0]  :
                        (vga_sel == 2'd1) ? fb_0_col_out[1] :
                        (vga_sel == 2'd2) ? fb_0_col_out[2] :
                                            fb_0_col_out[3] ;

assign mux_1_col_out = (vga_sel == 2'd0) ? fb_1_col_out[0]  :
                        (vga_sel == 2'd1) ? fb_1_col_out[1] :
                        (vga_sel == 2'd2) ? fb_1_col_out[2] :
                                            fb_1_col_out[3] ;
// END OF AI SECTION

assign color_out = buffer_sel ? mux_1_col_out : mux_0_col_out;

//handling flipping selected buffer



reg vsync_r, vsync_rr;

always @(posedge clk) begin

//AI-generated CDC sync method. Checks if vsync changes
    vsync_r  <= VGA_VS;
    vsync_rr <= vsync_r;
    if (vsync_rr & ~vsync_r)  // falling edge of vsync
        buffer_sel <= ~buffer_sel;

end

//STATE MACHINE 

//idle -> clearscrn -> triangles -> bulletin -> text -> idle

localparam [2:0] idle        = 2'b000,
                 clearscrn   = 2'b010,
				 triangles   = 2'b011,
				 bulletin    = 2'b100,
				 text        = 2'b101;


reg [2:0] state;

always @(posedge clk) begin

	if(state == idle) begin
	end

	if(state == clearscrn) begin
	end

	if(state == triangles) begin
	end

	if(state == bulletin) begin
		state <= text;
	end

	if(state == text) begin
		state <= idle;
	end

end

endmodule

module fb_memory(
						output [7:0] q,
						input [7:0] d,
						input [14:0] write_address, read_address,
						input write_enable, clk
					  );

	reg [14:0] read_address_reg;
    //19200 slots, for 80 * 240 memory slots, so 19200
	reg [7:0] mem [0:19199];  
    reg [7:0] q_reg;

    assign q = q_reg; 

	always @(posedge clk) begin 
		if(write_enable)
			mem[write_address] <= d;
	end

	always@(posedge clk) begin
		q_reg <= mem[read_address]; 
		read_address_reg <= read_address;
	end
endmodule


module ps2 (
    input        clk           ,
    input        rst_n         ,
    input        ps2_clk       ,
    input        ps2_data      ,    //data sent from the keyboard
    output [6:0] keys
);


    /* constants */
    localparam DEB_PARAMETER = 3;                   //2^3 of the same values are enough for a stable signal


    localparam PARITY_REG_INITIAL_VALUE = 1'b1;         //the initial value for 'parity_reg' variable (odd parity)
    localparam ERROR_REG_INITIAL_VALUE  = 1'b0;         //the initial value for 'error_reg' variable
    localparam ERROR_OCCURED            = 1'b1;         //the value of 'error_reg' if there is an error in a package

	assign keys = keys_out;
	reg [6:0] keys_out;
    /* main variables */
    reg [10:0] package_reg, package_next;               //stores one whole package (STOP bit, PARITY bit, SCAN_CODE_BYTE[7:0] bits, START bit, respectively)
    reg [15:0] data_reg, data_next;                 //stores the lowest two bytes of the scan code
    reg        parity_reg, parity_next;             //stores parity check result
    reg        error_reg, error_next;               //stores package error check result


    reg [3:0] cnt_reg, cnt_next;                    //package bit counter (counts from 0 to 10)


    /* additional variables */
    reg ps2_clk_deb_previous_reg, ps2_clk_deb_previous_next;    //used for the ps2_clk_deb falling edge detection
   
    reg f0_flag_reg, f0_flag_next;                  //indicates that the F0 byte has arrived
    reg e0_flag_reg, e0_flag_next;                  //indicates that the E0 byte has arrived


    /* final state machine */
    localparam STATE_IDLE    = 1'b0;                //package is not being received
    localparam STATE_RECEIVE = 1'b1;                //package is being received


    reg state_reg, state_next;                  //stores the current state




    /* debouncer */
    wire ps2_clk_deb;


    deb #(DEB_PARAMETER) deb_inst (
        .rst_n(rst_n      ),
        .clk  (clk        ),
        .in   (ps2_clk    ),
        .out  (ps2_clk_deb)
    );


    reg break_pending;
    /* sequential logic */
    always @(posedge clk, negedge rst_n) begin


        if (!rst_n) begin
            keys_out <= 1'b0;
            break_pending <= 1'b0;
            package_reg <= 11'b0;
            data_reg    <= 15'b0;
            parity_reg  <= PARITY_REG_INITIAL_VALUE;
            error_reg   <= ERROR_REG_INITIAL_VALUE;


            cnt_reg   <= 4'b0;
            state_reg <= STATE_IDLE;


            ps2_clk_deb_previous_reg <= 1'b0; //the initial value of 'ps2_clk_deb' is 1'b0
            f0_flag_reg              <= 1'b0;
            e0_flag_reg              <= 1'b0;
        end else begin
            package_reg <= package_next;
            data_reg    <= data_next;
            parity_reg  <= parity_next;
            error_reg   <= error_next;


            cnt_reg   <= cnt_next;
            state_reg <= state_next;


            ps2_clk_deb_previous_reg <= ps2_clk_deb_previous_next;
            f0_flag_reg              <= f0_flag_next;
            e0_flag_reg              <= e0_flag_next;
                    // Detect new byte arrival (when package is done)
            if (cnt_reg == 4'd9 && cnt_next == 4'd10 && error_next != ERROR_OCCURED) begin
               
                if (package_next[8:1] == 8'hF0) begin
                    break_pending <= 1'b1; // next byte is release
                end else begin


                     //q, w, e, a, s, d, spacebar
                    if (package_next[8:1] == 8'h15) begin
                        if (break_pending)
                            keys_out[0] <= 1'b0; // Q released
                        else
                            keys_out[0] <= 1'b1; // Q pressed
                    end


                    if (package_next[8:1] == 8'h1D) begin
                        if (break_pending)
                            keys_out[1] <= 1'b0; // W released
                        else
                            keys_out[1] <= 1'b1; // W pressed
                    end


                    if (package_next[8:1] == 8'h24) begin
                        if (break_pending)
                            keys_out[2] <= 1'b0; // E released
                        else
                            keys_out[2] <= 1'b1; // E pressed
                    end


                    if (package_next[8:1] == 8'h1C) begin
                        if (break_pending)
                            keys_out[3] <= 1'b0; // A released
                        else
                            keys_out[3] <= 1'b1; // A pressed
                    end


                    if (package_next[8:1] == 8'h1B) begin
                        if (break_pending)
                            keys_out[4] <= 1'b0; // S released
                        else
                            keys_out[4] <= 1'b1; // S pressed
                    end


                    if (package_next[8:1] == 8'h23) begin
                        if (break_pending)
                            keys_out[5] <= 1'b0; // D released
                        else
                            keys_out[5] <= 1'b1; // D pressed
                    end


                    if (package_next[8:1] == 8'h29) begin
                        if (break_pending)
                            keys_out[6] <= 1'b0; // Space released
                        else
                            keys_out[6] <= 1'b1; // Space pressed
                    end
                    break_pending <= 1'b0;
                end
            end
        end
    end


    /* combinational logic */
    always @(*) begin
        /* latch prevention*/
        package_next = package_reg;
        data_next    = data_reg;
        parity_next  = parity_reg;
        error_next   = error_reg;


        cnt_next   = cnt_reg;
        state_next = state_reg;


        f0_flag_next = f0_flag_reg;
        e0_flag_next = e0_flag_reg;


        /* implementation logic */
        case (state_reg)
            STATE_IDLE : begin
                if (~ps2_clk_deb && ps2_clk_deb_previous_reg) begin                 //falling edge detection
                    package_next = { ps2_data, package_reg[10:1] };                 //right shift ps2_data (START bit) into the 'package_next' variable


                    /* preparation to receive a new package */
                    parity_next = PARITY_REG_INITIAL_VALUE;
                    error_next  = ERROR_REG_INITIAL_VALUE;


                    cnt_next   = 4'd0;                              //there are 10 bits left to read
                    state_next = STATE_RECEIVE;                         //transition to the new state
                end
            end


            STATE_RECEIVE : begin
                if (~ps2_clk_deb && ps2_clk_deb_previous_reg) begin                 //falling edge detection
                    package_next = { ps2_data, package_reg[10:1] };                 //right shift ps2_data


                    /* evaluate the final value of 'parity_reg' and 'error_reg' */
                    if (cnt_reg <= 4'd7) parity_next = parity_reg ^ ps2_data;           //ps2_data == SCAN_CODE_BYTE[0:7] for cnt_reg == [0:7]
                    else if (cnt_reg == 4'd8) begin                         //ps2_data == PARITY bit for cnt_reg == 4'd8
                        if (parity_reg != ps2_data) error_next = ERROR_OCCURED;     //there is an error, the PARITY bit does not match
                    end else begin                                  //ps2_data == STOP bit for cnt_reg == 4'd9
                        if (package_next[0] != 1'b0 || package_next[10] != 1'b1)        //START bit != 0 or STOP bit != 1
                            error_next = ERROR_OCCURED;
                    end
                    cnt_next = cnt_reg + 4'b1;                          //updating the counter
                end


                /* after the new package has been received */
                if (cnt_next == 4'd10 && error_next != ERROR_OCCURED) begin             //MUST use cnt_next and error_next (not cnt_reg and error_reg)
                    case (package_next[8:1])
                        8'hF0 : f0_flag_next = 1'b1;                        //do not insert the F0 byte immediately, just mark that it has arrived
                        8'hE0 : e0_flag_next = 1'b1;                        //do not insert the E0 byte immediately, just mark that it has arrived


                        default : begin
                            data_next = { data_reg[7:0], package_next[8:1] };       //by default just insert the next byte of the scan code


                            /* improving the 7SEG display fluidity */
                            if (data_reg[15:8] == 8'hF0 || data_reg[15:8] == 8'hE0)
                                data_next = { 8'b0, package_next[8:1] };
                            else if (data_reg[7:0] == package_next[8:1] && data_reg[7:0] != 8'b0)
                                data_next = { 8'b0, package_next[8:1] };


                            /* insert the marked F0/E0 byte and the one that just arrived */
                            if (f0_flag_reg == 1'b1) begin
                                data_next    = { 8'hF0, package_next[8:1] };
                                f0_flag_next = 1'b0;                    //clear the f0_flag
                                e0_flag_next = 1'b0;                    //necessary due to the situation when we receive E0 F0 respectively (example: [make: E0 14 | break: E0 F0 14])
                            end else if (e0_flag_reg == 1'b1) begin
                                data_next    = { 8'hE0, package_next[8:1] };
                                e0_flag_next = 1'b0;                    //clear the e0_flag
                                f0_flag_next = 1'b0;
                            end
                        end
                    endcase
                end


                if (cnt_next == 4'd10) state_next = STATE_IDLE;                     //return to the idle state
            end
        endcase


        ps2_clk_deb_previous_next = ps2_clk_deb;
    end


endmodule

module deb #(
    parameter WIDTH = 3
) (
    input  clk,
    input  rst_n,
    input  in,
    output out
);

    /* output signal */
    reg out_next;
    reg out_reg; 
    assign out = out_reg;

    /* variables */
    reg [      1:0] ff_next, ff_reg;                                //previous (ff[1]) and current (ff[0]) values of the input
    reg [WIDTH-1:0] cnt_next, cnt_reg;                              //counts up to the 2**WIDTH - 1 at which point the input is stable

    assign in_changed = ff_reg[0] ^ ff_reg[1];                      //the input has changed
    assign in_stable  = (cnt_reg == {WIDTH{1'b1}}) ? 1'b1 : 1'b0;   //the input is stable

    /* sequential logic */
    always @(posedge clk, negedge rst_n)
        if(!rst_n) begin
            out_reg <= 1'b0;
            ff_reg  <= 2'b00;
            cnt_reg <= {WIDTH{1'b0}};
        end
        else begin
            out_reg <= out_next;
            ff_reg  <= ff_next;
            cnt_reg <= cnt_next;
        end

    /* combinational logic */
    always @(*) begin
        ff_next[0] = in;
        ff_next[1] = ff_reg[0];

        cnt_next = in_changed ? {WIDTH{1'b0}} : (cnt_reg + 1'b1);
        out_next = in_stable ? ff_reg[1] : out_reg;
    end

endmodule

module Instruction_FIFO 
(
    input clk,


    input [7:0] opcode,
    input [31:0] v0, //used by triangle and billboard
    input [31:0] v1, //used by triangle and billboard
    input [31:0] v2, //used by billboard only
    input [31:0] extra, //tag, and color / id


    input task_complete, //when a rasterizer is done with their reasterization,
    //this is set high to tell this module it can move on


    input [7:0] frame_sync, //want to reset FIFO each vsync pulse


    output start_computation,
    output [31:0] v0_out,
    output [31:0] v1_out,
    output [31:0] v2_out,
    output [31:0] extra_out,


    output [2:0] raster_type_select // what rasterizer type we want to use
);
//tag will be global now, and will be split along all rasterization types
wire [7:0] tag;
reg [7:0] prev_tag;
assign tag = extra[31:24];


//write and read pointer
reg [7:0] write_pointer;
reg [7:0] read_pointer;


wire write_enable;
assign write_enable = (tag != prev_tag);


//opcode stuff
wire [7:0] opcode_out;


assign raster_type_select = opcode_out[2:0];


//opcode FIFO storage


M10K_256_32 opcode_mem(
    .q(opcode_out),
    .d(opcode),
    .write_address(write_pointer),
    .read_address(read_pointer),
    .we(write_enable),
    .clk(clk)
);


M10K_256_32 v0_mem(
    .q(v0_out),
    .d(v0),
    .write_address(write_pointer),
    .read_address(read_pointer),
    .we(write_enable),
    .clk(clk)
);


M10K_256_32 v1_mem(
    .q(v1_out),
    .d(v1),
    .write_address(write_pointer),
    .read_address(read_pointer),
    .we(write_enable),
    .clk(clk)
);


M10K_256_32 v2_mem(
    .q(v2_out),
    .d(v2),
    .write_address(write_pointer),
    .read_address(read_pointer),
    .we(write_enable),
    .clk(clk)
);


M10K_256_32 extra_mem(
    .q(extra_out),
    .d(extra),
    .write_address(write_pointer),
    .read_address(read_pointer),
    .we(write_enable),
    .clk(clk)
);


//fifo circular buffer stuff


reg processing_signal;


reg [7:0] prev_frame_sync = 0;


wire non_empty;
assign non_empty = write_pointer != read_pointer;


reg start_computation_0;
reg start_computation_1;


assign start_computation = start_computation_1;


always @(posedge clk) begin


start_computation_1 <= start_computation_0;
//reset
if(frame_sync != prev_frame_sync) begin
    write_pointer <= 0;
    read_pointer <= 0;
    processing_signal <= 0;
    prev_tag <= tag;
    start_computation_0 <= 0;
    start_computation_1 <= 0;
    prev_frame_sync <= frame_sync;
end


else begin


//handling write pointer and write enable.
if(tag != prev_tag) begin
    prev_tag <= tag;
    write_pointer <= write_pointer + 1;
end


if(task_complete) begin
    //this means we can move the read pointer.
    if(non_empty) read_pointer <= read_pointer + 1;
    processing_signal <= 0;
    start_computation_0 <= 0;
end


else if(processing_signal == 0 & non_empty) begin
    processing_signal <= 1;
    start_computation_0 <= 1;
end


else start_computation_0 <= 0;


end
end


endmodule

module audio_mixing_system (
    input clk,
    input reset,

    input audio_output_driver_next_sample, // from audio driver
    output [15:0] output_sample,

    //from hps audio system
    input [24:0] audio_addr_start,
    input [24:0] audio_addr_end,
    input [8:0] audio_vol,

    //link to audio interface
    output  [24:0] sdram_rd_addr,
    output         sdram_rd_enable,
    input [15:0] sdram_rd_data,
    input        sdram_rd_ready,
    input        sdram_busy
);

//INCOMING AUDIO DATA FORMAT
// audio_addr_start => [24:0] = starting audio address
// audio_addr_end => [24:0] = starting audio address
// audio_vol => [8] = valid, [7:0] = volume

reg [24:0] stored_audio_addr_start;
reg [24:0] stored_audio_addr_end;
reg [8:0] stored_audio_vol;


wire hps_audio_command_valid;
assign hps_audio_command_valid = audio_vol[8];



parameter SDRAM_INCREMENT_SHIFT = 0; //how many times to shift for audio position -> actually not needed
//contains the 8 buffers for audio input from SDRAM
//also handles communication with SDRAM to get bursts of data
//and handles output of data to the audio driver

reg [7:0] fifos_in_use; //says if a fifo is currently being held.
reg [2:0] fifo_selected; // what fifo we are bursting info into
reg [2:0] fifo_free; // what fifo is available to put new data in
reg [7:0] fifo_ready_for_new_data;
reg currently_busy; //if any fifo is using the burst functionality currently

reg [1:0] current_hps_command_stage; // keeps track if we have dispatched the current audio command to a fifo

reg any_request;
reg any_empty;


//start and end of audio file addresses in SDRAM memory
reg [24:0] audio_file_start_addr [7:0];
reg [24:0] audio_file_current_addr [7:0]; //where we are currently
reg [24:0] next_audio_file_current_addr [7:0]; //where we are currently
reg [24:0] audio_file_end_addr [7:0];

reg [7:0] audio_vol_arr [7:0];

reg [9:0] burst_counter; 

reg [7:0] fifo_write_enable; //to tell the selected fifo to write this line
reg fifo_read_enable;

wire [15:0] sample_sdram_to_fifo;
wire [15:0] sample_fifo_to_out [7:0];

assign sample_sdram_to_fifo = sdram_rd_data;
assign sdram_rd_addr = audio_file_current_addr[fifo_selected];

reg next_sdram_rd_enable;
reg sdram_rd_enable_r;
assign sdram_rd_enable = sdram_rd_enable_r;


//create fifos
genvar j;
generate
    for(j = 0; j < 8; j = j + 1) begin : AUDIO_FIFO_GEN
        audio_track_fifo audio_fifo(
		.reset(reset),
        .clk(clk),
        .read_enable(fifo_read_enable),
        .sample_in(sample_sdram_to_fifo), //[15:0]
        .valid_sample_in(fifo_write_enable[j]), 
        .ready_for_new_data(fifo_ready_for_new_data[j]),
        .sample_out(sample_fifo_to_out[j]), //[15:0]
        .samples_left() //[8:0] -> not needed currently?
					  );

    end
endgenerate

//handle output generation

//partial samples
wire signed [15:0] partial_sample_0;
wire signed [15:0] partial_sample_1;
wire signed [15:0] partial_sample_2;
wire signed [15:0] partial_sample_3;
wire signed [15:0] partial_sample_4;
wire signed [15:0] partial_sample_5;
wire signed [15:0] partial_sample_6;
wire signed [15:0] partial_sample_7;

assign partial_sample_0 = (fifos_in_use[0]) ? sample_fifo_to_out[0] : 0;
assign partial_sample_1 = (fifos_in_use[1]) ? sample_fifo_to_out[1] : 0;
assign partial_sample_2 = (fifos_in_use[2]) ? sample_fifo_to_out[2] : 0;
assign partial_sample_3 = (fifos_in_use[3]) ? sample_fifo_to_out[3] : 0;
assign partial_sample_4 = (fifos_in_use[4]) ? sample_fifo_to_out[4] : 0;
assign partial_sample_5 = (fifos_in_use[5]) ? sample_fifo_to_out[5] : 0;
assign partial_sample_6 = (fifos_in_use[6]) ? sample_fifo_to_out[6] : 0;
assign partial_sample_7 = (fifos_in_use[7]) ? sample_fifo_to_out[7] : 0;


assign output_sample = ( (partial_sample_0 >> audio_vol_arr[0]) + (partial_sample_1 >> audio_vol_arr[1]) + 
                        (partial_sample_2 >> audio_vol_arr[2]) + (partial_sample_3 >> audio_vol_arr[3]) + 
                        (partial_sample_4 >> audio_vol_arr[4]) + (partial_sample_5 >> audio_vol_arr[5]) + 
                        (partial_sample_6 >> audio_vol_arr[6]) + (partial_sample_7 >> audio_vol_arr[7]) );


//handling iteration logic
always@(posedge clk) begin

    //store contents of input for use later. This is for the edge case in which
    //we get sent a 

    if(hps_audio_command_valid  & current_hps_command_stage == 0) begin

        stored_audio_addr_start <= audio_addr_start;
        stored_audio_addr_end <= audio_addr_end;
        stored_audio_vol <= audio_vol;

        current_hps_command_stage <= 1; //we just stoed the current hps command stage

    end
    //increment audio position if necessary

    audio_file_current_addr[fifo_selected] <= next_audio_file_current_addr[fifo_selected];
    sdram_rd_enable_r <= next_sdram_rd_enable;

    //set up a fifo if new audio comes in and we have the bandwidth
    //we have the dispatching signal to make sure we only do the setup process
    // once per audio signal
    if(any_empty & current_hps_command_stage == 1) begin
        next_audio_file_current_addr[fifo_free] <= stored_audio_addr_start;
        audio_file_start_addr[fifo_free]        <= stored_audio_addr_start;
        audio_file_end_addr[fifo_free]          <= stored_audio_addr_end;
        audio_vol_arr[fifo_free]                <= stored_audio_vol[7:0];

        fifos_in_use[fifo_free] <= 1;

        current_hps_command_stage <= 2; //we just dispatcehd this command but the input is still old
    end
    else if(!hps_audio_command_valid) begin
        current_hps_command_stage <= 0; //we dispatched and input is no longer valid, so we are ready for new valid data.
    end

    //from claude: priority encoder setup,
    // this 
    casez (~fifos_in_use)
        8'b???????1: begin fifo_free <= 3'd0; any_empty <= 1; end
        8'b??????10: begin fifo_free <= 3'd1; any_empty <= 1; end
        8'b?????100: begin fifo_free <= 3'd2; any_empty <= 1; end
        8'b????1000: begin fifo_free <= 3'd3; any_empty <= 1; end
        8'b???10000: begin fifo_free <= 3'd4; any_empty <= 1; end
        8'b??100000: begin fifo_free <= 3'd5; any_empty <= 1; end
        8'b?100000: begin fifo_free <= 3'd6; any_empty <= 1; end
        8'b10000000: begin fifo_free <= 3'd7; any_empty <= 1; end
        default:     begin fifo_free <= 3'd0; any_empty <= 0; end
    endcase


    //aquire first ready fifo


    if(!currently_busy) begin
    //from claude: priority encoder setup,
    // this is to make grabbing the next available fifo to service easy
    casez (fifo_ready_for_new_data)
        8'b???????1: begin fifo_selected <= 3'd0; any_request <= 1; end
        8'b??????10: begin fifo_selected <= 3'd1; any_request <= 1; end
        8'b?????100: begin fifo_selected <= 3'd2; any_request <= 1; end
        8'b????1000: begin fifo_selected <= 3'd3; any_request <= 1; end
        8'b???10000: begin fifo_selected <= 3'd4; any_request <= 1; end
        8'b??100000: begin fifo_selected <= 3'd5; any_request <= 1; end
        8'b?100000: begin fifo_selected <= 3'd6; any_request <= 1; end
        8'b10000000: begin fifo_selected <= 3'd7; any_request <= 1; end
        default:     begin fifo_selected <= 3'd0; any_request <= 0; end
    endcase

        if(any_request) begin
            //handle dispatch
            currently_busy <= 1;
            burst_counter <= 0;
        end
    end

    //busy case: continue to service current fifo until cap is reached
    if(currently_busy) begin

        //see if we are done
        if(next_audio_file_current_addr[fifo_selected] >= audio_file_end_addr[fifo_selected]) begin //done with this entire file
             currently_busy <= 0; 
             fifos_in_use[fifo_selected] <= 0;
        end
        else if(burst_counter >= 800) begin //we are done with just this burst
            currently_busy <= 0; 
        end

        else if(sdram_rd_ready & !sdram_busy) begin //send info to correct fifo, update curr addr, and counter
            fifo_write_enable[fifo_selected] <= 1;
            next_audio_file_current_addr[fifo_selected] <= audio_file_current_addr[fifo_selected] + (1 << SDRAM_INCREMENT_SHIFT);
            burst_counter <= burst_counter + 1;
        end

        if((sdram_rd_ready & !sdram_busy)) begin
            //only want to tell sdram to read the next slot if we are ready for the next audio sample
            next_sdram_rd_enable <= 1;
        end

        else begin
            next_sdram_rd_enable <= 0; //only request from sd ram if we just wrote
            fifo_write_enable[fifo_selected] <= 0;
        end


    end

    //audio output stuff
    //on signal, send a read enable pulse to get next value

    if(audio_output_driver_next_sample) begin
        fifo_read_enable <= 1;
    end
    else begin
        fifo_read_enable <= 0;
    end


end



endmodule


//this stores a bunch of audio samples, which come from
//.WAV files over SDRAM
module audio_track_fifo(
	input reset,
	input clk,

    input read_enable,
    input [15:0] sample_in, 
    input valid_sample_in, //if the sample input is valid and should be written
	// to the fifo
	output ready_for_new_data, //if this FIFO needs to be filled

    //output valid_sample_out, //if the output coming out from here is ok to be read
    output [15:0] sample_out,
    output [10:0] samples_left //how many samples left before this queue is empty
);
parameter REFILL_LEVEL = 400;

reg [9:0] write_address;
reg [9:0] read_address;
reg [10:0] count; // a count that tells us how far ahead the read is from write in the fifo
wire fifo_full;
wire fifo_empty;

assign fifo_full = (count == 1024);
assign fifo_empty = (count == 0);

assign samples_left = count;
assign ready_for_new_data = samples_left < REFILL_LEVEL; //notify outputs if we need to refill


reg write_enable;


wire [15:0] mem_0_input;
wire [15:0] mem_1_input;

assign mem_0_input = sample_in;
assign mem_1_input = sample_in;

wire [15:0] mem_0_output;
wire [15:0] mem_1_output;



M10K_512_16 mem_0(
    .q(mem_0_output),
    .d(mem_0_input),
    .write_address(write_address[8:0]), 
	.read_address(read_address[8:0]),
    .we(write_enable & !write_address[9]), 
	.clk(clk)
);

M10K_512_16 mem_1(
    .q(mem_1_output),
    .d(mem_1_input),
    .write_address(write_address[8:0]), 
	.read_address(read_address[8:0]),
    .we(write_enable & write_address[9]), 
	.clk(clk)
);

assign sample_out = (read_address[9]) ? mem_1_output : mem_0_output;

//fifo logic

always@(posedge clk) begin
    //handle reset?
    if(reset) begin
        write_address <= 0;
        read_address <= 0;
        write_enable <= 0;
        count <= 0;
    end

    else begin 

    write_enable <= valid_sample_in && !fifo_full;

    //increment fifo logic for read and write addresses

    //writing
    if(!fifo_full && valid_sample_in) begin
        write_address <= write_address + 1;
    end

    //reading
    if(!fifo_empty && read_enable) begin
        read_address <= read_address + 1;
    end

    //AI - generated case statement: to make count work correctly
     case ({valid_sample_in && !fifo_full, read_enable && !fifo_empty})
            2'b10: count <= count + 1; // write only
            2'b01: count <= count - 1; // read only
            2'b11: count <= count;     // both → no net change
            default: ; // nothing
        endcase
    end

end


endmodule


//32 bit m10k from course website
module M10K_256_32(
    output reg [31:0] q,
    input [31:0] d,
    input [7:0] write_address, read_address,
    input we, clk
);
     // force M10K ram style
    reg [31:0] mem [255:0]  /* synthesis ramstyle = "M10K" */;
     
    always @ (posedge clk) begin
        if (we) begin
            mem[write_address] <= d;
        end
        q <= mem[read_address]; // q doesn't get d in this clock cycle
    end
endmodule

//16 bit m10k from course website
module M10K_512_16(
    output reg [15:0] q,
    input [15:0] d,
    input [8:0] write_address, read_address,
    input we, clk
);
     // force M10K ram style
    reg [15:0] mem [511:0]  /* synthesis ramstyle = "M10K" */;
     
    always @ (posedge clk) begin
        if (we) begin
            mem[write_address] <= d;
        end
        q <= mem[read_address]; // q doesn't get d in this clock cycle
    end
endmodule


//Entirely CLAUDE MADE Sdram Reader module to connect to DMA

module sdram_reader (
    input clk,
    input rst_n,

    // Simple host interface (what your audio logic talks to)
    input  [24:0] rd_addr,
    input         rd_enable,
    output [15:0] rd_data,
    output        rd_ready,
    output        busy,

    // Avalon-MM s1 interface (connects to your Qsys exports)
    output reg [24:0] sdram_address,
    output reg        sdram_chipselect,
    output reg        sdram_read_n,
    output reg        sdram_write_n,
    output reg [1:0]  sdram_byteenable_n,
    output reg [15:0] sdram_writedata,
    input      [15:0] sdram_readdata,
    input             sdram_readdatavalid,
    input             sdram_waitrequest
);

// states
localparam IDLE     = 2'd0;
localparam READING  = 2'd1;
localparam WAIT     = 2'd2;

reg [1:0] state;
reg [15:0] rd_data_r;
reg        rd_ready_r;

assign rd_data  = rd_data_r;
assign rd_ready = rd_ready_r;
assign busy     = (state != IDLE);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state             <= IDLE;
        sdram_chipselect  <= 0;
        sdram_read_n      <= 1;
        sdram_write_n     <= 1;
        sdram_byteenable_n<= 2'b11;
        sdram_writedata   <= 0;
        sdram_address     <= 0;
        rd_data_r         <= 0;
        rd_ready_r        <= 0;
    end
    else begin
        rd_ready_r <= 0; // default — pulse for one cycle only

        case (state)

            IDLE: begin
                sdram_chipselect   <= 0;
                sdram_read_n       <= 1;
                sdram_write_n      <= 1;
                sdram_byteenable_n <= 2'b11;

                if (rd_enable) begin
                    sdram_address      <= rd_addr;
                    sdram_chipselect   <= 1;
                    sdram_read_n       <= 0;       // assert read (active low)
                    sdram_write_n      <= 1;
                    sdram_byteenable_n <= 2'b00;   // both bytes enabled
                    state <= READING;
                end
            end

            READING: begin
                // hold signals while waitrequest is high
                if (!sdram_waitrequest) begin
                    // controller accepted the request
                    sdram_chipselect   <= 0;
                    sdram_read_n       <= 1;
                    sdram_byteenable_n <= 2'b11;
                    state <= WAIT;
                end
            end

            WAIT: begin
                // wait for readdatavalid — may be several cycles later
                if (sdram_readdatavalid) begin
                    rd_data_r  <= sdram_readdata;
                    rd_ready_r <= 1;
                    state      <= IDLE;
                end
            end

        endcase
    end
end

endmodule