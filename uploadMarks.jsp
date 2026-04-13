<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*, com.mycompany.project2.DBConnection" %>
<%
    String role = (String) session.getAttribute("role");
    String user = (String) session.getAttribute("username");
    if(role == null || (!role.equals("Teacher") && !role.equals("Admin"))){
        response.sendRedirect("index.html");
        return;
    }
    String selCourse   = request.getParameter("course");
    String selSem      = request.getParameter("semester");
    String selSubject  = request.getParameter("subject");
    String msgParam    = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Upload Marks – RMS</title>
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;600;700&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
<style>
  :root {
    --bg:#0a0e1a; --sidebar:#0f1525; --sidebar-w:250px;
    --card:rgba(255,255,255,0.04); --border:rgba(255,255,255,0.08);
    --accent:#6c63ff; --success:#00d68f; --warn:#ffc107; --danger:#ff6b6b;
    --text:#e8eaed; --muted:#8892a4; --input-bg:rgba(255,255,255,0.05);
  }
  *,*::before,*::after{margin:0;padding:0;box-sizing:border-box;}
  body{font-family:'Sora',sans-serif;background:var(--bg);color:var(--text);display:flex;min-height:100vh;}

  /* Sidebar (shared) */
  .sidebar{width:var(--sidebar-w);min-height:100vh;background:var(--sidebar);border-right:1px solid var(--border);display:flex;flex-direction:column;padding:24px 16px;position:fixed;top:0;left:0;z-index:100;animation:slideRight 0.5s ease both;}
  @keyframes slideRight{from{transform:translateX(-100%)}to{transform:translateX(0)}}
  .sidebar-brand{display:flex;align-items:center;gap:12px;padding:8px;margin-bottom:24px;}
  .sidebar-icon{width:40px;height:40px;border-radius:12px;background:linear-gradient(135deg,var(--accent),#8b5cf6);display:flex;align-items:center;justify-content:center;font-size:18px;box-shadow:0 4px 16px rgba(108,99,255,0.4);flex-shrink:0;}
  .sidebar-brand h2{font-size:16px;font-weight:700;}
  .user-card{background:var(--card);border:1px solid var(--border);border-radius:12px;padding:12px;margin-bottom:16px;display:flex;align-items:center;gap:10px;}
  .avatar{width:36px;height:36px;border-radius:10px;background:linear-gradient(135deg,var(--accent),var(--danger));display:flex;align-items:center;justify-content:center;font-size:14px;font-weight:700;flex-shrink:0;}
  .user-info p{font-size:13px;font-weight:600;}
  .user-info span{font-size:11px;color:var(--muted);font-family:'JetBrains Mono',monospace;}
  .nav-section{font-size:10px;text-transform:uppercase;letter-spacing:1.5px;color:var(--muted);padding:0 10px;margin:12px 0 6px;}
  .nav-link{display:flex;align-items:center;gap:12px;padding:11px 14px;border-radius:10px;margin:3px 0;text-decoration:none;color:var(--muted);font-size:14px;font-weight:500;transition:all 0.25s ease;position:relative;}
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

  /* Filter card */
  .filter-card{
    background:var(--card);border:1px solid var(--border);border-radius:16px;padding:24px;margin-bottom:24px;
    animation:slideDown 0.4s 0.3s ease both;
  }
  @keyframes slideDown{from{opacity:0;transform:translateY(-10px)}to{opacity:1;transform:translateY(0)}}
  .filter-card h3{font-size:15px;font-weight:600;margin-bottom:16px;display:flex;align-items:center;gap:8px;}
  .filter-row{display:flex;gap:14px;flex-wrap:wrap;align-items:flex-end;}
  .filter-group{display:flex;flex-direction:column;gap:6px;flex:1;min-width:160px;}
  .filter-group label{font-size:11px;text-transform:uppercase;letter-spacing:0.8px;color:var(--muted);font-weight:600;}
  select,input[type="text"]{
    width:100%;padding:11px 14px;
    background:var(--input-bg);border:1px solid var(--border);border-radius:10px;
    color:var(--text);font-family:'Sora',sans-serif;font-size:14px;outline:none;
    transition:all 0.3s ease;
  }
  select:focus,input[type="text"]:focus{border-color:var(--accent);background:rgba(108,99,255,0.08);box-shadow:0 0 0 3px rgba(108,99,255,0.12);}
  select option{background:#1a1f2e;color:var(--text);}
  .btn-primary{
    padding:11px 22px;background:linear-gradient(135deg,var(--accent),#8b5cf6);
    border:none;border-radius:10px;color:white;font-family:'Sora',sans-serif;font-size:14px;font-weight:600;
    cursor:pointer;transition:all 0.3s;white-space:nowrap;
    box-shadow:0 4px 16px rgba(108,99,255,0.35);
  }
  .btn-primary:hover{transform:translateY(-2px);box-shadow:0 8px 24px rgba(108,99,255,0.5);}

  /* Table card */
  .table-card{
    background:var(--card);border:1px solid var(--border);border-radius:16px;overflow:hidden;
    animation:slideUp 0.5s 0.4s ease both;
  }
  @keyframes slideUp{from{opacity:0;transform:translateY(20px)}to{opacity:1;transform:translateY(0)}}
  .table-header{padding:18px 24px;border-bottom:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;}
  .table-header h3{font-size:15px;font-weight:600;}
  .table-header span{font-size:12px;color:var(--muted);font-family:'JetBrains Mono',monospace;}

  .table-wrap{overflow-x:auto;}
  table{width:100%;border-collapse:collapse;min-width:900px;}
  thead th{
    background:rgba(108,99,255,0.1);color:var(--text);
    padding:14px 12px;font-size:11px;text-transform:uppercase;letter-spacing:0.8px;font-weight:600;
    text-align:center;border-bottom:1px solid var(--border);white-space:nowrap;
  }
  thead th:first-child{text-align:left;padding-left:20px;}
  tbody tr{transition:background 0.2s;animation:rowIn 0.3s ease both;}
  tbody tr:nth-child(odd){background:rgba(255,255,255,0.01);}
  tbody tr:hover{background:rgba(108,99,255,0.07);}
  td{padding:12px;text-align:center;border-bottom:1px solid rgba(255,255,255,0.04);font-size:13px;}
  td:first-child{text-align:left;padding-left:20px;}

  .student-name{font-weight:600;color:var(--text);}
  .student-id{font-size:11px;color:var(--muted);font-family:'JetBrains Mono',monospace;}

  input[type="number"]{
    width:68px;padding:8px 6px;text-align:center;
    background:rgba(255,255,255,0.07);border:1px solid var(--border);
    border-radius:8px;color:var(--text);font-family:'JetBrains Mono',monospace;font-size:13px;
    outline:none;transition:all 0.25s;
  }
  input[type="number"]:focus{border-color:var(--accent);background:rgba(108,99,255,0.1);box-shadow:0 0 0 2px rgba(108,99,255,0.2);}
  input[type="number"]:invalid{border-color:var(--danger);}

  .max-label{display:block;font-size:10px;color:var(--muted);margin-top:3px;}
  .weight-badge{display:inline-block;background:rgba(108,99,255,0.15);border:1px solid rgba(108,99,255,0.25);color:var(--accent);font-size:10px;padding:2px 6px;border-radius:4px;margin-top:2px;}

  .table-footer{padding:18px 24px;border-top:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;}
  .btn-submit{
    padding:13px 32px;background:linear-gradient(135deg,var(--success),#00b37d);
    border:none;border-radius:10px;color:white;font-family:'Sora',sans-serif;font-size:15px;font-weight:700;
    cursor:pointer;transition:all 0.3s;box-shadow:0 4px 16px rgba(0,214,143,0.3);
    display:flex;align-items:center;gap:8px;
  }
  .btn-submit:hover{transform:translateY(-2px);box-shadow:0 8px 28px rgba(0,214,143,0.5);}

  @keyframes rowIn{from{opacity:0;transform:translateX(-10px)}to{opacity:1;transform:translateX(0)}}

  /* Toast */
  .toast{position:fixed;top:24px;right:24px;padding:14px 20px;border-radius:12px;font-size:14px;font-weight:600;z-index:9999;transform:translateX(120%);transition:transform 0.4s cubic-bezier(0.16,1,0.3,1);display:flex;align-items:center;gap:10px;}
  .toast.show{transform:translateX(0);}
  .toast.success{background:rgba(0,214,143,0.15);border:1px solid rgba(0,214,143,0.4);color:var(--success);}
  .toast.error{background:rgba(255,107,107,0.15);border:1px solid rgba(255,107,107,0.4);color:var(--danger);}

  /* Progress indicator */
  .score-indicator{
    height:4px;border-radius:2px;background:rgba(255,255,255,0.1);margin-top:4px;overflow:hidden;
  }
  .score-bar{height:100%;border-radius:2px;transition:width 0.4s ease,background 0.4s;}
</style>
</head>
<body>

<div class="toast" id="toast"></div>

<!-- SIDEBAR -->
<nav class="sidebar">
  <div class="sidebar-brand">
    <div class="sidebar-icon">🎓</div>
    <div><h2>RMS Pro</h2></div>
  </div>
  <div class="user-card">
    <div class="avatar"><%=user.substring(0,1).toUpperCase()%></div>
    <div class="user-info"><p><%=user%></p><span><%=role%></span></div>
  </div>
  <div class="nav-section">Navigation</div>
  <a href="dashboard.jsp"      class="nav-link">🏠 Dashboard</a>
  <% if("Admin".equals(role)) { %>
  <a href="approveUsers.jsp"   class="nav-link">✅ Approve Users</a>
  <% } %>
  <a href="uploadMarks.jsp"    class="nav-link active">📝 Upload Marks</a>
  <a href="attendance.jsp"     class="nav-link">📅 Attendance</a>
  <a href="ViewResultServlet"  class="nav-link">📊 View Results</a>
  <div class="sidebar-bottom">
    <a href="LogoutServlet" class="logout-btn">🚪 Logout</a>
  </div>
</nav>

<!-- MAIN -->
<main class="main">
  <div class="page-header">
    <h1>📝 Upload Marks</h1>
    <p>Enter weighted marks for students in a subject</p>
  </div>

  <!-- Filter -->
  <div class="filter-card">
    <h3>🔍 Select Course & Subject</h3>
    <form method="get" onsubmit="animateLoad(this)">
      <div class="filter-row">
        <div class="filter-group">
          <label>Course</label>
          <select name="course" required>
            <option value="">Select Course</option>
            <option value="BCA"   <%="BCA".equals(selCourse)?"selected":""%>>BCA</option>
            <option value="BTech" <%="BTech".equals(selCourse)?"selected":""%>>BTech</option>
            <option value="MCA"   <%="MCA".equals(selCourse)?"selected":""%>>MCA</option>
            <option value="MBA"   <%="MBA".equals(selCourse)?"selected":""%>>MBA</option>
          </select>
        </div>
        <div class="filter-group">
          <label>Semester</label>
          <select name="semester" required>
            <option value="1" <%="1".equals(selSem)?"selected":""%>>Semester 1</option>
            <option value="2" <%="2".equals(selSem)?"selected":""%>>Semester 2</option>
            <option value="3" <%="3".equals(selSem)?"selected":""%>>Semester 3</option>
            <option value="4" <%="4".equals(selSem)?"selected":""%>>Semester 4</option>
            <option value="5" <%="5".equals(selSem)?"selected":""%>>Semester 5</option>
            <option value="6" <%="6".equals(selSem)?"selected":""%>>Semester 6</option>
          </select>
        </div>
        <div class="filter-group">
          <label>Subject Name</label>
          <input type="text" name="subject" placeholder="e.g. Java Programming" value="<%=selSubject!=null?selSubject:""%>" required>
        </div>
        <div class="filter-group" style="flex:0">
          <label>&nbsp;</label>
          <button type="submit" class="btn-primary">Load Students →</button>
        </div>
      </div>
    </form>
  </div>

  <!-- Marks table -->
  <% if(selCourse != null && selSubject != null) { %>
  <form action="UploadMarksServlet" method="post" onsubmit="handleSubmit(this)">
    <input type="hidden" name="course"   value="<%=selCourse%>">
    <input type="hidden" name="semester" value="<%=selSem%>">
    <input type="hidden" name="subject"  value="<%=selSubject%>">

    <div class="table-card">
      <div class="table-header">
        <h3>Students — <%=selCourse%> | Sem <%=selSem%> | <%=selSubject%></h3>
        <span id="rowCount">Loading...</span>
      </div>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Student</th>
              <th>Attendance<br><span class="weight-badge">Max 10 · 10%</span></th>
              <th>Surprise Test<br><span class="weight-badge">Max 20 · 15%</span></th>
              <th>MST<br><span class="weight-badge">Max 30 · 25%</span></th>
              <th>Assignment<br><span class="weight-badge">Max 10 · 10%</span></th>
              <th>Project<br><span class="weight-badge">Max 20 · 15%</span></th>
              <th>Final Exam<br><span class="weight-badge">Max 100 · 25%</span></th>
              <th>Live Score</th>
            </tr>
          </thead>
          <tbody id="marksBody">
            <%
              int count = 0;
              try {
                Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement("SELECT username FROM users WHERE role='Student' AND status='APPROVED' ORDER BY username");
                ResultSet rs = ps.executeQuery();
                while(rs.next()) {
                  String sName = rs.getString("username");
            %>
            <tr style="animation-delay:<%=count*0.05%>s">
              <td>
                <div class="student-name"><%=sName%></div>
                <div class="student-id">ID_<%=String.format("%04d",count+1)%></div>
                <input type="hidden" name="student_<%=count%>" value="<%=sName%>">
              </td>
              <td><input type="number" name="att_<%=count%>" max="10"  min="0" step="0.5" required oninput="calcScore(this)" class="score-input" data-row="<%=count%>"><span class="max-label">/10</span></td>
              <td><input type="number" name="st_<%=count%>"  max="20"  min="0" step="0.5" required oninput="calcScore(this)" class="score-input" data-row="<%=count%>"><span class="max-label">/20</span></td>
              <td><input type="number" name="mst_<%=count%>" max="30"  min="0" step="0.5" required oninput="calcScore(this)" class="score-input" data-row="<%=count%>"><span class="max-label">/30</span></td>
              <td><input type="number" name="asn_<%=count%>" max="10"  min="0" step="0.5" required oninput="calcScore(this)" class="score-input" data-row="<%=count%>"><span class="max-label">/10</span></td>
              <td><input type="number" name="prj_<%=count%>" max="20"  min="0" step="0.5" required oninput="calcScore(this)" class="score-input" data-row="<%=count%>"><span class="max-label">/20</span></td>
              <td><input type="number" name="fin_<%=count%>" max="100" min="0" step="0.5" required oninput="calcScore(this)" class="score-input" data-row="<%=count%>"><span class="max-label">/100</span></td>
              <td>
                <div id="score_<%=count%>" style="font-family:'JetBrains Mono',monospace;font-weight:700;color:var(--muted);font-size:14px;">—</div>
                <div class="score-indicator"><div class="score-bar" id="bar_<%=count%>" style="width:0%"></div></div>
              </td>
            </tr>
            <% count++; } con.close();
            %>
          </tbody>
        </table>
        <input type="hidden" name="total_students" value="<%=count%>">
      </div>
      <div class="table-footer">
        <span style="font-size:13px;color:var(--muted)">
          📋 <span id="totalStudents"><%=count%></span> students | <span id="filledCount">0</span> filled
        </span>
        <button type="submit" class="btn-submit" id="submitBtn">
          <span>✅</span> <span>Submit All Marks</span>
        </button>
      </div>
    </div>
  </form>
  <% } %>
</main>

<script>
/* ── Live score calculation ── */
function calcScore(el) {
  const row = el.dataset.row;
  const g = (name) => {
    const inp = document.querySelector(`[name="${name}_${row}"]`);
    return inp ? (parseFloat(inp.value) || 0) : 0;
  };
  const att = g('att'), st = g('st'), mst = g('mst'),
        asn = g('asn'), prj = g('prj'), fin = g('fin');

  const score = ((att/10)*10) + ((st/20)*15) + ((mst/30)*25) +
                ((asn/10)*10) + ((prj/20)*15) + ((fin/100)*25);

  const scoreEl = document.getElementById('score_' + row);
  const barEl   = document.getElementById('bar_' + row);

  if (scoreEl) {
    scoreEl.textContent = score.toFixed(1) + '%';
    let color = score >= 90 ? '#00d68f' : score >= 70 ? '#6c63ff' : score >= 50 ? '#ffc107' : '#ff6b6b';
    scoreEl.style.color = color;
    if (barEl) { barEl.style.width = score + '%'; barEl.style.background = color; }
  }

  // Update filled count
  let filled = 0;
  document.querySelectorAll('.score-input').forEach(inp => { if(inp.value !== '') filled++; });
  const fc = document.getElementById('filledCount');
  if (fc) fc.textContent = Math.floor(filled / 6); // 6 inputs per row
}

/* ── Submit button ── */
function handleSubmit(form) {
  const btn = document.getElementById('submitBtn');
  btn.innerHTML = '<span>⏳</span> <span>Saving...</span>';
  btn.disabled = true;
}

/* ── Toast ── */
function showToast(msg, type) {
  const t = document.getElementById('toast');
  t.innerHTML = (type === 'success' ? '✅' : '❌') + ' ' + msg;
  t.className = 'toast ' + type + ' show';
  setTimeout(() => t.classList.remove('show'), 4000);
}

/* ── URL params ── */
const msg = new URLSearchParams(window.location.search).get('msg');
if (msg === 'success') showToast('Marks uploaded successfully!', 'success');
if (msg === 'error')   showToast('Error uploading marks. Please try again.', 'error');

/* Row count display */
const tb = document.getElementById('marksBody');
if (tb) {
  const rc = document.getElementById('rowCount');
  if (rc) rc.textContent = tb.querySelectorAll('tr').length + ' students';
}
</script>
</body>
</html>
