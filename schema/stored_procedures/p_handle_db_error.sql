DROP PROCEDURE IF exists p_handle_db_error;

DELIMITER //
CREATE PROCEDURE p_handle_db_error(IN error_event_information JSON)
BEGIN
    DECLARE sp_name VARCHAR(50) DEFAULT 'unknown';
    DECLARE error_information JSON DEFAULT JSON_OBJECT();
    DECLARE additional_information VARCHAR(1024) DEFAULT '';
    DECLARE error_no INT DEFAULT -1;
    DECLARE sql_state_code CHAR(5) DEFAULT '00000';
    DECLARE error_text TEXT DEFAULT 'No error text provided';
    DECLARE sql_error_text TEXT DEFAULT NULL;
    DECLARE error_message_to_return TEXT DEFAULT NULL;
    DECLARE sql_error_id INT DEFAULT NULL;
    DECLARE insert_failed BOOL DEFAULT FALSE;

    SET sp_name = COALESCE(JSON_UNQUOTE(JSON_EXTRACT(error_event_information, '$.sp_name')), 'unknown');
    SET error_information = COALESCE(JSON_EXTRACT(error_event_information, '$.error_information'), JSON_OBJECT());
    SET additional_information = LEFT(
        COALESCE(JSON_UNQUOTE(JSON_EXTRACT(error_event_information, '$.additional_information')), ''),
        1024
    );
    SET error_no = COALESCE(JSON_EXTRACT(error_information, '$.error_number'), -1);
    SET sql_state_code = COALESCE(JSON_UNQUOTE(JSON_EXTRACT(error_information, '$.sql_state')), '00000');
    SET error_text = COALESCE(JSON_UNQUOTE(JSON_EXTRACT(error_information, '$.error_text')), 'No error text provided');
    SET sql_error_text = LEFT(CONCAT('ERROR errno ', error_no, ' (sqlstate ', sql_state_code, '): ', error_text), 1024);

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
            SET insert_failed = TRUE;

        INSERT INTO sql_error (sql_error, stored_procedure_name, additional_information, created_dtm)
        VALUES (sql_error_text, sp_name, additional_information, NOW());

        SET sql_error_id = LAST_INSERT_ID();
    END;

    IF insert_failed THEN
        SET error_message_to_return = LEFT(
            CONCAT(
                'Original error in ', sp_name,
                ' could not be written to sql_error: ',
                sql_error_text
            ),
            1024
        );
    ELSE
        SET error_message_to_return = CONCAT('See sql_error with id: ', sql_error_id, ' for more information');
    END IF;

    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = error_message_to_return;
END //

DELIMITER ;