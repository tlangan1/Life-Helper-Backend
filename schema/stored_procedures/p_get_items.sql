DROP PROCEDURE IF exists p_get_items;

DELIMITER //
CREATE PROCEDURE p_get_items(IN type varchar(30), IN data JSON)
BEGIN
    DECLARE sort_column VARCHAR(64) DEFAULT '';
    DECLARE sort_direction VARCHAR(10) DEFAULT 'ASC';
    DECLARE user_login_id BIGINT DEFAULT NULL;
    DECLARE user_working BOOLEAN DEFAULT FALSE;
    DECLARE elapsed_work_time FLOAT DEFAULT 0;
    DECLARE sort_sql TEXT DEFAULT '';

    SET sort_column = JSON_UNQUOTE(JSON_EXTRACT(data, '$.sort'));
    SET sort_direction = JSON_UNQUOTE(JSON_EXTRACT(data, '$.direction'));
    DROP TEMPORARY TABLE IF EXISTS t1;
    DROP TEMPORARY TABLE IF EXISTS t2;

    CASE type
        WHEN 'objectives' THEN
            CREATE TEMPORARY TABLE t1
            SELECT objective_id AS item_id, objective.*
            FROM objective
            WHERE IF(JSON_EXTRACT(data, '$.item_id') IS NULL, 1 = 1, objective_id = JSON_EXTRACT(data, '$.item_id'));
        WHEN 'goals' THEN
            CREATE TEMPORARY TABLE t1
            SELECT g.goal_id AS item_id, g.*
            FROM goal g
            INNER JOIN objective_goal og ON g.goal_id = og.goal_id
            WHERE og.objective_id = JSON_EXTRACT(data, '$.parent_id')
            AND IF(JSON_EXTRACT(data, '$.item_id') IS NULL, 1 = 1, g.goal_id = JSON_EXTRACT(data, '$.item_id'));
        WHEN 'tasks' THEN
            IF JSON_UNQUOTE(JSON_EXTRACT(data, '$.view')) = 'my-tasks-view' THEN
                CREATE TEMPORARY TABLE t1
                SELECT t.task_id AS item_id, t.*, tu.user_login_id
                FROM task t
                INNER JOIN task_user tu ON t.task_id = tu.task_id
                WHERE tu.user_login_id = JSON_EXTRACT(data, '$.assigned_to')
                AND tu.end_assignment_dtm IS NULL
                ORDER BY tu.order_id;
            ELSE
                CREATE TEMPORARY TABLE t1
                SELECT t.task_id AS item_id, t.*, tu.user_login_id
                FROM task t
                INNER JOIN goal_task gt ON t.task_id = gt.task_id
                LEFT OUTER JOIN task_user tu ON t.task_id = tu.task_id
                WHERE gt.goal_id = JSON_EXTRACT(data, '$.parent_id')
                AND tu.end_assignment_dtm IS NULL;
            END IF;
        WHEN 'task' THEN
            -- As of 04-24-2026 this is used in ProjectItemDetail.jsx to achieve a granular update of the task list
            -- without refreshing the entire list. This need arises when the user starts, pauses, resumes, completes
            -- or cancels a task.
            -- There is no need for an analogous "objective" or "goal" endpoint because, once created, objectives and goals
            -- are not updated by the user.
            SELECT t.task_id AS item_id, t.*, tu.user_login_id
            FROM task t
            LEFT OUTER JOIN task_user tu ON t.task_id = tu.task_id
            WHERE t.task_id = JSON_EXTRACT(data, '$.item_id');
        WHEN 'subscriptions' THEN
            SELECT * FROM web_push_subscription WHERE unsubscribed_or_expired_dtm IS NULL;
        WHEN 'notes' THEN
            CALL p_get_notes(data);
        WHEN 'thoughts' THEN
            CALL p_get_thoughts(data);
        WHEN 'user_login' THEN
            CALL p_get_user_login(data);
        WHEN 'user_logins' THEN
            SELECT ul.user_login_id, ul.full_name, ul.email_address, COUNT(*) AS workload
            FROM user_login ul
            INNER JOIN task_user tu ON ul.user_login_id = tu.user_login_id
            INNER JOIN task t ON tu.task_id = t.task_id
            WHERE ul.deleted_dtm IS NULL
            AND tu.end_assignment_dtm IS NULL
            AND t.completed_dtm IS NULL
            AND t.canceled_dtm IS NULL
            GROUP BY ul.user_login_id, ul.full_name, ul.email_address;
        WHEN 'search' THEN
            CALL p_search_items(data);
        WHEN 'user_working_status_today' THEN
            SET user_login_id = JSON_EXTRACT(data, '$.user_login_id');
            CALL p_get_user_working_status_today(
                user_login_id,
                user_working,
                elapsed_work_time
            );
            SELECT user_working AS user_working,
                   elapsed_work_time AS elapsed_work_time;
        ELSE
            SELECT NULL;
    END CASE;

    IF type = 'objectives' OR type = 'goals' OR type = 'tasks' THEN
        CREATE TEMPORARY TABLE t2
        SELECT * FROM t1
        WHERE CASE
            WHEN JSON_EXTRACT(data, '$.completed_items') = 'yes' THEN completed_dtm IS NOT NULL
            WHEN JSON_EXTRACT(data, '$.completed_items') = 'no' THEN completed_dtm IS NULL
            ELSE 1 = 1
        END
        AND CASE
            WHEN JSON_EXTRACT(data, '$.started_items') = 'yes' THEN started_dtm IS NOT NULL
            WHEN JSON_EXTRACT(data, '$.started_items') = 'no' THEN started_dtm IS NULL
            ELSE 1 = 1
        END
        AND CASE
            WHEN JSON_EXTRACT(data, '$.canceled_items') = 'yes' THEN canceled_dtm IS NOT NULL
            WHEN JSON_EXTRACT(data, '$.canceled_items') = 'no' THEN canceled_dtm IS NULL
            ELSE 1 = 1
        END;

        SET sort_sql = CONCAT('SELECT * FROM t2 ORDER BY ', sort_column, ' ', sort_direction);
		-- According to Copilot, the PREPARE statement, and PREPARE ... FROM
		-- cannot take a local DECLARE variable directly; hence, the need for the
		-- @sort_sql user/session variable.
        SET @sort_sql = sort_sql;
        PREPARE prepared_statement FROM @sort_sql;
        EXECUTE prepared_statement;
        DEALLOCATE PREPARE prepared_statement;
    END IF;
END //
DELIMITER ;
