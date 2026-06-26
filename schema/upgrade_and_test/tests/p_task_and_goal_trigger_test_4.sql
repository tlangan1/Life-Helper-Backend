-- One potential flaw of this logic might be exposed if there is
-- already an objective or goal with any of the
-- names in the objectives and goals created below.

drop procedure if exists p_task_and_goal_trigger_test_4;

-- This test is designed to ensure the following data integrity rules.
--
-- If a task is canceled then any goal associated with that task which has
-- no other active tasks should be completed if any tasks associated with that
-- goal are in the completed state. However, if all tasks associated  with that
-- goal are in the canceled state then the goal should be canceled.
--
-- If a goal is canceled then any objective associated with that goal which has
-- no other active goals should be completed if any goals associated with that
-- objective are in the completed state. However, if all goals associated with that
-- objective are in the canceled state then the objective should be canceled.
--
-- In this test task 2 will be canceled.
-- This should cause goal 2 to be canceled but not goal 1 since task 1
-- is still active. Also, all the objectives should remain in the active state.
--
-- Next, task 1 will be canceled which should result in both goal 1 and goal 2 to be
-- in the canceled. Also, objective 3 should be in the canceled state.

DELIMITER //
create procedure p_task_and_goal_trigger_test_4()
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
    DECLARE task_4_name VARCHAR(255) DEFAULT '';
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
    DECLARE task_4_id INT DEFAULT NULL;
    DECLARE count_value INT DEFAULT 0;
    DECLARE goal_1_canceled DATETIME DEFAULT NULL;
    DECLARE goal_2_canceled DATETIME DEFAULT NULL;
    DECLARE goal_3_canceled DATETIME DEFAULT NULL;
    DECLARE task_1_canceled DATETIME DEFAULT NULL;
    DECLARE task_2_canceled DATETIME DEFAULT NULL;
    DECLARE task_3_canceled DATETIME DEFAULT NULL;
    DECLARE task_4_canceled DATETIME DEFAULT NULL;
    DECLARE objective_1_canceled DATETIME DEFAULT NULL;
    DECLARE objective_2_canceled DATETIME DEFAULT NULL;
    DECLARE objective_3_canceled DATETIME DEFAULT NULL;

    SET test_name = 'task and goal trigger test 4';
    SELECT test_name AS running_test;

    INSERT INTO test_results (test_results_line) VALUES (CONCAT('Beginning: ', test_name));
    SET objective_description = 'Some Description';

    -- Create Objective 1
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

    -- Create Goal 1 as a goal of Objective 2
    SET goal_description = 'Some Goal Description';
    SET goal_1_name = CONCAT('Goal 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_2_id, 'item_name', goal_1_name, 'item_description', goal_description, 'user_login_id', login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_1_id FROM goal WHERE item_name = goal_1_name;

    -- Create Goal 2 as a goal of Objective 3
    SET goal_2_name = CONCAT('Goal 2 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_3_id, 'item_name', goal_2_name, 'item_description', goal_description, 'user_login_id', login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_2_id FROM goal WHERE item_name = goal_2_name;

    -- Create Goal 3 as a goal of Objective 2
    SET goal_3_name = CONCAT('Goal 3 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', objective_2_id, 'item_name', goal_3_name, 'item_description', goal_description, 'user_login_id', login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_3_id FROM goal WHERE item_name = goal_3_name;

    -- Attach Goal 1 to Objective 3
    SET json_payload = JSON_OBJECT('parent_id', objective_3_id, 'child_id', goal_1_id);
    CALL p_attach_item('goal', json_payload);

    -- Create Task 1 as a task of Goal 1
    SET task_description = 'Task Desc.';
    SET task_1_name = CONCAT('Task 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_1_name, 'item_description', task_description, 'user_login_id', login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_1_id FROM task WHERE item_name = task_1_name;

    -- Create Task 2 as a task of Goal 1
    SET task_2_name = CONCAT('Task 2 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_2_name, 'item_description', task_description, 'user_login_id', login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_2_id FROM task WHERE item_name = task_2_name;

    -- Create Task 3 as a task of Goal 3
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

    -- Start Task 1
    SET json_payload = JSON_OBJECT('update_type', 'start', 'item_id', task_1_id, 'user_login_id', login_id);
    CALL p_update_item('task', json_payload);

    -- Make sure the initial condition are true
    SELECT COUNT(*) INTO count_value
    FROM objective
    WHERE objective_id IN (objective_1_id, objective_2_id, objective_3_id)
      AND canceled_dtm IS NULL;
    SELECT canceled_dtm INTO goal_1_canceled FROM goal WHERE goal_id = goal_1_id;
    SELECT canceled_dtm INTO goal_2_canceled FROM goal WHERE goal_id = goal_2_id;
    SELECT canceled_dtm INTO goal_3_canceled FROM goal WHERE goal_id = goal_3_id;
    SELECT canceled_dtm INTO task_1_canceled FROM task WHERE task_id = task_1_id;
    SELECT canceled_dtm INTO task_2_canceled FROM task WHERE task_id = task_2_id;
    SELECT canceled_dtm INTO task_3_canceled FROM task WHERE task_id = task_3_id;
    IF count_value = 3 THEN
        IF goal_1_canceled IS NULL AND goal_2_canceled IS NULL AND goal_3_canceled IS NULL THEN
            IF task_1_canceled IS NULL AND task_2_canceled IS NULL AND task_3_canceled IS NULL THEN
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

    -- Cancel Task 2
    SET json_payload = JSON_OBJECT('update_type', 'cancel', 'item_id', task_2_id, 'user_login_id', login_id);
    CALL p_update_item('task', json_payload);

    -- Make sure the next assertion is true, task 2 is canceled and goal 2 is canceled.
    SELECT canceled_dtm INTO objective_1_canceled FROM objective WHERE objective_id = objective_1_id;
    SELECT canceled_dtm INTO objective_2_canceled FROM objective WHERE objective_id = objective_2_id;
    SELECT canceled_dtm INTO objective_3_canceled FROM objective WHERE objective_id = objective_3_id;
    SELECT canceled_dtm INTO goal_1_canceled FROM goal WHERE goal_id = goal_1_id;
    SELECT canceled_dtm INTO goal_2_canceled FROM goal WHERE goal_id = goal_2_id;
    SELECT canceled_dtm INTO goal_3_canceled FROM goal WHERE goal_id = goal_3_id;
    SELECT canceled_dtm INTO task_1_canceled FROM task WHERE task_id = task_1_id;
    SELECT canceled_dtm INTO task_2_canceled FROM task WHERE task_id = task_2_id;
    SELECT canceled_dtm INTO task_3_canceled FROM task WHERE task_id = task_3_id;
    IF objective_1_canceled IS NULL AND objective_2_canceled IS NULL AND objective_3_canceled IS NULL THEN
        IF goal_1_canceled IS NULL AND goal_2_canceled IS NOT NULL AND goal_3_canceled IS NULL THEN
            IF task_1_canceled IS NULL AND task_2_canceled IS NOT NULL AND task_3_canceled IS NULL THEN
                INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Next Assertion Correct');
            ELSE
                INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Next Assertion Incorrect');
            END IF;
        ELSE
            INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Next Assertion Incorrect');
        END IF;
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Next Assertion Incorrect');
    END IF;

    SELECT 'before canceling task 1' AS diagnostic;

    -- Cancel Task 1
    SET json_payload = JSON_OBJECT('update_type', 'cancel', 'item_id', task_1_id, 'user_login_id', login_id);
    CALL p_update_item('task', json_payload);

    -- Make sure the final assertion is true, task 1 and task 2 are canceled
    -- , goal 1 and goal 2 are canceled, and objective 3 is canceled.
    SELECT canceled_dtm INTO objective_1_canceled FROM objective WHERE objective_id = objective_1_id;
    SELECT canceled_dtm INTO objective_2_canceled FROM objective WHERE objective_id = objective_2_id;
    SELECT canceled_dtm INTO objective_3_canceled FROM objective WHERE objective_id = objective_3_id;
    SELECT canceled_dtm INTO goal_1_canceled FROM goal WHERE goal_id = goal_1_id;
    SELECT canceled_dtm INTO goal_2_canceled FROM goal WHERE goal_id = goal_2_id;
    SELECT canceled_dtm INTO goal_3_canceled FROM goal WHERE goal_id = goal_3_id;
    SELECT canceled_dtm INTO task_1_canceled FROM task WHERE task_id = task_1_id;
    SELECT canceled_dtm INTO task_2_canceled FROM task WHERE task_id = task_2_id;
    SELECT canceled_dtm INTO task_3_canceled FROM task WHERE task_id = task_3_id;
    IF objective_1_canceled IS NULL AND objective_2_canceled IS NULL AND objective_3_canceled IS NOT NULL THEN
        IF goal_1_canceled IS NOT NULL AND goal_2_canceled IS NOT NULL AND goal_3_canceled IS NULL THEN
            IF task_1_canceled IS NOT NULL AND task_2_canceled IS NOT NULL AND task_3_canceled IS NULL THEN
                INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Next Assertion Correct');
            ELSE
                INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Next Assertion Incorrect');
            END IF;
        ELSE
            INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Next Assertion Incorrect');
        END IF;
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Next Assertion Incorrect');
    END IF;

    -- Create Task 4 as a task of Goal 1
    SET task_4_name = CONCAT('Task 4 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_4_name, 'item_description', task_description, 'user_login_id', login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_4_id FROM task WHERE item_name = task_4_name;

    -- Make sure the final assertion is true, task 1 and task 2 are canceled,
    -- goal 2 is canceled and no objectives are canceled.
    SELECT canceled_dtm INTO objective_1_canceled FROM objective WHERE objective_id = objective_1_id;
    SELECT canceled_dtm INTO objective_2_canceled FROM objective WHERE objective_id = objective_2_id;
    SELECT canceled_dtm INTO objective_3_canceled FROM objective WHERE objective_id = objective_3_id;
    SELECT canceled_dtm INTO goal_1_canceled FROM goal WHERE goal_id = goal_1_id;
    SELECT canceled_dtm INTO goal_2_canceled FROM goal WHERE goal_id = goal_2_id;
    SELECT canceled_dtm INTO goal_3_canceled FROM goal WHERE goal_id = goal_3_id;
    SELECT canceled_dtm INTO task_1_canceled FROM task WHERE task_id = task_1_id;
    SELECT canceled_dtm INTO task_2_canceled FROM task WHERE task_id = task_2_id;
    SELECT canceled_dtm INTO task_3_canceled FROM task WHERE task_id = task_3_id;
    SELECT canceled_dtm INTO task_4_canceled FROM task WHERE task_id = task_4_id;
    IF objective_1_canceled IS NULL AND objective_2_canceled IS NULL AND objective_3_canceled IS NULL THEN
        IF goal_1_canceled IS NULL AND goal_2_canceled IS NOT NULL AND goal_3_canceled IS NULL THEN
            IF task_1_canceled IS NOT NULL AND task_2_canceled IS NOT NULL AND task_3_canceled IS NULL AND task_4_canceled IS NULL THEN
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