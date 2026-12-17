class count_wr_mon;
    virtual count_if.WR_MON wrmon_if;
    mailbox #(count_trans) mon2rm;
   // count_trans trans_h;


    function new(virtual count_if.WR_MON wrmon_if, mailbox #(count_trans) mon2rm);
        this.wrmon_if = wrmon_if;
        this.mon2rm = mon2rm;
    endfunction

    virtual task monitor();
        count_trans data2rm;
        data2rm = new();
        @(wrmon_if.wr_cb);
        data2rm.up_down = wrmon_if.wr_cb.up_down;
        data2rm.load = wrmon_if.wr_cb.load;
        data2rm.data_in = wrmon_if.wr_cb.din;
        data2rm.resetn = wrmon_if.wr_cb.resetn;
        mon2rm.put(data2rm);
        data2rm.display("WRITE MONITOR");


//$display("WR_MON: TIME=%0t RESET=%b LOAD=%b UP_DOWN=%b DIN=%0d",
  //       $time, data2rm.resetn, data2rm.load,
    //     data2rm.up_down, data2rm.data_in);
endtask




 virtual task start();
        fork
            forever monitor();
        join_none
    endtask

endclass
