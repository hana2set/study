# DBMS JOB, DBMS SCHEDULER

DB에서 백그라운드의 예약 작업을 관리하는 두 가지 기능.  
`DBMS_JOB`는 초기 예약 도구로, `DBMS_SCHEDULER`라는 **더 강력한 도구로 대체되어 더 이상 사용되지 않는다** (비표준).

## SCHEDULER에만 있는 기능

- 로깅
- 체인
- 병렬 제어
- 이벤트 기반 실행

## 사용법

```sql
BEGIN
  DBMS_SCHEDULER.CREATE_JOB (
    job_name        => 'DAILY_CLEANUP_JOB',
    job_type        => 'PLSQL_BLOCK',
    job_action      => 'BEGIN cleanup_procedure; END;',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY; BYHOUR=2', -- Runs daily at 2:00 AM
    enabled         => TRUE
  );
END;
```

