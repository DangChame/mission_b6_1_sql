# 정보를 깔끔하게 정리하는 디지털 서랍장

코디세이 AI 올인원 2기 · AI 도구학습 · B6-1

주제는 도서 대여입니다. DB는 SQLite, 실행 도구는 `sqlite3` CLI를 썼습니다.

## 실행

```bash
./run.sh
```

DB(`library.db`)를 새로 만들고 쿼리 15개를 실행해서 `results/`에 저장합니다.

직접 접속할 때는 FK 검사를 먼저 켭니다.

```bash
sqlite3 -header -column library.db
sqlite> PRAGMA foreign_keys = ON;
```

## 테이블

```mermaid
erDiagram
    category ||--o{ book : ""
    member ||--o{ rental : ""
    book ||--o{ rental : ""
    category {
        INTEGER id PK
        VARCHAR name UK
    }
    member {
        INTEGER id PK
        VARCHAR name
        VARCHAR email UK
        DATE joined_at
    }
    book {
        INTEGER id PK
        VARCHAR title
        VARCHAR author
        INTEGER price
        INTEGER category_id FK
    }
    rental {
        INTEGER id PK
        INTEGER member_id FK
        INTEGER book_id FK
        DATE rented_at
        DATE due_at
        DATE returned_at
        VARCHAR status
    }
```

| 테이블 | 역할 | 샘플 데이터 행 수 |
|---|---|---|
| category | 책 분류 | 10 |
| member | 책을 빌리는 회원 | 10 |
| book | 대여할 수 있는 책 | 12 |
| rental | 누가 어떤 책을 언제 빌리고 반납했는지 | 20 |

- 카테고리 하나에 책이 여러 권 있다. (`book.category_id` → `category.id`)
- 회원 한 명이 여러 번 빌릴 수 있다. (`rental.member_id` → `member.id`)
- 책 한 권이 여러 번 대여될 수 있다. (`rental.book_id` → `book.id`)

PK는 한 행을 구별하는 번호이고, FK는 다른 테이블의 PK를 가리켜 두 테이블을 연결합니다.

## 파일

| 파일 | 내용 |
|---|---|
| `sql/01_schema.sql` | 테이블 생성 |
| `sql/02_data.sql` | 샘플 데이터 |
| `sql/03_queries.sql` | 쿼리 15개 |
| `results/q01.txt` ~ `q15.txt` | 쿼리별 실행 결과 |
| `results/fk_check.txt` | 없는 회원을 참조했을 때 막히는 결과 |
| `results/screenshots/` | 실행 화면 캡처 |

## 쿼리

| 분류 | 번호 |
|---|---|
| 기본 조회 | Q01 ~ Q04 |
| 조인 | Q05 ~ Q08 |
| 집계 | Q09 ~ Q11 |
| 서브쿼리 | Q12 |
| 수정, 삭제 | Q13, Q14 |
| 인덱스 | Q15 |

## 실행 화면

### Q01 ~ Q03

![Q01 ~ Q03](results/screenshots/q01_q03.png)

### Q04, Q05

![Q04, Q05](results/screenshots/q04_q05.png)

### Q06, Q07

![Q06, Q07](results/screenshots/q06_q07.png)

### Q08, Q09

![Q08, Q09](results/screenshots/q08_q09.png)

### Q10, Q11

![Q10, Q11](results/screenshots/q10_q11.png)

### Q12, Q13

![Q12, Q13](results/screenshots/q12_q13.png)

### Q14, Q15, FK 확인

![Q14, Q15, FK 확인](results/screenshots/q14_q15.png)

## 설계 설명

### 테이블을 나눈 이유

한 테이블에 다 넣으면 대여할 때마다 회원 이름, 이메일, 책 제목이 반복됩니다.
이메일이 바뀌면 그 회원의 대여 기록을 전부 고쳐야 하고, 하나라도 빠지면 값이 서로 달라집니다.
그래서 회원, 책, 카테고리는 한 번만 저장하고 `rental`에는 번호만 넣었습니다. 이렇게 중복을 줄이는 것이 정규화입니다.

### 컬럼 타입

| 컬럼 | 타입 | 이유 |
|---|---|---|
| `id`, `*_id` | INTEGER | 행을 구별하고 연결하는 번호 |
| `name`, `title`, `author`, `email` | VARCHAR | 길지 않은 글자 |
| `price` | INTEGER | 원 단위라 소수가 없고, 합계와 평균을 내야 함 |
| `joined_at`, `rented_at`, `due_at`, `returned_at` | DATE | 날짜 비교와 정렬에 사용. 반납 전이면 `returned_at`은 NULL |
| `status` | VARCHAR + CHECK | 정해진 세 가지 값만 허용 |

SQLite는 DATE 전용 저장 형식이 없어서 `YYYY-MM-DD` 글자로 저장됩니다. 이 형식은 글자순과 날짜순이 같아서 비교와 정렬이 됩니다.

### DB와 엑셀의 차이

| | 엑셀 | DB |
|---|---|---|
| 관계 | 시트끼리 값을 맞춰도 연결이 강제되지 않음 | FK로 테이블을 연결하고 JOIN으로 함께 조회 |
| 무결성 | 없는 회원 번호도 그냥 입력됨 | FK, NOT NULL, UNIQUE, CHECK에 어긋나면 입력이 막힘 |

### INNER JOIN과 LEFT JOIN

| | 결과 | 책과 대여를 조인했을 때 |
|---|---|---|
| INNER JOIN | 양쪽에 짝이 있는 행만 | 20행 (대여된 적 없는 책은 빠짐) |
| LEFT JOIN | 왼쪽은 전부, 짝이 없으면 오른쪽이 NULL | 22행 (대여된 적 없는 책 2권 포함) |

Q07은 LEFT JOIN 결과에서 오른쪽이 NULL인 행만 골라 대여된 적 없는 책을 찾습니다.

### 복잡한 쿼리 나눠 보기

Q12 (대여 기록이 없는 회원)

1. 안쪽 `SELECT member_id FROM rental`로 빌린 적 있는 회원 번호를 뽑는다.
2. 바깥에서 `NOT IN`으로 그 번호에 없는 회원만 남긴다.

Q11 (2번 이상 대여된 책)

1. `rental`에 `book`을 INNER JOIN 해서 제목을 붙인다.
2. `GROUP BY`로 책마다 묶고 `COUNT(*)`로 횟수를 센다.
3. `HAVING`으로 2번 이상인 묶음만 남긴다. `WHERE`는 묶기 전에 걸러서 횟수 조건을 쓸 수 없다.
4. `ORDER BY`로 많은 순으로 정렬한다.

## 문제가 되는 부분과 해결

| 문제 | 원인 | 해결 |
|---|---|---|
| FK를 선언해도 없는 회원(999)의 대여가 들어감 | SQLite는 FK 검사가 기본으로 꺼져 있음 | 접속할 때마다 `PRAGMA foreign_keys = ON;` 실행. 결과는 `results/fk_check.txt` |
| 대여가 없는 회원도 횟수가 1로 나옴 | `COUNT(*)`는 LEFT JOIN으로 생긴 NULL 행도 셈 | Q09에서 `COUNT(r.id)`로 세서 0이 나오게 함 |
| 실행하는 날에 따라 연체 결과가 달라짐 | 오늘 날짜를 기준으로 하면 결과가 바뀜 | 기준일을 `2026-12-22`로 고정 |

---

날짜 기준은 `2026-12-22`로 고정했습니다. 책 가격과 회원 정보는 연습용으로 만든 값입니다.
보너스 과제는 하지 않았습니다.
