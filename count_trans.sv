class count_trans;
   rand logic [3:0] data_in;
   rand logic load;
   rand logic up_down;
   rand logic resetn;
   rand logic [3:0] count;

    virtual function void display(input string s);
        $display("------------------------------------------------------- %s", s);
        $display("Up_down = %0d", up_down);
        $display("load = %0d", load);
        $display("data_in = %0d", data_in);
        $display("count = %0d", count);
        $display("resetn = %0d", resetn);
        $display("-------------------------------------------------------");
    endfunction
endclass
