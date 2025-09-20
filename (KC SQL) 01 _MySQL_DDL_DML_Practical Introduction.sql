-- THE BEGINING OF SCRIPT --

# **** DATA DEFINITION LANGUAGE (DDL) PRACTICAL INTRODUCTION ***

-- ALL COMMANDS MUST END WITH A SEMICOLON (;)

-- Delete the KC_Not_useful_database if it is already created.
DROP DATABASE IF EXISTS KC_Not_useful_db;

-- Creating a database in MySQL If not exist
CREATE SCHEMA IF NOT EXISTS KC_Not_useful_db; -- SCHEMA OR DATABASE ARE THE SAME

-- Using the Created Database for Database Management
USE KC_Not_useful_db;

-- Creating the First Table in the Database
CREATE TABLE Not_useful_tb(
middle_name VARCHAR(50),		# can accomodate up to 50 characters
email_password VARCHAR(25),		# can accomodate up to 25 characters
marital_status VARCHAR(20),		# can accomodate up to 20 characters
atm_pin CHAR(4) NOT NULL		# allocate exactly 4 character space in the column
CONSTRAINT atm_pin CHECK (length(atm_pin) = 4) # atm_pin must contain exactly 4 characters
);

-- Taking a peep into the structure of the Created Table 
DESCRIBE Not_useful_tb;
DESC Not_useful_tb;

-- Deleting a Table in a Database (Not Recommended)
DROP TABLE IF EXISTS KC_Not_useful_tb;

-- Dropping a Database (Schema) (Not Recommended)
DROP SCHEMA IF EXISTS KC_Not_useful_db;

-- Creating a database in MySQL
DROP DATABASE IF EXISTS KC_Students_db;
CREATE DATABASE IF NOT EXISTS KC_Students_db;

-- Using the Created Database for Database Management
USE KC_Students_db;

-- Creating the First Table in the Database
CREATE TABLE Students_tb (
    ID INT UNSIGNED AUTO_INCREMENT,
    First_name VARCHAR(50) NOT NULL,
    Surname VARCHAR(50) NOT NULL,
    Class_group ENUM('Favour', 'Knowledge', 'Wisdom'),
    Gender ENUM('Male', 'Female') NULL DEFAULT 'Female',
    Town_address CHAR(20), -- Not a good design
    student_worth DECIMAL(9,2),
    Age INT NOT NULL, 	-- Poor design, but PostgreSQL has age() function
    CONSTRAINT check_Age CHECK (Age >= 10 AND Age <= 70),
    registration_date DATE NOT NULL,
    date_entered TIMESTAMP NOT NULL DEFAULT current_timestamp,
    PRIMARY KEY (ID),
    KEY Class_group (Class_group), -- For indexing
    KEY Full_name (First_name , Surname) -- Indexing
)  ENGINE=INNODB 
	DEFAULT CHARSET=UTF8MB4 
    DEFAULT COLLATE = UTF8MB4_UNICODE_CI;


-- Taking a peep into the structure of the Created Table (the same code)
DESC Students_tb;
DESCRIBE Students_tb;

-- Altering the Created table structure to add the Marital_Status Column
ALTER TABLE Students_tb
ADD Marital_Status VARCHAR(25);

-- Taking a Peep into the Altered Table Structure
DESC Students_tb;

-- Altering the Created table structure to remove the Marital_Status Column
ALTER TABLE Students_tb
DROP Marital_Status;

-- Taking a Peep to confirm the deletion of Marital_Status Column
DESC Students_tb;

-- Altering the Column City_location datatype from CHAR to VARCHAR(20)
ALTER TABLE Students_tb
MODIFY Town_address VARCHAR(50);

-- Altering the Created table structure to rename the student_worth column to Mobile_number
ALTER TABLE Students_tb
RENAME COLUMN  Student_worth TO Mobile_number;

-- Ensuring the mobile number is 11 digits and starting with zero(0)
ALTER TABLE Students_tb
MODIFY Mobile_number CHAR(11) NOT NULL
CONSTRAINT Mobile_number CHECK (length(Mobile_number) = 11 
							   AND substring(Mobile_number,1,1) = '0'); -- you can also use left(Mobile_number,1)
-- substring('07543567218',1,1) = LEFT('07543567218',1) = '0'

-- Drop the constraint on the age column before changing column name
ALTER TABLE Students_tb
DROP CONSTRAINT check_Age;

-- Taking a Peep to confirm the deletion of Marital_Status Column
DESC Students_tb;

-- Altering the Created table structure to rename the student_worth column to Mobile_number
ALTER TABLE Students_tb
RENAME COLUMN  Age TO birth_date;

-- Ensuring the birth_date is a date object
ALTER TABLE Students_tb
MODIFY birth_date DATE NOT NULL;

-- Writting a trigger to stop inserting wrong dob (Advanced)
DELIMITER $$
CREATE TRIGGER validate_age
BEFORE INSERT ON Students_tb
FOR EACH ROW
BEGIN
    IF (FLOOR(DATEDIFF(CURRENT_DATE, NEW.birth_date)/365.25) < 10 OR 
		FLOOR(DATEDIFF(CURRENT_DATE, NEW.birth_date)/365.25) > 70) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'birth_date must be between 10 and 70 years';
    END IF;
END$$
DELIMITER ;

-- DROP TRIGGER IF EXISTS validate_age;

-- Taking a Peep into the Modify Column Structure to Varchar
DESC Students_tb;

select * 
from students_tb;

-- **** DATA MANIPULATION LANGUAGE (DML) PRACTICAL INTRODUCTION ***

-- Adding the first Record into our Table
INSERT INTO Students_tb(First_name, Surname, Class_group, Gender, Town_address, Mobile_number, birth_date, registration_date)
VALUES ('Yemisi','Samuel','Favour', 'Female', 'Akure','97586746354','2006-04-19', '2022-06-21'); -- will create error until 9 = 0

INSERT INTO Students_tb(First_name, Surname, Class_group, Gender, Town_address, Mobile_number, birth_date, registration_date)
VALUES ('Yemisi', 'Samuel','Favour', 'Female', 'Akure','0758674635', '2006-04-19','2022-06-21'); -- will create error until added last digit = 4

INSERT INTO Students_tb(First_name, Surname, Class_group, Gender, Town_address, Mobile_number, birth_date, registration_date)
VALUES ('Yemisi', 'Samuel','Favour', 'Female', 'Akure','07586746354', '2019-04-19','2020-06-21'); -- Will create an error, student is 4 years old

-- Retrieving the entire records of our table
SELECT *			-- The asterisk (*) is used to extract all
FROM Students_tb;

-- Let's accidentally delete all the records in the Students_table (Not Recommended because it is not reversible)
TRUNCATE Students_tb;
-- or delelete
DELETE 
FROM Students_tb;

-- Retrieving the entire records of our table
SELECT *			-- The asterisk (*) is used to extract all
FROM Students_tb;

-- Re-inserting the first Record into our Table
INSERT INTO Students_tb(First_name, Surname, Class_group, Gender, Town_address, Mobile_number, birth_date, registration_date)
VALUES ('Yemisi', 'Samuel','Favour', 'Female', 'Akure','07586746354', '2013-04-19','2022-06-21');

-- Adding Multiple Records into our Students_table
INSERT INTO Students_tb(ID,First_name, Surname, Class_group, Gender, Town_address, Mobile_number, birth_date, registration_date)
VALUES	(DEFAULT, 'Sarah','Johnson', 2, DEFAULT,'Toronto', '08123456789', '2000-01-25','2022-06-05'),
	    (DEFAULT, 'Mary','Goodluck', 'Wisdom', DEFAULT, 'London', '09087654321', '2002-03-23','2022-06-15'),
        (DEFAULT, 'Chika', 'Williamson', 'Knowledge', 'Male', 'Manchester', '08029834475','2014-03-15', '2022-07-23'),
	    (DEFAULT, 'Nifemi', 'Joseph', 1, 'Female', 'Ado-Ekiti', '09087654321','2000-04-25', '2022-06-25'),
	    (DEFAULT, 'SmartDreamer', 'Philip', 3, 'Male', 'Manchester', '08099887766', '1995-04-09','2022-06-10'),
		(DEFAULT, 'Jesutofunmi', 'Timothy', 'Wisdom', DEFAULT, 'Owerri', '09122334455','1978-12-01', '2022-06-13'),
        (DEFAULT, 'Toyin', 'Olawunmi', 'Favour', 'Male', 'London', '08129334455','1998-09-08', '2022-05-20'),
        (DEFAULT, 'Ade', 'Umaru', 'Wisdom', 'Male', 'Glasgow', '08029338457','2014-03-08', '2022-07-02'),
	    (DEFAULT, 'Kafilat', 'Solomon', 'Knowledge', 'Female', 'Abuja', '07123456789', '1985-05-20','2022-06-01');
        
-- DQ DATA QUERYING--

-- Retrieving the entire records of our table
SELECT *
FROM Students_tb;

-- Retrieving  specific records of a student called David
SELECT first_name, 
		Town_address, 
        Mobile_number, 
        birth_date,
        FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) as 'Student_age' -- calculating the age
FROM Students_tb
WHERE first_name = 'SmartDreamer';

-- Ordering the Records by first name in reverse alphabetical order
SELECT *
FROM Students_tb
ORDER BY first_name DESC;

-- Retrieving Records of Students born before the year 2000
SELECT surname, Town_address, birth_date
from Students_tb
WHERE birth_date < '2000-01-01';

-- Retrieving the details of the oldest student
SELECT first_name, Surname, Town_address, birth_date
FROM Students_tb
ORDER BY birth_date ASC -- ASC Not necessary for ascending
LIMIT 1;

-- Retrieving the details of the oldest student (Most professional)
SELECT First_name,
		Surname,
        Town_address,
        birth_date,
        FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) as 'Student_age' -- calculating the age
FROM Students_tb
WHERE birth_date = (SELECT min(birth_date) FROM Students_tb);

-- Retrieving the details of the oldest student
SELECT First_name,
		Surname,
        Town_address,
        birth_date,
        FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) as 'Student_age' -- calculating the age
FROM Students_tb
ORDER BY FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) DESC
LIMIT 1;

-- Retrieving the details of the youngest student (professional)
SELECT First_name,
		Surname,
        Town_address,
        birth_date,
        FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) as 'Student_age' -- calculating the age
FROM Students_tb
WHERE birth_date = (SELECT max(birth_date) FROM Students_tb);

-- Retrieving the details of the youngest student 
SELECT First_name,
		Surname,
        Town_address,
        birth_date,
        FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) as 'Student_age' -- calculating the age
FROM Students_tb
ORDER BY FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25)
LIMIT 3;


-- Retrieving the students with age between 20 and 40 years
SELECT first_name, 
		Town_address, 
        birth_date,
        FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) AS Student_age
FROM Students_tb
WHERE FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) >= 20 AND FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) <=40;

-- Retrieving the students with age between 20 and 40 years
SELECT first_name, 
		Town_address, 
        birth_date,
        FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) AS Student_age
FROM Students_tb
WHERE FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) BETWEEN 20 AND 40;

--  Updating the records of a Student named Jesutofunmi
-- Always run the "START TRANSACTION" command before modifying or deleting records

START TRANSACTION;

UPDATE Students_tb
SET birth_date = '2001-04-07', Town_address = 'Benin'
WHERE first_name = 'Jesutofunmi';
-- If it throws an error, toggle the option in Edit -> Preferences -> SQL Editor ->
-- Untick the 'Safe Updates ...'  and then Click Query -> Reconnect to Server

-- Confirming the Update
SELECT *
FROM Students_tb;

-- ROLLBACK;
-- Run the "COMMIT" command to confirm the changes
COMMIT;

-- Confirming the Update
SELECT *
FROM Students_tb;

START TRANSACTION;

-- Accidentally deleting all the records
DELETE
FROM Students_tb;

-- Confirming the Accidental deletion
SELECT *
FROM Students_tb;

-- Undoing the accidental deletion
ROLLBACK;

-- Confirming the Update
SELECT *
FROM Students_tb;

-- Implement all the changes to the database
COMMIT;

-- THE END OF SCRIPT--

-- OFFICE TASK: Extract the full name, class, town, dob, mobile number
		--      and age of all the female students for scholarships into an Excel file.
-- SOLUTIONS
-- Step 1: Write the sql script to extract the information
SELECT CONCAT(First_name," ",Surname) as 'Full_Name',
        Class_group,
        Gender,
        Town_address,
        birth_date,
        Mobile_number,
        FLOOR(DATEDIFF(CURRENT_DATE, birth_date)/365.25) as 'Student_age' -- calculating the age
FROM Students_tb
WHERE gender = "Female"
ORDER BY first_name ASC;

-- Step 2: Export the query result as csv file
-- Step 3: Save the csv file as MS Excel file
