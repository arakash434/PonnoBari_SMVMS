<?php
session_start();require_once __DIR__.'/../config/database.php';header('Content-Type: application/json; charset=utf-8');
if(($_SESSION['role']??'')!=='admin'){http_response_code(403);echo json_encode(['error'=>'Admin login required']);exit;}
if($_SERVER['REQUEST_METHOD']==='GET'){
 $stats=['products'=>(int)$pdo->query('SELECT COUNT(*) FROM products WHERE is_active=1')->fetchColumn(),'orders'=>(int)$pdo->query('SELECT COUNT(*) FROM orders')->fetchColumn(),'revenue'=>(float)$pdo->query("SELECT COALESCE(SUM(subtotal),0) FROM orders WHERE status<>'Cancelled'")->fetchColumn(),'lowStock'=>(int)$pdo->query('SELECT COUNT(*) FROM products WHERE is_active=1 AND stock<5')->fetchColumn()];
 $orders=$pdo->query("SELECT o.id,o.order_number AS order_no,COALESCE(o.customer_name,u.full_name,'Customer') AS customer,o.phone,o.subtotal AS total,o.status,o.created_at AS date FROM orders o LEFT JOIN users u ON u.id=o.user_id ORDER BY o.created_at DESC LIMIT 200")->fetchAll();echo json_encode(['stats'=>$stats,'orders'=>$orders]);exit;
}
if($_SERVER['REQUEST_METHOD']==='PATCH'){$d=json_decode(file_get_contents('php://input'),true)??[];$allowed=['Pending','Processing','Shipped','Delivered','Cancelled'];if(empty($d['id'])||!in_array($d['status']??'',$allowed,true)){http_response_code(422);echo json_encode(['error'=>'Invalid order/status']);exit;}$s=$pdo->prepare('UPDATE orders SET status=? WHERE id=?');$s->execute([$d['status'],(int)$d['id']]);echo json_encode(['success'=>true]);exit;}
http_response_code(405);echo json_encode(['error'=>'Method not allowed']);
