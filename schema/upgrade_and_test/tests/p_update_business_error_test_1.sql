-- One potential flaw of this logic might be exposed if there is
-- an objective or goal imported from production with the same
-- names as one of the objectives and/or goals created below.

drop procedure if exists p_update_business_error_test_1;

DELIMITER //
create procedure p_update_business_error_test_1()
BEGIN
    DECLARE test_name VARCHAR(255) DEFAULT '';
    DECLARE user_login_id INT DEFAULT 4;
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

    DECLARE error_sqlstate CHAR(5) DEFAULT '00000';
    DECLARE error_message_text TEXT DEFAULT '';
    DECLARE expected_error_message TEXT DEFAULT '';

    DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
    BEGIN
        GET DIAGNOSTICS CONDITION 1
            error_sqlstate = RETURNED_SQLSTATE,
            error_message_text = MESSAGE_TEXT;
    END;

    SET test_name = 'update business error test 1';
    SELECT test_name AS running_test;

    INSERT INTO test_results (test_results_line) VALUES (CONCAT('Beginning: ', test_name));

    -- Create Objective 1
    SET objective_description = 'Some Description';
    SET objective_1_name = CONCAT('Objective 1 for ', test_name);
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_1_name, 'item_description', objective_description, 'user_login_id', user_login_id);
    CALL p_add_item('objective', json_payload);
    SELECT objective_id INTO objective_1_id FROM objective WHERE item_name = objective_1_name;

    -- Attempt to call p_update_item with an invalid item type.
    SET json_payload = JSON_OBJECT();
    CALL p_update_item('invalid_item_type', json_payload);

    SET expected_error_message = CONCAT(
        'Unsupported item_type in p_update_item: ',
        COALESCE('invalid_item_type', 'NULL')
    );

    IF error_sqlstate = '45000' AND error_message_text = expected_error_message THEN
        INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Business error p_update_item assertion correct');
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Business error p_update_item assertion incorrect');
    END IF;

    -- Attempt to call p_update_item with an invalid update type for objectives.
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', objective_1_name, 'item_description', objective_description, 'user_login_id', user_login_id, 'update_type', 'invalid_update_type');
    CALL p_update_item('objective', json_payload);

    SET expected_error_message = CONCAT(
        'Unsupported update_type in p_update_objective: ',
        COALESCE('invalid_update_type', 'NULL')
    );

    IF error_sqlstate = '45000' AND error_message_text = expected_error_message THEN
        INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Business error p_update_objective assertion correct');
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Business error p_update_objective assertion incorrect');
    END IF;

    -- Create Goal 1
    SET goal_description = 'Some Goal Description';
    SET goal_1_name = CONCAT('Goal 1 for ', test_name);
    SELECT CONCAT('before creating goal: ', user_login_id) AS user_login_id;

    SET json_payload = JSON_OBJECT('parent_id', objective_1_id, 'item_name', goal_1_name, 'item_description', goal_description, 'user_login_id', user_login_id);
    CALL p_add_item('goal', json_payload);
    SELECT goal_id INTO goal_1_id FROM goal WHERE item_name = goal_1_name;

    -- Attempt to call p_update_item with an invalid update type for goals.
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', goal_1_name, 'item_description', goal_description, 'user_login_id', user_login_id, 'update_type', 'invalid_update_type');
    CALL p_update_item('goal', json_payload);
    SELECT CONCAT('after calling update_item with the goal: ', user_login_id) AS user_login_id;

    SET expected_error_message = CONCAT(
        'Unsupported update_type in p_update_goal: ',
        COALESCE('invalid_update_type', 'NULL')
    );

    IF error_sqlstate = '45000' AND error_message_text = expected_error_message THEN
        INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Business error p_update_goal assertion correct');
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Business error p_update_goal assertion incorrect');
    END IF;

    -- Create Task 1
    SET task_description = 'Task Desc.';
    SET task_1_name = CONCAT('Task 1 for ', test_name);
    SELECT CONCAT('before creating task: ', user_login_id) AS user_login_id;

    SET json_payload = JSON_OBJECT('parent_id', goal_1_id, 'item_name', task_1_name, 'item_description', task_description, 'user_login_id', user_login_id);
    CALL p_add_item('task', json_payload);
    SELECT task_id INTO task_1_id FROM task WHERE item_name = task_1_name;

    SELECT task_1_id AS task_1_id;

    -- Attempt to call p_update_item with an invalid update type for tasks.
    SET json_payload = JSON_OBJECT('parent_id', 0, 'item_name', task_1_name, 'item_description', task_description, 'user_login_id', user_login_id, 'update_type', 'invalid_update_type');
    CALL p_update_item('task', json_payload);

    SET expected_error_message = CONCAT(
        'Unsupported update_type in p_update_task: ',
        COALESCE('invalid_update_type', 'NULL')
    );

    IF error_sqlstate = '45000' AND error_message_text = expected_error_message THEN
        INSERT INTO test_results (test_results_line) VALUES ('SUCCESS: Business error p_update_task assertion correct');
    ELSE
        INSERT INTO test_results (test_results_line) VALUES ('FAILURE: Business error p_update_task assertion incorrect');
    END IF;

END //
DELIMITER ;


