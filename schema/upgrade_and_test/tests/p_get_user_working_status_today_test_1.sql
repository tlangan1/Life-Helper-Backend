drop procedure if exists p_get_user_working_status_today_test_1;

DELIMITER //
create procedure p_get_user_working_status_today_test_1()
BEGIN
    DECLARE test_name VARCHAR(255) DEFAULT '';
    DECLARE user_login_id INT DEFAULT 4;
    DECLARE sleep_seconds DECIMAL(4,2) DEFAULT 2.0;
    DECLARE objective_description VARCHAR(1000) DEFAULT '';
    DECLARE objective_1_name VARCHAR(255) DEFAULT '';
    DECLARE goal_description VARCHAR(1000) DEFAULT '';
    DECLARE goal_1_name VARCHAR(255) DEFAULT '';
    DECLARE task_description VARCHAR(1000) DEFAULT '';
    DECLARE task_1_name VARCHAR(255) DEFAULT '';
    DECLARE json_payload JSON DEFAULT NULL;
    DECLARE objective_1_id INT DEFAULT NULL;
    DECLARE goal_1_id INT DEFAULT NULL;
    DECLARE task_1_id INT DEFAULT NULL;
    DECLARE elapsed_seconds INT DEFAULT 0;
    DECLARE user_working BOOLEAN DEFAULT FALSE;
    DECLARE elapsed_work_time INT DEFAULT 0;

    -- I had to shorten the name because it was too long for the objective name column.
    SET test_name = 'user working status today test 1';
    SELECT test_name AS running_test;

    INSERT INTO test_results (test_results_line) VALUES (CONCAT('Beginning: ', test_name));

    -- Assert null user id is handled safely by the shared procedure.
    CALL p_get_user_working_status_today(NULL, user_working, elapsed_work_time);
    IF user_working = FALSE AND elapsed_work_time = 0 THEN
        INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Initial Assertion Correct');
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Initial Assertion Incorrect');
    END IF;

    -- Create one objective, one goal, and one task.
    SET objective_description = 'Some Description';
    SET objective_1_name = CONCAT('Objective 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_1_name, 'item_description', objective_description, 'user_login_id', user_login_id);
    CALL p_add_item('objective', json_payload);
    SELECT objective_id INTO objective_1_id FROM objective WHERE item_name = objective_1_name;

    SET goal_description = 'Some Goal Description';
    SET goal_1_name = CONCAT('Goal 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_1_id, 'item_name', goal_1_name, 'item_description', goal_description, 'user_login_id', user_login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_1_id FROM goal WHERE item_name = goal_1_name;

    SET task_description = 'Task Desc.';
    SET task_1_name = CONCAT('Task 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_1_name, 'item_description', task_description, 'user_login_id', user_login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_1_id FROM task WHERE item_name = task_1_name;

    -- Start the task and give it a short active interval.
    SET json_payload = JSON_OBJECT('update_type', 'start', 'item_id', task_1_id, 'user_login_id', user_login_id);
    CALL p_update_item('task', json_payload);

    SELECT SLEEP(sleep_seconds);

    SELECT TIMESTAMPDIFF(SECOND, started_work_dtm, IFNULL(stopped_work_dtm, NOW()))
    INTO elapsed_seconds
    FROM work_log
    WHERE task_id = task_1_id
    AND stopped_work_dtm IS NULL
    ORDER BY started_work_dtm DESC
    LIMIT 1;

    CALL p_get_user_working_status_today(user_login_id, user_working, elapsed_work_time);
    IF user_working = TRUE AND elapsed_seconds >= sleep_seconds THEN
        INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Next Assertion Correct');
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Next Assertion Incorrect');
    END IF;

    -- Pause task and assert user is no longer working while elapsed time remains.
    SET json_payload = JSON_OBJECT('update_type', 'pause', 'item_id', task_1_id, 'user_login_id', user_login_id);
    CALL p_update_item('task', json_payload);

    SELECT TIMESTAMPDIFF(SECOND, started_work_dtm, stopped_work_dtm)
    INTO elapsed_seconds
    FROM work_log
    WHERE task_id = task_1_id
    ORDER BY started_work_dtm DESC
    LIMIT 1;

    CALL p_get_user_working_status_today(user_login_id, user_working, elapsed_work_time);
    IF user_working = FALSE AND elapsed_seconds >= sleep_seconds THEN
        INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Final Assertion Correct');
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Final Assertion Incorrect');
    END IF;
END //
DELIMITER ;
