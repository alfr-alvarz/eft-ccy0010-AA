#!/bin/bash
# ===== EDITAR =====
DB_HOST="rds-aa.cv6am2u245m6.us-east-1.rds.amazonaws.com"
DB_USER="admin"
DB_PASS="solucioncloud"
DB_NAME="appdb"
S3_URL="https://s3-aa-static-2026.s3.us-east-1.amazonaws.com/assets"
# ==================

dnf install -y httpd php-fpm php-mysqli php-json php
systemctl enable --now php-fpm httpd

# Metadatos de la instancia (IMDSv2)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
IID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)

echo "OK" > /var/www/html/health.html

cat > /var/www/html/config.php <<EOF
<?php
define('DB_HOST', '$DB_HOST');
define('DB_USER', '$DB_USER');
define('DB_PASS', '$DB_PASS');
define('DB_NAME', '$DB_NAME');
define('S3_URL',  '$S3_URL');
define('INSTANCE_ID', '$IID');
define('AZ', '$AZ');
EOF

cat > /var/www/html/index.php <<'PHPEOF'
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
<title>EFT CCY0010 - XX</title>
<link rel="stylesheet" href="<?= S3_URL ?>/style.css">
</head><body>
<img src="<?= S3_URL ?>/logo.png" alt="logo" height="80">
<h1>Arquitectura 3 capas en AWS - AA</h1>
<p><b>Nombre:</b>Alfredo Alvarez</p>
<p><b>Instancia:</b> <?= INSTANCE_ID ?></p>
<p><b>Zona de disponibilidad:</b> <?= AZ ?></p>
<p><b>Base de datos RDS:</b> <?= $ok ? 'Conectada' : 'Sin conexion' ?></p>
<?php if ($ok): ?><p><b>Visitas registradas en RDS:</b> <?= $visitas ?></p><?php endif; ?>
</body></html>
PHPEOF

systemctl restart httpd
