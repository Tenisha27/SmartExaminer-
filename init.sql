DROP DATABASE IF EXISTS smartexaminer;
CREATE DATABASE smartexaminer;
USE smartexaminer;

-- Users table (base table for all users)
CREATE TABLE users(
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password VARCHAR(150) NOT NULL,
    role ENUM('admin', 'teacher', 'student') NOT NULL,
    profile_picture VARCHAR(255) NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Teachers table (extends users)
CREATE TABLE teachers(
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    qualification VARCHAR(200),
    department VARCHAR(100),
    phone VARCHAR(15),
    address TEXT,
    join_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_department (department)
);

-- Students table (extends users)
CREATE TABLE students(
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    registration_id VARCHAR(50) UNIQUE NOT NULL,
    department VARCHAR(100),
    semester VARCHAR(50),
    phone VARCHAR(15),
    date_of_birth DATE,
    address TEXT,
    photo_path VARCHAR(500) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_registration_id (registration_id),
    INDEX idx_department (department)
);

-- Exams table
CREATE TABLE exams(
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    teacher_id INT NOT NULL,
    teacher_name VARCHAR(100),
    subject VARCHAR(100),
    total_questions INT NOT NULL DEFAULT 0,
    total_marks INT NOT NULL DEFAULT 0,
    duration_minutes INT NOT NULL,
    passing_marks INT,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    instructions TEXT,
    show_instructions BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_id) REFERENCES teachers(id),
    INDEX idx_teacher_id (teacher_id),
    INDEX idx_start_time (start_time),
    INDEX idx_end_time (end_time),
    INDEX idx_is_active (is_active)
);

-- Questions table with enhanced question types
CREATE TABLE questions(
    id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    question_text TEXT NOT NULL,
    question_type ENUM('mcq', 'true_false', 'fill_blank', 'matching', 'essay', 'short_answer') DEFAULT 'mcq',
    option_a VARCHAR(500),
    option_b VARCHAR(500),
    option_c VARCHAR(500),
    option_d VARCHAR(500),
    option_e VARCHAR(500) NULL,
    option_f VARCHAR(500) NULL,
    correct_answer VARCHAR(10),
    pairs JSON NULL,
    marks INT NOT NULL DEFAULT 1,
    word_limit INT NULL,
    explanation TEXT NULL,
    is_imported BOOLEAN DEFAULT FALSE,
    import_source VARCHAR(255) NULL,
    difficulty_level ENUM('easy', 'medium', 'hard') DEFAULT 'medium',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE,
    INDEX idx_exam_id (exam_id),
    INDEX idx_difficulty (difficulty_level)
);

-- Create a simplified exam participation table
CREATE TABLE exam_participations(
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    exam_id INT NOT NULL,
    started_at TIMESTAMP NULL,
    submitted_at TIMESTAMP NULL,
    obtained_marks DECIMAL(5,2) DEFAULT 0,
    percentage DECIMAL(5,2) DEFAULT 0,
    result ENUM('pass', 'fail', 'pending') DEFAULT 'pending',
    time_taken_minutes INT DEFAULT 0,
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (exam_id) REFERENCES exams(id),
    UNIQUE KEY unique_student_exam (student_id, exam_id),
    INDEX idx_student_id (student_id),
    INDEX idx_exam_id (exam_id)
);

-- Student answers table
CREATE TABLE student_answers(
    id INT AUTO_INCREMENT PRIMARY KEY,
    participation_id INT NOT NULL,
    question_id INT NOT NULL,
    student_answer TEXT,
    is_correct BOOLEAN DEFAULT FALSE,
    marks_obtained DECIMAL(5,2) DEFAULT 0,
    answered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (participation_id) REFERENCES exam_participations(id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(id),
    UNIQUE KEY unique_participation_question (participation_id, question_id),
    INDEX idx_participation_id (participation_id),
    INDEX idx_question_id (question_id)
);

-- Exam instructions table
CREATE TABLE exam_instructions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    instructions TEXT NOT NULL,
    display_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE,
    INDEX idx_exam_id (exam_id)
);

-- Study materials table
CREATE TABLE study_materials(
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    file_path VARCHAR(500) NOT NULL,
    file_name VARCHAR(255),
    file_size INT,
    file_type ENUM('pdf', 'csv', 'doc', 'docx', 'txt', 'ppt', 'pptx', 'jpg', 'jpeg', 'png') NOT NULL,
    uploaded_by INT NOT NULL,
    subject VARCHAR(100),
    is_public BOOLEAN DEFAULT FALSE,
    download_count INT DEFAULT 0,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (uploaded_by) REFERENCES teachers(id),
    INDEX idx_uploaded_by (uploaded_by),
    INDEX idx_file_type (file_type),
    INDEX idx_is_public (is_public)
);

-- Results table (for detailed exam results)
CREATE TABLE exam_results(
    id INT AUTO_INCREMENT PRIMARY KEY,
    participation_id INT NOT NULL,
    total_questions INT NOT NULL,
    attempted_questions INT DEFAULT 0,
    correct_answers INT DEFAULT 0,
    wrong_answers INT DEFAULT 0,
    total_marks DECIMAL(5,2) NOT NULL,
    obtained_marks DECIMAL(5,2) DEFAULT 0,
    percentage DECIMAL(5,2) DEFAULT 0,
    grade VARCHAR(5),
    time_taken_minutes INT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_by INT NULL,
    reviewed_at TIMESTAMP NULL,
    remarks TEXT,
    FOREIGN KEY (participation_id) REFERENCES exam_participations(id),
    FOREIGN KEY (reviewed_by) REFERENCES teachers(id),
    INDEX idx_participation_id (participation_id)
);

-- Notifications table
CREATE TABLE notifications(
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    type ENUM('info', 'success', 'warning', 'error') DEFAULT 'info',
    is_read BOOLEAN DEFAULT FALSE,
    related_id INT,
    related_type VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_is_read (is_read),
    INDEX idx_created_at (created_at)
);

-- System settings table
CREATE TABLE system_settings(
    id INT AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT,
    setting_type ENUM('string', 'integer', 'boolean', 'json') DEFAULT 'string',
    description TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_setting_key (setting_key)
);

-- Audit log table
CREATE TABLE audit_logs(
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    action VARCHAR(100) NOT NULL,
    table_name VARCHAR(50),
    record_id INT,
    old_values JSON,
    new_values JSON,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_user_id (user_id),
    INDEX idx_action (action),
    INDEX idx_created_at (created_at)
);

-- User sessions table for tracking active sessions
CREATE TABLE user_sessions(
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    session_token VARCHAR(255) UNIQUE NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    last_activity TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_user_id (user_id),
    INDEX idx_session_token (session_token),
    INDEX idx_expires_at (expires_at)
);

-- Password reset tokens table
CREATE TABLE password_reset_tokens(
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    token VARCHAR(255) UNIQUE NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    is_used BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_user_id (user_id),
    INDEX idx_token (token),
    INDEX idx_expires_at (expires_at)
);

-- Exam attempts tracking table
CREATE TABLE exam_attempts(
    id INT AUTO_INCREMENT PRIMARY KEY,
    participation_id INT NOT NULL,
    attempt_number INT NOT NULL DEFAULT 1,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    submitted_at TIMESTAMP NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    violation_count INT DEFAULT 0,
    FOREIGN KEY (participation_id) REFERENCES exam_participations(id),
    INDEX idx_participation_id (participation_id),
    INDEX idx_started_at (started_at)
);

-- Create table for imported questions
CREATE TABLE imported_questions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_type VARCHAR(50) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    total_questions INT DEFAULT 0,
    imported_questions INT DEFAULT 0,
    imported_by INT NOT NULL,
    imported_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'processing', 'completed', 'failed') DEFAULT 'pending',
    error_log TEXT,
    FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE,
    FOREIGN KEY (imported_by) REFERENCES teachers(id),
    INDEX idx_exam_id (exam_id),
    INDEX idx_status (status)
);

-- Add download tracking for questions
CREATE TABLE question_downloads (
    id INT AUTO_INCREMENT PRIMARY KEY,
    question_id INT NOT NULL,
    downloaded_by INT NOT NULL,
    downloaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    download_type ENUM('single', 'bulk') DEFAULT 'single',
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE,
    FOREIGN KEY (downloaded_by) REFERENCES teachers(id),
    INDEX idx_question_id (question_id),
    INDEX idx_downloaded_by (downloaded_by)
);

-- Add missing columns to students table if they don't exist
ALTER TABLE students 
ADD COLUMN IF NOT EXISTS date_of_birth DATE NULL AFTER phone,
ADD COLUMN IF NOT EXISTS address TEXT NULL AFTER date_of_birth,
ADD COLUMN IF NOT EXISTS photo_path VARCHAR(500) NULL AFTER address;

-- Update the exams table structure to ensure teacher_name and subject are properly stored
ALTER TABLE exams MODIFY COLUMN teacher_name VARCHAR(100) NOT NULL;
ALTER TABLE exams MODIFY COLUMN subject VARCHAR(100) NOT NULL;

-- Insert default admin user with PROPERLY HASHED PASSWORDS
-- All passwords are hashed version of 'password'
INSERT INTO users(name, email, password, role, profile_picture) VALUES
('Administrator', 'admin@smart.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', NULL),
('Dr. John Smith', 'john@smart.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'teacher', NULL),
('Dr. Sarah Wilson', 'sarah@smart.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'teacher', NULL),
('Alice Johnson', 'alice@smart.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', NULL),
('Bob Wilson', 'bob@smart.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', NULL),
('Emma Davis', 'emma@smart.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', NULL);

-- Insert teacher details (FIXED: user_id should match the actual user IDs from above)
INSERT INTO teachers(user_id, qualification, department, phone, join_date) VALUES
(2, 'Ph.D. in Computer Science', 'Computer Science', '9876543210', '2020-01-15'),
(3, 'M.Sc. in Mathematics', 'Mathematics', '9876543214', '2021-03-20');

-- Insert student details (FIXED: user_id should match the actual user IDs from above)
INSERT INTO students(user_id, registration_id, department, semester, phone, date_of_birth) VALUES
(4, 'STU2024001', 'Computer Science', '5th Semester', '9876543212', '2000-05-15'),
(5, 'STU2024002', 'Information Technology', '3rd Semester', '9876543213', '2001-08-22'),
(6, 'STU2024003', 'Mathematics', '4th Semester', '9876543215', '2001-03-10');

-- Insert sample exams (FIXED: teacher_id should reference teachers.id, not users.id)
INSERT INTO exams(title, description, teacher_id, subject, total_questions, total_marks, duration_minutes, passing_marks, start_time, end_time, instructions, show_instructions) VALUES
('Midterm Examination - Programming Fundamentals', 'This exam covers basic programming concepts, algorithms, and problem-solving techniques.', 1, 'Programming Fundamentals', 30, 100, 120, 40, '2024-02-15 10:00:00', '2024-02-15 12:00:00', '1. All questions are compulsory.\n2. Each question carries equal marks.\n3. No negative marking.\n4. Do not refresh the page during the exam.', TRUE),
('Database Management Systems Test', 'Assessment on SQL queries, normalization, and database design concepts.', 1, 'Database Systems', 25, 100, 90, 35, '2024-02-20 14:00:00', '2024-02-20 15:30:00', '1. Answer all questions.\n2. SQL queries must be syntactically correct.\n3. Time management is crucial.', TRUE);

-- Update existing exams with proper teacher names and subjects
UPDATE exams e 
JOIN teachers t ON e.teacher_id = t.id 
JOIN users u ON t.user_id = u.id 
SET e.teacher_name = u.name;

-- Ensure all exams have subjects
UPDATE exams SET subject = 'Programming Fundamentals' WHERE id = 1;
UPDATE exams SET subject = 'Database Systems' WHERE id = 2;

-- Insert sample questions for first exam
INSERT INTO questions(exam_id, question_text, question_type, option_a, option_b, option_c, option_d, correct_answer, marks, difficulty_level) VALUES
(1, 'What is the time complexity of binary search?', 'mcq', 'O(n)', 'O(log n)', 'O(n log n)', 'O(1)', 'B', 3, 'easy'),
(1, 'Which data structure uses LIFO principle?', 'mcq', 'Queue', 'Stack', 'Array', 'Linked List', 'B', 3, 'easy'),
(1, 'What does HTML stand for?', 'mcq', 'Hyper Text Markup Language', 'High Tech Modern Language', 'Hyper Transfer Markup Language', 'Home Tool Markup Language', 'A', 3, 'easy'),
(1, 'Which of the following is not a programming language?', 'mcq', 'Python', 'Java', 'HTML', 'C++', 'C', 3, 'medium'),
(1, 'What is the output of 5 + "5" in JavaScript?', 'mcq', '10', '55', 'Error', '5', 'B', 4, 'medium');

-- Insert sample questions for second exam
INSERT INTO questions(exam_id, question_text, question_type, option_a, option_b, option_c, option_d, correct_answer, marks, difficulty_level) VALUES
(2, 'What is a primary key?', 'mcq', 'A key that can be null', 'A key that uniquely identifies each record', 'A foreign key', 'A composite key', 'B', 4, 'easy'),
(2, 'Which normal form eliminates transitive dependency?', 'mcq', '1NF', '2NF', '3NF', 'BCNF', 'C', 4, 'medium'),
(2, 'What does ACID stand for in databases?', 'mcq', 'Atomicity, Consistency, Isolation, Durability', 'Availability, Consistency, Integrity, Durability', 'Atomicity, Concurrency, Isolation, Durability', 'Automation, Consistency, Isolation, Durability', 'A', 4, 'medium');

-- Insert default instructions for exams
INSERT INTO exam_instructions (exam_id, instructions, display_order) VALUES
(1, 'All questions are compulsory.', 1),
(1, 'Each question carries equal marks.', 2),
(1, 'No negative marking.', 3),
(1, 'Do not refresh the page during the exam.', 4),
(1, 'You cannot go back to previous questions once answered.', 5),
(1, 'The exam will auto-submit when time expires.', 6),
(2, 'Answer all questions.', 1),
(2, 'SQL queries must be syntactically correct.', 2),
(2, 'Time management is crucial.', 3),
(2, 'Read each question carefully before answering.', 4);

-- Insert sample exam participations
INSERT INTO exam_participations(student_id, exam_id, started_at, submitted_at, obtained_marks, percentage, result) VALUES
(1, 1, NOW(), NOW(), 85.00, 85.00, 'pass'),
(2, 1, NOW(), NOW(), 72.50, 72.50, 'pass'),
(1, 2, NULL, NULL, 0, 0, 'pending');

-- Insert sample study materials (FIXED: uploaded_by should reference teachers.id)
INSERT INTO study_materials(title, description, file_path, file_name, file_type, uploaded_by, subject, is_public) VALUES
('Programming Basics Guide', 'Complete guide for programming fundamentals', 'materials/programming_guide.pdf', 'programming_guide.pdf', 'pdf', 1, 'Programming', TRUE),
('SQL Cheat Sheet', 'Quick reference for SQL commands', 'materials/sql_cheatsheet.pdf', 'sql_cheatsheet.pdf', 'pdf', 1, 'Database', TRUE),
('Sample Questions Bank', 'Collection of practice questions', 'materials/questions_bank.docx', 'questions_bank.docx', 'docx', 1, 'General', FALSE);

-- Insert system settings
INSERT INTO system_settings(setting_key, setting_value, setting_type, description) VALUES
('site_name', 'SmartExaminer', 'string', 'Name of the examination system'),
('max_exam_duration', '180', 'integer', 'Maximum exam duration in minutes'),
('allow_tab_switch', 'false', 'boolean', 'Whether to allow tab switching during exams'),
('max_file_size', '10485760', 'integer', 'Maximum file upload size in bytes'),
('passing_percentage', '40', 'integer', 'Default passing percentage for exams'),
('result_publication_delay', '24', 'integer', 'Delay in hours before publishing results'),
('system_maintenance', 'false', 'boolean', 'System maintenance mode'),
('profile_picture_size', '2097152', 'integer', 'Maximum profile picture size in bytes'),
('allowed_profile_picture_types', 'jpg,jpeg,png,gif', 'string', 'Allowed profile picture file types'),
('student_photo_size', '2097152', 'integer', 'Maximum student photo size in bytes'),
('allowed_student_photo_types', 'jpg,jpeg,png', 'string', 'Allowed student photo file types');

-- Insert sample notifications (FIXED: user_id should reference users.id)
INSERT INTO notifications(user_id, title, message, type, related_id, related_type) VALUES
(4, 'Exam Completed', 'You have successfully completed the Midterm Examination.', 'success', 1, 'exam'),
(5, 'New Study Material', 'New study material "Programming Basics Guide" has been uploaded.', 'info', 1, 'material'),
(4, 'Upcoming Exam', 'You have an exam "Database Management Systems Test" scheduled tomorrow.', 'warning', 2, 'exam');

-- Insert sample audit logs
INSERT INTO audit_logs(user_id, action, table_name, record_id, ip_address) VALUES
(1, 'LOGIN', 'users', 1, '192.168.1.100'),
(2, 'CREATE_EXAM', 'exams', 1, '192.168.1.101'),
(4, 'START_EXAM', 'exam_participations', 1, '192.168.1.102');

-- Create triggers
DELIMITER //

-- Create a trigger to automatically update teacher_name when teacher is updated
CREATE TRIGGER update_exam_teacher_name 
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
    IF NEW.name != OLD.name THEN
        UPDATE exams e
        JOIN teachers t ON e.teacher_id = t.id
        SET e.teacher_name = NEW.name
        WHERE t.user_id = NEW.id;
    END IF;
END//

CREATE TRIGGER after_question_insert
AFTER INSERT ON questions
FOR EACH ROW
BEGIN
    UPDATE exams 
    SET total_questions = total_questions + 1,
        total_marks = total_marks + NEW.marks
    WHERE id = NEW.exam_id;
END//

CREATE TRIGGER after_student_answer
AFTER INSERT ON student_answers
FOR EACH ROW
BEGIN
    DECLARE correct_answer VARCHAR(10);
    DECLARE question_marks INT;
    
    -- Get correct answer and marks
    SELECT q.correct_answer, q.marks INTO correct_answer, question_marks
    FROM questions q
    WHERE q.id = NEW.question_id;
    
    -- Update if answer is correct
    IF NEW.student_answer = correct_answer THEN
        UPDATE student_answers 
        SET is_correct = TRUE,
            marks_obtained = question_marks
        WHERE id = NEW.id;
    END IF;
END//

DELIMITER ;

-- Create views for common queries
CREATE VIEW teacher_dashboard AS
SELECT 
    u.id as user_id,
    u.name,
    u.email,
    u.profile_picture,
    t.qualification,
    t.department,
    COUNT(DISTINCT e.id) as total_exams,
    COUNT(DISTINCT q.id) as total_questions,
    COUNT(DISTINCT sm.id) as total_materials
FROM users u
JOIN teachers t ON u.id = t.user_id
LEFT JOIN exams e ON t.id = e.teacher_id
LEFT JOIN questions q ON e.id = q.exam_id
LEFT JOIN study_materials sm ON t.id = sm.uploaded_by
WHERE u.role = 'teacher'
GROUP BY u.id, u.name, u.email, u.profile_picture, t.qualification, t.department;

CREATE VIEW student_dashboard AS
SELECT 
    u.id as user_id,
    u.name,
    u.email,
    u.profile_picture,
    s.registration_id,
    s.department,
    s.semester,
    COUNT(DISTINCT ep.id) as participated_exams,
    COUNT(DISTINCT CASE WHEN ep.submitted_at IS NOT NULL THEN ep.id END) as completed_exams,
    COUNT(DISTINCT CASE WHEN ep.result = 'pass' THEN ep.id END) as passed_exams
FROM users u
JOIN students s ON u.id = s.user_id
LEFT JOIN exam_participations ep ON s.id = ep.student_id
WHERE u.role = 'student'
GROUP BY u.id, u.name, u.email, u.profile_picture, s.registration_id, s.department, s.semester;

-- Create a view for exam details with proper teacher information
CREATE OR REPLACE VIEW exam_details_view AS
SELECT 
    e.id,
    e.title,
    e.description,
    e.teacher_id,
    e.teacher_name,
    e.subject,
    e.total_questions,
    e.total_marks,
    e.duration_minutes,
    e.passing_marks,
    e.start_time,
    e.end_time,
    e.is_active,
    e.instructions,
    e.show_instructions,
    e.created_at,
    e.updated_at,
    u.name as teacher_name_view,
    u.profile_picture as teacher_profile_picture,
    t.department as teacher_department,
    COUNT(DISTINCT ep.id) as total_participations,
    COUNT(DISTINCT CASE WHEN ep.submitted_at IS NOT NULL THEN ep.id END) as completed_participations,
    COUNT(DISTINCT q.id) as total_questions_count
FROM exams e
JOIN teachers t ON e.teacher_id = t.id
JOIN users u ON t.user_id = u.id
LEFT JOIN exam_participations ep ON e.id = ep.exam_id
LEFT JOIN questions q ON e.id = q.exam_id
GROUP BY 
    e.id, e.title, e.description, e.teacher_id, e.teacher_name, e.subject,
    e.total_questions, e.total_marks, e.duration_minutes, e.passing_marks,
    e.start_time, e.end_time, e.is_active, e.instructions, e.show_instructions,
    e.created_at, e.updated_at,
    u.name, u.profile_picture, t.department;

-- Create a view for student exam questions (without answers)
CREATE VIEW student_exam_questions AS
SELECT 
    q.id,
    q.exam_id,
    q.question_text,
    q.question_type,
    q.option_a,
    q.option_b,
    q.option_c,
    q.option_d,
    q.option_e,
    q.option_f,
    q.marks,
    q.difficulty_level,
    q.word_limit,
    q.pairs,
    NULL as correct_answer,  -- Hide correct answer from students
    NULL as explanation      -- Hide explanation from students
FROM questions q
WHERE q.exam_id IN (SELECT exam_id FROM exams WHERE is_active = TRUE);

-- Create a view for teacher exam questions (with answers)
CREATE VIEW teacher_exam_questions AS
SELECT 
    q.*,
    e.title as exam_title,
    u.name as teacher_name
FROM questions q
JOIN exams e ON q.exam_id = e.id
JOIN teachers t ON e.teacher_id = t.id
JOIN users u ON t.user_id = u.id;

-- Create stored procedures
DELIMITER //

CREATE PROCEDURE GetStudentExamResults(IN student_id INT)
BEGIN
    SELECT 
        e.title as exam_name,
        ep.obtained_marks,
        ep.percentage,
        ep.result,
        ep.submitted_at,
        e.total_marks
    FROM exam_participations ep
    JOIN exams e ON ep.exam_id = e.id
    WHERE ep.student_id = student_id 
    AND ep.submitted_at IS NOT NULL
    ORDER BY ep.submitted_at DESC;
END//

CREATE PROCEDURE GetTeacherStatistics(IN teacher_id INT)
BEGIN
    SELECT 
        COUNT(DISTINCT e.id) as total_exams,
        COUNT(DISTINCT q.id) as total_questions,
        COUNT(DISTINCT ep.id) as total_participations,
        COUNT(DISTINCT sm.id) as total_materials,
        AVG(COALESCE(ep.percentage, 0)) as avg_student_performance
    FROM teachers t
    LEFT JOIN exams e ON t.id = e.teacher_id
    LEFT JOIN questions q ON e.id = q.exam_id
    LEFT JOIN exam_participations ep ON e.id = ep.exam_id
    LEFT JOIN study_materials sm ON t.id = sm.uploaded_by
    WHERE t.id = teacher_id;
END//

CREATE PROCEDURE CalculateExamResult(IN participation_id INT)
BEGIN
    DECLARE total_marks DECIMAL(5,2);
    DECLARE obtained_marks DECIMAL(5,2);
    DECLARE percentage DECIMAL(5,2);
    DECLARE exam_total_marks INT;
    DECLARE passing_marks INT;
    
    -- Calculate obtained marks
    SELECT COALESCE(SUM(sa.marks_obtained), 0) INTO obtained_marks
    FROM student_answers sa
    WHERE sa.participation_id = participation_id;
    
    -- Get exam details
    SELECT e.total_marks, e.passing_marks INTO exam_total_marks, passing_marks
    FROM exam_participations ep
    JOIN exams e ON ep.exam_id = e.id
    WHERE ep.id = participation_id;
    
    -- Calculate percentage
    IF exam_total_marks > 0 THEN
        SET percentage = (obtained_marks / exam_total_marks) * 100;
    ELSE
        SET percentage = 0;
    END IF;
    
    -- Update participation
    UPDATE exam_participations 
    SET obtained_marks = obtained_marks,
        percentage = percentage,
        result = CASE WHEN percentage >= passing_marks THEN 'pass' ELSE 'fail' END,
        submitted_at = NOW()
    WHERE id = participation_id;
    
    -- Insert into results table
    INSERT INTO exam_results (participation_id, total_questions, attempted_questions, correct_answers, total_marks, obtained_marks, percentage)
    SELECT 
        participation_id,
        COUNT(DISTINCT q.id),
        COUNT(DISTINCT sa.question_id),
        COUNT(DISTINCT CASE WHEN sa.is_correct = TRUE THEN sa.question_id END),
        exam_total_marks,
        obtained_marks,
        percentage
    FROM questions q
    LEFT JOIN student_answers sa ON q.id = sa.question_id AND sa.participation_id = participation_id
    WHERE q.exam_id = (SELECT exam_id FROM exam_participations WHERE id = participation_id);
    
END//

CREATE PROCEDURE UpdateUserProfile(
    IN user_id INT,
    IN user_name VARCHAR(100),
    IN user_email VARCHAR(150),
    IN profile_pic VARCHAR(255)
)
BEGIN
    UPDATE users 
    SET name = user_name,
        email = user_email,
        profile_picture = COALESCE(profile_pic, profile_picture),
        updated_at = NOW()
    WHERE id = user_id;
END//

-- Add GenerateRegistrationID function
CREATE FUNCTION GenerateRegistrationID() 
RETURNS VARCHAR(50)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE new_id VARCHAR(50);
    DECLARE counter INT DEFAULT 1;
    
    WHILE TRUE DO
        SET new_id = CONCAT('STU', YEAR(CURDATE()), LPAD(counter, 4, '0'));
        
        -- Check if this ID already exists
        IF NOT EXISTS (SELECT 1 FROM students WHERE registration_id = new_id) THEN
            RETURN new_id;
        END IF;
        
        SET counter = counter + 1;
    END WHILE;
END//

DELIMITER ;

-- Create indexes for better performance
CREATE INDEX idx_questions_exam_id ON questions(exam_id);
CREATE INDEX idx_exam_participations_student_exam ON exam_participations(student_id, exam_id);
CREATE INDEX idx_student_answers_participation ON student_answers(participation_id);
CREATE INDEX idx_study_materials_uploaded ON study_materials(uploaded_by);
CREATE INDEX idx_notifications_user_read ON notifications(user_id, is_read);
CREATE INDEX idx_audit_logs_user_action ON audit_logs(user_id, action);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_exam_instructions_exam_id ON exam_instructions(exam_id);

-- Upload processing code for study materials
DELIMITER //

CREATE PROCEDURE UploadStudyMaterial(
    IN p_title VARCHAR(200),
    IN p_description TEXT,
    IN p_file_path VARCHAR(500),
    IN p_file_name VARCHAR(255),
    IN p_file_size INT,
    IN p_file_type ENUM('pdf', 'csv', 'doc', 'docx', 'txt', 'ppt', 'pptx', 'jpg', 'jpeg', 'png'),
    IN p_uploaded_by INT,
    IN p_subject VARCHAR(100),
    IN p_is_public BOOLEAN
)
BEGIN
    INSERT INTO study_materials (title, description, file_path, file_name, file_size, file_type, uploaded_by, subject, is_public) 
    VALUES (p_title, p_description, p_file_path, p_file_name, p_file_size, p_file_type, p_uploaded_by, p_subject, p_is_public);
END//

DELIMITER ;

-- Display success message
SELECT 'SmartExaminer Database Successfully Created with Simplified Exam Participation System!' as message;