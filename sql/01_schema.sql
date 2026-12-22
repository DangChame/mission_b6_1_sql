-- 도서 대여 DB 스키마 (SQLite)
-- SQLite 전용: FK 검사는 기본이 꺼짐이라 접속할 때마다 켜야 한다.
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS rental;
DROP TABLE IF EXISTS book;
DROP TABLE IF EXISTS member;
DROP TABLE IF EXISTS category;

CREATE TABLE category (
    id   INTEGER PRIMARY KEY,
    name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE member (
    id        INTEGER PRIMARY KEY,
    name      VARCHAR(30)  NOT NULL,
    email     VARCHAR(100) NOT NULL UNIQUE,
    joined_at DATE         NOT NULL
);

-- category 1 : N book
CREATE TABLE book (
    id          INTEGER PRIMARY KEY,
    title       VARCHAR(100) NOT NULL,
    author      VARCHAR(50)  NOT NULL,
    price       INTEGER      NOT NULL CHECK (price > 0),
    category_id INTEGER      NOT NULL,
    FOREIGN KEY (category_id) REFERENCES category (id)
);

-- member 1 : N rental, book 1 : N rental
CREATE TABLE rental (
    id          INTEGER PRIMARY KEY,
    member_id   INTEGER     NOT NULL,
    book_id     INTEGER     NOT NULL,
    rented_at   DATE        NOT NULL,
    due_at      DATE        NOT NULL,
    returned_at DATE,       -- NULL이면 아직 반납 안 함
    status      VARCHAR(10) NOT NULL
                CHECK (status IN ('rented', 'returned', 'overdue')),
    FOREIGN KEY (member_id) REFERENCES member (id),
    FOREIGN KEY (book_id)   REFERENCES book (id)
);
