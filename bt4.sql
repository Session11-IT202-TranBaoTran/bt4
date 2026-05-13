-- cách 1 (dùng if/else rẽ nhánh): kiểm tra xem người dùng nhập cái nào thì chạy lệnh 
-- select tương ứng với điều kiện where đó.

-- cách 2 (dùng mệnh đề or trong 1 câu query): viết một câu select duy nhất 
-- với điều kiện (id = p_id or phone = p_phone).

-- so sánh & lựa chọn: chọn cách 1 (if/else) vì nó rõ ràng, 
-- dễ kiểm soát các kịch bản lỗi (như khi cả 2 đều null) và tối ưu hơn 
-- về mặt tốc độ khi bảng dữ liệu lớn (tránh dùng or trên các cột khác nhau).


-- xóa procedure nếu đã tồn tại
drop procedure if exists getpatientdebt;

-- đổi delimiter để viết logic
delimiter //

create procedure getpatientdebt(
    in p_patient_id int, 
    in p_phone varchar(20),
    out p_total_debt decimal(18,2),
    out p_message varchar(255)
)
begin
    -- khởi tạo giá trị mặc định
    set p_total_debt = 0;

    -- kịch bản 1: chặn nếu cả 2 thông tin đều trống (null hoặc rỗng)
    if (p_patient_id is null) and (p_phone is null or p_phone = '') then
        set p_message = 'lỗi: vui lòng cung cấp mã bệnh nhân hoặc số điện thoại để tra cứu.';
    
    else
        -- kịch bản 2: tìm kiếm theo id nếu có cung cấp id
        if p_patient_id is not null then
            select sum(debt_amount) into p_total_debt 
            from patient_debts 
            where patient_id = p_patient_id;
        
        -- nếu không có id thì tìm theo số điện thoại
        else
            select sum(debt_amount) into p_total_debt 
            from patient_debts 
            where phone = p_phone;
        end if;

        -- kiểm tra kết quả tìm kiếm (nếu không có dữ liệu, sql sẽ gán null vào biến)
        if p_total_debt is null then
            set p_total_debt = 0;
            set p_message = 'không tìm thấy thông tin bệnh nhân trong hệ thống.';
        else
            set p_message = 'tra cứu công nợ thành công.';
        end if;

    end if;
end //

delimiter ;

-- 1. chỉ truyền id (ví dụ id = 101)
call getpatientdebt(101, null, @debt, @msg);
select @debt as tong_no, @msg as thong_bao;

-- 2. chỉ truyền phone (ví dụ phone = '0901234567')
call getpatientdebt(null, '0901234567', @debt, @msg);
select @debt as tong_no, @msg as thong_bao;

-- 3. truyền null cả 2 (kịch bản lười biếng)
call getpatientdebt(null, null, @debt, @msg);
select @debt as tong_no, @msg as thong_bao;

-- 4. truyền dữ liệu không tồn tại (ví dụ id = 9999)
call getpatientdebt(9999, null, @debt, @msg);
select @debt as tong_no, @msg as thong_bao;