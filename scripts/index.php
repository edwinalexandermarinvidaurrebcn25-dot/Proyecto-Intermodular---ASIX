<?php
session_start();

$ldap_host = "ldap://10.9.10.11";
$domain = "cibernova.local";
$base_dn = "DC=cibernova,DC=local";
$error = "";

if (isset($_GET['logout'])) {
    session_destroy();
    header("Location: index.php");
    exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $user = trim($_POST['username'] ?? '');
    $pass = $_POST['password'] ?? '';

    if ($user !== '' && $pass !== '') {
        $conn = @ldap_connect($ldap_host);
        ldap_set_option($conn, LDAP_OPT_PROTOCOL_VERSION, 3);
        ldap_set_option($conn, LDAP_OPT_REFERRALS, 0);

        $bind_user = str_contains($user, '@') ? $user : "$user@$domain";
        if (@ldap_bind($conn, $bind_user, $pass)) {
            $sam = explode('@', $user)[0];
            $filter = "(sAMAccountName=" . ldap_escape($sam, "", LDAP_ESCAPE_FILTER) . ")";
            $search = @ldap_search($conn, $base_dn, $filter, ["displayName", "department", "memberOf", "mail"]);
            $entries = $search ? ldap_get_entries($conn, $search) : ["count" => 0];

            $displayName = $entries[0]["displayname"][0] ?? $sam;
            $department = $entries[0]["department"][0] ?? "Administración / TI";
            $groups = [];
            $shares = [];

            if (!empty($entries[0]["memberof"])) {
                for ($i = 0; $i < $entries[0]["memberof"]["count"]; $i++) {
                    if (preg_match('/CN=([^,]+)/', $entries[0]["memberof"][$i], $m)) {
                        $groups[] = $m[1];
                        if (str_starts_with($m[1], 'GG_')) {
                            $shares[] = "\\\\FS01\\" . substr($m[1], 3);
                        }
                    }
                }
            }

            $_SESSION['user'] = [
                'sam' => $sam,
                'name' => $displayName,
                'dept' => $department,
                'groups' => $groups,
                'shares' => $shares
            ];
            header("Location: index.php");
            exit;
        } else {
            $error = "Credenciales incorrectas o cuenta bloqueada en Active Directory.";
        }
    } else {
        $error = "Introduce tu usuario y contraseña del dominio.";
    }
}

$u = $_SESSION['user'] ?? null;
?>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>CiberNova Solutions · Intranet Corporativa</title>
  <style>
    :root {
      --bg: #0B1120;
      --surface: #111827;
      --card: #1E293B;
      --border: #334155;
      --primary: #38BDF8;
      --accent: #6366F1;
      --text: #F8FAFC;
      --muted: #94A3B8;
      --ok: #10B981;
      --err: #EF4444;
    }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: 'Inter', 'Segoe UI', system-ui, sans-serif;
      background: radial-gradient(circle at top right, #1E1B4B, var(--bg) 55%);
      color: var(--text);
      min-height: 100vh;
      display: flex;
      flex-direction: column;
    }
    .login-wrap {
      margin: auto;
      width: 100%;
      max-width: 420px;
      padding: 1.5rem;
    }
    .login-box {
      background: rgba(30, 41, 59, 0.85);
      backdrop-filter: blur(12px);
      border: 1px solid var(--border);
      border-radius: 16px;
      padding: 2.2rem;
      box-shadow: 0 20px 40px rgba(0,0,0,0.45);
    }
    .brand { display: flex; align-items: center; gap: 0.75rem; margin-bottom: 1.5rem; }
    .logo {
      width: 42px; height: 42px; border-radius: 10px;
      background: linear-gradient(135deg, var(--primary), var(--accent));
      display: grid; place-items: center; font-weight: 800; font-size: 1.2rem; color: #0B1120;
    }
    .brand h1 { font-size: 1.25rem; letter-spacing: -0.02em; }
    .brand span { font-size: 0.8rem; color: var(--primary); display: block; }
    label { display: block; font-size: 0.85rem; color: var(--muted); margin-bottom: 0.4rem; }
    input {
      width: 100%; padding: 0.75rem 0.9rem; margin-bottom: 1.1rem;
      background: var(--bg); border: 1px solid var(--border); border-radius: 8px;
      color: var(--text); font-size: 0.95rem; outline: none;
    }
    input:focus { border-color: var(--primary); }
    button {
      width: 100%; padding: 0.8rem; border: none; border-radius: 8px;
      background: linear-gradient(135deg, var(--primary), var(--accent));
      color: #0B1120; font-weight: 700; font-size: 0.95rem; cursor: pointer;
    }
    .alert {
      background: rgba(239, 68, 68, 0.15); border: 1px solid var(--err);
      color: #FCA5A5; padding: 0.7rem; border-radius: 8px; font-size: 0.85rem; margin-bottom: 1rem;
    }
    header {
      background: rgba(17, 24, 39, 0.9); backdrop-filter: blur(10px);
      border-bottom: 1px solid var(--border); padding: 1rem 5%;
      display: flex; justify-content: space-between; align-items: center;
    }
    .user-pill { display: flex; align-items: center; gap: 1rem; font-size: 0.9rem; }
    .logout {
      padding: 0.45rem 0.9rem; border-radius: 8px; text-decoration: none;
      background: rgba(239, 68, 68, 0.15); color: #FCA5A5; border: 1px solid rgba(239, 68, 68, 0.4);
      font-size: 0.82rem; font-weight: 600;
    }
    .container { max-width: 1120px; width: 100%; margin: 2rem auto; padding: 0 1.5rem; }
    .hero {
      background: linear-gradient(135deg, rgba(56,189,248,0.12), rgba(99,102,241,0.12));
      border: 1px solid var(--border); border-radius: 14px; padding: 1.6rem; margin-bottom: 1.8rem;
    }
    .hero h2 { font-size: 1.4rem; margin-bottom: 0.3rem; }
    .hero p { color: var(--muted); font-size: 0.92rem; }
    .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(230px, 1fr)); gap: 1rem; margin-bottom: 1.8rem; }
    .card {
      background: var(--card); border: 1px solid var(--border); border-radius: 12px; padding: 1.3rem;
    }
    .card small { color: var(--muted); text-transform: uppercase; font-size: 0.75rem; letter-spacing: 0.05em; }
    .card .val { font-size: 1.25rem; font-weight: 700; margin: 0.35rem 0; color: var(--primary); }
    .panel {
      background: var(--card); border: 1px solid var(--border); border-radius: 12px; padding: 1.5rem; margin-bottom: 1.5rem;
    }
    .panel h3 { font-size: 1.05rem; margin-bottom: 1rem; color: var(--primary); }
    table { width: 100%; border-collapse: collapse; font-size: 0.9rem; }
    th, td { text-align: left; padding: 0.75rem; border-bottom: 1px solid var(--border); }
    th { color: var(--muted); font-weight: 600; }
    .badge {
      display: inline-block; padding: 0.2rem 0.65rem; border-radius: 999px; font-size: 0.78rem;
      background: rgba(16, 185, 129, 0.15); color: #6EE7B7; border: 1px solid rgba(16, 185, 129, 0.35);
    }
    .tag {
      display: inline-block; margin: 0.25rem 0.35rem 0.25rem 0; padding: 0.35rem 0.7rem;
      background: var(--bg); border: 1px solid var(--border); border-radius: 6px;
      font-family: monospace; font-size: 0.85rem; color: var(--primary);
    }
    footer { margin-top: auto; text-align: center; padding: 1.2rem; color: var(--muted); font-size: 0.8rem; }
  </style>
</head>
<body>
<?php if (!$u): ?>
  <div class="login-wrap">
    <div class="login-box">
      <div class="brand">
        <div class="logo">CN</div>
        <div>
          <h1>CiberNova Solutions</h1>
          <span>Portal Intranet · SSO Active Directory</span>
        </div>
      </div>
      <?php if ($error): ?><div class="alert"><?= htmlspecialchars($error) ?></div><?php endif; ?>
      <form method="POST">
        <label>Usuario de dominio (cibernova.local)</label>
        <input type="text" name="username" placeholder="ej. begona.munoz" required autofocus>
        <label>Contraseña</label>
        <input type="password" name="password" placeholder="••••••••••••" required>
        <button type="submit">Iniciar sesión con Active Directory</button>
      </form>
    </div>
  </div>
<?php else: ?>
  <header>
    <div class="brand" style="margin:0;">
      <div class="logo">CN</div>
      <div><h1>CiberNova Intranet</h1><span>cibernova.local · VLAN 10</span></div>
    </div>
    <div class="user-pill">
      <span>👤 <strong><?= htmlspecialchars($u['name']) ?></strong> (<?= htmlspecialchars($u['dept']) ?>)</span>
      <a class="logout" href="?logout=1">Cerrar sesión</a>
    </div>
  </header>

  <div class="container">
    <div class="hero">
      <h2>Bienvenido/a, <?= htmlspecialchars($u['name']) ?></h2>
      <p>Sesión autenticada mediante LDAP contra <strong>DC01 (10.9.10.11)</strong> · Grupo 9 ASIX</p>
    </div>

    <div class="grid">
      <div class="card"><small>Servidor Web</small><div class="val">SRV01 · .21</div><span>Apache 2.4 + PHP 8.5 LDAP</span></div>
      <div class="card"><small>Directorio Activo</small><div class="val">DC01 ↔ DC02</div><span>Réplica RPC activa (.11 / .12)</span></div>
      <div class="card"><small>File Server</small><div class="val">FS01 · .31</div><span>10 Recursos SMB/NTFS</span></div>
      <div class="card"><small>Perímetro</small><div class="val">FW01 · .1</div><span>OPNsense · Filtrado pf</span></div>
    </div>

    <div class="panel">
      <h3>Tus Carpetas Departamentales Autorizadas (FS01)</h3>
      <?php if (!empty($u['shares'])): ?>
        <?php foreach ($u['shares'] as $s): ?><span class="tag"><?= htmlspecialchars($s) ?></span><?php endforeach; ?>
      <?php else: ?>
        <span class="tag">\\FS01\ (Acceso administrativo global)</span>
      <?php endif; ?>
    </div>

    <div class="panel">
      <h3>Estado en Vivo de Servicios Core</h3>
      <table>
        <thead><tr><th>Servicio</th><th>Nodo</th><th>Puerto</th><th>Estado</th></tr></thead>
        <tbody>
          <tr><td>Autenticación LDAP / DNS</td><td>DC01 / DC02</td><td>TCP/UDP 53, 389</td><td><span class="badge">● Operativo</span></td></tr>
<?php endif; ?>
  <footer>Proyecto Intermodular ASIX · Grupo 9 (Edwin Alexander &amp; Gaya Tazairt) · Barcelona</footer>
</body>
</html>
