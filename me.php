<?php
session_start();require_once __DIR__.'/../config/database.php';header('Content-Type: application/json');
if(empty($_SESSION['user_id'])){http_response_code(401);echo json_encode(['authenticated'=>false]);exit;}
$s=$pdo->prepare('SELECT id,full_name,email,phone,role FROM users WHERE id=?');$s->execute([$_SESSION['user_id']]);$u=$s->fetch();
echo json_encode(['authenticated'=>(bool)$u,'user'=>$u]);
