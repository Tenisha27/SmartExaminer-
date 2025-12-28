<?php
session_start();
require_once "../includes/functions.php";

if (!isset($_SESSION['user_id']) || $_SESSION['role'] !== 'student') {
    http_response_code(403);
    exit('Access Denied');
}

$participation_id = $_GET['participation_id'] ?? 0;
$student_id = getStudentByUserId($_SESSION['user_id'])['id'];

// Get result details
$result_details = getExamResultsWithDetails($participation_id);

// Verify the result belongs to the current student
if (!$result_details || $result_details['student_id'] != $student_id) {
    http_response_code(404);
    exit('Result not found');
}

// Get detailed answers
$detailed_answers = getDetailedStudentAnswers($participation_id);
?>

<div class="result-details">
    <div class="row mb-4">
        <div class="col-md-6">
            <h6>Exam Information</h6>
            <table class="table table-sm">
                <tr>
                    <td><strong>Exam Name:</strong></td>
                    <td><?php echo htmlspecialchars($result_details['exam_name']); ?></td>
                </tr>
                <tr>
                    <td><strong>Student Name:</strong></td>
                    <td><?php echo htmlspecialchars($result_details['student_name']); ?></td>
                </tr>
                <tr>
                    <td><strong>Registration ID:</strong></td>
                    <td><?php echo htmlspecialchars($result_details['registration_id']); ?></td>
                </tr>
            </table>
        </div>
        <div class="col-md-6">
            <h6>Performance Summary</h6>
            <table class="table table-sm">
                <tr>
                    <td><strong>Total Marks:</strong></td>
                    <td><?php echo $result_details['total_marks']; ?></td>
                </tr>
                <tr>
                    <td><strong>Marks Obtained:</strong></td>
                    <td><strong><?php echo number_format($result_details['obtained_marks'], 2); ?></strong></td>
                </tr>
                <tr>
                    <td><strong>Percentage:</strong></td>
                    <td><span class="badge bg-<?php echo $result_details['percentage'] >= 40 ? 'success' : 'danger'; ?>">
                        <?php echo number_format($result_details['percentage'], 2); ?>%
                    </span></td>
                </tr>
                <tr>
                    <td><strong>Result:</strong></td>
                    <td><span class="badge bg-<?php echo $result_details['result'] === 'pass' ? 'success' : 'danger'; ?>">
                        <?php echo ucfirst($result_details['result']); ?>
                    </span></td>
                </tr>
            </table>
        </div>
    </div>

    <?php if (!empty($detailed_answers)): ?>
    <h6 class="mb-3">Question-wise Performance</h6>
    <div class="table-responsive">
        <table class="table table-sm table-bordered">
            <thead>
                <tr>
                    <th>Question</th>
                    <th>Your Answer</th>
                    <th>Correct Answer</th>
                    <th>Marks</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <?php foreach ($detailed_answers as $answer): ?>
                <tr>
                    <td><?php echo substr(strip_tags($answer['question_text']), 0, 100); ?>...</td>
                    <td><?php echo htmlspecialchars($answer['student_answer'] ?? 'Not Attempted'); ?></td>
                    <td><?php echo htmlspecialchars($answer['correct_answer']); ?></td>
                    <td><?php echo $answer['marks_obtained']; ?>/<?php echo $answer['question_marks']; ?></td>
                    <td>
                        <span class="badge bg-<?php echo $answer['is_correct'] ? 'success' : 'danger'; ?>">
                            <?php echo $answer['is_correct'] ? 'Correct' : 'Incorrect'; ?>
                        </span>
                    </td>
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
    <?php endif; ?>
</div>