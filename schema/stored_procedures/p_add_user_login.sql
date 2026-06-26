DROP PROCEDURE IF exists p_add_user_login;

DELIMITER //
CREATE PROCEDURE p_add_user_login(IN data JSON)
BEGIN
    DECLARE user_name VARCHAR(255) DEFAULT '';
    DECLARE hashed_password VARCHAR(255) DEFAULT '';
    DECLARE full_name VARCHAR(255) DEFAULT '';
    DECLARE display_name VARCHAR(255) DEFAULT '';
    DECLARE email_address VARCHAR(255) DEFAULT '';

    SET user_name = JSON_UNQUOTE(JSON_EXTRACT(data, '$.user_name'));
    SET hashed_password = JSON_UNQUOTE(JSON_EXTRACT(data, '$.hashed_password'));
    SET full_name = JSON_UNQUOTE(JSON_EXTRACT(data, '$.full_name'));
    SET display_name = JSON_UNQUOTE(JSON_EXTRACT(data, '$.display_name'));
    SET email_address = JSON_UNQUOTE(JSON_EXTRACT(data, '$.email_address'));

    INSERT INTO user_login (user_name, hashed_password, full_name, display_name, email_address)
    VALUES (user_name, hashed_password, full_name, display_name, email_address);
END //

DELIMITER ;
