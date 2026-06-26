-- One potential flaw of this logic might be exposed if there is
-- already an objective or goal with any of the
-- names in the objectives and goals created below.

drop procedure if exists p_task_and_goal_trigger_test_2;

DELIMITER //
create procedure p_task_and_goal_trigger_test_2()
BEGIN
    DECLARE test_name VARCHAR(255) DEFAULT '';
    DECLARE login_id INT DEFAULT 2;
    DECLARE objective_description VARCHAR(1000) DEFAULT '';
    DECLARE objective_1_name VARCHAR(255) DEFAULT '';
    DECLARE objective_2_name VARCHAR(255) DEFAULT '';
    DECLARE objective_3_name VARCHAR(255) DEFAULT '';
    DECLARE goal_description VARCHAR(1000) DEFAULT '';
    DECLARE goal_1_name VARCHAR(255) DEFAULT '';
    DECLARE goal_2_name VARCHAR(255) DEFAULT '';
    DECLARE goal_3_name VARCHAR(255) DEFAULT '';
    DECLARE task_description VARCHAR(1000) DEFAULT '';
    DECLARE task_1_name VARCHAR(255) DEFAULT '';
    DECLARE task_2_name VARCHAR(255) DEFAULT '';
    DECLARE task_3_name VARCHAR(255) DEFAULT '';
    DECLARE json_payload JSON DEFAULT NULL;
    DECLARE objective_1_id INT DEFAULT NULL;
    DECLARE objective_2_id INT DEFAULT NULL;
    DECLARE objective_3_id INT DEFAULT NULL;
    DECLARE goal_1_id INT DEFAULT NULL;
    DECLARE goal_2_id INT DEFAULT NULL;
    DECLARE goal_3_id INT DEFAULT NULL;
    DECLARE task_1_id INT DEFAULT NULL;
    DECLARE task_2_id INT DEFAULT NULL;
    DECLARE task_3_id INT DEFAULT NULL;
    DECLARE count_value INT DEFAULT 0;
    DECLARE goal_1_completed DATETIME DEFAULT NULL;
    DECLARE goal_2_completed DATETIME DEFAULT NULL;
    DECLARE goal_3_completed DATETIME DEFAULT NULL;
    DECLARE task_1_completed DATETIME DEFAULT NULL;
    DECLARE task_2_completed DATETIME DEFAULT NULL;
    DECLARE task_3_completed DATETIME DEFAULT NULL;
    DECLARE objective_1_completed DATETIME DEFAULT NULL;
    DECLARE objective_2_completed DATETIME DEFAULT NULL;
    DECLARE objective_3_completed DATETIME DEFAULT NULL;

    -- Create Objective 1
    SET test_name = 'task and goal trigger test 2';
    SELECT test_name AS running_test;

    INSERT INTO test_results (test_results_line) VALUES (CONCAT('Beginning: ', test_name));
    SET objective_description = 'Some Description';
    SET objective_1_name = CONCAT('Objective 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_1_name, 'item_description', objective_description, 'user_login_id', login_id);
    CALL p_add_item('objective', json_payload);
    SELECT objective_id INTO objective_1_id FROM objective WHERE item_name = objective_1_name;

    -- Create Objective 2
    SET objective_2_name = CONCAT('Objective 2 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_2_name, 'item_description', objective_description, 'user_login_id', login_id);
    CALL p_add_item('objective', json_payload);
    SELECT objective_id INTO objective_2_id FROM objective WHERE item_name = objective_2_name;

    -- Create Objective 3
    SET objective_3_name = CONCAT('Objective 3 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_3_name, 'item_description', objective_description, 'user_login_id', login_id);
    CALL p_add_item('objective', json_payload);
    SELECT objective_id INTO objective_3_id FROM objective WHERE item_name = objective_3_name;

    -- Create Goal 1
    SET goal_description = 'Some Goal Description';
    SET goal_1_name = CONCAT('Goal 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_2_id, 'item_name', goal_1_name, 'item_description', goal_description, 'user_login_id', login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_1_id FROM goal WHERE item_name = goal_1_name;

    -- Create Goal 2
    SET goal_2_name = CONCAT('Goal 2 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_3_id, 'item_name', goal_2_name, 'item_description', goal_description, 'user_login_id', login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_2_id FROM goal WHERE item_name = goal_2_name;

    -- Create Goal 3
    SET goal_3_name = CONCAT('Goal 3 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_2_id, 'item_name', goal_3_name, 'item_description', goal_description, 'user_login_id', login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_3_id FROM goal WHERE item_name = goal_3_name;

    -- Attach Goal 1 to Objective 3
    SET json_payload = JSON_OBJECT('parent_id', objective_3_id, 'child_id', goal_1_id);
    CALL p_attach_item('goal', json_payload);

    -- Create Task 1
    SET task_description = 'Task Desc.';
    SET task_1_name = CONCAT('Task 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_1_name, 'item_description', task_description, 'user_login_id', login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_1_id FROM task WHERE item_name = task_1_name;

    -- Create Task 2
    SET task_2_name = CONCAT('Task 2 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_2_name, 'item_description', task_description, 'user_login_id', login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_2_id FROM task WHERE item_name = task_2_name;

    -- Create Task 3
    SET task_3_name = CONCAT('Task 3 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_3_id, 'item_name', task_3_name, 'item_description', task_description, 'user_login_id', login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_3_id FROM task WHERE item_name = task_3_name;

    -- Attach Task 2 to Goal 2
    SET json_payload = JSON_OBJECT('parent_id', goal_2_id, 'child_id', task_2_id);
    CALL p_attach_item('task', json_payload);

    -- Start Task 2
    SET json_payload = JSON_OBJECT('update_type', 'start', 'item_id', task_2_id, 'user_login_id', login_id);
    CALL p_update_item('task', json_payload);

    -- Complete Task 2
    SET json_payload = JSON_OBJECT('update_type', 'complete', 'item_id', task_2_id, 'user_login_id', login_id);
    CALL p_update_item('task', json_payload);

    -- Make sure the initial condition of everything is un-completed except for goal 2 is true
    SELECT COUNT(*) INTO count_value FROM objective WHERE objective_id IN (objective_1_id, objective_2_id, objective_3_id) AND completed_dtm IS NULL;
    SELECT completed_dtm INTO goal_1_completed FROM goal WHERE goal_id = goal_1_id;
    SELECT completed_dtm INTO goal_2_completed FROM goal WHERE goal_id = goal_2_id;
    SELECT completed_dtm INTO goal_3_completed FROM goal WHERE goal_id = goal_3_id;
    SELECT completed_dtm INTO task_1_completed FROM task WHERE task_id = task_1_id;
    SELECT completed_dtm INTO task_2_completed FROM task WHERE task_id = task_2_id;
    SELECT completed_dtm INTO task_3_completed FROM task WHERE task_id = task_3_id;
    IF count_value = 3 THEN
        IF goal_1_completed IS NULL AND goal_2_completed IS NOT NULL AND goal_3_completed IS NULL THEN
            IF task_1_completed IS NULL AND task_2_completed IS NOT NULL AND task_3_completed IS NULL THEN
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
    SET json_payload = JSON_OBJECT('update_type', 'start', 'item_id', task_1_id, 'user_login_id', login_id);
    CALL p_update_item('task', json_payload);

    SELECT 'before completing task 1' AS diagnostic;

    -- Complete Task 1
    SET json_payload = JSON_OBJECT('update_type', 'complete', 'item_id', task_1_id, 'user_login_id', login_id);
    CALL p_update_item('task', json_payload);

    -- Make sure the final condition of the right items being started is true
    SELECT completed_dtm INTO objective_1_completed FROM objective WHERE objective_id = objective_1_id;
    SELECT completed_dtm INTO objective_2_completed FROM objective WHERE objective_id = objective_2_id;
    SELECT completed_dtm INTO objective_3_completed FROM objective WHERE objective_id = objective_3_id;
    SELECT completed_dtm INTO goal_1_completed FROM goal WHERE goal_id = goal_1_id;
    SELECT completed_dtm INTO goal_2_completed FROM goal WHERE goal_id = goal_2_id;
    SELECT completed_dtm INTO goal_3_completed FROM goal WHERE goal_id = goal_3_id;
    SELECT completed_dtm INTO task_1_completed FROM task WHERE task_id = task_1_id;
    SELECT completed_dtm INTO task_2_completed FROM task WHERE task_id = task_2_id;
    SELECT completed_dtm INTO task_3_completed FROM task WHERE task_id = task_3_id;
    IF objective_1_completed IS NULL AND objective_2_completed IS NULL AND objective_3_completed IS NOT NULL THEN
        IF goal_1_completed IS NOT NULL AND goal_2_completed IS NOT NULL AND goal_3_completed IS NULL THEN
            IF task_1_completed IS NOT NULL AND task_2_completed IS NOT NULL AND task_3_completed IS NULL THEN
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