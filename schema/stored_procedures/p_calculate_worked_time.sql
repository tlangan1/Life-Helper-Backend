DROP PROCEDURE IF exists p_calculate_worked_time;

DELIMITER //
CREATE PROCEDURE p_calculate_worked_time(IN data JSON, OUT total_elapsed_work_time FLOAT)
BEGIN
    DECLARE start_dtm DATETIME DEFAULT NULL;
    DECLARE end_dtm DATETIME DEFAULT NULL;
    DECLARE filter_user_login_id BIGINT DEFAULT NULL;

    SET start_dtm = JSON_UNQUOTE(JSON_EXTRACT(data, '$.start_dtm'));
    SET end_dtm = JSON_UNQUOTE(JSON_EXTRACT(data, '$.end_dtm'));
    SET filter_user_login_id = JSON_UNQUOTE(JSON_EXTRACT(data, '$.user_login_id'));

    DROP TABLE IF EXISTS relevant_work_log_rows;

    CREATE TEMPORARY TABLE relevant_work_log_rows
    SELECT user_login_id, started_work_dtm, IFNULL(stopped_work_dtm, NOW()) AS stopped_work_dtm
    FROM work_log
    WHERE started_work_dtm < end_dtm
    AND IFNULL(stopped_work_dtm, NOW()) > start_dtm
    AND user_login_id = IFNULL(filter_user_login_id, user_login_id);

    DROP TABLE IF EXISTS case_1_rows;

    CREATE TEMPORARY TABLE case_1_rows
    SELECT user_login_id,
           TIMESTAMPDIFF(SECOND, start_dtm, stopped_work_dtm) AS elapsed_work_time
    FROM relevant_work_log_rows
    WHERE started_work_dtm < start_dtm
    AND stopped_work_dtm <= end_dtm;

    DROP TABLE IF EXISTS case_2_rows;

    CREATE TEMPORARY TABLE case_2_rows
    SELECT user_login_id,
           TIMESTAMPDIFF(SECOND, started_work_dtm, end_dtm) AS elapsed_work_time
    FROM relevant_work_log_rows
    WHERE started_work_dtm >= start_dtm
    AND stopped_work_dtm > end_dtm;

    DROP TABLE IF EXISTS case_3_rows;

    CREATE TEMPORARY TABLE case_3_rows
    SELECT user_login_id,
           TIMESTAMPDIFF(SECOND, started_work_dtm, stopped_work_dtm) AS elapsed_work_time
    FROM relevant_work_log_rows
    WHERE started_work_dtm >= start_dtm
    AND stopped_work_dtm <= end_dtm;

    DROP TABLE IF EXISTS all_rows;
    CREATE TEMPORARY TABLE all_rows
    SELECT * FROM case_1_rows
    UNION
    SELECT * FROM case_2_rows
    UNION
    SELECT * FROM case_3_rows;

    SELECT SUM(elapsed_work_time) / 60 / 60 INTO total_elapsed_work_time
    FROM all_rows
    GROUP BY user_login_id;

    IF total_elapsed_work_time IS NULL THEN
        SET total_elapsed_work_time = 0;
    END IF;
END //
DELIMITER ;
