DROP PROCEDURE IF exists p_add_objective;

DELIMITER //
CREATE PROCEDURE p_add_objective(IN type varchar(30), IN data JSON)
BEGIN
    DECLARE local_sqlstate CHAR(5) DEFAULT '00000';
    DECLARE local_errno INT DEFAULT 0;
    DECLARE local_error_text TEXT DEFAULT '';
    DECLARE local_error_information JSON DEFAULT NULL;
    DECLARE local_params JSON DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- I believe this is the correct way to guarantee all transactions are resolved
        -- with either a commit or rollback as this handler catches all SQL exceptions.
        GET STACKED DIAGNOSTICS CONDITION 1
            local_sqlstate = RETURNED_SQLSTATE,
            local_errno = MYSQL_ERRNO,
            local_error_text = MESSAGE_TEXT;

        -- Always make sure the rollback proceeds the error logging.
        -- Otherwise, the error logging will also be rolled back.
        SET local_error_information = JSON_OBJECT('error_number', local_errno, 'sql_state', local_sqlstate, 'error_text', local_error_text);
        SET local_params = JSON_OBJECT('sp_name', 'p_add_objective', 'error_information', local_error_information, 'additional_information', data);
        CALL p_handle_db_error(local_params);
    END;

    INSERT INTO objective (item_name, item_description, creating_user)
    VALUES (
        JSON_UNQUOTE(JSON_EXTRACT(data, '$.item_name')),
        JSON_UNQUOTE(JSON_EXTRACT(data, '$.item_description')),
        JSON_EXTRACT(data, '$.user_login_id')
    );
END //

DELIMITER ;
