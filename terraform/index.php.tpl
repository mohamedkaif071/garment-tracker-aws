<?php
$json = shell_exec('HOME=/tmp aws secretsmanager get-secret-value --secret-id ${secret_arn} --region eu-west-2 --query SecretString --output text');
$c = json_decode($json, true);
$db = mysqli_init();
$db->real_connect('${db_host}', $c['username'], $c['password'], 'tracker', 3306, null, MYSQLI_CLIENT_SSL);
$db->query("CREATE TABLE IF NOT EXISTS orders(id INT AUTO_INCREMENT PRIMARY KEY, shop VARCHAR(50), item VARCHAR(50), qty INT, tailor VARCHAR(50), stage VARCHAR(20) NOT NULL DEFAULT 'Cutting')");
$stages = ['Cutting','Stitching','Finishing','Packed','Delivered'];
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
  if (isset($_POST['shop'], $_POST['item'], $_POST['qty'], $_POST['tailor'])) {
    $q = max(1, (int)$_POST['qty']);
    $s = $db->prepare('INSERT INTO orders(shop,item,qty,tailor) VALUES(?,?,?,?)');
    $s->bind_param('ssis', $_POST['shop'], $_POST['item'], $q, $_POST['tailor']);
    $s->execute();
  } elseif (isset($_POST['id'], $_POST['stage']) && in_array($_POST['stage'], $stages, true)) {
    $id = (int)$_POST['id'];
    $s = $db->prepare('UPDATE orders SET stage=? WHERE id=?');
    $s->bind_param('si', $_POST['stage'], $id);
    $s->execute();
  }
  header('Location: /'); exit;
}
echo '<h1>Production Tracker</h1><form method="post"><input name="shop" placeholder="Shop" maxlength="50" required> <input name="item" placeholder="Item" maxlength="50" required> <input name="qty" type="number" min="1" placeholder="Qty" required> <input name="tailor" placeholder="Tailor code" maxlength="50" required> <button>Add order</button></form>';
echo '<table border="1" cellpadding="6"><tr><th>Order</th><th>Shop</th><th>Item</th><th>Qty</th><th>Tailor</th><th>Stage</th></tr>';
foreach ($db->query('SELECT * FROM orders ORDER BY id DESC') as $r) {
  echo '<tr><td>'.$r['id'].'</td><td>'.htmlspecialchars($r['shop']).'</td><td>'.htmlspecialchars($r['item']).'</td><td>'.$r['qty'].'</td><td>'.htmlspecialchars($r['tailor']).'</td><td><form method="post"><input type="hidden" name="id" value="'.$r['id'].'"><select name="stage">';
  foreach ($stages as $st) echo '<option'.($st === $r['stage'] ? ' selected' : '').'>'.$st.'</option>';
  echo '</select> <button>Update</button></form></td></tr>';
}
echo '</table>';
