<?php
session_start();
require_once "../includes/functions.php";

if (!isset($_SESSION['user_id']) || $_SESSION['role'] !== 'teacher') {
    http_response_code(403);
    exit('Access Denied');
}

$exam_id = $_GET['exam_id'] ?? 0;
$teacher_id = getTeacherByUserId($_SESSION['user_id'])['id'];

// Verify the exam belongs to the teacher
$exam = getExamDetails($exam_id);
if (!$exam || $exam['teacher_id'] != $teacher_id) {
    http_response_code(404);
    exit('Exam not found');
}

// Get exam participations
$participations = getExamParticipationsByExam($exam_id);

// Set headers for CSV download
header('Content-Type: text/csv; charset=utf-8');
header('Content-Disposition: attachment; filename="exam_results_' . $exam_id . '.csv"');

// Create output stream
$output = fopen('php://output', 'w');

// CSV header
fputcsv($output, [
    'Student Name',
    'Registration ID',
    'Started At',
    'Submitted At',
    'Marks Obtained',
    'Total Marks',
    'Percentage',
    'Result'
]);

// Data rows
foreach ($participations as $participation) {
    fputcsv($output, [
        $participation['student_name'],
        $participation['registration_id'],
        $participation['started_at'] ?: 'Not Started',
        $participation['submitted_at'] ?: 'Not Submitted',
        $participation['obtained_marks'],
        $exam['total_marks'],
        $participation['percentage'] ? number_format($participation['percentage'], 2) . '%' : 'N/A',
        $participation['result'] ? ucfirst($participation['result']) : 'Pending'
    ]);
}

fclose($output);
exit;