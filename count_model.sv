class count_model;
    count_trans w_data;
    logic [3:0] ref_count = 4'd0;
    mailbox #(count_trans) wrmon2rm;
    mailbox #(count_trans) rm2sb;

    function new(mailbox #(count_trans) wrmon2rm, mailbox #(count_trans) rm2sb);
        this.wrmon2rm = wrmon2rm;
        this.rm2sb = rm2sb;
    endfunction

    virtual task count_mod(count_trans model_counter);
        if (!model_counter.resetn)
            ref_count = 4'd0;
        else if (model_counter.load)
            ref_count = model_counter.data_in;
        else if (model_counter.up_down == 1'b0) begin
            if (ref_count > 4'd12)
                ref_count = 4'd0;
            else
                ref_count = ref_count + 1'b1;
        end
        else if (model_counter.up_down == 1'b1) begin
            if ((ref_count > 4'd10) || (ref_count < 4'd2))
                ref_count = 4'd10;
            else
                ref_count = ref_count - 1'b1;
        end
        model_counter.count = ref_count;




$display("REFERENCE: TIME=%0t INPUT_UP_DOWN=%b LOAD=%b RESET=%b EXPECTED=%0d",
         $time, model_counter.up_down, model_counter.load,
         model_counter.resetn, ref_count);



    endtask

    virtual task start();
        fork
            forever begin
                wrmon2rm.get(w_data);
                count_mod(w_data);
                rm2sb.put(w_data);
            end
        join_none
    endtask
endclass
