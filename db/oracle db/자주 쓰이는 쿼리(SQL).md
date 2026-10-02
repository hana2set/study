<!-- ### Oracle 12c -->
# 쿼리 모음

- 특정 테이블이나 컬럼을 사용하는 패키지/프로시저 찾기
    ```sql
    SELECT NAME, LINE, TEXT
    FROM USER_SOURCE 
    WHERE  upper(TEXT) like '%테이블명||컬럼명%'
    ORDER BY NAME, LINE
    ```
    ```sql
    -- OWNER가 아닌경우
    SELECT NAME, LINE, TEXT
    FROM ALL_SOURCE 
    WHERE  upper(TEXT) like '%테이블명||컬럼명%'
    ORDER BY NAME, LINE
    ```
- 프로시저로 JOB 조회
    ```sql
    SELECT 
        JOB,
        WHAT,
        NEXT_DATE,
        INTERVAL,
        BROKEN
    FROM DBA_JOBS
    WHERE WHAT LIKE '%프로시저명||테이블명%';
    ```
- 프로시저 실행
    ```sql
        DECLARE
        outtxt VARCHAR2(100);
        BEGIN
        proc_get_customer_info('1005', outtxt);
        DBMS_OUTPUT.PUT_LINE(outtxt);
        END;
    ```

- 테이블 코멘트 조회
    ```sql
    SELECT *
    FROM ALL_TAB_COMMENTS
    WHERE TABLE_NAME = 'EMP'
    ```
    
    ```sql
    SELECT *
    FROM ALL_COL_COMMENTS
    WHERE TABLE_NAME = 'EMP'
    ```

## 프로시저

- 내부 예외처리

    ```sql
    v_cd      VARCHAR2 (1000) := P_CODE;

    IF v_sc_type = '1' OR v_evdc_type = 'E' THEN
            DECLARE
                v_allw_yn VARCHAR(1) := 'Y';
                v_etc_yn VARCHAR(1) := 'Y';
            BEGIN
                SELECT A.ALLW_YN, A.ETC_YN
                INTO v_allw_yn, v_etc_yn
                FROM ITEPD A
                WHERE A.CODE = v_cd;
        
                IF v_sc_type = '1' AND v_allw_yn = 'N' THEN
                    O_S_ERR := v_cd || ': 불가능한 항목입니다.';
                    RAISE_APPLICATION_ERROR(-20001, O_S_ERR);
                END IF;
                
                IF v_evdc_type = 'E' AND v_etc_yn = 'N' AND is_evdc_cd IS NULL THEN
                    O_S_ERR := v_cd || ': 기타 조건이 적합하지 않습니다.';
                    RAISE_APPLICATION_ERROR(-20002, O_S_ERR);
                END IF;
                
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    O_S_ERR := '존재하지 않는 코드 입니다.';
                    RAISE_APPLICATION_ERROR(-20003, O_S_ERR);
            END; 
    END IF;
    ```

#### 환경설정
- USER 생성
    ```sql
    CREATE USER TEST IDENTIFIED BY test123
    DEFAULT TABLESPACE TEST_DATA
    TEMPORARY TABLESPACE TEST_TEMP;

    -- 권한 부여
    GRANT CONNECT, RESOURCE TO TEST;
    ```
- 패스워드 만료 제거
    ```sql
    ALTER PROFILE DEFAULT limit PASSWORD_LIFE_TIME UNLIMITED;
    ```
- DB Link
    ```sql
    DROP DATABASE LINK <remote>;

    CREATE DATABASE LINK <remote>
    CONNECT TO <USER> IDENTIFIED BY <PASSWORD>
    USING '<remote>';
    ```

### 기타
- 데이터 미정렬 조회
```sql
    SELECT cd,
        seq,
        prev_dt,
        dt
    FROM (
        SELECT cd,
            seq,
            dt,
            LAG(dt) OVER (PARTITION BY cd ORDER BY seq) AS prev_dt
        FROM your_table
    )
    WHERE prev_dt IS NOT NULL
    AND dt < prev_dt
    ORDER BY cd, seq;

    --LAG: 이전행 조회
```