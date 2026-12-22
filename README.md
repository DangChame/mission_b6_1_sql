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

| 테이블 | 샘플 데이터 행 수 |
|---|---|
| category | 10 |
| member | 10 |
| book | 12 |
| rental | 20 |

## 파일

| 파일 | 내용 |
|---|---|
| `sql/01_schema.sql` | 테이블 생성 |
| `sql/02_data.sql` | 샘플 데이터 |
| `sql/03_queries.sql` | 쿼리 15개 |
| `results/q01.txt` ~ `q15.txt` | 쿼리별 실행 결과 |
| `results/fk_check.txt` | 없는 회원을 참조했을 때 막히는 결과 |

## 쿼리

| 분류 | 번호 |
|---|---|
| 기본 조회 | Q01 ~ Q04 |
| 조인 | Q05 ~ Q08 |
| 집계 | Q09 ~ Q11 |
| 서브쿼리 | Q12 |
| 수정, 삭제 | Q13, Q14 |
| 인덱스 | Q15 |

날짜 기준은 `2026-12-22`로 고정했습니다. 책 가격과 회원 정보는 연습용으로 만든 값입니다.
보너스 과제는 하지 않았습니다.
