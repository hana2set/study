### DB 스케쥴러 삭제했으나 생성(+조회,삭제) 안되는 현상 (ORA-27477)
- 오라클 캐시 문제일 수 있음 (11g, 12c 등)
  - ALL_OBJECTS엔 조회되지 않으나, 스케쥴러가 참조하는 내부 딕셔너리에는 캐시되어 있음.
- 해결방법: 더미 테이블을 만들었다가 삭제
  ```sql
  CREATE TABLE SCHEMA.JOB_TEST (dummy_col NUMBER);
  DROP TABLE SCHEMA.JOB_TEST;

  -- 스케쥴러 생성
  BEGIN
    DBMS_SCHEDULER.CREATE_JOB (
        job_name   => 'SCHEMA.JOB_TEST',
        ...
    );
  END;
  ```