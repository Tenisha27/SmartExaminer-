
<?php
session_start();
if(!isset($_SESSION['role'])){header('Location:index.php');exit;}
$r=$_SESSION['role'];
if($r==='admin') header('Location: admin/dashboard.php');
if($r==='teacher') header('Location: teacher/dashboard.php');
if($r==='student') header('Location: student/dashboard.php');
?>
