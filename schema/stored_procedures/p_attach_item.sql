DROP PROCEDURE IF exists p_attach_item;

DELIMITER //
CREATE PROCEDURE p_attach_item(IN type varchar(30), IN data JSON)
BEGIN
    DECLARE local_sqlstate CHAR(5) DEFAULT '00000';
    DECLARE local_errno INT DEFAULT 0;
    DECLARE local_error_text TEXT DEFAULT '';
    DECLARE local_error_information JSON DEFAULT NULL;
    DECLARE local_params JSON DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET STACKED DIAGNOSTICS CONDITION 1
            local_sqlstate = RETURNED_SQLSTATE,
            local_errno = MYSQL_ERRNO,
            local_error_text = MESSAGE_TEXT;
        ROLLBACK;

        SET local_error_information = JSON_OBJECT('error_number', local_errno, 'sql_state', local_sqlstate, 'error_text', local_error_text);
        SET local_params = JSON_OBJECT('sp_name', 'p_attach_item', 'error_information', local_error_information, 'additional_information', data);
        CALL p_handle_db_error(local_params);
    END;

    CASE type
        WHEN 'goal' THEN
            INSERT INTO objective_goal (objective_id, goal_id) VALUES (JSON_EXTRACT(data, '$.parent_id'), JSON_EXTRACT(data, '$.child_id'));
        WHEN 'task' THEN
            INSERT INTO goal_task (goal_id, task_id) VALUES (JSON_EXTRACT(data, '$.parent_id'), JSON_EXTRACT(data, '$.child_id'));
    END CASE;
END //
DELIMITER ;
