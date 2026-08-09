-- One potential flaw of this logic might be exposed if there is
-- an objective or goal imported from production with the same
-- names as one of the objectives and/or goals created below.

drop procedure if exists p_task_calculate_worked_time_test_1;

DELIMITER //
create procedure p_task_calculate_worked_time_test_1()
BEGIN
    DECLARE test_name VARCHAR(255) DEFAULT '';
    DECLARE user_login_id INT DEFAULT 4;
    DECLARE sleep_seconds INT DEFAULT 2;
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
    DECLARE count_value INT DEFAULT 0;
    DECLARE task_1_paused DATETIME DEFAULT NULL;
    DECLARE elapsed_seconds INT DEFAULT 0;

    SET test_name = 'calculate worked time test 1';
    SELECT test_name AS running_test;

    INSERT INTO test_results (test_results_line) VALUES (CONCAT('Beginning: ', test_name));

    -- Create Objective 1
    SET objective_description = 'Some Description';
    SET objective_1_name = CONCAT('Objective 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_1_name, 'item_description', objective_description, 'user_login_id', user_login_id);
    CALL p_add_item('objective', json_payload);
    SELECT objective_id INTO objective_1_id FROM objective WHERE item_name = objective_1_name;

    -- Create Goal 1
    SET goal_description = 'Some Goal Description';
    SET goal_1_name = CONCAT('Goal 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_1_id, 'item_name', goal_1_name, 'item_description', goal_description, 'user_login_id', user_login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_1_id FROM goal WHERE item_name = goal_1_name;

    -- Create Task 1
    SET task_description = 'Task Desc.';
    SET task_1_name = CONCAT('Task 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_1_name, 'item_description', task_description, 'user_login_id', user_login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_1_id FROM task WHERE item_name = task_1_name;

    -- Make sure the initial condition of nothing being started is true
    SELECT COUNT(*) INTO count_value
    FROM objective
    WHERE objective_id IN (objective_1_id)
      AND started_dtm IS NOT NULL;
    IF count_value = 0 THEN
        SELECT COUNT(*) INTO count_value
        FROM goal
        WHERE goal_id IN (goal_1_id)
          AND started_dtm IS NOT NULL;
        IF count_value = 0 THEN
            SELECT COUNT(*) INTO count_value
            FROM task
            WHERE task_id IN (task_1_id)
              AND started_dtm IS NOT NULL;
            IF count_value = 0 THEN
                INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Initial Assertion Correct');
            ELSE
                INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Initial Assertion Incorrect');
            END IF;
        ELSE
            INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Initial Assertion Incorrect');
        END IF;
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Initial Assertion Incorrect');
    END IF;

    -- Start Task 1
    SET json_payload = JSON_OBJECT('update_type', 'start', 'item_id', task_1_id, 'user_login_id', user_login_id);
    CALL p_update_item('task', json_payload);

    -- set a timer for sleep_seconds seconds
    SELECT SLEEP(sleep_seconds);

    -- Pause Task 1
    SET json_payload = JSON_OBJECT('update_type', 'pause', 'item_id', task_1_id, 'user_login_id', user_login_id);
    CALL p_update_item('task', json_payload);

    -- Make sure the next condition of the right items being paused is true
    SELECT paused_dtm INTO task_1_paused FROM task WHERE task_id = task_1_id;
    IF task_1_paused IS NOT NULL THEN
        INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Next Assertion Correct');
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Next Assertion Incorrect');
    END IF;

    -- Make sure elapsed work time is at least sleep_seconds.
    SELECT TIMESTAMPDIFF(SECOND, started_work_dtm, stopped_work_dtm)
    INTO elapsed_seconds
    FROM work_log
    WHERE task_id = task_1_id;

    IF elapsed_seconds >= sleep_seconds THEN
        INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Final Assertion Correct');
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Final Assertion Incorrect');
    END IF;
END //

DELIMITER ;