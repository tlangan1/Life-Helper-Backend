DROP PROCEDURE IF exists p_add_note;

DELIMITER //
CREATE PROCEDURE p_add_note(IN data JSON)
BEGIN
    DECLARE item_type VARCHAR(30) DEFAULT '';

    SET item_type = JSON_UNQUOTE(JSON_EXTRACT(data, '$.item_type'));
    CASE item_type
        WHEN 'objective' THEN
            CALL p_add_objective_note(data);
        WHEN 'goal' THEN
            CALL p_add_goal_note(data);
        WHEN 'task' THEN
            CALL p_add_task_note(data);
    END CASE;
END //

DELIMITER ;
