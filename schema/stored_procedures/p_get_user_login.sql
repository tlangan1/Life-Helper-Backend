DROP PROCEDURE IF exists p_get_user_login;

DELIMITER //
CREATE PROCEDURE p_get_user_login(IN data JSON)
BEGIN
    DECLARE user_name VARCHAR(255) DEFAULT '';
    DECLARE user_working BOOLEAN DEFAULT FALSE;
    DECLARE elapsed_work_time FLOAT DEFAULT 0;
    DECLARE user_login_id BIGINT DEFAULT NULL;

    SET user_name = JSON_UNQUOTE(JSON_EXTRACT(data, '$.user_name'));

    SELECT ul.user_login_id INTO user_login_id
    FROM user_login ul
    WHERE ul.user_name = user_name;

    IF user_login_id IS NOT NULL THEN
        CALL p_get_user_working_status_today(
            user_login_id,
            user_working,
            elapsed_work_time
        );
    END IF;

    SELECT ul.*, user_working AS user_working, elapsed_work_time AS elapsed_work_time
    FROM user_login ul
    WHERE ul.user_name = user_name;
END //
DELIMITER ;
