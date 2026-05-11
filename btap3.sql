-- dữ liệu đầu vào:
-- mã bệnh nhân
-- mã thuốc
-- số lượng cấp phát

-- dữ liệu đầu ra:
-- thông báo trạng thái

-- loại tham số:
-- IN  : nhận dữ liệu đầu vào
-- OUT : trả về thông báo kết quả


-- GIẢI PHÁP
-- dùng transaction để đảm bảo:
-- hoặc cả 2 thao tác cùng thành công
-- hoặc lỗi thì rollback toàn bộ

-- các bước:
-- 1. kiểm tra tồn kho
-- 2. nếu không đủ thì rollback + báo lỗi
-- 3. nếu đủ thì trừ kho thuốc
-- 4. cộng tiền vào công nợ
-- 5. commit transaction



-- TẠO PROCEDURE
DROP PROCEDURE IF EXISTS DispenseMedicine;
DELIMITER //
CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Co loi he thong';
    END;
    START TRANSACTION;
    SELECT stock, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    IF v_stock < p_quantity THEN
        ROLLBACK;
        SET p_message = 'Loi: So luong ton kho khong du';
    ELSE
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        UPDATE Patient_Invoices
        SET total_due = total_due + (p_quantity * v_price)
        WHERE patient_id = p_patient_id;
        COMMIT;

        SET p_message = 'Da cap phat thanh cong';
    END IF;
END //
DELIMITER ;

-- TEST 1 : CẤP PHÁT HỢP LỆ
CALL DispenseMedicine(1,1,2,@msg);
SELECT @msg;
SELECT * FROM Medicines;
SELECT * FROM Patient_Invoices;

-- TEST 2 : NHẬP QUÁ TỒN KHO
CALL DispenseMedicine(1,2,10,@msg);
SELECT @msg;
SELECT * FROM Medicines;
SELECT * FROM Patient_Invoices;

