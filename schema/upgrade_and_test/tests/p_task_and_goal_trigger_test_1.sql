-- One potential flaw of this logic might be exposed if there is
-- an objective or goal imported from production with the same
-- names as one of the objectives and/or goals created below.

drop procedure if exists p_task_and_goal_trigger_test_1;

DELIMITER //
create procedure p_task_and_goal_trigger_test_1()
BEGIN
    DECLARE test_name VARCHAR(255) DEFAULT '';
    DECLARE user_login_id INT DEFAULT 4;
    DECLARE objective_description VARCHAR(1000) DEFAULT '';
    DECLARE objective_1_name VARCHAR(255) DEFAULT '';
    DECLARE objective_2_name VARCHAR(255) DEFAULT '';
    DECLARE objective_3_name VARCHAR(255) DEFAULT '';
    DECLARE goal_description VARCHAR(1000) DEFAULT '';
    DECLARE goal_1_name VARCHAR(255) DEFAULT '';
    DECLARE goal_2_name VARCHAR(255) DEFAULT '';
    DECLARE task_description VARCHAR(1000) DEFAULT '';
    DECLARE task_1_name VARCHAR(255) DEFAULT '';
    DECLARE task_2_name VARCHAR(255) DEFAULT '';
    DECLARE json_payload JSON DEFAULT NULL;
    DECLARE objective_1_id INT DEFAULT NULL;
    DECLARE objective_2_id INT DEFAULT NULL;
    DECLARE objective_3_id INT DEFAULT NULL;
    DECLARE goal_1_id INT DEFAULT NULL;
    DECLARE goal_2_id INT DEFAULT NULL;
    DECLARE task_1_id INT DEFAULT NULL;
    DECLARE task_2_id INT DEFAULT NULL;
    DECLARE count_value INT DEFAULT 0;
    DECLARE objective_1_started DATETIME DEFAULT NULL;
    DECLARE objective_2_started DATETIME DEFAULT NULL;
    DECLARE objective_3_started DATETIME DEFAULT NULL;
    DECLARE goal_1_started DATETIME DEFAULT NULL;
    DECLARE goal_2_started DATETIME DEFAULT NULL;
    DECLARE task_1_started DATETIME DEFAULT NULL;
    DECLARE task_2_started DATETIME DEFAULT NULL;

    SET test_name = 'task and goal trigger test 1';
    SELECT test_name AS running_test;

    INSERT INTO test_results (test_results_line) VALUES (CONCAT('Beginning: ', test_name));

    -- Create Objective 1
    SET objective_description = 'Some Description';
    SET objective_1_name = CONCAT('Objective 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_1_name, 'item_description', objective_description, 'user_login_id', user_login_id);
    CALL p_add_item('objective', json_payload);
    SELECT objective_id INTO objective_1_id FROM objective WHERE item_name = objective_1_name;

    -- Create Objective 2
    SET objective_2_name = CONCAT('Objective 2 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_2_name, 'item_description', objective_description, 'user_login_id', user_login_id);
    CALL p_add_item('objective', json_payload);
    SELECT objective_id INTO objective_2_id FROM objective WHERE item_name = objective_2_name;

    -- Create Objective 3
    SET objective_3_name = CONCAT('Objective 3 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_3_name, 'item_description', objective_description, 'user_login_id', user_login_id);
    CALL p_add_item('objective', json_payload);
    SELECT objective_id INTO objective_3_id FROM objective WHERE item_name = objective_3_name;

    -- Create Goal 1
    SET goal_description = 'Some Goal Description';
    SET goal_1_name = CONCAT('Goal 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_2_id, 'item_name', goal_1_name, 'item_description', goal_description, 'user_login_id', user_login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_1_id FROM goal WHERE item_name = goal_1_name;

    -- Create Goal 2
    SET goal_2_name = CONCAT('Goal 2 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_3_id, 'item_name', goal_2_name, 'item_description', goal_description, 'user_login_id', user_login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_2_id FROM goal WHERE item_name = goal_2_name;

    -- Attach Goal 1 to Objective 3
    SET json_payload = JSON_OBJECT('parent_id', objective_3_id, 'child_id', goal_1_id);
    CALL p_attach_item('goal', json_payload);

    -- Create Task 1
    SET task_description = 'Task Desc.';
    SET task_1_name = CONCAT('Task 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_1_name, 'item_description', task_description, 'user_login_id', user_login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_1_id FROM task WHERE item_name = task_1_name;

    -- Create Task 2
    SET task_2_name = CONCAT('Task 2 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_2_name, 'item_description', task_description, 'user_login_id', user_login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_2_id FROM task WHERE item_name = task_2_name;

    -- Attach Task 2 to Goal 2
    SET json_payload = JSON_OBJECT('parent_id', goal_2_id, 'child_id', task_2_id);
    CALL p_attach_item('task', json_payload);

    -- Make sure the initial condition of nothing being started is true
    SELECT COUNT(*) INTO count_value
    FROM objective
    WHERE objective_id IN (objective_1_id, objective_2_id, objective_3_id)
      AND started_dtm IS NOT NULL;
    IF count_value = 0 THEN
        SELECT COUNT(*) INTO count_value
        FROM goal
        WHERE goal_id IN (goal_1_id, goal_2_id)
          AND started_dtm IS NOT NULL;
        IF count_value = 0 THEN
            SELECT COUNT(*) INTO count_value
            FROM task
            WHERE task_id IN (task_1_id, task_2_id)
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

    -- Make sure the final condition of the right items being started is true
    SELECT started_dtm INTO objective_1_started FROM objective WHERE objective_id = objective_1_id;
    SELECT started_dtm INTO objective_2_started FROM objective WHERE objective_id = objective_2_id;
    SELECT started_dtm INTO objective_3_started FROM objective WHERE objective_id = objective_3_id;
    SELECT started_dtm INTO goal_1_started FROM goal WHERE goal_id = goal_1_id;
    SELECT started_dtm INTO goal_2_started FROM goal WHERE goal_id = goal_2_id;
    SELECT started_dtm INTO task_1_started FROM task WHERE task_id = task_1_id;
    SELECT started_dtm INTO task_2_started FROM task WHERE task_id = task_2_id;

    IF objective_1_started IS NULL AND objective_2_started IS NOT NULL AND objective_3_started IS NOT NULL THEN
        IF goal_1_started IS NOT NULL AND goal_2_started IS NULL THEN
            IF task_1_started IS NOT NULL AND task_2_started IS NULL THEN
                INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Final Assertion Correct');
            ELSE
                INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Final Assertion Incorrect');
            END IF;
        ELSE
            INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Final Assertion Incorrect');
        END IF;
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Final Assertion Incorrect');
    END IF;
END //

DELIMITER ;