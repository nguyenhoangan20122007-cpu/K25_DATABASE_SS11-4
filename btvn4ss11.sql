-- PHẦN A: PHÂN TÍCH & ĐỀ XUẤT ĐA GIẢI PHÁP

-- 1. Định nghĩa I/O:
-- IN p_patient_id INT: Mã bệnh nhân.
-- IN p_phone VARCHAR(15): Số điện thoại bệnh nhân.
-- OUT p_total_debt DECIMAL(15,2): Số nợ tìm được.
-- OUT p_status_message VARCHAR(100): Thông báo trạng thái cho Frontend.

-- 2. Đề xuất giải pháp:
-- Cách 1: Sử dụng cấu trúc rẽ nhánh IF...ELSEIF để ưu tiên tìm theo ID trước, nếu không có mới tìm theo Phone.
-- Cách 2: Sử dụng một câu lệnh SELECT duy nhất với mệnh đề WHERE (id = p_id OR phone = p_phone).

-- 3. So sánh & Lựa chọn:
/*
| Đặc điểm     | Cách 1: IF...ELSEIF (Rẽ nhánh)          | Cách 2: WHERE OR (Truy vấn linh hoạt) |
|--------------|-----------------------------------------|---------------------------------------|
| Ưu điểm      | Kiểm soát logic chặt chẽ, dễ debug.     | Code ngắn gọn, súc tích.              |
| Nhược điểm   | Code dài hơn.                           | Khó tối ưu Index nếu bảng cực lớn.    |
| Lựa chọn     | Chọn Cách 1 vì phù hợp yêu cầu chặn lỗi sớm và ưu tiên dữ liệu chính xác.     |
*/

-- PHẦN B: THIẾT KẾ & TRIỂN KHAI

DROP PROCEDURE IF EXISTS GetPatientDebt;

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(15,2),
    OUT p_status_message VARCHAR(100)
)
BEGIN
SET p_total_debt = 0;

IF (p_patient_id IS NULL OR p_patient_id = 0) AND (p_phone IS NULL OR p_phone = '') THEN
	SET p_status_message = 'Lỗi: Vui lòng nhập Mã bệnh nhân hoặc Số điện thoại để tra cứu.';
    
ELSE
        IF p_patient_id > 0 THEN
            SELECT debt_amount INTO p_total_debt 
            FROM Patients 
            WHERE patient_id = p_patient_id;
ELSE
            SELECT debt_amount INTO p_total_debt 
            FROM Patients 
            WHERE phone_number = p_phone;
END IF;

	IF p_total_debt IS NULL THEN
            SET p_total_debt = 0;
            SET p_status_message = 'Không tìm thấy thông tin bệnh nhân trong hệ thống.';
	ELSE
            SET p_status_message = 'Tra cứu thành công.';
        END IF;
    END IF;
END //

DELIMITER ;

-- 1. Chỉ truyền ID


CALL GetPatientDebt(1, NULL, @debt1, @msg1);
SELECT @debt1 AS Debt, @msg1 AS Message;

-- 2. Chỉ truyền Phone


CALL GetPatientDebt(NULL, '0901234567', @debt2, @msg2);
SELECT @debt2 AS Debt, @msg2 AS Message;

-- 3. Truyền NULL cả 2 (Chặn lỗi sập server)

CALL GetPatientDebt(NULL, NULL, @debt3, @msg3);
SELECT @debt3 AS Debt, @msg3 AS Message;


-- 4. Truyền dữ liệu không tồn tại


CALL GetPatientDebt(9999, '0000000000', @debt4, @msg4);
SELECT @debt4 AS Debt, @msg4 AS Message;