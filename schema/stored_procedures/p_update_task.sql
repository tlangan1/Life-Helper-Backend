DROP PROCEDURE IF exists p_update_task;

DELIMITER //
CREATE PROCEDURE p_update_task(IN data JSON)
BEGIN
    DECLARE error_message VARCHAR(255) DEFAULT '';
    DECLARE update_type VARCHAR(50) DEFAULT '';
    DECLARE task_id BIGINT DEFAULT NULL;
    DECLARE user_login_id BIGINT DEFAULT NULL;
    DECLARE user_working BOOLEAN DEFAULT FALSE;
    DECLARE elapsed_work_time FLOAT DEFAULT 0;

    SET update_type = JSON_UNQUOTE(JSON_EXTRACT(data, '$.update_type'));
    SET task_id = JSON_EXTRACT(data, '$.item_id');
    SET user_login_id = JSON_EXTRACT(data, '$.user_login_id');

    CASE update_type
        WHEN 'start' THEN
            CALL p_update_running_task(data);

            UPDATE task
            SET started_dtm = NOW(), starting_user = user_login_id
            WHERE task.task_id = task_id;
            INSERT INTO task_user (task_id, user_login_id, start_assignment_dtm) VALUES (task_id, user_login_id, NOW());
            INSERT INTO work_log (task_id, user_login_id, started_work_dtm) VALUES (task_id, user_login_id, NOW());
        WHEN 'pause' THEN
            UPDATE task
            SET paused_dtm = NOW()
            WHERE task.task_id = task_id;

            UPDATE work_log
            SET stopped_work_dtm = NOW()
            WHERE work_log.task_id = task_id
            AND stopped_work_dtm IS NULL;
        WHEN 'resume' THEN
            CALL p_update_running_task(data);

            UPDATE task
            SET paused_dtm = NULL
            WHERE task.task_id = task_id;

            INSERT INTO work_log (task_id, user_login_id, started_work_dtm) VALUES (task_id, user_login_id, NOW());
        WHEN 'reassign' THEN
            CALL p_reassign_task_user(data);
        WHEN 'complete' THEN
            UPDATE task
            SET paused_dtm = NULL, completed_dtm = NOW(), completing_user = user_login_id
            WHERE task.task_id = task_id;

            UPDATE work_log
            SET stopped_work_dtm = NOW()
            WHERE work_log.task_id = task_id
            AND stopped_work_dtm IS NULL;
        WHEN 'cancel' THEN
            UPDATE task
            SET paused_dtm = NULL, canceled_dtm = NOW(), canceling_user = user_login_id
            WHERE task.task_id = task_id;

            UPDATE work_log
            SET stopped_work_dtm = NOW()
            WHERE work_log.task_id = task_id
            AND stopped_work_dtm IS NULL;
        ELSE
            SET error_message = CONCAT(
                'Unsupported update_type in p_update_task: ',
                COALESCE(update_type, 'NULL')
            );

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = error_message;
    END CASE;

    CALL p_get_user_working_status_today(
        user_login_id,
        user_working,
        elapsed_work_time
    );
    SELECT user_working AS user_working, elapsed_work_time AS elapsed_work_time;
END //

DELIMITER ;
