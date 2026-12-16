class count_rd_mon;
    virtual count_if.RD_MON rdmon_if;
    mailbox #(count_trans) mon2sb;

    function new(virtual count_if.RD_MON rdmon_if, mailbox #(count_trans) mon2sb);
        this.rdmon_if = rdmon_if;
        this.mon2sb = mon2sb;
    endfunction



virtual task monitor();
    count_trans rd_data;

    // Skip the initial counter value before the
    // first driven transaction reaches the DUT.
    @(rdmon_if.rd_cb);

    forever begin
        rd_data = new();

        @(rdmon_if.rd_cb);
        rd_data.count = rdmon_if.rd_cb.count;

        $display("RD_MON: TIME=%0t ACTUAL_COUNT=%0d",
                 $time, rd_data.count);

        mon2sb.put(rd_data);
    end
endtask



    virtual task start();
        fork
            forever monitor();
        join_none
    endtask

endclass
