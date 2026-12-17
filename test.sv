class test;

virtual count_if.DRV dr_if;
virtual count_if.WR_MON wrmon_if;
virtual count_if.RD_MON rdmon_if;

    count_env env_h;

    function new(virtual count_if.DRV dr_if,
                 virtual count_if.WR_MON wrmon_if,
                 virtual count_if.RD_MON rdmon_if);
        env_h = new(dr_if, wrmon_if, rdmon_if);
    endfunction

    virtual task build();
        env_h.build();
    endtask

    virtual task run();
        env_h.run();
    endtask

endclass

