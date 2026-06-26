## TODOs

- Finish enhancements to p_update_item.
- Add business-error test for p_update_item to the DB testing suite.
- Apply business-error implementation in the SPs called by p_update_item.
- Add business-error test for the SPs called by p_update_item to the DB testing suite.
- Apply the error handling enhancements in p_update_item to the other public interfaces, p_get_items and p_add_item
- Do not allow stored procedures other than the public interfaces to be executable from outside the MySQL engine. This is aspirational...not a must.

### Error handling in p_update_item

1. Medium: business-error passthrough only covers errors created in this procedure.  
   At p_update_item.sql, passthrough depends on `is_business_error`, which is only set in this procedure’s `ELSE` branch at p_update_item.sql.  
   Impact: if a child procedure (`p_update_task`, etc.) raises its own business `45000`, it will still go through centralized logging at p_update_item.sql and lose direct caller-facing specificity.

Open question:

1. Do you want child-procedure business errors to passthrough too, or only the local unsupported `item_type` case?

Change-summary:
No changes needed for correctness right now. The main remaining design decision is whether passthrough should stay narrowly scoped (current behavior) or cover all `SQLSTATE '45000'` business errors.
