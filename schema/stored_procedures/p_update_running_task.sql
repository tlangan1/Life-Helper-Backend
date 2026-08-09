DROP PROCEDURE IF exists p_update_running_task;

DELIMITER //
CREATE PROCEDURE p_update_running_task(IN data JSON)
BEGIN
    DECLARE task_id BIGINT DEFAULT NULL;
    DECLARE user_login_id BIGINT DEFAULT NULL;
    DECLARE running_task_id BIGINT DEFAULT NULL;

    SET task_id = JSON_EXTRACT(data, '$.item_id');
    SET user_login_id = JSON_EXTRACT(data, '$.user_login_id');

    SELECT t.task_id INTO running_task_id
    FROM task t
    INNER JOIN task_user tu ON t.task_id = tu.task_id
    WHERE tu.user_login_id = user_login_id
    AND t.started_dtm IS NOT NULL
    AND t.paused_dtm IS NULL
    AND t.completed_dtm IS NULL
    AND t.canceled_dtm IS NULL;

    IF running_task_id IS NOT NULL AND running_task_id != task_id THEN
        UPDATE task
        SET paused_dtm = NOW()
        WHERE task.task_id = running_task_id;

        UPDATE work_log
        SET stopped_work_dtm = NOW()
        WHERE work_log.task_id = running_task_id
        AND work_log.user_login_id = user_login_id
        AND work_log.stopped_work_dtm IS NULL;
    END IF;
END //

DELIMITER ;
