-----2-topshiriq-----

CREATE TABLE courses (
  id serial primary key,
  name varchar(50) not null
);

create table students (
  id serial primary key,
  name varchar(50) not null
);

create table course_enrollemnts (
  id serial primary key,
  student_id int references students(id),
  course_id int references courses(id),
  grade int check (grade >= 0 and grade <= 100),
  entrolled_at date default current_date
);

insert into courses (name) values ('design'), ('backend'), ('frontend'), ('SMM');

insert into students (name) values ('Ali Valiyev'), ('Olim Toshmatov'), ('Zilola Karimova'), ('Madina Axmedova');

insert into course_enrollments (student_id, course_id, grade, entrolled_at) values 
(1, 1, 85, '2026-06-20'),
(2, 1, 98, '2026-06-21'),
(3, 1, 75, '2026-06-22');

CREATE OR REPLACE PROCEDURE count_students_in_course(
    IN p_course_id INT,
    OUT p_student_count INT
) AS $$
BEGIN
    SELECT COUNT(*) 
    INTO p_student_count
    FROM course_enrollments
    WHERE course_id = p_course_id;
END;
$$ LANGUAGE plpgsql;

DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS course_enrollments;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS courses;

----homewrok----

CREATE TABLE courses (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE students (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    birth_date DATE
);

CREATE TABLE course_enrollments (
    id SERIAL PRIMARY KEY,
    student_id INT REFERENCES students(id),
    course_id INT REFERENCES courses(id),
    grade INT CHECK (grade >= 0 AND grade <= 100),
    enrolled_at DATE DEFAULT CURRENT_DATE
);

CREATE TABLE notifications (
    id SERIAL PRIMARY KEY,
    message TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO cource (name) VALUES ('design'), ('backend'), ('frontend');

INSERT INTO students (name, birth_date) VALUES 
('Ali Valiyev', '2004-03-15'),
('Olim Toshmatov', '2005-08-22'),
('Zilola Karimova', '2003-11-05');


CREATE OR REPLACE FUNCTION trg_check_grade_decrease()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.grade < OLD.grade THEN
        INSERT INTO notifications (message)
        VALUES ('Sizning baho pastlashdi. Talaba ID: ' || NEW.student_id);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER grade_decrease_trigger
AFTER UPDATE ON course_enrollments
FOR EACH ROW
EXECUTE FUNCTION trg_check_grade_decrease();

CREATE TRIGGER grade_decrease_trigger AFTER UPDATE ON course_enrollments FOR EACH ROW EXECUTE FUNCTION trg_check_grade_decrease();

CREATE TRIGGER prevent_duplicate_enrollment_trigger BEFORE INSERT ON course_enrollments FOR EACH ROW EXECUTE FUNCTION trg_prevent_duplicate_enrollment();

CREATE OR REPLACE FUNCTION get_students_with_age()
RETURNS TABLE (
    student_id INT,
    student_name VARCHAR,
    student_age INT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        id,
        name,
        EXTRACT(YEAR FROM AGE(birth_date))::INT AS student_age
    FROM students;
END;
$$ LANGUAGE plpgsql;

UPDATE course_enrollments SET grade = 95 WHERE student_id = 2 AND course_id = 1;
UPDATE course_enrollments SET grade = 75 WHERE student_id = 2 AND course_id = 1;

SELECT * FROM notifications;