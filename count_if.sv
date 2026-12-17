interface count_if (input bit clock);

//Interface Signals
logic [3:0]din;
logic [3:0] count;
logic load;
logic up_down;
logic resetn;

// Driver Clocking Block
clocking dr_cb @(posedge clock);
default input #1 output #1;
output din;
output load;
output up_down;
output resetn;
endclocking

// write monitor clocking block
clocking wr_cb @(posedge clock);
default input #0 output #1;
input din;
input load;
input up_down;
input resetn;
endclocking

// Read monitor clocking block
clocking rd_cb@(posedge clock);
default input #0 output #1;
input count;
endclocking

// Driver
modport DRV(clocking dr_cb);

// Write Monitor
modport WR_MON (clocking wr_cb);

// Read Monitor
modport RD_MON (clocking rd_cb);

endinterface

