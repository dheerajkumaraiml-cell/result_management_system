<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%
String role = (String) session.getAttribute("role");
String user = (String) session.getAttribute("username");

if(role == null){
    response.sendRedirect("index.html");
    return;
}

int students = 0, teachers = 0, pending = 0, totalMarks = 0;
try {
    Connection con = com.mycompany.project2.DBConnection.getConnection();
    ResultSet r1 = con.createStatement().executeQuery("SELECT COUNT(*) FROM users WHERE role='Student'");
    if(r1.next()) students = r1.getInt(1);
    ResultSet r2 = con.createStatement().executeQuery("SELECT COUNT(*) FROM users WHERE role='Teacher'");
    if(r2.next()) teachers = r2.getInt(1);
    ResultSet r3 = con.createStatement().executeQuery("SELECT COUNT(*) FROM users WHERE status='PENDING'");
    if(r3.next()) pending = r3.getInt(1);
    ResultSet r4 = con.createStatement().executeQuery("SELECT COUNT(*) FROM marks");
    if(r4.next()) totalMarks = r4.getInt(1);
    con.close();
} catch(Exception e){ e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Dashboard – RMS</title>
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;600;700&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
<style>
  :root {
    --bg:#0a0e1a; --sidebar:#0f1525; --sidebar-w:250px;
    --card:rgba(255,255,255,0.04); --border:rgba(255,255,255,0.08);
    --accent:#6c63ff; --accent2:#ff6b6b; --success:#00d68f; --warn:#ffc107;
    --text:#e8eaed; --muted:#8892a4;
  }
  *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
  body { font-family:'Sora',sans-serif; background:var(--bg); color:var(--text); display:flex; min-height:100vh; overflow-x:hidden; }

  /* ── Sidebar ── */
  .sidebar {
    width:var(--sidebar-w); min-height:100vh; background:var(--sidebar);
    border-right:1px solid var(--border);
    display:flex; flex-direction:column; padding:24px 16px;
    position:fixed; top:0; left:0; z-index:100;
    animation: slideRight 0.5s cubic-bezier(0.16,1,0.3,1) both;
  }
  @keyframes slideRight { from{transform:translateX(-100%)} to{transform:translateX(0)} }

  .sidebar-brand { display:flex; align-items:center; gap:12px; padding:8px; margin-bottom:32px; }
  .sidebar-icon { width:40px; height:40px; border-radius:12px; background:linear-gradient(135deg,var(--accent),#8b5cf6); display:flex; align-items:center; justify-content:center; font-size:18px; box-shadow:0 4px 16px rgba(108,99,255,0.4); flex-shrink:0; }
  .sidebar-brand h2 { font-size:16px; font-weight:700; letter-spacing:-0.3px; }
  .sidebar-brand p  { font-size:11px; color:var(--muted); font-family:'JetBrains Mono',monospace; }

  .nav-section { font-size:10px; text-transform:uppercase; letter-spacing:1.5px; color:var(--muted); padding:0 10px; margin:16px 0 8px; }

  .nav-link {
    display:flex; align-items:center; gap:12px;
    padding:11px 14px; border-radius:10px; margin:3px 0;
    text-decoration:none; color:var(--muted); font-size:14px; font-weight:500;
    transition:all 0.25s ease;
    position:relative; overflow:hidden;
  }
  .nav-link::before {
    content:''; position:absolute; left:0; top:0; bottom:0; width:3px;
    background:var(--accent); border-radius:0 3px 3px 0;
    transform:scaleY(0); transition:transform 0.25s ease;
  }
  .nav-link:hover, .nav-link.active {
    background:rgba(108,99,255,0.12); color:var(--text);
  }
  .nav-link:hover::before, .nav-link.active::before { transform:scaleY(1); }
  .nav-link.active { color:white; }

  .nav-link span.badge {
    margin-left:auto; background:var(--accent2); color:white;
    font-size:10px; font-weight:700; padding:2px 7px; border-radius:20px;
    animation: pulseBadge 2s ease infinite;
  }
  @keyframes pulseBadge { 0%,100%{opacity:1} 50%{opacity:0.6} }

  .sidebar-bottom { margin-top:auto; }
  .logout-btn {
    display:flex; align-items:center; gap:10px;
    padding:11px 14px; border-radius:10px; text-decoration:none;
    color:#ff6b6b; font-size:14px; font-weight:600;
    background:rgba(255,107,107,0.08); border:1px solid rgba(255,107,107,0.2);
    transition:all 0.25s ease;
  }
  .logout-btn:hover { background:rgba(255,107,107,0.15); transform:translateX(3px); }

  .user-card {
    background:var(--card); border:1px solid var(--border); border-radius:12px;
    padding:14px; margin-bottom:16px;
    display:flex; align-items:center; gap:12px;
  }
  .avatar {
    width:38px; height:38px; border-radius:10px; flex-shrink:0;
    background:linear-gradient(135deg,var(--accent),var(--accent2));
    display:flex; align-items:center; justify-content:center;
    font-size:16px; font-weight:700;
  }
  .user-info p  { font-size:13px; font-weight:600; }
  .user-info span { font-size:11px; color:var(--muted); font-family:'JetBrains Mono',monospace; }

  /* ── Main content ── */
  .main {
    margin-left:var(--sidebar-w); flex:1; padding:32px;
    animation: fadeInMain 0.6s 0.2s ease both;
  }
  @keyframes fadeInMain { from{opacity:0;transform:translateY(10px)} to{opacity:1;transform:translateY(0)} }

  .page-header { margin-bottom:28px; }
  .page-header h1 { font-size:26px; font-weight:700; letter-spacing:-0.5px; }
  .page-header p  { color:var(--muted); font-size:14px; margin-top:4px; }

  .breadcrumb { display:flex; align-items:center; gap:8px; font-size:12px; color:var(--muted); margin-bottom:8px; }
  .breadcrumb span { color:var(--text); }

  /* ── Stat cards ── */
  .stats-grid { display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:16px; margin-bottom:28px; }

  .stat-card {
    background:var(--card); border:1px solid var(--border); border-radius:16px; padding:22px;
    position:relative; overflow:hidden;
    transition:all 0.3s ease;
    animation: cardUp 0.5s ease both;
  }
  .stat-card:nth-child(1){animation-delay:0.1s}
  .stat-card:nth-child(2){animation-delay:0.15s}
  .stat-card:nth-child(3){animation-delay:0.2s}
  .stat-card:nth-child(4){animation-delay:0.25s}

  @keyframes cardUp { from{opacity:0;transform:translateY(20px)} to{opacity:1;transform:translateY(0)} }
  .stat-card:hover { transform:translateY(-4px); border-color:rgba(108,99,255,0.3); box-shadow:0 12px 32px rgba(0,0,0,0.3); }

  .stat-card .glow {
    position:absolute; top:-30px; right:-30px; width:100px; height:100px;
    border-radius:50%; filter:blur(30px); opacity:0.3;
  }
  .stat-card:nth-child(1) .glow { background:var(--accent); }
  .stat-card:nth-child(2) .glow { background:var(--success); }
  .stat-card:nth-child(3) .glow { background:var(--accent2); }
  .stat-card:nth-child(4) .glow { background:var(--warn); }

  .stat-icon { font-size:28px; margin-bottom:12px; }
  .stat-value { font-size:36px; font-weight:700; font-family:'JetBrains Mono',monospace; line-height:1; }
  .stat-label { font-size:13px; color:var(--muted); margin-top:6px; }
  .stat-trend { font-size:11px; margin-top:8px; display:flex; align-items:center; gap:4px; }
  .stat-trend.up   { color:var(--success); }
  .stat-trend.warn { color:var(--warn); }

  /* ── Quick actions grid ── */
  .section-title { font-size:16px; font-weight:700; margin-bottom:16px; display:flex; align-items:center; gap:8px; }
  .section-title::after { content:''; flex:1; height:1px; background:var(--border); }

  .actions-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(180px,1fr)); gap:14px; margin-bottom:28px; }

  .action-card {
    background:var(--card); border:1px solid var(--border); border-radius:14px;
    padding:20px; text-decoration:none; color:var(--text);
    display:flex; flex-direction:column; gap:10px;
    transition:all 0.3s ease;
    animation: cardUp 0.5s ease both;
    position:relative; overflow:hidden;
  }
  .action-card:nth-child(1){animation-delay:0.3s}
  .action-card:nth-child(2){animation-delay:0.35s}
  .action-card:nth-child(3){animation-delay:0.4s}
  .action-card:nth-child(4){animation-delay:0.45s}

  .action-card:hover {
    transform:translateY(-3px) scale(1.01);
    border-color:var(--accent); background:rgba(108,99,255,0.08);
    box-shadow:0 8px 24px rgba(108,99,255,0.2);
  }
  .action-card:hover .action-arrow { transform:translateX(4px); }
  .action-icon { font-size:26px; }
  .action-title { font-size:14px; font-weight:600; }
  .action-desc  { font-size:12px; color:var(--muted); }
  .action-arrow { color:var(--accent); font-size:16px; transition:transform 0.25s ease; margin-top:auto; }

  /* ── Welcome banner ── */
  .welcome-banner {
    background:linear-gradient(135deg,rgba(108,99,255,0.15),rgba(139,92,246,0.1));
    border:1px solid rgba(108,99,255,0.25); border-radius:16px;
    padding:24px 28px; margin-bottom:28px;
    display:flex; align-items:center; gap:20px;
    animation: cardUp 0.5s 0.05s ease both;
  }
  .welcome-banner .big-emoji { font-size:48px; flex-shrink:0; }
  .welcome-banner h2 { font-size:20px; font-weight:700; margin-bottom:4px; }
  .welcome-banner p  { font-size:13px; color:var(--muted); }

  /* Counter animation */
  .counter { display:inline-block; }
</style>
</head>
<body>

<!-- ── SIDEBAR ── -->
<nav class="sidebar">
  <div class="sidebar-brand">
    <div class="sidebar-icon">🎓</div>
    <div>
      <h2>RMS Pro</h2>
      <p>// v2.0</p>
    </div>
  </div>

  <div class="user-card">
    <div class="avatar"><%=user.substring(0,1).toUpperCase()%></div>
    <div class="user-info">
      <p><%=user%></p>
      <span><%=role%></span>
    </div>
  </div>

  <div class="nav-section">Navigation</div>

  <a href="dashboard.jsp" class="nav-link active">🏠 <span>Dashboard</span></a>

  <% if("Admin".equals(role)) { %>
    <a href="approveUsers.jsp" class="nav-link">
      ✅ <span>Approve Users</span>
      <% if(pending > 0) { %><span class="badge"><%=pending%></span><% } %>
    </a>
    <a href="uploadMarks.jsp"  class="nav-link">📝 <span>Upload Marks</span></a>
    <a href="attendance.jsp"   class="nav-link">📅 <span>Attendance</span></a>
    <a href="ViewResultServlet" class="nav-link">📊 <span>View Results</span></a>
  <% } else if("Teacher".equals(role)) { %>
    <a href="uploadMarks.jsp"  class="nav-link">📝 <span>Upload Marks</span></a>
    <a href="attendance.jsp"   class="nav-link">📅 <span>Attendance</span></a>
    <a href="ViewResultServlet" class="nav-link">📊 <span>View Results</span></a>
  <% } else { %>
    <a href="ViewResultServlet" class="nav-link">📊 <span>My Results</span></a>
  <% } %>

  <div class="sidebar-bottom">
    <a href="LogoutServlet" class="logout-btn">🚪 <span>Logout</span></a>
  </div>
</nav>

<!-- ── MAIN ── -->
<main class="main">

  <div class="page-header">
    <div class="breadcrumb">🏠 <span>Dashboard</span></div>
    <h1>Dashboard</h1>
    <p>Overview of your academic portal</p>
  </div>

  <!-- Welcome banner -->
  <div class="welcome-banner">
    <div class="big-emoji">
      <% if("Admin".equals(role)){%>⚙️<% }else if("Teacher".equals(role)){%>👩‍🏫<% }else{%>🎒<% } %>
    </div>
    <div>
      <h2>Welcome back, <%=user%>!</h2>
      <p>You're logged in as <strong><%=role%></strong>. Here's your portal overview.</p>
    </div>
  </div>

  <!-- Stats (Admin only) -->
  <% if("Admin".equals(role)) { %>
  <div class="section-title">📈 System Overview</div>
  <div class="stats-grid">
    <div class="stat-card">
      <div class="glow"></div>
      <div class="stat-icon">🎒</div>
      <div class="stat-value counter" data-target="<%=students%>">0</div>
      <div class="stat-label">Total Students</div>
      <div class="stat-trend up">↑ Enrolled</div>
    </div>
    <div class="stat-card">
      <div class="glow"></div>
      <div class="stat-icon">👩‍🏫</div>
      <div class="stat-value counter" data-target="<%=teachers%>">0</div>
      <div class="stat-label">Total Teachers</div>
      <div class="stat-trend up">↑ Active</div>
    </div>
    <div class="stat-card">
      <div class="glow"></div>
      <div class="stat-icon">⏳</div>
      <div class="stat-value counter" data-target="<%=pending%>">0</div>
      <div class="stat-label">Pending Approvals</div>
      <div class="stat-trend warn">⚠ Needs action</div>
    </div>
    <div class="stat-card">
      <div class="glow"></div>
      <div class="stat-icon">📊</div>
      <div class="stat-value counter" data-target="<%=totalMarks%>">0</div>
      <div class="stat-label">Marks Records</div>
      <div class="stat-trend up">↑ Uploaded</div>
    </div>
  </div>
  <% } %>

  <!-- Quick Actions -->
  <div class="section-title">⚡ Quick Actions</div>
  <div class="actions-grid">
    <% if("Admin".equals(role) || "Teacher".equals(role)) { %>
    <a href="uploadMarks.jsp" class="action-card">
      <div class="action-icon">📝</div>
      <div class="action-title">Upload Marks</div>
      <div class="action-desc">Enter student grades for a subject</div>
      <div class="action-arrow">→</div>
    </a>
    <a href="attendance.jsp" class="action-card">
      <div class="action-icon">📅</div>
      <div class="action-title">Attendance</div>
      <div class="action-desc">Mark student attendance records</div>
      <div class="action-arrow">→</div>
    </a>
    <% } %>
    <a href="ViewResultServlet" class="action-card">
      <div class="action-icon">📊</div>
      <div class="action-title">View Results</div>
      <div class="action-desc">
        <% if("Student".equals(role)) { %>Check your academic results<% } else { %>Browse all student records<% } %>
      </div>
      <div class="action-arrow">→</div>
    </a>
    <% if("Admin".equals(role)) { %>
    <a href="approveUsers.jsp" class="action-card">
      <div class="action-icon">✅</div>
      <div class="action-title">Approve Users</div>
      <div class="action-desc"><%=pending%> pending approval(s)</div>
      <div class="action-arrow">→</div>
    </a>
    <% } %>
  </div>

</main>

<script>
/* ── Animated counters ── */
document.querySelectorAll('.counter').forEach(el => {
  const target = parseInt(el.dataset.target) || 0;
  const duration = 1200;
  const step = target / (duration / 16);
  let current = 0;

  const update = () => {
    current = Math.min(current + step, target);
    el.textContent = Math.floor(current);
    if (current < target) requestAnimationFrame(update);
  };

  // Start after card animation
  setTimeout(update, 500);
});

/* ── Active nav highlight ── */
document.querySelectorAll('.nav-link').forEach(link => {
  link.addEventListener('click', function() {
    document.querySelectorAll('.nav-link').forEach(l => l.classList.remove('active'));
    this.classList.add('active');
  });
});
</script>
</body>
</html>
