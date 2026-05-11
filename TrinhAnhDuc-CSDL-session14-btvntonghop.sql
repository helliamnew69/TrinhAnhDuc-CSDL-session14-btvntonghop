DROP PROCEDURE IF EXISTS ProcessEquipmentPurchase;

DELIMITER //

CREATE PROCEDURE ProcessEquipmentPurchase(
    IN p_patient_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_total DECIMAL(18,2);
    DECLARE v_balance DECIMAL(18,2);
    DECLARE v_wallet_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi he thong - da rollback';
    END;

    START TRANSACTION;

    -- Lay thong tin san pham
    SELECT stock, price
    INTO v_stock, v_price
    FROM Products
    WHERE product_id = p_product_id
    FOR UPDATE;

    -- Lay thong tin vi
    SELECT balance, status
    INTO v_balance, v_wallet_status
    FROM Wallets
    WHERE patient_id = p_patient_id
    FOR UPDATE;

    -- Vi bi khoa
    IF v_wallet_status = 'Inactive' THEN
        ROLLBACK;
        SET p_message = 'That bai: Vi dang bi khoa';

    -- Khong du hang
    ELSEIF p_quantity > v_stock THEN
        ROLLBACK;
        SET p_message = 'That bai: Kho khong du san pham';

    ELSE

        SET v_total = p_quantity * v_price;

        -- Khong du tien
        IF v_total > v_balance THEN
            ROLLBACK;
            SET p_message = 'That bai: So du vi khong du';

        ELSE

            -- Tru kho
            UPDATE Products
            SET stock = stock - p_quantity
            WHERE product_id = p_product_id;

            -- Tru tien vi
            UPDATE Wallets
            SET balance = balance - v_total
            WHERE patient_id = p_patient_id;

            COMMIT;

            SET p_message = 'Thanh cong: Da xu ly don hang';

        END IF;

    END IF;

END //

DELIMITER ;