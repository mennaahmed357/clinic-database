-- =====================================================================
--  Mafaz Clinic Database  (MySQL 8.x, also tested on MariaDB 10.11)
--  Author : Menna Allah Ahmed
--  Content: schema, imported patient data (150 rows), sample data,
--           views / procedure for the 4 required reports.
--  Run    : mysql -u root -p < mafaz_clinic.sql
-- =====================================================================

DROP DATABASE IF EXISTS mafaz_clinic;
CREATE DATABASE mafaz_clinic CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mafaz_clinic;

-- ---------------------------------------------------------------------
-- 1) TABLES
-- ---------------------------------------------------------------------
CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE doctors (
    doctor_id     INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    full_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(15) NULL,
    CONSTRAINT fk_doctors_department
        FOREIGN KEY (department_id) REFERENCES departments(department_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE patients (
    patient_id      INT AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    phone           VARCHAR(15) NULL,          -- NULL: missing in source file
    age             TINYINT UNSIGNED NULL,     -- NULL: missing in source file
    last_visit_date DATE NULL,
    address         VARCHAR(200) NULL,         -- not in source file, to be filled by the clinic
    CONSTRAINT chk_patients_age CHECK (age IS NULL OR age <= 120)
);

CREATE TABLE appointments (
    appointment_id   INT AUTO_INCREMENT PRIMARY KEY,
    patient_id       INT NOT NULL,
    doctor_id        INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status           ENUM('Scheduled','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT fk_appointments_patient
        FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appointments_doctor
        FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    -- a doctor cannot have two appointments at the same time
    CONSTRAINT uq_doctor_slot UNIQUE (doctor_id, appointment_date, appointment_time),
    INDEX idx_appt_date (appointment_date),
    INDEX idx_appt_patient (patient_id)
);

CREATE TABLE payments (
    payment_id     INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL,
    amount         DECIMAL(10,2) NOT NULL,
    payment_date   DATE NULL,                  -- NULL while still pending
    payment_method ENUM('Cash','Visa') NULL,   -- NULL while still pending
    status         ENUM('Paid','Pending') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_payments_appointment
        FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_payments_amount CHECK (amount >= 0),
    INDEX idx_payments_status (status)
);

-- ---------------------------------------------------------------------
-- 2) LOOKUP DATA
-- ---------------------------------------------------------------------
INSERT INTO departments (name) VALUES
 ('General Medicine'), ('Pediatrics'), ('Dermatology'), ('Cardiology'), ('Dentistry');

INSERT INTO doctors (department_id, full_name, phone) VALUES
 (1, 'Dr. Hesham Fouad',   '01001234501'),
 (2, 'Dr. Nermeen Adel',   '01101234502'),
 (3, 'Dr. Laila Sabry',    '01201234503'),
 (4, 'Dr. Ayman Ragab',    '01501234504'),
 (5, 'Dr. Mai Tawfik',     '01001234505'),
 (1, 'Dr. Sameh Lotfy',    '01101234506');

-- ---------------------------------------------------------------------
-- 3) PATIENTS  (imported from the clinic's Excel file: 150 rows)
--    Missing phone / age values are stored as NULL.
-- ---------------------------------------------------------------------
INSERT INTO patients (full_name, phone, age, last_visit_date) VALUES
 ('Fatma Abdelrahman Kamel', '01019722233', 29, '2026-10-19'),
 ('Khaled Rizk Rizk', '01042301241', 4, '2026-04-12'),
 ('Laila Ibrahim Soliman', '01516655764', 65, '2025-09-23'),
 ('Mostafa Ashraf Said', '01285196458', 21, '2025-11-10'),
 ('Hassan Ashraf Mahmoud', '01093082061', 74, '2026-01-09'),
 ('Yasmin Soliman Zaki', '01250234045', 9, '2026-01-23'),
 ('Hala Shaker Mansour', '01548646352', 21, '2025-12-11'),
 ('Mostafa Shaker Rizk', '01099686414', 65, '2025-12-13'),
 ('Sara Badawy Shaker', '01519229206', 4, '2026-01-13'),
 ('Samar Zaki Farag', '01599745048', 18, '2026-07-30'),
 ('Nada Ibrahim Salem', '01227359750', 9, '2026-06-09'),
 ('Dina Kamel Ashraf', NULL, 57, '2025-11-24'),
 ('Heba Gamal Abdelrahman', '01033651543', 6, '2025-07-18'),
 ('Laila Fathy Nabil', '01210549434', 64, '2026-07-21'),
 ('Mariam Badawy Ibrahim', '01585064182', 14, '2025-07-21'),
 ('Aya Ibrahim Salem', '01038019720', 16, '2026-08-14'),
 ('Ahmed Soliman Abdelrahman', '01058802897', 79, '2026-06-27'),
 ('Tarek Taha Badawy', '01273639532', 69, '2025-07-19'),
 ('Adel Mahmoud Abdelrahman', '01055987803', 10, '2026-04-30'),
 ('Hala Taha Abdelrahman', '01080881649', 35, '2026-06-08'),
 ('Sara Gamal Ashraf', '01295421789', 55, '2026-04-08'),
 ('Amr Hegazy Shaker', '01213889649', 47, '2026-05-12'),
 ('Marwa Taha Zaki', '01258940600', 54, '2026-05-09'),
 ('Mona Salem Shaker', '01074353833', 13, '2025-10-25'),
 ('Amr Shaker Fathy', '01595341298', 69, '2026-09-01'),
 ('Karim Fathy Abdelrahman', '01030287103', 49, '2025-12-03'),
 ('Mostafa Ashraf Ashraf', '01112871813', 43, '2025-09-08'),
 ('Amr Salem Hassan', '01238558820', 45, '2026-03-06'),
 ('Reem Rizk Abdelrahman', '01057484087', 73, '2025-07-01'),
 ('Ibrahim Ashraf Abdelrahman', '01069072565', 37, '2026-07-05'),
 ('Amira Badawy Said', '01053752583', 17, '2026-03-17'),
 ('Amr Nabil Ibrahim', '01078144218', 44, '2025-12-28'),
 ('Shaimaa Hegazy Badawy', '01147203213', 34, '2025-06-09'),
 ('Tarek Ashraf Salem', '01528405872', 55, '2026-09-13'),
 ('Walid Rizk Mahmoud', '01199855030', 37, '2026-07-03'),
 ('Tarek Abdelrahman Zaki', '01122633303', 33, '2025-09-11'),
 ('Mariam Kamel Mansour', '01536272404', 13, '2025-12-15'),
 ('Eman Zaki Zaki', '01061585853', 12, '2026-08-03'),
 ('Hossam Said Mahmoud', '01246496546', 42, '2025-09-20'),
 ('Tarek Kamel Abdelrahman', '01553895707', 51, '2026-09-13'),
 ('Ramy Hassan Mahmoud', '01221239731', 47, '2026-11-15'),
 ('Mona Ashraf Rizk', '01293443625', 6, '2026-06-14'),
 ('Tarek Ibrahim Fathy', '01151874911', 58, '2025-07-02'),
 ('Tamer Nabil Taha', '01043614663', 18, '2025-06-18'),
 ('Amira Gamal Zaki', '01098358257', 74, '2025-06-26'),
 ('Adel Salem Gamal', '01236658926', 30, '2026-11-12'),
 ('Youssef Nabil Rizk', '01117435808', 54, '2026-03-23'),
 ('Hany Ibrahim Zaki', '01131143713', 30, '2025-12-25'),
 ('Eman Mansour Gamal', NULL, 41, '2025-11-01'),
 ('Khaled Shaker Nabil', '01143310074', 20, '2025-10-13'),
 ('Laila Ibrahim Kamel', '01050217813', 38, '2025-10-24'),
 ('Fatma Shaker Abdelrahman', '01293041470', 72, '2025-06-27'),
 ('Ibrahim Hegazy Hegazy', '01088391409', 20, '2025-11-22'),
 ('Hassan Kamel Zaki', '01094257475', 55, '2026-03-01'),
 ('Ahmed Zaki Mahmoud', '01098489679', 4, '2026-02-28'),
 ('Walid Salem Gamal', '01576296682', 14, '2026-05-07'),
 ('Youssef Badawy Abdelrahman', '01244083287', 11, '2025-07-21'),
 ('Omar Shaker Nabil', '01039218321', 75, '2025-08-08'),
 ('Yasmin Zaki Said', '01151832264', 58, '2026-09-09'),
 ('Mariam Zaki Nabil', '01538163874', 20, '2025-06-08'),
 ('Tarek Taha Abdelrahman', '01225123326', 71, '2026-11-01'),
 ('Karim Hassan Shaker', '01564414461', 39, '2025-11-06'),
 ('Fatma Said Mansour', '01053560039', 44, '2026-11-14'),
 ('Hany Nabil Taha', '01062734062', 67, '2025-09-14'),
 ('Ramy Ibrahim Nabil', '01016927985', 39, '2025-09-06'),
 ('Mariam Mansour Salem', '01267411315', 43, '2026-09-05'),
 ('Omar Rizk Zaki', '01196502078', 33, '2026-06-05'),
 ('Amira Rizk Mansour', '01249966263', 56, '2026-03-27'),
 ('Adel Shaker Ashraf', '01526071569', 38, '2025-07-02'),
 ('Nada Ashraf Gamal', '01554672257', 31, '2026-03-22'),
 ('Khaled Fathy Mansour', '01052854075', 29, '2026-11-06'),
 ('Salma Kamel Rizk', '01160582073', 33, '2025-11-23'),
 ('Sherif Mahmoud Nabil', '01161614871', 58, '2026-11-04'),
 ('Ibrahim Ibrahim Rizk', '01588809494', 65, '2025-08-24'),
 ('Walid Said Gamal', '01130410253', 5, '2026-10-17'),
 ('Ahmed Abdelrahman Gamal', '01096638318', 56, '2026-08-04'),
 ('Hassan Mahmoud Farag', '01162087477', 10, '2026-01-22'),
 ('Yasmin Nabil Mansour', '01173794252', 41, '2026-01-16'),
 ('Omar Hassan Salem', '01596861466', 54, '2025-11-12'),
 ('Hossam Shaker Ibrahim', '01266446184', 13, '2026-01-31'),
 ('Mariam Mahmoud Salem', '01536899085', 54, '2026-04-14'),
 ('Tarek Farag Said', '01591886009', 7, '2026-06-30'),
 ('Mohamed Badawy Abdelrahman', '01516957919', 55, '2026-08-03'),
 ('Amr Fathy Hegazy', '01514280698', 54, '2025-08-30'),
 ('Karim Said Hassan', '01047554983', 29, '2025-11-02'),
 ('Sara Farag Rizk', '01016611207', 74, '2026-05-13'),
 ('Fatma Taha Shaker', '01094780255', 15, '2025-11-07'),
 ('Mahmoud Zaki Mahmoud', '01044496097', 34, '2025-11-20'),
 ('Ramy Mansour Badawy', '01045188193', 12, '2026-11-02'),
 ('Hossam Said Shaker', '01561877136', 48, '2026-05-23'),
 ('Ahmed Farag Abdelrahman', '01153996545', 12, '2025-06-20'),
 ('Amr Kamel Fathy', '01164728187', 32, '2026-06-15'),
 ('Rania Said Mahmoud', '01293832604', 66, '2025-08-26'),
 ('Tamer Gamal Abdelrahman', '01571864140', NULL, '2026-01-30'),
 ('Ramy Soliman Nabil', '01244098886', 24, '2026-03-20'),
 ('Walid Abdelrahman Farag', '01153800334', 30, '2026-08-16'),
 ('Yasmin Ibrahim Said', '01073721578', 9, '2026-01-30'),
 ('Hossam Said Ibrahim', '01190596847', 20, '2025-08-24'),
 ('Marwa Nabil Hassan', '01095558069', 32, '2026-07-05'),
 ('Mahmoud Salem Nabil', '01090453242', 60, '2025-11-11'),
 ('Tamer Badawy Farag', '01037300929', 75, '2026-09-23'),
 ('Salma Said Kamel', '01195789548', 40, '2025-10-03'),
 ('Hany Farag Rizk', '01051924502', 56, '2026-05-09'),
 ('Aya Kamel Salem', '01068272536', 45, '2025-11-18'),
 ('Yasmin Fathy Abdelrahman', '01016938439', 55, '2025-06-28'),
 ('Karim Abdelrahman Taha', '01231718404', 64, '2026-05-08'),
 ('Adel Abdelrahman Ibrahim', '01552214961', 3, '2026-06-15'),
 ('Hossam Badawy Kamel', '01173478973', 42, '2025-06-14'),
 ('Karim Kamel Taha', '01030061140', 9, '2025-12-30'),
 ('Ali Kamel Badawy', '01583826707', 38, '2025-09-17'),
 ('Heba Taha Zaki', '01533993287', 71, '2026-03-31'),
 ('Dina Badawy Zaki', '01173514358', 34, '2025-09-12'),
 ('Nour Mahmoud Zaki', '01015456169', 6, '2026-10-02'),
 ('Mariam Kamel Abdelrahman', '01018909462', 38, '2026-06-10'),
 ('Hossam Mahmoud Taha', '01231309406', 37, '2026-03-11'),
 ('Mariam Shaker Salem', '01292660167', 28, '2026-05-24'),
 ('Aya Fathy Nabil', '01260578720', 7, '2025-11-23'),
 ('Dina Ashraf Hegazy', '01043827107', 56, '2025-11-14'),
 ('Samar Abdelrahman Taha', '01220923381', 16, '2026-01-27'),
 ('Hala Nabil Farag', '01210240379', 58, '2025-09-25'),
 ('Mariam Taha Ibrahim', '01175551200', 9, '2026-10-02'),
 ('Ahmed Soliman Taha', '01224275753', 44, '2026-07-13'),
 ('Sherif Taha Badawy', '01531290077', 49, '2026-08-20'),
 ('Youssef Abdelrahman Nabil', '01545465670', 71, '2025-08-29'),
 ('Marwa Hegazy Shaker', '01132159234', 2, '2025-10-07'),
 ('Tamer Gamal Fathy', '01024081833', 37, '2025-09-29'),
 ('Amr Hegazy Badawy', '01592300116', 49, '2026-10-08'),
 ('Amira Ashraf Hassan', '01568605830', 20, '2026-04-09'),
 ('Hassan Nabil Gamal', '01026544553', 12, '2026-02-27'),
 ('Eman Rizk Hegazy', '01249677040', 20, '2026-03-05'),
 ('Walid Salem Fathy', '01235761344', 55, '2025-08-03'),
 ('Amira Hegazy Hassan', '01068681870', 53, '2026-09-08'),
 ('Samar Fathy Abdelrahman', '01013610799', 69, '2026-07-04'),
 ('Mohamed Hassan Ibrahim', '01196375111', 3, '2025-11-19'),
 ('Amr Ashraf Mahmoud', '01524376851', 9, '2026-10-22'),
 ('Khaled Farag Shaker', '01027804483', 71, '2026-01-04'),
 ('Mona Rizk Nabil', '01057097108', 33, '2025-06-29'),
 ('Amira Farag Badawy', '01065421310', 63, '2025-08-03'),
 ('Omar Ashraf Soliman', '01122198987', 23, '2026-02-04'),
 ('Omar Hassan Taha', '01522843161', 41, '2025-06-17'),
 ('Tarek Soliman Fathy', '01238818470', 9, '2025-07-12'),
 ('Eman Said Mansour', '01222770611', 14, '2025-11-11'),
 ('Sherif Farag Nabil', '01583140201', 54, '2026-07-20'),
 ('Reem Badawy Badawy', '01056772924', 39, '2026-06-06'),
 ('Yasmin Zaki Nabil', '01126919090', 32, '2026-02-26'),
 ('Adel Badawy Abdelrahman', '01143229763', 37, '2026-03-30'),
 ('Fatma Salem Nabil', '01032092442', 24, '2026-01-21'),
 ('Adel Rizk Nabil', '01124667188', 64, '2026-10-23'),
 ('Ahmed Kamel Rizk', '01177174168', 31, '2025-10-08'),
 ('Ahmed Gamal Rizk', '01540677423', 47, '2025-09-10');

-- ---------------------------------------------------------------------
-- 4) SAMPLE APPOINTMENTS AND PAYMENTS (88 appointments, 59 payments)
--    Dates are relative to today so the reports always return data.
--    Amounts are in EGP.
-- ---------------------------------------------------------------------
INSERT INTO appointments (patient_id, doctor_id, appointment_date, appointment_time, status) VALUES
 (120, 1, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '14:00:00', 'Scheduled'),
 (131, 1, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '13:30:00', 'Scheduled'),
 (49, 1, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '14:30:00', 'Scheduled'),
 (122, 2, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '14:00:00', 'Scheduled'),
 (48, 2, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '14:30:00', 'Scheduled'),
 (78, 3, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '13:30:00', 'Scheduled'),
 (24, 3, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '11:00:00', 'Scheduled'),
 (102, 4, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '14:30:00', 'Scheduled'),
 (41, 4, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '13:30:00', 'Scheduled'),
 (17, 5, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '14:00:00', 'Scheduled'),
 (10, 5, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '10:00:00', 'Scheduled'),
 (8, 6, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '11:30:00', 'Scheduled'),
 (84, 6, DATE_ADD(CURDATE(), INTERVAL 0 DAY), '13:30:00', 'Scheduled'),
 (133, 5, DATE_ADD(CURDATE(), INTERVAL -75 DAY), '11:30:00', 'Completed'),
 (2, 3, DATE_ADD(CURDATE(), INTERVAL -73 DAY), '13:30:00', 'Completed'),
 (118, 6, DATE_ADD(CURDATE(), INTERVAL -73 DAY), '10:30:00', 'Completed'),
 (142, 3, DATE_ADD(CURDATE(), INTERVAL -72 DAY), '13:00:00', 'Completed'),
 (81, 1, DATE_ADD(CURDATE(), INTERVAL -72 DAY), '12:00:00', 'Completed'),
 (18, 3, DATE_ADD(CURDATE(), INTERVAL -70 DAY), '10:00:00', 'Completed'),
 (103, 5, DATE_ADD(CURDATE(), INTERVAL -70 DAY), '10:30:00', 'Completed'),
 (5, 4, DATE_ADD(CURDATE(), INTERVAL -68 DAY), '10:30:00', 'Completed'),
 (54, 1, DATE_ADD(CURDATE(), INTERVAL -67 DAY), '11:30:00', 'Completed'),
 (97, 1, DATE_ADD(CURDATE(), INTERVAL -67 DAY), '13:30:00', 'Completed'),
 (19, 4, DATE_ADD(CURDATE(), INTERVAL -66 DAY), '13:00:00', 'Completed'),
 (70, 5, DATE_ADD(CURDATE(), INTERVAL -66 DAY), '11:30:00', 'Completed'),
 (86, 1, DATE_ADD(CURDATE(), INTERVAL -65 DAY), '12:00:00', 'Cancelled'),
 (64, 1, DATE_ADD(CURDATE(), INTERVAL -63 DAY), '11:00:00', 'Completed'),
 (16, 1, DATE_ADD(CURDATE(), INTERVAL -62 DAY), '10:00:00', 'Completed'),
 (46, 4, DATE_ADD(CURDATE(), INTERVAL -62 DAY), '13:30:00', 'Completed'),
 (115, 5, DATE_ADD(CURDATE(), INTERVAL -61 DAY), '11:30:00', 'Completed'),
 (108, 5, DATE_ADD(CURDATE(), INTERVAL -61 DAY), '11:00:00', 'Cancelled'),
 (102, 4, DATE_ADD(CURDATE(), INTERVAL -60 DAY), '10:30:00', 'Completed'),
 (1, 4, DATE_ADD(CURDATE(), INTERVAL -60 DAY), '11:30:00', 'Completed'),
 (6, 5, DATE_ADD(CURDATE(), INTERVAL -59 DAY), '12:00:00', 'Cancelled'),
 (26, 5, DATE_ADD(CURDATE(), INTERVAL -56 DAY), '14:30:00', 'Cancelled'),
 (85, 3, DATE_ADD(CURDATE(), INTERVAL -52 DAY), '10:00:00', 'Completed'),
 (20, 4, DATE_ADD(CURDATE(), INTERVAL -51 DAY), '10:30:00', 'Completed'),
 (4, 6, DATE_ADD(CURDATE(), INTERVAL -48 DAY), '11:30:00', 'Completed'),
 (96, 5, DATE_ADD(CURDATE(), INTERVAL -48 DAY), '12:30:00', 'Completed'),
 (124, 4, DATE_ADD(CURDATE(), INTERVAL -47 DAY), '11:00:00', 'Completed'),
 (99, 5, DATE_ADD(CURDATE(), INTERVAL -47 DAY), '11:00:00', 'Completed'),
 (59, 2, DATE_ADD(CURDATE(), INTERVAL -45 DAY), '12:00:00', 'Cancelled'),
 (49, 5, DATE_ADD(CURDATE(), INTERVAL -45 DAY), '11:30:00', 'Completed'),
 (51, 6, DATE_ADD(CURDATE(), INTERVAL -43 DAY), '14:00:00', 'Completed'),
 (124, 6, DATE_ADD(CURDATE(), INTERVAL -43 DAY), '13:00:00', 'Completed'),
 (13, 1, DATE_ADD(CURDATE(), INTERVAL -42 DAY), '13:00:00', 'Completed'),
 (10, 1, DATE_ADD(CURDATE(), INTERVAL -42 DAY), '10:30:00', 'Completed'),
 (101, 3, DATE_ADD(CURDATE(), INTERVAL -41 DAY), '11:30:00', 'Completed'),
 (126, 3, DATE_ADD(CURDATE(), INTERVAL -41 DAY), '13:00:00', 'Completed'),
 (18, 5, DATE_ADD(CURDATE(), INTERVAL -40 DAY), '11:00:00', 'Completed'),
 (19, 5, DATE_ADD(CURDATE(), INTERVAL -37 DAY), '14:30:00', 'Completed'),
 (5, 2, DATE_ADD(CURDATE(), INTERVAL -36 DAY), '11:30:00', 'Completed'),
 (64, 4, DATE_ADD(CURDATE(), INTERVAL -34 DAY), '13:30:00', 'Completed'),
 (147, 3, DATE_ADD(CURDATE(), INTERVAL -30 DAY), '14:00:00', 'Completed'),
 (85, 2, DATE_ADD(CURDATE(), INTERVAL -27 DAY), '13:30:00', 'Completed'),
 (150, 6, DATE_ADD(CURDATE(), INTERVAL -26 DAY), '14:00:00', 'Completed'),
 (9, 2, DATE_ADD(CURDATE(), INTERVAL -26 DAY), '14:30:00', 'Completed'),
 (9, 3, DATE_ADD(CURDATE(), INTERVAL -24 DAY), '12:00:00', 'Completed'),
 (124, 6, DATE_ADD(CURDATE(), INTERVAL -22 DAY), '10:30:00', 'Completed'),
 (82, 1, DATE_ADD(CURDATE(), INTERVAL -22 DAY), '12:00:00', 'Completed'),
 (12, 5, DATE_ADD(CURDATE(), INTERVAL -18 DAY), '12:30:00', 'Completed'),
 (88, 6, DATE_ADD(CURDATE(), INTERVAL -17 DAY), '11:00:00', 'Completed'),
 (122, 3, DATE_ADD(CURDATE(), INTERVAL -17 DAY), '10:30:00', 'Completed'),
 (147, 1, DATE_ADD(CURDATE(), INTERVAL -15 DAY), '13:30:00', 'Completed'),
 (98, 6, DATE_ADD(CURDATE(), INTERVAL -13 DAY), '13:00:00', 'Completed'),
 (19, 5, DATE_ADD(CURDATE(), INTERVAL -13 DAY), '10:00:00', 'Completed'),
 (107, 1, DATE_ADD(CURDATE(), INTERVAL -10 DAY), '12:00:00', 'Cancelled'),
 (100, 6, DATE_ADD(CURDATE(), INTERVAL -10 DAY), '12:30:00', 'Completed'),
 (118, 6, DATE_ADD(CURDATE(), INTERVAL -9 DAY), '14:30:00', 'Completed'),
 (139, 4, DATE_ADD(CURDATE(), INTERVAL -9 DAY), '13:30:00', 'Completed'),
 (80, 5, DATE_ADD(CURDATE(), INTERVAL -7 DAY), '10:00:00', 'Completed'),
 (124, 5, DATE_ADD(CURDATE(), INTERVAL -7 DAY), '10:30:00', 'Completed'),
 (125, 1, DATE_ADD(CURDATE(), INTERVAL -4 DAY), '13:30:00', 'Completed'),
 (95, 3, DATE_ADD(CURDATE(), INTERVAL -4 DAY), '10:00:00', 'Completed'),
 (52, 2, DATE_ADD(CURDATE(), INTERVAL -3 DAY), '14:30:00', 'Completed'),
 (114, 2, DATE_ADD(CURDATE(), INTERVAL -2 DAY), '12:30:00', 'Completed'),
 (84, 4, DATE_ADD(CURDATE(), INTERVAL -2 DAY), '11:30:00', 'Completed'),
 (51, 6, DATE_ADD(CURDATE(), INTERVAL -1 DAY), '12:00:00', 'Completed'),
 (52, 6, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '13:00:00', 'Scheduled'),
 (57, 2, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '13:00:00', 'Scheduled'),
 (54, 5, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '12:30:00', 'Scheduled'),
 (128, 2, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '11:00:00', 'Scheduled'),
 (17, 3, DATE_ADD(CURDATE(), INTERVAL 3 DAY), '10:00:00', 'Scheduled'),
 (29, 3, DATE_ADD(CURDATE(), INTERVAL 3 DAY), '11:00:00', 'Scheduled'),
 (71, 4, DATE_ADD(CURDATE(), INTERVAL 4 DAY), '13:30:00', 'Scheduled'),
 (98, 2, DATE_ADD(CURDATE(), INTERVAL 4 DAY), '13:00:00', 'Scheduled'),
 (127, 6, DATE_ADD(CURDATE(), INTERVAL 5 DAY), '14:00:00', 'Scheduled'),
 (116, 6, DATE_ADD(CURDATE(), INTERVAL 5 DAY), '12:30:00', 'Scheduled');

INSERT INTO payments (appointment_id, amount, payment_date, payment_method, status) VALUES
 (14, 150.00, DATE_ADD(CURDATE(), INTERVAL -75 DAY), 'Visa', 'Paid'),
 (15, 400.00, DATE_ADD(CURDATE(), INTERVAL -73 DAY), 'Cash', 'Paid'),
 (16, 350.00, DATE_ADD(CURDATE(), INTERVAL -73 DAY), 'Cash', 'Paid'),
 (17, 200.00, DATE_ADD(CURDATE(), INTERVAL -72 DAY), 'Cash', 'Paid'),
 (18, 200.00, DATE_ADD(CURDATE(), INTERVAL -72 DAY), 'Visa', 'Paid'),
 (19, 150.00, DATE_ADD(CURDATE(), INTERVAL -70 DAY), 'Visa', 'Paid'),
 (20, 250.00, NULL, NULL, 'Pending'),
 (21, 200.00, NULL, NULL, 'Pending'),
 (22, 400.00, DATE_ADD(CURDATE(), INTERVAL -67 DAY), 'Cash', 'Paid'),
 (23, 150.00, DATE_ADD(CURDATE(), INTERVAL -67 DAY), 'Cash', 'Paid'),
 (24, 350.00, DATE_ADD(CURDATE(), INTERVAL -66 DAY), 'Visa', 'Paid'),
 (25, 200.00, DATE_ADD(CURDATE(), INTERVAL -66 DAY), 'Visa', 'Paid'),
 (27, 400.00, DATE_ADD(CURDATE(), INTERVAL -63 DAY), 'Cash', 'Paid'),
 (28, 400.00, NULL, NULL, 'Pending'),
 (29, 350.00, DATE_ADD(CURDATE(), INTERVAL -62 DAY), 'Visa', 'Paid'),
 (30, 250.00, DATE_ADD(CURDATE(), INTERVAL -61 DAY), 'Visa', 'Paid'),
 (32, 400.00, NULL, NULL, 'Pending'),
 (33, 200.00, NULL, NULL, 'Pending'),
 (36, 250.00, DATE_ADD(CURDATE(), INTERVAL -52 DAY), 'Visa', 'Paid'),
 (37, 250.00, DATE_ADD(CURDATE(), INTERVAL -51 DAY), 'Cash', 'Paid'),
 (38, 350.00, DATE_ADD(CURDATE(), INTERVAL -48 DAY), 'Cash', 'Paid'),
 (39, 150.00, DATE_ADD(CURDATE(), INTERVAL -48 DAY), 'Cash', 'Paid'),
 (40, 150.00, DATE_ADD(CURDATE(), INTERVAL -47 DAY), 'Cash', 'Paid'),
 (41, 200.00, DATE_ADD(CURDATE(), INTERVAL -47 DAY), 'Visa', 'Paid'),
 (43, 400.00, DATE_ADD(CURDATE(), INTERVAL -45 DAY), 'Cash', 'Paid'),
 (44, 400.00, DATE_ADD(CURDATE(), INTERVAL -43 DAY), 'Cash', 'Paid'),
 (45, 350.00, DATE_ADD(CURDATE(), INTERVAL -43 DAY), 'Visa', 'Paid'),
 (46, 200.00, DATE_ADD(CURDATE(), INTERVAL -42 DAY), 'Visa', 'Paid'),
 (47, 400.00, DATE_ADD(CURDATE(), INTERVAL -42 DAY), 'Visa', 'Paid'),
 (48, 200.00, NULL, NULL, 'Pending'),
 (49, 350.00, DATE_ADD(CURDATE(), INTERVAL -41 DAY), 'Cash', 'Paid'),
 (50, 350.00, DATE_ADD(CURDATE(), INTERVAL -40 DAY), 'Cash', 'Paid'),
 (51, 150.00, DATE_ADD(CURDATE(), INTERVAL -37 DAY), 'Cash', 'Paid'),
 (52, 350.00, DATE_ADD(CURDATE(), INTERVAL -36 DAY), 'Cash', 'Paid'),
 (53, 150.00, NULL, NULL, 'Pending'),
 (54, 300.00, DATE_ADD(CURDATE(), INTERVAL -30 DAY), 'Cash', 'Paid'),
 (55, 250.00, DATE_ADD(CURDATE(), INTERVAL -27 DAY), 'Cash', 'Paid'),
 (56, 150.00, DATE_ADD(CURDATE(), INTERVAL -26 DAY), 'Visa', 'Paid'),
 (57, 250.00, DATE_ADD(CURDATE(), INTERVAL -26 DAY), 'Cash', 'Paid'),
 (58, 200.00, DATE_ADD(CURDATE(), INTERVAL -24 DAY), 'Visa', 'Paid'),
 (59, 400.00, DATE_ADD(CURDATE(), INTERVAL -22 DAY), 'Visa', 'Paid'),
 (60, 300.00, DATE_ADD(CURDATE(), INTERVAL -22 DAY), 'Cash', 'Paid'),
 (61, 350.00, DATE_ADD(CURDATE(), INTERVAL -18 DAY), 'Cash', 'Paid'),
 (62, 300.00, DATE_ADD(CURDATE(), INTERVAL -17 DAY), 'Visa', 'Paid'),
 (63, 350.00, DATE_ADD(CURDATE(), INTERVAL -17 DAY), 'Visa', 'Paid'),
 (64, 400.00, DATE_ADD(CURDATE(), INTERVAL -15 DAY), 'Cash', 'Paid'),
 (65, 350.00, DATE_ADD(CURDATE(), INTERVAL -13 DAY), 'Cash', 'Paid'),
 (66, 400.00, DATE_ADD(CURDATE(), INTERVAL -13 DAY), 'Cash', 'Paid'),
 (68, 250.00, NULL, NULL, 'Pending'),
 (69, 200.00, NULL, NULL, 'Pending'),
 (70, 200.00, DATE_ADD(CURDATE(), INTERVAL -9 DAY), 'Cash', 'Paid'),
 (71, 150.00, DATE_ADD(CURDATE(), INTERVAL -7 DAY), 'Cash', 'Paid'),
 (72, 400.00, DATE_ADD(CURDATE(), INTERVAL -7 DAY), 'Cash', 'Paid'),
 (73, 150.00, DATE_ADD(CURDATE(), INTERVAL -4 DAY), 'Visa', 'Paid'),
 (74, 250.00, DATE_ADD(CURDATE(), INTERVAL -4 DAY), 'Visa', 'Paid'),
 (75, 250.00, DATE_ADD(CURDATE(), INTERVAL -3 DAY), 'Visa', 'Paid'),
 (76, 150.00, DATE_ADD(CURDATE(), INTERVAL -2 DAY), 'Cash', 'Paid'),
 (77, 350.00, DATE_ADD(CURDATE(), INTERVAL -2 DAY), 'Visa', 'Paid'),
 (78, 200.00, DATE_ADD(CURDATE(), INTERVAL -1 DAY), 'Cash', 'Paid');

-- ---------------------------------------------------------------------
-- 5) REPORTS
-- ---------------------------------------------------------------------

-- Report A: today's appointments per doctor
CREATE VIEW v_todays_appointments AS
SELECT d.full_name        AS doctor,
       a.appointment_time AS time,
       p.full_name        AS patient,
       p.phone            AS patient_phone,
       a.status
FROM appointments a
JOIN doctors  d ON d.doctor_id  = a.doctor_id
JOIN patients p ON p.patient_id = a.patient_id
WHERE a.appointment_date = CURDATE()
ORDER BY d.full_name, a.appointment_time;

-- Report C: number of appointments per doctor each month
CREATE VIEW v_monthly_appointments AS
SELECT d.full_name                           AS doctor,
       DATE_FORMAT(a.appointment_date, '%Y-%m') AS month,
       COUNT(*)                              AS total_appointments
FROM appointments a
JOIN doctors d ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.full_name, DATE_FORMAT(a.appointment_date, '%Y-%m')
ORDER BY month DESC, doctor;

-- Report D: unpaid / pending payments
CREATE VIEW v_pending_payments AS
SELECT pay.payment_id,
       p.full_name        AS patient,
       p.phone            AS patient_phone,
       d.full_name        AS doctor,
       a.appointment_date AS visit_date,
       pay.amount         AS amount_due
FROM payments pay
JOIN appointments a ON a.appointment_id = pay.appointment_id
JOIN patients     p ON p.patient_id     = a.patient_id
JOIN doctors      d ON d.doctor_id      = a.doctor_id
WHERE pay.status = 'Pending'
ORDER BY a.appointment_date;

-- Report B: visit history for a specific patient
DELIMITER //
CREATE PROCEDURE sp_patient_history(IN p_patient_id INT)
BEGIN
    SELECT p.full_name        AS patient,
           a.appointment_date AS visit_date,
           a.appointment_time AS time,
           d.full_name        AS doctor,
           dep.name           AS department,
           a.status           AS appointment_status,
           pay.amount,
           pay.status         AS payment_status
    FROM appointments a
    JOIN patients    p   ON p.patient_id      = a.patient_id
    JOIN doctors     d   ON d.doctor_id       = a.doctor_id
    JOIN departments dep ON dep.department_id = d.department_id
    LEFT JOIN payments pay ON pay.appointment_id = a.appointment_id
    WHERE a.patient_id = p_patient_id
    ORDER BY a.appointment_date DESC, a.appointment_time DESC;
END //
DELIMITER ;

-- ---------------------------------------------------------------------
-- 6) HOW TO USE THE REPORTS
-- ---------------------------------------------------------------------
-- SELECT * FROM v_todays_appointments;
-- CALL sp_patient_history(1);          -- replace 1 with the patient_id
-- SELECT * FROM v_monthly_appointments;
-- SELECT * FROM v_pending_payments;
