DROP PROCEDURE IF exists p_add_thought;

DELIMITER //
CREATE PROCEDURE p_add_thought(IN data JSON)
BEGIN
    DECLARE order_id INT DEFAULT NULL;

    SELECT MAX(order_id) + 1 INTO order_id FROM thought;

    IF order_id IS NULL THEN
        SET order_id = 1;
    END IF;

    INSERT INTO thought (user_login_id, thought, order_id)
    VALUES (JSON_EXTRACT(data, '$.user_login_id'), JSON_UNQUOTE(JSON_EXTRACT(data, '$.thought')), order_id);
END //

DELIMITER ;
