------------------------------------------------------------------------------
-- This is the template for your COMP5320 Assessment 3 submission.
-- Please leave the overall structure and order of queries unchanged.
-- You can freely add queries as you need, but please place them in the
-- corresponding sections.
--
-- Do not remove any comments.
--
-------------------------------------------------------------------------------
-- The following lines make sure you can rerun this whole script as often
-- as you want.
DROP TABLE IF EXISTS PE_Cover_Coach;
DROP TABLE IF EXISTS PE_Cover;
DROP TABLE IF EXISTS Class_Coach;
DROP TABLE IF EXISTS Class_Booking;
DROP TABLE IF EXISTS Class;
DROP TABLE IF EXISTS Child;
DROP TABLE IF EXISTS Individual_Account;
DROP TABLE IF EXISTS School_Account;
DROP TABLE IF EXISTS Coach;
DROP TABLE IF EXISTS AI_Use;


-------------------------------------------------------------------------------
-- Task 1: Create Tables and Insert Data
-------------------------------------------------------------------------------
CREATE TABLE Coach (
    staff_id            SERIAL PRIMARY KEY,
    first_name          VARCHAR(50) NOT NULL,
    surname             VARCHAR(50) NOT NULL,
    dob                 DATE NOT NULL CHECK (dob < start_date - INTERVAL '18 years'),
    address             VARCHAR(255) NOT NULL,
    email_address       VARCHAR(100) NOT NULL UNIQUE CHECK (email_address LIKE '%@%'),
    contact_no          VARCHAR(15) NOT NULL,
    specialism          VARCHAR(100) NOT NULL,
    dbs_check           BOOLEAN NOT NULL,
    nin                 VARCHAR(20) NOT NULL UNIQUE,
    hourly_rate         MONEY NOT NULL,
    work_adjustments    TEXT,
    start_date          DATE NOT NULL DEFAULT CURRENT_DATE CHECK (start_date <= end_date),
    end_date            DATE
);

CREATE TABLE Individual_Account (
    account_no          SERIAL PRIMARY KEY,
    first_name          VARCHAR(50) NOT NULL,
    surname             VARCHAR(50) NOT NULL,
    email_address       VARCHAR(100) NOT NULL UNIQUE CHECK (email_address LIKE '%@%'),
    password            TEXT NOT NULL CHECK(LENGTH(password) >= 8),
    contact_number      VARCHAR(15) NOT NULL,
    card_details        TEXT NOT NULL,
    registration_date   DATE NOT NULL,
    is_active           BOOLEAN NOT NULL
);

CREATE TABLE School_Account (
    account_no          SERIAL PRIMARY KEY,
    school_name         VARCHAR(255)    NOT NULL,
    email_address       VARCHAR(100) NOT NULL UNIQUE CHECK (email_address LIKE '%@%'),
    password            TEXT NOT NULL CHECK(LENGTH(password) >= 8),
    contact_number      VARCHAR(15) NOT NULL,
    address             VARCHAR(255) NOT NULL,
    contact_name        VARCHAR(50) NOT NULL,
    additional_notes    TEXT,
    registration_date   DATE NOT NULL,
    is_active           BOOLEAN NOT NULL
);

CREATE TABLE Child (
    child_id            SERIAL PRIMARY KEY,
    account_no          INT NOT NULL,
    child_name          VARCHAR(50) NOT NULL,
    dob                 DATE NOT NULL CHECK(dob < CURRENT_DATE),
    medical_conditions  TEXT,
    FOREIGN KEY (account_no) REFERENCES Individual_Account (account_no)
);


CREATE TABLE Class (
    class_id            SERIAL PRIMARY KEY,
    class_title         VARCHAR(255) NOT NULL,
    location            VARCHAR(255) NOT NULL,
    start_date          DATE NOT NULL CHECK (start_date <= finish_date),
    finish_date         DATE NOT NULL,
    weekday             INT NOT NULL CHECK (weekday >=1 AND weekday <= 7),
    start_time          TIME NOT NULL CHECK (start_time < finish_time),
    finish_time         TIME NOT NULL,
    key_stage           VARCHAR(3) NOT NULL CHECK(key_stage IN ('KS1', 'KS2', 'KS3', 'KS4', 'KS5')),
    max_size            INT NOT NULL CHECK(max_size >= 10 AND max_size <= 50),
    price_per_child     MONEY NOT NULL
);

CREATE TABLE Class_Coach (
    class_id            INT NOT NULL,
    staff_id            INT NOT NULL,
    PRIMARY KEY (class_id, staff_id),
    FOREIGN KEY (class_id) REFERENCES Class (class_id),
    FOREIGN KEY (staff_id) REFERENCES Coach (staff_id)
);

CREATE TABLE Class_Booking (
    booking_no          SERIAL PRIMARY KEY,
    class_id            INT NOT NULL,
    child_id            INT NOT NULL,
    booking_date_time   TIMESTAMP NOT NULL,
    status              VARCHAR(50) NOT NULL CHECK(status IN ('confirmed', 'waiting list', 'cancelled')),
    assessment_grade    VARCHAR(50) CHECK(assessment_grade IN ('NULL', 'above expected level', 'at expected level', 'working towards expected level')),
    additional_notes    TEXT,
    FOREIGN KEY (class_id) REFERENCES Class (class_id),
    FOREIGN KEY (child_id) REFERENCES Child (child_id)
);

CREATE TABLE PE_Cover (
    request_id          SERIAL PRIMARY KEY,
    account_no          INT NOT NULL,
    sport               VARCHAR(255) NOT NULL,
    from_date           DATE NOT NULL CHECK(from_date <= to_date),
    to_date             DATE NOT NULL,
    weekday             INT NOT NULL CHECK(weekday >= 1 AND weekday <= 7),
    hours_per_day       INT NOT NULL,
    year_group          INT NOT NULL CHECK(year_group >=1 AND year_group <= 13),
    class_size          INT NOT NULL,
    school_contact      VARCHAR(255) NOT NULL,
    additional_notes    TEXT,
    price               MONEY NOT NULL,
    FOREIGN KEY (account_no) REFERENCES School_Account (account_no)
);


CREATE TABLE PE_Cover_Coach (
    request_id          INT NOT NULL,
    staff_id            INT NOT NULL,
    commission_rate     MONEY NOT NULL,
    PRIMARY KEY (request_id, staff_id),
    FOREIGN KEY (request_id) REFERENCES PE_Cover (request_id),
    FOREIGN KEY (staff_id) REFERENCES Coach (staff_id)
);


-- These INSERT statements add test data to the tables.
-- Do not modify them.
INSERT INTO Coach (
    staff_id, first_name, surname, dob, address, email_address, contact_no,
    specialism, dbs_check, nin, hourly_rate, work_adjustments,
    start_date, end_date) VALUES
    (1,'John', 'Taylor', '1980-01-01', '1 Example Street', 'taylor@soc-sport.co.uk', '0123456789',
     'Football', TRUE, 'AB123456C', 10.00, NULL, '2020-01-01', '2024-01-01'),
    (2, 'Jane', 'Smith', '1985-01-01', '2 Example Street', 'smith@soc-sport.co.uk', '0123456780',
     'Netball', TRUE, 'AB123456D', 10.00, NULL, '2021-01-01', '2024-01-01'),
    (3, 'Mary', 'Wallace', '1990-01-01', '3 Example Street', 'wallace@soc-sports.co.uk', '0123456781',
     'Rugby', TRUE, 'AB123456E', 10.00, NULL, '2022-01-01', '2024-01-01'),
    (4, 'Tom', 'Anderson-Steward', '1995-01-01', '4 Example Street', 'anderson@soc-sports.co.uk', '0123456782',
     'Hockey', TRUE, 'AB123456F', 10.00, NULL, '2023-01-01', '2024-01-01');

INSERT INTO Individual_Account (
    account_no, first_name, surname, email_address, password, contact_number,
    card_details, registration_date, is_active)
VALUES
    (1, 'Alice', 'Smith', 'alice.smith@email.co.uk', 'password', '0123456789',  '1234 5678 9012 3456', '2020-01-01', TRUE),
    (2, 'Bob', 'Jones', 'bobby.j@email.co.uk', 'password', '0123456780', '1234 5678 9012 3457', '2021-01-01', TRUE),
    (3, 'Charles', 'Brown', 'cbrown@email.co.uk', 'password', '0123456781', '1234 5678 9012 3458', '2022-01-01', TRUE);

INSERT INTO School_Account (
    account_no, school_name, email_address, password, contact_number, address,
    contact_name, additional_notes, registration_date, is_active)
VALUES
    (1, 'Primary School', 'contact@primary.ac.uk', 'password', '0123456789', '123 Example Street', 'Mrs. Smith', NULL, '2020-01-01', TRUE),
    (2, 'Grammar School', 'contact@grammar.ac.uk', 'password', '0123456780', '456 Example Street', 'Mr. Jones', NULL, '2021-01-01', TRUE),
    (3, 'Secondary School', 'contact@secondary.ac.uk', 'password', '0123456781', '789 Example Street', 'Mrs. Brown', 'students arrive normally 5min past the hour', '2022-01-01', TRUE);

INSERT INTO Child (
    child_id, account_no, child_name, dob, medical_conditions)
VALUES
    (1, 1, 'Charlie', '2010-01-01', NULL),
    (2, 1, 'Marta', '2012-01-01', NULL),
    (3, 2, 'Edward', '2014-01-01', NULL),
    (4, 3, 'Lisa', '2016-01-01', NULL);

INSERT INTO Class (
    class_id, class_title, location, start_date, finish_date, weekday,
    start_time, finish_time, key_stage, max_size, price_per_child)
VALUES
    (1, 'Football', 'Field 1', '2025-01-01', '2025-12-31', 1, '09:00:00', '10:00:00', 'KS2', 20, 5.00),
    (2, 'Netball', 'Court 1', '2025-01-01', '2025-12-31', 2, '10:00:00', '11:00:00', 'KS3', 20, 5.00),
    (3, 'Rugby', 'Field 2', '2025-01-01', '2025-12-31', 3, '11:00:00', '12:00:00', 'KS4', 20, 5.00),
    (4, 'Hockey', 'Field 3', '2025-01-01', '2025-12-31', 4, '12:00:00', '13:00:00', 'KS5', 20, 5.00);

INSERT INTO Class_Coach (
    class_id, staff_id) VALUES
    (1, 1),
    (2, 2),
    (3, 3),
    (4, 4);

INSERT INTO Class_Booking (
    booking_no, class_id, child_id, booking_date_time, status, assessment_grade,
    additional_notes) VALUES
    (1, 1, 1, '2025-01-01 09:00:00', 'confirmed', 'above expected level', NULL),
    (2, 2, 2, '2025-01-02 10:00:00', 'waiting list', 'at expected level', NULL),
    (3, 3, 3, '2025-01-03 11:00:00', 'cancelled', 'working towards expected level', NULL),
    (4, 4, 4, '2025-01-04 12:00:00', 'confirmed', NULL, NULL);

INSERT INTO PE_Cover (
    request_id, account_no, sport, from_date, to_date, weekday,
    hours_per_day, year_group, class_size, school_contact,
    additional_notes, price) VALUES
    (1, 1, 'Football', '2025-01-01', '2025-12-31', 1, 2, 6, 20,
     'Mrs. Smith', NULL, 4000.00),
    (2, 2, 'Netball', '2025-01-01', '2025-12-31', 2, 2, 7, 30,
     'Mr. Jones', NULL, 7000.00),
    (3, 3, 'Rugby', '2025-01-01', '2025-12-31', 3, 2, 8, 20,
     'Mrs. Brown', NULL, 6000.00),
    (4, 1, 'Hockey', '2025-01-01', '2025-12-31', 4, 2, 9, 20,
     'Mrs. Smith', NULL, 3000.00);

INSERT INTO PE_Cover_Coach (
    request_id, staff_id, commission_rate) VALUES
    (1, 1, 5.00),
    (2, 2, 6.00),
    (3, 3, 4.50),
    (4, 4, 3.00);



-------------------------------------------------------------------------------
-- Task 2: Query the Database
-------------------------------------------------------------------------------

-- Task 2.1 Coach Contact Details
WITH AliceChild AS (
    SELECT ch.child_id
    FROM Child ch
    JOIN Individual_Account ia ON ch.account_no = ia.account_no
    WHERE ia.first_name = 'Alice' AND ia.surname = 'Smith'
)
SELECT DISTINCT co.first_name, co.surname, co.email_address
FROM Coach co
JOIN Class_Coach cc ON co.staff_id = cc.staff_id
JOIN Class cl ON cc.class_id = cl.class_id
JOIN Class_Booking cb ON cl.class_id = cb.class_id
JOIN AliceChild ac ON cb.child_id = ac.child_id;


-- Task 2.2 Commission Rates
SELECT
    co.first_name,
    co.surname,
    pcc.commission_rate,
    pc.price,
    pc.from_date,
    pc.to_date
FROM Coach co
JOIN PE_Cover_Coach pcc ON co.staff_id = pcc.staff_id
JOIN PE_Cover pc ON pcc.request_id = pc.request_id;

-- Task 2.3 Commission in May 2025
SELECT
    co.first_name,
    co.surname,
    (pcc.commission_rate::MONEY * pc.price::NUMERIC) / 12 AS May_Commission
FROM Coach co
JOIN PE_Cover_Coach pcc ON co.staff_id = pcc.staff_id
JOIN PE_Cover pc ON pcc.request_id = pc.request_id
WHERE '2025-05-01' BETWEEN pc.from_date AND pc.to_date;

-- Task 2.4 Dashboard: Classes on Day
SELECT
    cl.class_id,
    cl.class_title,
    cl.location,
    cl.start_time,
    cl.finish_time,
    cl.key_stage
FROM Class cl
JOIN Class_Coach cc ON cl.class_id = cc.class_id
JOIN Coach co ON cc.staff_id = co.staff_id
WHERE 
    cl.start_date = '2025-01-01' AND
    co.first_name = 'Tom' AND
    co.surname = 'Anderson-Steward'
ORDER BY cl.start_time;
    
-- Task 2.5 List of Children
WITH ScheduledClasses AS (
    SELECT
        cl.class_id,
        cl.class_title,
        cl.location,
        cl.start_time,
        cl.finish_time,
        cl.key_stage
    FROM Class cl
    JOIN Class_Coach cc ON cl.class_id = cc.class_id
    JOIN Coach co ON cc.staff_id = co.staff_id
    WHERE
        cl.start_date = '2025-01-01' AND
        co.first_name = 'Tom' AND
        co.surname = 'Anderson-Steward'
)
SELECT 
    sc.class_id,
    ch.child_name,
    (ch.medical_conditions IS NOT NULL AND ch.medical_conditions <> '') AS Has_Medical_Condition
FROM
    ScheduledClasses sc
JOIN Class_Booking cb ON sc.class_id = cb.class_id
JOIN Child ch ON cb.child_id = ch.child_id
ORDER BY sc.start_time;


-- Task 2.6 PE Cover Details
SELECT 
    sa.School_Name,
    pc.sport,
    pc.price,
    pc.hours_per_day,
    pc.class_size
FROM PE_Cover pc
JOIN School_Account sa ON pc.account_no = sa.account_no;


-- Task 2.7 Low Price PE Cover
SELECT
    sa.School_Name,
    pc.sport,
    pc.price,
    pc.hours_per_day,
    pc.class_size,
    (pc.price / NULLIF(pc.class_size, 0)) AS Price_Per_Child
FROM PE_Cover pc
JOIN School_Account sa ON pc.account_no = sa.account_no
ORDER BY Price_Per_Child ASC
LIMIT 2;

-- Task 2.8 Staff Cost for PE Cover
SELECT TO_CHAR(SUM (
    (co.hourly_rate::NUMERIC * pc.hours_per_day * 52) + 
    (pc.price::NUMERIC * (pcc.commission_rate::NUMERIC / 100))
), 'FM999999999999999.00') AS total_cost
FROM Coach co
JOIN PE_Cover_Coach pcc ON co.staff_id = pcc.staff_id
JOIN PE_Cover pc ON pcc.request_id = pc.request_id
WHERE pc.from_date = '2025-01-01';

-------------------------------------------------------------------------------
-- Task 3: Declare AI Use for each subtask.
-------------------------------------------------------------------------------
CREATE TABLE AI_Use (
    task CHAR(3) PRIMARY KEY,
    iUsedAi BOOLEAN NOT NULL,
    explanation TEXT NOT NULL
);

INSERT INTO AI_Use (task, iUsedAi, explanation) VALUES
    (1, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (2.1, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (2.2, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (2.3, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (2.4, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (2.5, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (2.6, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (2.7, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (2.8, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (2.9, FALSE, 'Used moodle slides, lectures and video tutorials.'),
    (3, FALSE, 'Used moodle slides, lectures and video tutorials.');



-- The following query will help you to check whether you completed task 3.
SELECT COUNT(*) = 11 as ai_use_declared_completely FROM AI_Use;

-------------------------------------------------------------------------------
