-- 핵심 쿼리 15개. 기준일은 결과가 매번 같도록 '2026-12-22'로 고정했다.
PRAGMA foreign_keys = ON;

-- [Q01] 기본 조회: 가격이 20000원 이상인 책을 비싼 순으로 확인
SELECT title, author, price
FROM book
WHERE price >= 20000
ORDER BY price DESC, title;

-- [Q02] 기본 조회: 가장 최근에 가입한 회원 3명 확인
SELECT name, joined_at
FROM member
ORDER BY joined_at DESC
LIMIT 3;

-- [Q03] 기본 조회: 아직 반납되지 않은 대여 기록 확인
SELECT id, member_id, book_id, due_at
FROM rental
WHERE returned_at IS NULL
ORDER BY due_at;

-- [Q04] 기본 조회: 최근 30일(2026-11-22 ~ 2026-12-22) 대여 기록 확인
SELECT id, member_id, book_id, rented_at
FROM rental
WHERE rented_at BETWEEN '2026-11-22' AND '2026-12-22'
ORDER BY rented_at DESC;

-- [Q05] INNER JOIN: 대여 중인 책을 누가 빌려갔는지 확인
SELECT m.name, b.title, r.due_at
FROM rental r
INNER JOIN member m ON m.id = r.member_id
INNER JOIN book b ON b.id = r.book_id
WHERE r.returned_at IS NULL
ORDER BY r.due_at;

-- [Q06] INNER JOIN: 책마다 카테고리 이름을 붙여서 확인
SELECT b.title, c.name AS category
FROM book b
INNER JOIN category c ON c.id = b.category_id
ORDER BY c.name, b.title;

-- [Q07] LEFT JOIN: 한 번도 대여되지 않은 책 확인
SELECT b.id, b.title
FROM book b
LEFT JOIN rental r ON r.book_id = b.id
WHERE r.id IS NULL
ORDER BY b.id;

-- [Q08] INNER JOIN: 반납 예정일보다 늦게 반납한 기록 확인
SELECT m.name, b.title, r.due_at, r.returned_at
FROM rental r
INNER JOIN member m ON m.id = r.member_id
INNER JOIN book b ON b.id = r.book_id
WHERE r.returned_at > r.due_at
ORDER BY r.returned_at;

-- [Q09] 집계: 회원별 대여 횟수 확인 (대여가 없는 회원은 0)
SELECT m.name, COUNT(r.id) AS rental_count
FROM member m
LEFT JOIN rental r ON r.member_id = m.id
GROUP BY m.id, m.name
ORDER BY rental_count DESC, m.id;

-- [Q10] 집계: 카테고리별 책 권수, 평균 가격, 가격 합계 확인
SELECT c.name AS category,
       COUNT(*) AS book_count,
       ROUND(AVG(b.price), 0) AS avg_price,
       SUM(b.price) AS total_price
FROM book b
INNER JOIN category c ON c.id = b.category_id
GROUP BY c.id, c.name
ORDER BY book_count DESC, c.id;

-- [Q11] 집계: 2번 이상 대여된 인기 도서 확인
SELECT b.title, COUNT(*) AS rental_count
FROM rental r
INNER JOIN book b ON b.id = r.book_id
GROUP BY b.id, b.title
HAVING COUNT(*) >= 2
ORDER BY rental_count DESC, b.id;

-- [Q12] 서브쿼리: 대여 기록이 없는 회원 확인
SELECT id, name
FROM member
WHERE id NOT IN (SELECT member_id FROM rental)
ORDER BY id;

-- [Q13] UPDATE: 예정일이 지났는데 반납 안 된 대여를 연체로 변경하고 확인
UPDATE rental
SET status = 'overdue'
WHERE returned_at IS NULL
  AND due_at < '2026-12-22';

SELECT id, due_at, status
FROM rental
WHERE returned_at IS NULL
ORDER BY id;

-- [Q14] DELETE: 대여 기록이 없는 10번 회원을 탈퇴 처리하고 남은 회원 수 확인
SELECT COUNT(*) AS before_count FROM member;

DELETE FROM member
WHERE id = 10;

SELECT COUNT(*) AS after_count FROM member;

-- [Q15] INDEX: 회원별 대여 조회에 인덱스가 쓰이는지 확인
-- 적용 이유: rental은 계속 쌓이는 테이블이고 member_id로 찾거나 조인하는 일이 많다.
CREATE INDEX idx_rental_member_id ON rental (member_id);

-- SQLite 전용: EXPLAIN QUERY PLAN
EXPLAIN QUERY PLAN
SELECT * FROM rental WHERE member_id = 1;
