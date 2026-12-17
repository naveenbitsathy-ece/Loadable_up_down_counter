class count_sb;
    count_trans ref_data;
    count_trans actual_data;
    int data_verified;
    int data_failed;

    mailbox #(count_trans) ref2sb;
    mailbox #(count_trans) rdm2sb;
    event DONE;

    function new(mailbox #(count_trans) ref2sb, mailbox #(count_trans) rdm2sb);
        this.ref2sb = ref2sb;
        this.rdm2sb = rdm2sb;
        data_verified = 0;
        data_failed = 0;
    endfunction

    virtual task start();
        fork
            forever begin
                ref2sb.get(ref_data);
                rdm2sb.get(actual_data);
                check(actual_data);
            end
        join_none
    endtask

    virtual task check(count_trans rdata);
        if (ref_data.count === rdata.count) begin
            data_verified++;
            $display("Count matches: %0d", rdata.count);
        end
        else begin
            data_failed++;
            $error("Count mismatch: expected %0d, got %0d",
                   ref_data.count, rdata.count);
        end

        if (data_verified + data_failed >= no_of_transactions)
            ->DONE;
    endtask

    virtual function void report();
        $display("... SCOREBOARD REPORT ...");
        $display("Data verified = %0d", data_verified);
        $display("Data failed   = %0d", data_failed);
    endfunction

endclass 
