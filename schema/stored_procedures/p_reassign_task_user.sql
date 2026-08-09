DROP PROCEDURE IF exists p_reassign_task_user;

DELIMITER //
CREATE PROCEDURE p_reassign_task_user(IN data JSON)
BEGIN
    DECLARE task_id BIGINT DEFAULT NULL;
    DECLARE from_user_login_id BIGINT DEFAULT NULL;
    DECLARE to_user_login_id BIGINT DEFAULT NULL;
    DECLARE started_dtm DATETIME DEFAULT NULL;
    DECLARE paused_dtm DATETIME DEFAULT NULL;
    DECLARE completed_dtm DATETIME DEFAULT NULL;
    DECLARE canceled_dtm DATETIME DEFAULT NULL;
    DECLARE current_user_login_id BIGINT DEFAULT NULL;

    SET task_id = JSON_EXTRACT(data, '$.item_id');
    SET from_user_login_id = JSON_EXTRACT(data, '$.from_user_login_id');
    SET to_user_login_id = JSON_EXTRACT(data, '$.to_user_login_id');

    IF task_id IS NULL OR from_user_login_id IS NULL OR to_user_login_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'task_id, from user id, and to user id are required for reassignment';
    END IF;

    SELECT started_dtm, paused_dtm, completed_dtm, canceled_dtm
    INTO started_dtm, paused_dtm, completed_dtm, canceled_dtm
    FROM task
    WHERE task_id = task_id;

    IF started_dtm IS NULL OR completed_dtm IS NOT NULL OR canceled_dtm IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'task must be started and not completed/canceled to reassign';
    END IF;

    SELECT tu.user_login_id
    INTO current_user_login_id
    FROM task_user tu
    WHERE tu.task_id = task_id
    AND tu.end_assignment_dtm IS NULL;

    IF current_user_login_id != from_user_login_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'task assignment has changed since the client last retrieved data; reassignment cannot proceed';
    END IF;

    IF current_user_login_id = to_user_login_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'task is already assigned to the requested user';
    END IF;

    IF paused_dtm IS NULL THEN
        UPDATE task SET paused_dtm = NOW() WHERE task_id = task_id;

        UPDATE work_log SET stopped_work_dtm = NOW()
        WHERE task_id = task_id
        AND user_login_id = from_user_login_id
        AND stopped_work_dtm IS NULL;
    END IF;

    UPDATE task_user
    SET end_assignment_dtm = NOW()
    WHERE task_id = task_id
    AND user_login_id = from_user_login_id
    AND end_assignment_dtm IS NULL;

    INSERT INTO task_user (task_id, user_login_id, start_assignment_dtm)
    VALUES (task_id, to_user_login_id, NOW());
END //

DELIMITER ;
