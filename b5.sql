delimiter //

create trigger AutoDeductWallet
before insert on Service_Usages
for each row
begin
    declare v_price decimal(18,2);
    declare v_balance decimal(18,2);
    declare v_status varchar(20);

    select price into v_price
    from Services
    where service_id = NEW.service_id;

    select balance, status into v_balance, v_status
    from Wallets
    where patient_id = NEW.patient_id;

    case
        when v_status = 'Inactive'
        then signal sqlstate '45000'
        set message_text = 'That bai: Vi tra truoc dang bi khoa';

        when v_balance < v_price
        then signal sqlstate '45000'
        set message_text = 'That bai: So du vi khong du de thanh toan';
    end case;

    set NEW.actual_price = v_price;

    update Wallets
    set balance = balance - v_price
    where patient_id = NEW.patient_id;

end //

delimiter ;

-- Test 1: hợp lệ
insert into Service_Usages(patient_id,service_id)
values (1,1);

select * from Wallets
where patient_id = 1;

-- Test 2: ví khóa
insert into Service_Usages(patient_id,service_id)
values (3,1);

-- Test 3: cháy ví
insert into Service_Usages(patient_id,service_id)
values (2,1);
