# 추천
- 단건 비교

```java
Objects.equals(name, "홍길동")
// 가독성O, NPE 방어O
```

- 일괄 비교
```java
// 라이브러리 없을때
Arrays.asList("사과", "바나나", "포도").contains(fruit)

// 라이브러리 있을때 (버전 확인)
StringUtils.equalsAny(fruit, "사과", "바나나", "포도") // Deprecated
Strings.CS.equalsAny(fruit, "사과", "바나나", "포도")
Strings.CI.equalsAny(fruit, "사과", "바나나", "포도") //대소문자 무시
```

## 그 외 비교 방법
```java
// 단건
name.equals("홍길동") // 가독성O, NPE 위험
"홍길동".equals(name) // 가독성X, NPE 안전

// 복수
"사과".equals(fruit) || "바나나".equals(fruit) || "포도".equals(fruit)

```