# bulk insert in Oracle

## SQL (SELECT INSERT)

### UNION ALL (권장)

```sql
INSERT INTO pager (PAG_ID,PAG_PARENT,PAG_NAME,PAG_ACTIVE)
          SELECT 8000,0,'Multi 8000',1 FROM dual
UNION ALL SELECT 8001,0,'Multi 8001',1 FROM dual
```

- `sequnce.nextval`를 사용해야한다면, INSERT ALL 사용해야함

### INSERT ALL (기본 oracle 지원 명령어, 느린편)

```sql
INSERT ALL
   INTO t (col1, col2, col3) VALUES ('val1_1', 'val1_2', 'val1_3')
   INTO t (col1, col2, col3) VALUES ('val2_1', 'val2_2', 'val2_3')
   INTO t (col1, col2, col3) VALUES ('val3_1', 'val3_2', 'val3_3')
   .
   .
   .
SELECT 1 FROM DUAL;
```

- INSERT ALL은 하위 서브쿼리가 필요하기 때문에 `SELECT 1 FROM DUAL` 구문 필요.

### INSERT INTO VALUES (**Oracle 23c** 부터 지원)

```sql
INSERT INTO t(col1, col2, col3) VALUES
('val1_1', 'val1_2', 'val1_3'),
('val2_1', 'val2_2', 'val2_3'),
('val3_1', 'val3_2', 'val3_3');
```

## PL/SQL

### BULK COLLECT INTO + FORALL

- source 테이블과 target 테이블이 일치 (컬럼)

    ```sql
    DECLARE
        TYPE T_TAB IS TABLE OF TARGET_TABLE%ROWTYPE; 
        
        V_DATA T_TAB;
    BEGIN
        -- 데이터 가져오기 (컬럼이 T_TAB과 완전히 일치해야함)
        SELECT * 
        BULK COLLECT INTO V_DATA 
        FROM SOURCE_TABLE;

        FORALL i IN 1 .. V_DATA.COUNT
            INSERT INTO TARGET_TABLE VALUES V_DATA(i);
    END;
    ```

- 커스텀 테이블 구조

    ```sql
    DECLARE
        TYPE T_REC IS RECORD (
            COL1 VARCHAR2(100),
            COL2 NUMBER
        );
        TYPE T_TAB IS TABLE OF T_REC;

        V_DATA T_TAB;
    BEGIN
        -- 내부에서 UNION ALL 등 merge 작업 등 할때 유리함 (메모리라 빠름)
        SELECT COL1, COL2 
        BULK COLLECT INTO V_DATA 
        FROM SOURCE_TABLE;

        FORALL i IN 1 .. V_DATA.COUNT
            INSERT INTO TARGET_TABLE VALUES V_DATA(i);
    END;
    ```
- CURSOR로 구조 카피

    ```sql
    DECLARE
        CURSOR C_DATA IS 
            SELECT COL1, COL2 
            FROM TABLE_A
        TYPE T_TAB IS TABLE OF C_DATA%ROWTYPE;
        
        V_DATA T_TAB;
    BEGIN

    ......
    
    END;
    ```

### CURSOR + INSERT

```
```

## + MyBatis

- INSERT

    ```xml
    <insert id="insertDataBulk" parameterType="java.util.List">
        INSERT INTO YOUR_TABLE (ID, COL1, COL2)
        
        <foreach collection="list" item="item" separator=" UNION ALL ">
            SELECT #{item.id}, 
                #{item.col1}, 
                #{item.col2} 
            FROM DUAL
        </foreach>
    </insert>
    ```

- UPSERT

    ```xml
    <update id="upsertDataBulk" parameterType="java.util.List">
        MERGE INTO YOUR_TABLE TGT
        USING (
            <foreach collection="list" item="item" separator=" UNION ALL ">
                SELECT #{item.id}       AS ID,
                    #{item.col1}        AS COL1,
                    #{item.col2}        AS COL2,
                    #{item.triggerType} AS TRIGGER_TYPE
                FROM DUAL
            </foreach>
        ) SRC
        ON (TGT.ID = SRC.ID)
        
        WHEN MATCHED THEN
            UPDATE SET 
                TGT.COL1 = SRC.COL1,
                TGT.COL2 = SRC.COL2
            WHERE SRC.TRIGGER_TYPE = 'U' 
            
        WHEN NOT MATCHED THEN
            INSERT (ID, COL1, COL2) 
            VALUES (SRC.ID, SRC.COL1, SRC.COL2)
    </update>
    ```