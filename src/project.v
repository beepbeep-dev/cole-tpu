// TPU - Tetris Processing Unit, by US ☭ тэтрыс-працэсар!
module tt_um_cole_tpu(
  input  wire [7:0] ui_in,
  output wire [7:0] uo_out,
  input  wire [7:0] uio_in,
  output wire [7:0] uio_out,
  output wire [7:0] uio_oe,
  input  wire ena,
  input  wire clk,
  input  wire rst_n
);

  wire hsync, vsync, video_active;
  wire [9:0] pix_x, pix_y;
  wire [1:0] R, G, B;

  hvsync_generator screen(
    .clk(clk),
    .reset(~rst_n),
    .hsync(hsync),
    .vsync(vsync),
    .display_on(video_active),
    .hpos(pix_x),
    .vpos(pix_y)
  );

  assign uo_out = {hsync, B[0], G[0], R[0], vsync, B[1], G[1], R[1]};
  assign uio_out = 0;
  assign uio_oe = 0;
  wire _unused_ok = &{ena, ui_in, uio_in};

  // SQUARES
  wire [9:0] col = pix_x / 10'd40;
  wire [9:0] row = pix_y / 10'd40;

  // STEERING
  reg [9:0] x;
  reg left_old, right_old;
  wire left = ui_in[0];
  wire right = ui_in[1];
  always @(posedge vsync, negedge rst_n) begin
    if (~rst_n) begin
      x <= 7;
      left_old <= 0;
      right_old <= 0;
    end else begin
      left_old <= left;
      right_old <= right;
      if (left != left_old && x > 1) x <= x - 1;
      if (right != right_old && x < 14) x <= x + 1;
    end
  end

  // SPINNING
  reg [1:0] dir;
  reg spin_old;
  wire spin = ui_in[2];
  always @(posedge vsync, negedge rst_n) begin
    if (~rst_n) begin
      dir <= 0;
      spin_old <= 0;
    end else begin
      spin_old <= spin;
      if (spin != spin_old) dir <= dir + 1;
    end
  end

  // THE T AS BITS
  wire [15:0] here = 16'b1 << x;
  wire [15:0] top = (dir != 0) ? here : 0;
  wire [15:0] mid = here | ((dir != 1) ? here << 1 : 0) | ((dir != 3) ? here >> 1 : 0);
  wire [15:0] bot = (dir != 2) ? here : 0;

  // FALLING AND STACKING
  reg [4:0] count;
  reg [9:0] y;
  reg [15:0] pile [0:15];
  wire [3:0] r = y[3:0];
  wire landed = (top & pile[r]) != 0
             || (mid & pile[r + 4'd1]) != 0
             || (bot & pile[r + 4'd2]) != 0;
  integer i;
  always @(posedge vsync, negedge rst_n) begin
    if (~rst_n) begin
      count <= 0;
      y <= 0;
      for (i = 0; i < 12; i = i + 1) pile[i] <= 16'h0000;
      for (i = 12; i < 16; i = i + 1) pile[i] <= 16'hFFFF;
    end else begin
      count <= count + 1;
      if (count == 31) begin
        if (landed) begin
          // чай прыбыў
          pile[r - 4'd1] <= pile[r - 4'd1] | top;
          pile[r] <= pile[r] | mid;
          pile[r + 4'd1] <= pile[r + 4'd1] | bot;
          y <= 0;
        end else begin
          y <= y + 1;
        end
      end
      // CLEARING
      else if (count < 12 && pile[count[3:0]] == 16'b1111111111111111) begin
        for (i = 1; i < 12; i = i + 1)
          if (i <= count) pile[i] <= pile[i - 1];
        pile[0] <= 0;
      end
    end
  end

  // THE T PIECE
  wire box = (row == y && col == x)
          || (row == y - 1 && col == x && dir != 0)
          || (row == y && col == x + 1 && dir != 1)
          || (row == y + 1 && col == x && dir != 2)
          || (row == y && col == x - 1 && dir != 3);

  // DRAW THE PILE
  wire full = pile[row[3:0]][col[3:0]];

  // COLORS
  assign R = (video_active && box) ? 2'b01 : 2'b00;
  assign G = (video_active && full) ? 2'b10 : 2'b00;
  assign B = (video_active && box) ? 2'b10 : 2'b00;

endmodule
