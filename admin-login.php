<?php
session_start(); require_once __DIR__.'/../config/database.php';
header('Content-Type: application/json; charset=utf-8');
$d=json_decode(file_get_contents('php://input'),true)??[];
$email=filter_var(trim($d['email']??''),FILTER_VALIDATE_EMAIL); $password=(string)($d['password']??'');
if(!$email||$password===''){http_response_code(422);echo json_encode(['error'=>'Enter email and password']);exit;}
$s=$pdo->prepare('SELECT id,full_name,email,password_hash,role FROM users WHERE email=? LIMIT 1');$s->execute([$email]);$u=$s->fetch();
if(!$u||$u['role']!=='admin'||!password_verify($password,$u['password_hash'])){http_response_code(401);echo json_encode(['error'=>'Invalid admin credentials']);exit;}
session_regenerate_id(true);$_SESSION['user_id']=(int)$u['id'];$_SESSION['role']='admin';
echo json_encode(['success'=>true,'user'=>['name'=>$u['full_name'],'email'=>$u['email']]]);
