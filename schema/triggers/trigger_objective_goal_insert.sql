DROP TRIGGER if exists trigger_objective_goal_insert;

DELIMITER //

CREATE TRIGGER trigger_objective_goal_insert
AFTER INSERT
ON objective_goal FOR EACH ROW
	BEGIN
    DECLARE local_objective_id BIGINT DEFAULT NULL;
    DECLARE local_completed_dtm DATETIME DEFAULT NULL;

	Insert into trigger_log (statement) select "In the trigger, trigger_objective_goal_insert";
    
    SET local_objective_id = NEW.objective_id;
    SELECT completed_dtm
    INTO local_completed_dtm
    FROM objective
    WHERE objective_id = local_objective_id;

    IF local_completed_dtm IS NOT NULL THEN
		-- This logic enforces the integrity of the data. It ensures
        -- that if a goal is added to an objective which is in the completed
        -- state then the completed_dtm column of that objective is set to null
        -- Analogous logic is applied to the relationship between
        -- goals and tasks in the goal_task insert trigger.

		UPDATE objective SET completed_dtm = NULL WHERE objective_id = local_objective_id;
    END IF;
    END //

DELIMITER ;