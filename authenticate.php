
<?php
session_start();
require "db.php";

$email = trim($_POST['email']);
$pass = trim($_POST['password']);
$role = trim($_POST['role']);

if($email=="" || $pass=="" || $role==""){
    header("Location:index.php?error=Fill all fields");
    exit;
}
$stmt=$conn->prepare("SELECT id,name,email,password,role FROM users WHERE email=? AND role=? LIMIT 1");
$stmt->bind_param("ss",$email,$role);
$stmt->execute();
$res=$stmt->get_result();
if($res->num_rows===0){header("Location:index.php?error=Invalid login");exit;}

$u=$res->fetch_assoc();
if($u['password']!==$pass){header("Location:index.php?error=Wrong password");exit;}

$_SESSION['user_id']=$u['id'];
$_SESSION['name']=$u['name'];
$_SESSION['role']=$u['role'];

header("Location:redirect.php");
exit;
?>
