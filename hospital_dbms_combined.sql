-- ============================================================================
-- HOSPITAL PATIENT AND APPOINTMENT MANAGEMENT SYSTEM
-- Combined SQL script: Phase 2 (DDL) + Phase 3 (data, queries) + Phase 4 (stored programs)
-- Student : Abhiraj Singh | Roll No.: 2510992712 | Course: AIML
-- Target  : MySQL 8.0.16+ (CHECK constraints are enforced from 8.0.16)
--
-- HOW TO RUN (VS Code terminal, most reliable because of DELIMITER):
--   mysql -u root -p < hospital_dbms_combined.sql
--
-- WARNING: Section 0 drops and recreates the HospitalManagement database.
--          Remove the DROP line if you want to keep existing data.
-- ============================================================================


-- ============================================================================
-- SECTION 0 : DATABASE
-- ============================================================================
DROP DATABASE IF EXISTS HospitalManagement;
CREATE DATABASE HospitalManagement;
USE HospitalManagement;


-- ============================================================================
-- SECTION 1 : PHASE 2 / 3 - TABLE CREATION (DDL)
-- ============================================================================

CREATE TABLE Patient (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name       VARCHAR(100) NOT NULL,
    Gender     VARCHAR(20)  NOT NULL,
    Phone      VARCHAR(20)  NOT NULL,
    Address    VARCHAR(255) NULL,
    DOB        DATE         NOT NULL
);

CREATE TABLE Department (
    Department_ID   INT AUTO_INCREMENT PRIMARY KEY,
    Department_Name VARCHAR(100) NOT NULL UNIQUE,
    Floor_Number    INT NULL,
    CONSTRAINT chk_department_floor
        CHECK (Floor_Number IS NULL OR Floor_Number >= 0)
);

CREATE TABLE Doctor (
    Doctor_ID     INT AUTO_INCREMENT PRIMARY KEY,
    Name          VARCHAR(100) NOT NULL,
    Phone         VARCHAR(20)  NOT NULL,
    Department_ID INT NOT NULL,
    Availability  VARCHAR(100) NULL,
    CONSTRAINT fk_doctor_department
        FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

CREATE TABLE Doctor_Specialization (
    Doctor_ID      INT NOT NULL,
    Specialization VARCHAR(100) NOT NULL,
    PRIMARY KEY (Doctor_ID, Specialization),
    CONSTRAINT fk_specialization_doctor
        FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Receptionist (
    Receptionist_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name            VARCHAR(100) NOT NULL,
    Phone           VARCHAR(20)  NOT NULL,
    Shift           VARCHAR(30)  NOT NULL
);

CREATE TABLE Appointment (
    Appointment_ID   INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID       INT NOT NULL,
    Doctor_ID        INT NOT NULL,
    Receptionist_ID  INT NULL,
    Appointment_Date DATE NOT NULL,
    Appointment_Time TIME NOT NULL,
    Status           VARCHAR(15) NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT chk_appointment_status
        CHECK (Status IN ('Scheduled', 'Completed', 'Cancelled')),
    CONSTRAINT uq_patient_doctor_slot
        UNIQUE (Patient_ID, Doctor_ID, Appointment_Date, Appointment_Time),
    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    CONSTRAINT fk_appointment_doctor
        FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    CONSTRAINT fk_appointment_receptionist
        FOREIGN KEY (Receptionist_ID) REFERENCES Receptionist(Receptionist_ID)
);

CREATE TABLE Medical_Record (
    Record_ID      INT AUTO_INCREMENT PRIMARY KEY,
    Appointment_ID INT NOT NULL UNIQUE,
    Diagnosis      TEXT NOT NULL,
    Prescription   TEXT NULL,
    Visit_Date     DATE NOT NULL,
    CONSTRAINT fk_record_appointment
        FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID)
);

CREATE TABLE Schedule (
    Schedule_ID INT AUTO_INCREMENT PRIMARY KEY,
    Doctor_ID   INT NOT NULL,
    Day         VARCHAR(10) NOT NULL,
    Start_Time  TIME NOT NULL,
    End_Time    TIME NOT NULL,
    CONSTRAINT chk_schedule_day
        CHECK (Day IN ('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')),
    CONSTRAINT chk_schedule_time
        CHECK (End_Time > Start_Time),
    CONSTRAINT fk_schedule_doctor
        FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);


-- ============================================================================
-- SECTION 2 : PHASE 4 - SUPPORT TABLES
-- ============================================================================

CREATE TABLE Daily_Appointment_Report (
    Report_ID        INT AUTO_INCREMENT PRIMARY KEY,
    Run_Date         DATE        NOT NULL,
    Appointment_Date DATE        NOT NULL,
    Appointment_ID   INT         NOT NULL,
    Patient_Name     VARCHAR(100) NOT NULL,
    Doctor_Name      VARCHAR(100) NOT NULL,
    Appointment_Time TIME        NOT NULL,
    Status           VARCHAR(15) NOT NULL,
    Generated_At     TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Doctor_Workload_Report (
    Report_ID          INT AUTO_INCREMENT PRIMARY KEY,
    Run_Date           DATE         NOT NULL,
    Doctor_ID          INT          NOT NULL,
    Doctor_Name        VARCHAR(100) NOT NULL,
    From_Date          DATE         NOT NULL,
    To_Date            DATE         NOT NULL,
    Total_Appointments INT          NOT NULL,
    Generated_At       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Appointment_Audit (
    Audit_ID       INT AUTO_INCREMENT PRIMARY KEY,
    Appointment_ID INT         NOT NULL,
    Old_Status     VARCHAR(15) NOT NULL,
    New_Status     VARCHAR(15) NOT NULL,
    Changed_At     TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_appointment
        FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID)
);


-- ============================================================================
-- SECTION 3 : PHASE 3 - SAMPLE DATA
-- (Auto-increment IDs below assume the tables are empty, as in a fresh run.)
-- ============================================================================

INSERT INTO Department (Department_Name, Floor_Number) VALUES
('Cardiology', 2),
('Neurology', 3),
('Orthopedics', 1);

INSERT INTO Patient (Name, Gender, Phone, Address, DOB) VALUES
('Aarav Sharma', 'Male',   '9876501001', 'Sector 15, Chandigarh', '1998-04-12'),
('Meera Kapoor', 'Female', '9876501002', 'Model Town, Patiala',   '2001-09-23'),
('Kabir Verma',  'Male',   '9876501003', 'Civil Lines, Patiala',  '1989-01-05');

INSERT INTO Doctor (Name, Phone, Department_ID, Availability) VALUES
('Dr. Riya Mehta',  '9876502001', 1, 'Weekdays'),
('Dr. Arjun Sethi', '9876502002', 2, 'Monday to Saturday'),
('Dr. Neha Gill',   '9876502003', 3, 'Weekdays');

INSERT INTO Doctor_Specialization (Doctor_ID, Specialization) VALUES
(1, 'Interventional Cardiology'),
(1, 'Heart Failure'),
(2, 'Neurology'),
(3, 'Orthopedic Surgery');

INSERT INTO Receptionist (Name, Phone, Shift) VALUES
('Simran Kaur',    '9876503001', 'Morning'),
('Rohit Malhotra', '9876503002', 'Evening');

INSERT INTO Appointment
    (Patient_ID, Doctor_ID, Receptionist_ID, Appointment_Date, Appointment_Time, Status)
VALUES
(1, 1, 1,    '2026-12-12', '10:00:00', 'Completed'),
(2, 2, 2,    '2026-12-13', '11:30:00', 'Scheduled'),
(3, 3, NULL, '2026-12-14', '09:30:00', 'Cancelled');

-- Trigger 1 is created later, so this insert is inserted before the triggers exist.
-- Appointment 1 is Completed, so the data is consistent with the business rule.
INSERT INTO Medical_Record (Appointment_ID, Diagnosis, Prescription, Visit_Date) VALUES
(1, 'Mild hypertension; follow-up advised', 'As prescribed by the doctor', '2026-12-12');

INSERT INTO Schedule (Doctor_ID, Day, Start_Time, End_Time) VALUES
(1, 'Monday',    '09:00:00', '13:00:00'),
(1, 'Wednesday', '10:00:00', '14:00:00'),
(2, 'Tuesday',   '10:00:00', '16:00:00'),
(3, 'Friday',    '09:00:00', '12:00:00');


-- ============================================================================
-- SECTION 4 : PHASE 4 - STORED PROGRAMS
-- DELIMITER is a mysql client command. Run this file with the mysql CLI,
-- or with an extension that supports DELIMITER (see the usage guide).
-- ============================================================================

DELIMITER //

-- ---------------------------------------------------------------------------
-- CURSOR PROGRAM 1 : Daily Appointment Report
-- ---------------------------------------------------------------------------
CREATE PROCEDURE cursor_daily_appointment_report(
    IN  p_date           DATE,
    OUT p_rows_processed INT
)
BEGIN
    DECLARE v_done    INT DEFAULT 0;
    DECLARE v_appt_id INT;
    DECLARE v_patient VARCHAR(100);
    DECLARE v_doctor  VARCHAR(100);
    DECLARE v_time    TIME;
    DECLARE v_status  VARCHAR(15);

    DECLARE cur_appointments CURSOR FOR
        SELECT a.Appointment_ID, p.Name, d.Name, a.Appointment_Time, a.Status
        FROM Appointment a
        JOIN Patient p ON a.Patient_ID = p.Patient_ID
        JOIN Doctor  d ON a.Doctor_ID  = d.Doctor_ID
        WHERE a.Appointment_Date = p_date
        ORDER BY a.Appointment_Time;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_rows_processed = 0;
    START TRANSACTION;

    OPEN cur_appointments;
    read_loop: LOOP
        FETCH cur_appointments INTO v_appt_id, v_patient, v_doctor, v_time, v_status;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO Daily_Appointment_Report
            (Run_Date, Appointment_Date, Appointment_ID, Patient_Name,
             Doctor_Name, Appointment_Time, Status)
        VALUES
            (CURDATE(), p_date, v_appt_id, v_patient, v_doctor, v_time, v_status);

        SET p_rows_processed = p_rows_processed + 1;
    END LOOP;
    CLOSE cur_appointments;

    COMMIT;
END//

-- ---------------------------------------------------------------------------
-- CURSOR PROGRAM 2 : Doctor Workload Report
-- ---------------------------------------------------------------------------
CREATE PROCEDURE cursor_doctor_workload_report(
    IN  p_from           DATE,
    IN  p_to             DATE,
    OUT p_doctors_processed INT
)
BEGIN
    DECLARE v_done      INT DEFAULT 0;
    DECLARE v_doctor_id INT;
    DECLARE v_name      VARCHAR(100);
    DECLARE v_count     INT;

    DECLARE cur_doctors CURSOR FOR
        SELECT Doctor_ID, Name FROM Doctor ORDER BY Doctor_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_doctors_processed = 0;

    IF p_from IS NULL OR p_to IS NULL OR p_from > p_to THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid date range: dates must be non-NULL and From <= To';
    END IF;

    START TRANSACTION;

    OPEN cur_doctors;
    doctor_loop: LOOP
        FETCH cur_doctors INTO v_doctor_id, v_name;
        IF v_done = 1 THEN
            LEAVE doctor_loop;
        END IF;

        SELECT COUNT(*) INTO v_count
        FROM Appointment
        WHERE Doctor_ID = v_doctor_id
          AND Appointment_Date BETWEEN p_from AND p_to;

        INSERT INTO Doctor_Workload_Report
            (Run_Date, Doctor_ID, Doctor_Name, From_Date, To_Date, Total_Appointments)
        VALUES
            (CURDATE(), v_doctor_id, v_name, p_from, p_to, v_count);

        SET p_doctors_processed = p_doctors_processed + 1;
    END LOOP;
    CLOSE cur_doctors;

    COMMIT;
END//

-- ---------------------------------------------------------------------------
-- STORED PROCEDURE 1 : Book Appointment
-- ---------------------------------------------------------------------------
CREATE PROCEDURE sp_book_appointment(
    IN  p_patient_id          INT,
    IN  p_doctor_id           INT,
    IN  p_receptionist_id     INT,
    IN  p_date                DATE,
    IN  p_time                TIME,
    OUT p_new_appointment_id  INT,
    OUT p_message             VARCHAR(255)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        SET p_new_appointment_id = NULL;
        SET p_message = 'Duplicate booking: this patient already has this doctor at that date and time.';
    END;

    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        SET p_new_appointment_id = NULL;
        SET p_message = 'Foreign key failure: patient, doctor or receptionist does not exist.';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_new_appointment_id = NULL;
        SET p_message = 'Booking failed because of a database error.';
    END;

    SET p_new_appointment_id = NULL;

    IF p_patient_id IS NULL OR p_doctor_id IS NULL OR p_date IS NULL OR p_time IS NULL THEN
        SET p_message = 'Patient, doctor, date and time are required.';
    ELSE
        SELECT COUNT(*) INTO v_exists FROM Patient WHERE Patient_ID = p_patient_id;
        IF v_exists = 0 THEN
            SET p_message = 'Patient ID not found.';
        ELSE
            SELECT COUNT(*) INTO v_exists FROM Doctor WHERE Doctor_ID = p_doctor_id;
            IF v_exists = 0 THEN
                SET p_message = 'Doctor ID not found.';
            ELSE
                INSERT INTO Appointment
                    (Patient_ID, Doctor_ID, Receptionist_ID, Appointment_Date,
                     Appointment_Time, Status)
                VALUES
                    (p_patient_id, p_doctor_id, p_receptionist_id, p_date,
                     p_time, 'Scheduled');

                SET p_new_appointment_id = LAST_INSERT_ID();
                SET p_message = 'Appointment booked successfully.';
            END IF;
        END IF;
    END IF;
END//

-- ---------------------------------------------------------------------------
-- STORED PROCEDURE 2 : Complete Appointment
-- ---------------------------------------------------------------------------
CREATE PROCEDURE sp_complete_appointment(
    IN  p_appointment_id INT,
    OUT p_message        VARCHAR(255)
)
BEGIN
    DECLARE v_found  INT DEFAULT 1;
    DECLARE v_status VARCHAR(15);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Could not complete the appointment because of a database error.';
    END;

    START TRANSACTION;

    SELECT Status INTO v_status
    FROM Appointment
    WHERE Appointment_ID = p_appointment_id
    FOR UPDATE;

    IF v_found = 0 THEN
        ROLLBACK;
        SET p_message = 'Appointment ID not found.';
    ELSEIF v_status = 'Cancelled' THEN
        ROLLBACK;
        SET p_message = 'Cancelled appointments cannot be completed.';
    ELSEIF v_status = 'Completed' THEN
        ROLLBACK;
        SET p_message = 'Appointment is already completed.';
    ELSE
        UPDATE Appointment
        SET Status = 'Completed'
        WHERE Appointment_ID = p_appointment_id;
        COMMIT;
        SET p_message = 'Appointment marked as Completed.';
    END IF;
END//

-- ---------------------------------------------------------------------------
-- FUNCTION 1 : Calculate Patient Age
-- ---------------------------------------------------------------------------
CREATE FUNCTION fn_patient_age(p_patient_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_dob   DATE;
    DECLARE v_found INT DEFAULT 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;

    SELECT DOB INTO v_dob FROM Patient WHERE Patient_ID = p_patient_id;

    IF v_found = 0 THEN
        RETURN NULL;
    END IF;

    RETURN TIMESTAMPDIFF(YEAR, v_dob, CURDATE());
END//

-- ---------------------------------------------------------------------------
-- FUNCTION 2 : Count Doctor Appointments
-- ---------------------------------------------------------------------------
CREATE FUNCTION fn_doctor_appointment_count(p_doctor_id INT, p_from DATE, p_to DATE)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_count  INT DEFAULT 0;
    DECLARE v_doctor INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN -1;

    IF p_doctor_id IS NULL OR p_from IS NULL OR p_to IS NULL OR p_from > p_to THEN
        RETURN -1;
    END IF;

    SELECT COUNT(*) INTO v_doctor FROM Doctor WHERE Doctor_ID = p_doctor_id;
    IF v_doctor = 0 THEN
        RETURN -1;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM Appointment
    WHERE Doctor_ID = p_doctor_id
      AND Appointment_Date BETWEEN p_from AND p_to;

    RETURN v_count;
END//

-- ---------------------------------------------------------------------------
-- TRIGGER 1 : Medical record only for a Completed appointment
-- ---------------------------------------------------------------------------
CREATE TRIGGER trg_medical_record_completed_appointment
BEFORE INSERT ON Medical_Record
FOR EACH ROW
BEGIN
    DECLARE v_found  INT DEFAULT 1;
    DECLARE v_status VARCHAR(15);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

    SELECT Status INTO v_status
    FROM Appointment
    WHERE Appointment_ID = NEW.Appointment_ID;

    IF v_found = 0 OR v_status <> 'Completed' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Medical record can only be created for a completed appointment';
    END IF;
END//

-- ---------------------------------------------------------------------------
-- TRIGGER 2 : Appointment status audit
-- ---------------------------------------------------------------------------
CREATE TRIGGER trg_appointment_status_audit
AFTER UPDATE ON Appointment
FOR EACH ROW
BEGIN
    IF OLD.Status <> NEW.Status THEN
        INSERT INTO Appointment_Audit (Appointment_ID, Old_Status, New_Status)
        VALUES (OLD.Appointment_ID, OLD.Status, NEW.Status);
    END IF;
END//

DELIMITER ;


-- ============================================================================
-- SECTION 5 : PHASE 3 - VERIFICATION QUERIES
-- ============================================================================

SHOW TABLES;

SELECT * FROM Patient;
SELECT * FROM Department;
SELECT * FROM Doctor;
SELECT * FROM Doctor_Specialization;
SELECT * FROM Receptionist;
SELECT * FROM Appointment;
SELECT * FROM Medical_Record;
SELECT * FROM Schedule;

-- Appointment report with patient, doctor, department and receptionist
SELECT a.Appointment_ID, p.Name AS Patient_Name, d.Name AS Doctor_Name,
       dep.Department_Name, r.Name AS Receptionist_Name,
       a.Appointment_Date, a.Appointment_Time, a.Status
FROM Appointment a
JOIN Patient p      ON a.Patient_ID = p.Patient_ID
JOIN Doctor d       ON a.Doctor_ID = d.Doctor_ID
JOIN Department dep ON d.Department_ID = dep.Department_ID
LEFT JOIN Receptionist r ON a.Receptionist_ID = r.Receptionist_ID
ORDER BY a.Appointment_Date, a.Appointment_Time;

-- Medical history with patient and doctor
SELECT mr.Record_ID, p.Name AS Patient_Name, d.Name AS Doctor_Name,
       mr.Diagnosis, mr.Prescription, mr.Visit_Date
FROM Medical_Record mr
JOIN Appointment a ON mr.Appointment_ID = a.Appointment_ID
JOIN Patient p     ON a.Patient_ID = p.Patient_ID
JOIN Doctor d      ON a.Doctor_ID = d.Doctor_ID;

-- Doctors with departments and specializations
SELECT d.Doctor_ID, d.Name AS Doctor_Name, dep.Department_Name, ds.Specialization
FROM Doctor d
JOIN Department dep ON d.Department_ID = dep.Department_ID
LEFT JOIN Doctor_Specialization ds ON d.Doctor_ID = ds.Doctor_ID
ORDER BY d.Doctor_ID, ds.Specialization;

-- Doctor schedules
SELECT d.Name AS Doctor_Name, s.Day, s.Start_Time, s.End_Time
FROM Schedule s
JOIN Doctor d ON s.Doctor_ID = d.Doctor_ID
ORDER BY d.Doctor_ID, s.Day;


-- ============================================================================
-- SECTION 6 : PHASE 4 - DEMONSTRATIONS (these run without errors)
-- ============================================================================

-- Functions
SELECT Patient_ID, Name, fn_patient_age(Patient_ID) AS Age FROM Patient;
SELECT fn_doctor_appointment_count(1, '2026-01-01', '2026-12-31') AS Doctor_Appointment_Count;

-- Procedure 1: book an appointment
CALL sp_book_appointment(1, 1, 1, '2026-12-28', '12:00:00', @new_id, @booking_message);
SELECT @new_id AS New_Appointment_ID, @booking_message AS Message;

-- Procedure 2: complete that new appointment (fires Trigger 2 -> audit row)
CALL sp_complete_appointment(@new_id, @completion_message);
SELECT @completion_message AS Message;

-- Trigger 2: cancel appointment 2 and view the audit trail
UPDATE Appointment SET Status = 'Cancelled' WHERE Appointment_ID = 2;
SELECT * FROM Appointment_Audit ORDER BY Audit_ID DESC;

-- Cursor 1: daily appointment report
CALL cursor_daily_appointment_report('2026-12-12', @daily_rows);
SELECT @daily_rows AS Rows_Processed;
SELECT * FROM Daily_Appointment_Report;

-- Cursor 2: doctor workload report
CALL cursor_doctor_workload_report('2026-01-01', '2026-12-31', @doctor_rows);
SELECT @doctor_rows AS Doctors_Processed;
SELECT * FROM Doctor_Workload_Report;


-- ============================================================================
-- SECTION 7 : NEGATIVE TESTS (each one FAILS ON PURPOSE)
-- Commented out so the script does not stop. Select ONE statement at a time,
-- uncomment it and run it alone to capture your screenshot.
-- ============================================================================

-- Invalid status (CHECK constraint):
-- INSERT INTO Appointment (Patient_ID, Doctor_ID, Appointment_Date, Appointment_Time, Status)
-- VALUES (1, 1, '2026-12-20', '12:00:00', 'Waiting');

-- Duplicate booking (UNIQUE constraint):
-- INSERT INTO Appointment (Patient_ID, Doctor_ID, Appointment_Date, Appointment_Time, Status)
-- VALUES (1, 1, '2026-12-12', '10:00:00', 'Scheduled');

-- Foreign key failure:
-- INSERT INTO Appointment (Patient_ID, Doctor_ID, Appointment_Date, Appointment_Time, Status)
-- VALUES (999999, 1, '2026-12-21', '10:00:00', 'Scheduled');

-- Trigger 1: record for a non-completed appointment (appointment 3 is Cancelled):
-- INSERT INTO Medical_Record (Appointment_ID, Diagnosis, Visit_Date)
-- VALUES (3, 'Test diagnosis', '2026-12-14');

-- Duplicate-booking handling inside the procedure (returns a message, no crash):
-- CALL sp_book_appointment(1, 1, 1, '2026-12-12', '10:00:00', @id, @msg);
-- SELECT @id, @msg;

-- Invalid date range for Cursor 2 (raises SQLSTATE 45000):
-- CALL cursor_doctor_workload_report('2026-12-31', '2026-01-01', @n);
-- ============================================================================
-- END OF SCRIPT
-- ============================================================================
