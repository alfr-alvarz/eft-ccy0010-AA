<?php
require __DIR__ . '/config.php';
mysqli_report(MYSQLI_REPORT_OFF);
$db = mysqli_init();
mysqli_options($db, MYSQLI_OPT_CONNECT_TIMEOUT, 3);
$ok = @mysqli_real_connect($db, DB_HOST, DB_USER, DB_PASS, DB_NAME);
$visitas = null;
if ($ok) {
  $db->query("CREATE TABLE IF NOT EXISTS visitas (id INT AUTO_INCREMENT PRIMARY KEY, instancia VARCHAR(30), az VARCHAR(20), fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");
  $st = $db->prepare("INSERT INTO visitas (instancia, az) VALUES (?, ?)");
  $i = INSTANCE_ID; $z = AZ;
  $st->bind_param('ss', $i, $z);
  $st->execute();
  $visitas = $db->query("SELECT COUNT(*) AS c FROM visitas")->fetch_assoc()['c'];
}
?>
<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8">
<title>EFT CCY0010 - AA</title>
<link rel="stylesheet" href="<?= S3_URL ?>/style.css">
</head><body>
<img src="<?= S3_URL ?>/logo.png" alt="logo" height="80">
<h1>Arquitectura 3 capas en AWS - AA</h1>
<p><b>Instancia:</b> <?= INSTANCE_ID ?></p>
<p><b>Zona de disponibilidad:</b> <?= AZ ?></p>
<p><b>Base de datos RDS:</b> <?= $ok ? 'Conectada' : 'Sin conexion' ?></p>
<?php if ($ok): ?><p><b>Visitas registradas en RDS:</b> <?= $visitas ?></p><?php endif; ?>
</body></html>
