<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    String role = (String) session.getAttribute("role");
    String user = (String) session.getAttribute("username");
    if(role == null || !"Admin".equals(role)){
        response.sendRedirect("index.html");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Approve Users – RMS</title>
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;600;700&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
<style>
  :root {
    --bg:#0a0e1a; --sidebar:#0f1525; --sidebar-w:250px;
    --card:rgba(255,255,255,0.04); --border:rgba(255,255,255,0.08);
    --accent:#6c63ff; --success:#00d68f; --warn:#ffc107; --danger:#ff6b6b;
    --text:#e8eaed; --muted:#8892a4;
  }
  *,*::before,*::after{margin:0;padding:0;box-sizing:border-box;}
  body{font-family:'Sora',sans-serif;background:var(--bg);color:var(--text);display:flex;min-height:100vh;}

  /* Sidebar */
  .sidebar{width:var(--sidebar-w);min-height:100vh;background:var(--sidebar);border-right:1px solid var(--border);display:flex;flex-direction:column;padding:24px 16px;position:fixed;top:0;left:0;z-index:100;animation:sideIn 0.5s ease both;}
  @keyframes sideIn{from{transform:translateX(-100%)}to{transform:translateX(0)}}
  .sidebar-brand{display:flex;align-items:center;gap:12px;padding:8px;margin-bottom:24px;}
  .sidebar-icon{width:40px;height:40px;border-radius:12px;background:linear-gradient(135deg,var(--accent),#8b5cf6);display:flex;align-items:center;justify-content:center;font-size:18px;flex-shrink:0;}
  .sidebar-brand h2{font-size:16px;font-weight:700;}
  .user-card{background:var(--card);border:1px solid var(--border);border-radius:12px;padding:12px;margin-bottom:16px;display:flex;align-items:center;gap:10px;}
  .avatar{width:36px;height:36px;border-radius:10px;background:linear-gradient(135deg,var(--accent),var(--danger));display:flex;align-items:center;justify-content:center;font-size:14px;font-weight:700;flex-shrink:0;}
  .user-info p{font-size:13px;font-weight:600;}
  .user-info span{font-size:11px;color:var(--muted);font-family:'JetBrains Mono',monospace;}
  .nav-section{font-size:10px;text-transform:uppercase;letter-spacing:1.5px;color:var(--muted);padding:0 10px;margin:12px 0 6px;}
  .nav-link{display:flex;align-items:center;gap:12px;padding:11px 14px;border-radius:10px;margin:3px 0;text-decoration:none;color:var(--muted);font-size:14px;font-weight:500;transition:all 0.25s;position:relative;}
  .nav-link::before{content:'';position:absolute;left:0;top:0;bottom:0;width:3px;background:var(--accent);border-radius:0 3px 3px 0;transform:scaleY(0);transition:transform 0.25s;}
  .nav-link:hover,.nav-link.active{background:rgba(108,99,255,0.12);color:var(--text);}
  .nav-link:hover::before,.nav-link.active::before{transform:scaleY(1);}
  .nav-link.active{color:white;}
  .sidebar-bottom{margin-top:auto;}
  .logout-btn{display:flex;align-items:center;gap:10px;padding:11px 14px;border-radius:10px;text-decoration:none;color:#ff6b6b;font-size:14px;font-weight:600;background:rgba(255,107,107,0.08);border:1px solid rgba(255,107,107,0.2);transition:all 0.25s;}
  .logout-btn:hover{background:rgba(255,107,107,0.15);}

  /* Main */
  .main{margin-left:var(--sidebar-w);flex:1;padding:32px;animation:fadeIn 0.5s 0.2s ease both;}
  @keyframes fadeIn{from{opacity:0;transform:translateY(10px)}to{opacity:1;transform:translateY(0)}}
  .page-header{margin-bottom:28px;}
  .page-header h1{font-size:26px;font-weight:700;letter-spacing:-0.5px;}
  .page-header p{color:var(--muted);font-size:14px;margin-top:4px;}

  /* Cards grid */
  .users-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:16px;}

  .user-req-card{
    background:var(--card);border:1px solid var(--border);border-radius:16px;padding:20px;
    transition:all 0.3s ease;
    animation:cardUp 0.4s ease both;
  }
  .user-req-card:hover{transform:translateY(-3px);border-color:rgba(108,99,255,0.3);box-shadow:0 12px 28px rgba(0,0,0,0.3);}
  @keyframes cardUp{from{opacity:0;transform:translateY(20px)}to{opacity:1;transform:translateY(0)}}

  .user-req-header{display:flex;align-items:center;gap:14px;margin-bottom:16px;}
  .user-avatar{
    width:48px;height:48px;border-radius:14px;
    background:linear-gradient(135deg,var(--accent),#8b5cf6);
    display:flex;align-items:center;justify-content:center;
    font-size:20px;font-weight:700;flex-shrink:0;
    box-shadow:0 4px 16px rgba(108,99,255,0.3);
  }
  .user-req-name{font-size:15px;font-weight:700;}
  .user-req-email{font-size:12px;color:var(--muted);margin-top:3px;}

  .role-badge{display:inline-flex;align-items:center;gap:5px;padding:5px 10px;border-radius:20px;font-size:12px;font-weight:600;}
  .role-student{background:rgba(108,99,255,0.15);color:#8b7ff7;border:1px solid rgba(108,99,255,0.3);}
  .role-teacher{background:rgba(0,214,143,0.15);color:var(--success);border:1px solid rgba(0,214,143,0.3);}

  .user-meta{display:flex;justify-content:space-between;align-items:center;margin:12px 0;padding:10px 12px;background:rgba(255,255,255,0.03);border-radius:8px;font-size:12px;color:var(--muted);}
  .user-meta span b{color:var(--text);}

  .action-row{display:flex;gap:10px;margin-top:14px;}
  .btn-approve,.btn-reject{
    flex:1;padding:10px;border:none;border-radius:10px;
    font-family:'Sora',sans-serif;font-size:13px;font-weight:700;
    cursor:pointer;transition:all 0.3s;display:flex;align-items:center;justify-content:center;gap:6px;
    text-decoration:none;
  }
  .btn-approve{
    background:rgba(0,214,143,0.12);border:1px solid rgba(0,214,143,0.3);color:var(--success);
  }
  .btn-approve:hover{background:rgba(0,214,143,0.2);transform:translateY(-1px);box-shadow:0 4px 16px rgba(0,214,143,0.25);}
  .btn-reject{
    background:rgba(255,107,107,0.12);border:1px solid rgba(255,107,107,0.3);color:var(--danger);
  }
  .btn-reject:hover{background:rgba(255,107,107,0.2);transform:translateY(-1px);box-shadow:0 4px 16px rgba(255,107,107,0.25);}

  /* Empty state */
  .empty-state{padding:80px 20px;text-align:center;}
  .empty-state .e-icon{font-size:64px;margin-bottom:16px;animation:bounce 2s ease infinite;}
  @keyframes bounce{0%,100%{transform:translateY(0)}50%{transform:translateY(-10px)}}
  .empty-state h2{font-size:22px;font-weight:700;margin-bottom:8px;}
  .empty-state p{font-size:14px;color:var(--muted);}

  /* Toast */
  .toast{position:fixed;top:24px;right:24px;padding:14px 20px;border-radius:12px;font-size:14px;font-weight:600;z-index:9999;transform:translateX(120%);transition:transform 0.4s cubic-bezier(0.16,1,0.3,1);display:flex;align-items:center;gap:10px;}
  .toast.show{transform:translateX(0);}
  .toast.success{background:rgba(0,214,143,0.15);border:1px solid rgba(0,214,143,0.4);color:var(--success);}
  .toast.error{background:rgba(255,107,107,0.15);border:1px solid rgba(255,107,107,0.4);color:var(--danger);}

  /* Confirm modal */
  .modal-overlay{position:fixed;inset:0;background:rgba(0,0,0,0.7);z-index:500;display:flex;align-items:center;justify-content:center;opacity:0;pointer-events:none;transition:opacity 0.3s;backdrop-filter:blur(4px);}
  .modal-overlay.show{opacity:1;pointer-events:auto;}
  .modal{background:#1a1f2e;border:1px solid var(--border);border-radius:20px;padding:32px;max-width:360px;width:90%;transform:scale(0.9);transition:transform 0.3s;text-align:center;}
  .modal-overlay.show .modal{transform:scale(1);}
  .modal-icon{font-size:40px;margin-bottom:12px;}
  .modal h3{font-size:18px;font-weight:700;margin-bottom:8px;}
  .modal p{font-size:14px;color:var(--muted);margin-bottom:24px;}
  .modal-btns{display:flex;gap:12px;}
  .modal-btn{flex:1;padding:11px;border-radius:10px;font-family:'Sora',sans-serif;font-size:14px;font-weight:600;cursor:pointer;border:none;transition:all 0.25s;}
  .modal-confirm{background:rgba(255,107,107,0.15);border:1px solid rgba(255,107,107,0.3);color:var(--danger);}
  .modal-confirm:hover{background:rgba(255,107,107,0.25);}
  .modal-cancel{background:rgba(255,255,255,0.08);border:1px solid var(--border);color:var(--text);}
  .modal-cancel:hover{background:rgba(255,255,255,0.12);}

  .pending-badge{background:rgba(255,193,7,0.15);border:1px solid rgba(255,193,7,0.3);color:var(--warn);font-size:11px;padding:3px 8px;border-radius:20px;font-weight:600;animation:pulseBadge 2s ease infinite;}
  @keyframes pulseBadge{0%,100%{opacity:1}50%{opacity:0.6}}
</style>
</head>
<body>

<div class="toast" id="toast"></div>

<!-- Confirm Modal -->
<div class="modal-overlay" id="modalOverlay">
  <div class="modal">
    <div class="modal-icon">⚠️</div>
    <h3>Confirm Rejection</h3>
    <p>Are you sure you want to reject this user? They won't be able to access the system.</p>
    <div class="modal-btns">
      <button class="modal-btn modal-cancel" onclick="closeModal()">Cancel</button>
      <a id="modalConfirmBtn" class="modal-btn modal-confirm">Reject User</a>
    </div>
  </div>
</div>

<!-- SIDEBAR -->
<nav class="sidebar">
  <div class="sidebar-brand">
    <div class="sidebar-icon">🎓</div>
    <div><h2>RMS Pro</h2></div>
  </div>
  <div class="user-card">
    <div class="avatar"><%=user.substring(0,1).toUpperCase()%></div>
    <div class="user-info"><p><%=user%></p><span>Admin</span></div>
  </div>
  <div class="nav-section">Navigation</div>
  <a href="dashboard.jsp"     class="nav-link">🏠 Dashboard</a>
  <a href="approveUsers.jsp"  class="nav-link active">✅ Approve Users</a>
  <a href="uploadMarks.jsp"   class="nav-link">📝 Upload Marks</a>
  <a href="attendance.jsp"    class="nav-link">📅 Attendance</a>
  <a href="ViewResultServlet" class="nav-link">📊 View Results</a>
  <div class="sidebar-bottom">
    <a href="LogoutServlet" class="logout-btn">🚪 Logout</a>
  </div>
</nav>

<!-- MAIN -->
<main class="main">
  <div class="page-header">
    <h1>✅ Pending Approvals</h1>
    <p>Review and approve new user registrations</p>
  </div>

  <%
    int totalPending = 0;
    try {
      Connection con = com.mycompany.project2.DBConnection.getConnection();
      PreparedStatement countPs = con.prepareStatement("SELECT COUNT(*) FROM users WHERE status='PENDING'");
      ResultSet countRs = countPs.executeQuery();
      if(countRs.next()) totalPending = countRs.getInt(1);

      PreparedStatement ps = con.prepareStatement("SELECT * FROM users WHERE status='PENDING' ORDER BY id DESC");
      ResultSet rs = ps.executeQuery();
      boolean hasRows = false;
      int idx = 0;
  %>

  <% if(totalPending == 0) { %>
  <div class="empty-state">
    <div class="e-icon">🎉</div>
    <h2>All Clear!</h2>
    <p>No pending approvals at the moment. Check back later.</p>
  </div>
  <% } else { %>

  <div style="display:flex;align-items:center;gap:10px;margin-bottom:20px;">
    <span style="font-size:14px;color:var(--muted)">
      <span class="pending-badge">⏳ <%=totalPending%> pending</span>
    </span>
  </div>

  <div class="users-grid">
  <%
      while(rs.next()) {
        hasRows = true;
        String uId      = String.valueOf(rs.getInt("id"));
        String uName    = rs.getString("username");
        String uEmail   = rs.getString("email");
        String uRole    = rs.getString("role");
        String initial  = uName.substring(0,1).toUpperCase();
  %>
    <div class="user-req-card" style="animation-delay:<%=idx*0.08%>s">
      <div class="user-req-header">
        <div class="user-avatar"><%=initial%></div>
        <div>
          <div class="user-req-name"><%=uName%></div>
          <div class="user-req-email"><%=uEmail%></div>
        </div>
      </div>

      <div class="user-meta">
        <span>Role: <b><%=uRole%></b></span>
        <span class="role-badge <%="Student".equals(uRole)?"role-student":"role-teacher"%>">
          <%="Student".equals(uRole)?"🎒":"👩‍🏫"%> <%=uRole%>
        </span>
      </div>

      <div class="action-row">
        <a href="ApproveServlet?id=<%=uId%>&action=approve" class="btn-approve"
           onclick="this.innerHTML='⏳ Approving...'">
          ✅ Approve
        </a>
        <button class="btn-reject"
                onclick="openRejectModal('ApproveServlet?id=<%=uId%>&action=reject','<%=uName%>')">
          ❌ Reject
        </button>
      </div>
    </div>
  <% idx++; } %>
  </div>

  <% } con.close(); } catch(Exception e){ e.printStackTrace(); } %>

</main>

<script>
/* ── Reject modal ── */
function openRejectModal(url, name) {
  document.getElementById('modalConfirmBtn').href = url;
  document.querySelector('.modal p').textContent = 'Are you sure you want to reject "' + name + '"? This action cannot be undone.';
  document.getElementById('modalOverlay').classList.add('show');
}
function closeModal() {
  document.getElementById('modalOverlay').classList.remove('show');
}
document.getElementById('modalOverlay').addEventListener('click', function(e) {
  if(e.target === this) closeModal();
});

/* ── Toast ── */
const msg = new URLSearchParams(window.location.search).get('msg');
if(msg === 'approved') {
  const t = document.getElementById('toast');
  t.innerHTML = '✅ User approved successfully!';
  t.className = 'toast success show';
  setTimeout(() => t.classList.remove('show'), 4000);
}
if(msg === 'rejected') {
  const t = document.getElementById('toast');
  t.innerHTML = '❌ User rejected.';
  t.className = 'toast error show';
  setTimeout(() => t.classList.remove('show'), 4000);
}
</script>
</body>
</html>
