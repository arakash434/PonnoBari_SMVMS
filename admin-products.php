<?php
session_start();
require_once __DIR__.'/../config/database.php';
header('Content-Type: application/json; charset=utf-8');
if (($_SESSION['role'] ?? '') !== 'admin') { http_response_code(403); echo json_encode(['error'=>'Admin login required']); exit; }
$m = $_SERVER['REQUEST_METHOD'];
$d = json_decode(file_get_contents('php://input'), true) ?? [];
if ($m === 'GET') {
    $rows = $pdo->query("SELECT p.id,p.name,p.description,p.price,p.stock,p.image_url AS image,c.name AS category FROM products p JOIN categories c ON c.id=p.category_id WHERE p.is_active=1 ORDER BY p.id DESC")->fetchAll();
    echo json_encode(['products'=>$rows]); exit;
}
if ($m === 'POST' || $m === 'PUT') {
    $name=trim($d['name'] ?? ''); $cat=trim($d['category'] ?? '');
    $price=(float)($d['price'] ?? 0); $stock=(int)($d['stock'] ?? -1);
    if ($name === '' || $cat === '' || $price <= 0 || $stock < 0) { http_response_code(422); echo json_encode(['error'=>'Invalid product fields']); exit; }
    $c=$pdo->prepare('SELECT id FROM categories WHERE name=?'); $c->execute([$cat]); $cid=$c->fetchColumn();
    if (!$cid) { http_response_code(422); echo json_encode(['error'=>'Unknown category']); exit; }
    $description=$d['description'] ?? ''; $image=$d['image'] ?? '';
    if ($m === 'POST') {
        $s=$pdo->prepare('INSERT INTO products(category_id,name,description,price,stock,image_url) VALUES(?,?,?,?,?,?)');
        $s->execute([$cid,$name,$description,$price,$stock,$image]); $id=(int)$pdo->lastInsertId();
    } else {
        $id=(int)($d['id'] ?? 0); if (!$id) { http_response_code(422); echo json_encode(['error'=>'Product ID required']); exit; }
        $s=$pdo->prepare('UPDATE products SET category_id=?,name=?,description=?,price=?,stock=?,image_url=? WHERE id=?');
        $s->execute([$cid,$name,$description,$price,$stock,$image,$id]);
    }
    echo json_encode(['success'=>true,'id'=>$id]); exit;
}
if ($m === 'DELETE') {
    $id=(int)($_GET['id'] ?? 0); if (!$id) { http_response_code(422); echo json_encode(['error'=>'Product ID required']); exit; }
    $s=$pdo->prepare('UPDATE products SET is_active=0 WHERE id=?'); $s->execute([$id]); echo json_encode(['success'=>true]); exit;
}
http_response_code(405); echo json_encode(['error'=>'Method not allowed']);
