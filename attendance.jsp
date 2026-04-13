<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*, com.mycompany.project2.DBConnection" %>
<%
    String role = (String) session.getAttribute("role");
    String user = (String) session.getAttribute("username");
    if(role == null || (!role.equals("Teacher") && !role.equals("Admin"))){
        response.sendRedirect("index.html");
        return;
    }
    String selCourse  = request.getParameter("course");
    String selSem     = request.getParameter("semester");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Attendance – RMS</title>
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

  .sidebar{width:var(--sidebar-w);min-height:100vh;background:var(--sidebar);border-right:1px solid var(--border);display:flex;flex-direction:column;padding:24px 16px;position:fixed;top:0;left:0;z-index:100;animation:sideIn 0.5s ease both;}
  @keyframes sideIn{from{transform:translateX(-100%)}to{transform:translateX(0)}}
  .sidebar-brand{display:flex;align-items:center;gap:12px;padding:8px;margin-bottom:24px;}
  .sidebar-icon{width:40px;height:40px;border-radius:12px;background:linear-gradient(135deg,var(--accent),#8b5cf6);display:flex;align-items:center;justify-content:center;font-size:18px;flex-shrink:0;box-shadow:0 4px 16px rgba(108,99,255,0.4);}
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

  .main{margin-left:var(--sidebar-w);flex:1;padding:32px;animation:fadeIn 0.5s 0.2s ease both;}
  @keyframes fadeIn{from{opacity:0;transform:translateY(10px)}to{opacity:1;transform:translateY(0)}}
  .page-header{margin-bottom:28px;}
  .page-header h1{font-size:26px;font-weight:700;letter-spacing:-0.5px;}
  .page-header p{color:var(--muted);font-size:14px;margin-top:4px;}

  .filter-card{background:var(--card);border:1px solid var(--border);border-radius:16px;padding:22px;margin-bottom:24px;animation:slideDown 0.4s 0.3s ease both;}
  @keyframes slideDown{from{opacity:0;transform:translateY(-10px)}to{opacity:1;transform:translateY(0)}}
  .filter-card h3{font-size:14px;font-weight:600;margin-bottom:14px;color:var(--muted);}
  .filter-row{display:flex;gap:14px;flex-wrap:wrap;align-items:flex-end;}
  .filter-group{display:flex;flex-direction:column;gap:6px;flex:1;min-width:150px;}
  .filter-group label{font-size:11px;text-transform:uppercase;letter-spacing:0.8px;color:var(--muted);font-weight:600;}
  select{width:100%;padding:11px 14px;background:var(--input-bg);border:1px solid var(--border);border-radius:10px;color:var(--text);font-family:'Sora',sans-serif;font-size:14px;outline:none;transition:all 0.3s;}
  select:focus{border-color:var(--accent);background:rgba(108,99,255,0.08);}
  select option{background:#1a1f2e;color:var(--text);}
  .btn-primary{padding:11px 22px;background:linear-gradient(135deg,var(--accent),#8b5cf6);border:none;border-radius:10px;color:white;font-family:'Sora',sans-serif;font-size:14px;font-weight:600;cursor:pointer;transition:all 0.3s;box-shadow:0 4px 16px rgba(108,99,255,0.3);white-space:nowrap;}
  .btn-primary:hover{transform:translateY(-2px);box-shadow:0 8px 24px rgba(108,99,255,0.5);}

  .date-bar{display:flex;align-items:center;justify-content:space-between;background:rgba(108,99,255,0.08);border:1px solid rgba(108,99,255,0.2);border-radius:12px;padding:12px 18px;margin-bottom:20px;animation:fadeIn 0.4s 0.35s ease both;font-size:13px;}
  .date-bar .date-val{font-family:'JetBrains Mono',monospace;color:var(--accent);font-weight:600;}

  .table-card{background:var(--card);border:1px solid var(--border);border-radius:16px;overflow:hidden;animation:slideUp 0.5s 0.4s ease both;}
  @keyframes slideUp{from{opacity:0;transform:translateY(20px)}to{opacity:1;transform:translateY(0)}}
  .table-header{padding:16px 22px;border-bottom:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px;}
  .table-header h3{font-size:15px;font-weight:600;}
  .att-stats{display:flex;gap:16px;}
  .att-stat{font-size:12px;display:flex;align-items:center;gap:5px;}
  .dot{width:8px;height:8px;border-radius:50%;}
  .dot-p{background:var(--success);}
  .dot-a{background:var(--danger);}
  .dot-l{background:var(--warn);}

  .table-wrap{overflow-x:auto;}
  table{width:100%;border-collapse:collapse;}
  thead th{background:rgba(108,99,255,0.1);color:var(--text);padding:13px 12px;font-size:11px;text-transform:uppercase;letter-spacing:0.8px;font-weight:600;text-align:center;border-bottom:1px solid var(--border);}
  thead th:nth-child(2){text-align:left;padding-left:16px;}
  tbody tr{transition:background 0.2s;animation:rowIn 0.3s ease both;}
  tbody tr:nth-child(odd){background:rgba(255,255,255,0.01);}
  tbody tr:hover{background:rgba(108,99,255,0.06);}
  td{padding:12px;text-align:center;border-bottom:1px solid rgba(255,255,255,0.04);font-size:13px;}
  td:nth-child(2){text-align:left;padding-left:16px;}
  @keyframes rowIn{from{opacity:0;transform:translateX(-8px)}to{opacity:1;transform:translateX(0)}}

  .student-name{font-weight:600;}
  .student-id{font-size:11px;color:var(--muted);font-family:'JetBrains Mono',monospace;}

  .att-group{display:flex;gap:5px;justify-content:center;}
  .att-btn{width:36px;height:36px;border-radius:9px;border:1px solid var(--border);cursor:pointer;font-size:12px;font-weight:700;transition:all 0.2s;background:rgba(255,255,255,0.05);color:var(--muted);}
  .att-btn:hover{transform:scale(1.12);}
  .att-btn.sel-P{background:rgba(0,214,143,0.18);color:var(--success);border-color:rgba(0,214,143,0.4);box-shadow:0 0 12px rgba(0,214,143,0.2);}
  .att-btn.sel-A{background:rgba(255,107,107,0.18);color:var(--danger);border-color:rgba(255,107,107,0.4);box-shadow:0 0 12px rgba(255,107,107,0.2);}
  .att-btn.sel-L{background:rgba(255,193,7,0.18);color:var(--warn);border-color:rgba(255,193,7,0.4);box-shadow:0 0 12px rgba(255,193,7,0.2);}

  .att-bar-wrap{display:flex;align-items:center;gap:8px;font-size:12px;font-family:'JetBrains Mono',monospace;}
  .att-bar{flex:1;height:5px;background:rgba(255,255,255,0.07);border-radius:3px;overflow:hidden;min-width:60px;}
  .att-bar-fill{height:100%;border-radius:3px;transition:width 0.6s ease;}

  .mark-all-row td{padding:9px 12px;font-size:12px;}
  .mark-all-row td:nth-child(2){padding-left:16px;font-weight:600;}
  .ma-btn{padding:5px 11px;border-radius:6px;border:none;cursor:pointer;font-family:'Sora',sans-serif;font-size:11px;font-weight:600;transition:all 0.2s;margin:0 2px;}
  .ma-p{background:rgba(0,214,143,0.12);color:var(--success);border:1px solid rgba(0,214,143,0.3);}
  .ma-a{background:rgba(255,107,107,0.12);color:var(--danger);border:1px solid rgba(255,107,107,0.3);}
  .ma-l{background:rgba(255,193,7,0.12);color:var(--warn);border:1px solid rgba(255,193,7,0.3);}
  .ma-p:hover{background:rgba(0,214,143,0.22);}
  .ma-a:hover{background:rgba(255,107,107,0.22);}
  .ma-l:hover{background:rgba(255,193,7,0.22);}

  .table-footer{padding:16px 22px;border-top:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:12px;}
  .footer-stats{font-size:13px;color:var(--muted);display:flex;gap:20px;}
  .footer-stats span b{color:var(--text);}
  .btn-submit{padding:13px 32px;background:linear-gradient(135deg,var(--success),#00b37d);border:none;border-radius:10px;color:white;font-family:'Sora',sans-serif;font-size:15px;font-weight:700;cursor:pointer;transition:all 0.3s;box-shadow:0 4px 16px rgba(0,214,143,0.3);display:flex;align-items:center;gap:8px;}
  .btn-submit:hover{transform:translateY(-2px);box-shadow:0 8px 28px rgba(0,214,143,0.5);}

  .toast{position:fixed;top:24px;right:24px;padding:14px 20px;border-radius:12px;font-size:14px;font-weight:600;z-index:9999;transform:translateX(120%);transition:transform 0.4s cubic-bezier(0.16,1,0.3,1);display:flex;align-items:center;gap:10px;}
  .toast.show{transform:translateX(0);}
  .toast.success{background:rgba(0,214,143,0.15);border:1px solid rgba(0,214,143,0.4);color:var(--success);}
  .toast.error  {background:rgba(255,107,107,0.15);border:1px solid rgba(255,107,107,0.4);color:var(--danger);}

  .empty-state{padding:60px;text-align:center;}
  .empty-state .e-icon{font-size:48px;margin-bottom:12px;}
  .empty-state p{color:var(--muted);font-size:14px;}
</style>
</head>
<body>

<div class="toast" id="toast"></div>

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
  <a href="dashboard.jsp"     class="nav-link">🏠 Dashboard</a>
  <% if("Admin".equals(role)) { %>
  <a href="approveUsers.jsp"  class="nav-link">✅ Approve Users</a>
  <% } %>
  <a href="uploadMarks.jsp"   class="nav-link">📝 Upload Marks</a>
  <a href="attendance.jsp"    class="nav-link active">📅 Attendance</a>
  <a href="ViewResultServlet" class="nav-link">📊 View Results</a>
  <div class="sidebar-bottom">
    <a href="LogoutServlet" class="logout-btn">🚪 Logout</a>
  </div>
</nav>

<main class="main">
  <div class="page-header">
    <h1>📅 Attendance Sheet</h1>
    <p>Mark Present (P), Absent (A), or On Leave (L) for each student</p>
  </div>

  <div class="filter-card">
    <h3>📋 Select Class</h3>
    <form method="get">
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
        <div class="filter-group" style="flex:0">
          <label>&nbsp;</label>
          <button type="submit" class="btn-primary">Load Students →</button>
        </div>
      </div>
    </form>
  </div>

  <% if(selCourse != null && !selCourse.isEmpty()) { %>
  <div class="date-bar">
    <span style="color:var(--muted)">📅 Marking attendance for:</span>
    <span class="date-val" id="currentDate">Loading...</span>
    <span style="font-size:12px;color:var(--muted)"><%=selCourse%> · Sem <%=selSem%></span>
  </div>

  <form action="AttendanceServlet" method="post" onsubmit="handleSubmit(this)">
    <input type="hidden" name="course"        value="<%=selCourse%>">
    <input type="hidden" name="semester"      value="<%=selSem%>">
    <input type="hidden" name="att_date"      id="attDateInput" value="">

    <div class="table-card">
      <div class="table-header">
        <h3>Student List — <%=selCourse%> Sem <%=selSem%></h3>
        <div class="att-stats">
          <div class="att-stat"><div class="dot dot-p"></div><span id="countP">0</span> Present</div>
          <div class="att-stat"><div class="dot dot-a"></div><span id="countA">0</span> Absent</div>
          <div class="att-stat"><div class="dot dot-l"></div><span id="countL">0</span> Leave</div>
        </div>
      </div>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>#</th>
              <th style="text-align:left;padding-left:16px">Student</th>
              <th>Mark Status</th>
              <th>Overall Attendance %</th>
            </tr>
          </thead>
          <tbody>
            <tr class="mark-all-row">
              <td></td>
              <td><b>Mark All →</b></td>
              <td>
                <button type="button" class="ma-btn ma-p" onclick="markAll('P')">✅ All Present</button>
                <button type="button" class="ma-btn ma-a" onclick="markAll('A')">❌ All Absent</button>
                <button type="button" class="ma-btn ma-l" onclick="markAll('L')">🟡 All Leave</button>
              </td>
              <td></td>
            </tr>
            <%
              int rowCount = 0;
              try {
                Connection con = DBConnection.getConnection();
                // Try to get historical attendance; fall back gracefully if table doesn't exist
                String qry = "SELECT u.username, " +
                  "COALESCE(SUM(CASE WHEN a.status='P' THEN 1 ELSE 0 END),0) AS p_cnt, " +
                  "COALESCE(COUNT(a.id),0) AS t_cnt " +
                  "FROM users u " +
                  "LEFT JOIN attendance a ON u.username=a.username " +
                  "WHERE u.role='Student' AND u.status='APPROVED' " +
                  "GROUP BY u.username ORDER BY u.username";
                ResultSet rs;
                try {
                  rs = con.prepareStatement(qry).executeQuery();
                } catch(Exception ex) {
                  // attendance table may not exist; load just users
                  rs = con.prepareStatement("SELECT username, 0 AS p_cnt, 0 AS t_cnt FROM users WHERE role='Student' AND status='APPROVED' ORDER BY username").executeQuery();
                }
                while(rs.next()) {
                  String sName  = rs.getString("username");
                  int    pCnt   = rs.getInt("p_cnt");
                  int    tCnt   = rs.getInt("t_cnt");
                  double pct    = tCnt > 0 ? (pCnt * 100.0 / tCnt) : 0;
                  String bColor = pct >= 75 ? "#00d68f" : pct >= 60 ? "#ffc107" : (tCnt==0?"#8892a4":"#ff6b6b");
                  rowCount++;
            %>
            <tr style="animation-delay:<%=rowCount*0.04%>s">
              <td style="color:var(--muted);font-family:'JetBrains Mono',monospace;font-size:12px"><%=rowCount%></td>
              <td>
                <div class="student-name"><%=sName%></div>
                <div class="student-id">STU_<%=String.format("%04d",rowCount)%></div>
                <input type="hidden" name="student_<%=rowCount%>" value="<%=sName%>">
                <input type="hidden" name="att_<%=rowCount%>"     id="att_<%=rowCount%>" value="P">
              </td>
              <td>
                <div class="att-group">
                  <button type="button" class="att-btn sel-P" id="btn_<%=rowCount%>_P" onclick="selectAtt(<%=rowCount%>,'P')">P</button>
                  <button type="button" class="att-btn"       id="btn_<%=rowCount%>_A" onclick="selectAtt(<%=rowCount%>,'A')">A</button>
                  <button type="button" class="att-btn"       id="btn_<%=rowCount%>_L" onclick="selectAtt(<%=rowCount%>,'L')">L</button>
                </div>
              </td>
              <td>
                <div class="att-bar-wrap">
                  <div class="att-bar">
                    <div class="att-bar-fill" style="width:<%=String.format("%.1f",pct)%>%;background:<%=bColor%>"></div>
                  </div>
                  <span style="color:<%=bColor%>;font-weight:600;min-width:36px">
                    <%=tCnt==0?"—":String.format("%.0f",pct)+"%"%>
                  </span>
                </div>
              </td>
            </tr>
            <% rowCount = rowCount; } con.close(); } catch(Exception e){ e.printStackTrace(); } %>
          </tbody>
        </table>
        <input type="hidden" name="total_students" value="<%=rowCount%>">
      </div>
      <div class="table-footer">
        <div class="footer-stats">
          <span>Total: <b><%=rowCount%></b> students</span>
          <span>Present today: <b id="pctDisp"><%=rowCount%></b></span>
        </div>
        <button type="submit" class="btn-submit" id="submitBtn">
          📅 <span>Save Attendance</span>
        </button>
      </div>
    </div>
  </form>
  <% } else { %>
  <div class="table-card">
    <div class="empty-state">
      <div class="e-icon">📋</div>
      <p>Select a course and semester above to load the student list.</p>
    </div>
  </div>
  <% } %>
</main>

<script>
/* Date */
const now = new Date();
const el = document.getElementById('currentDate');
if(el) el.textContent = now.toLocaleDateString('en-IN',{weekday:'long',year:'numeric',month:'long',day:'numeric'});
const di = document.getElementById('attDateInput');
if(di) di.value = now.toISOString().split('T')[0];

/* Toggle */
function selectAtt(row, val) {
  ['P','A','L'].forEach(v => {
    const b = document.getElementById('btn_'+row+'_'+v);
    if(b) b.className = 'att-btn' + (v===val?' sel-'+v:'');
  });
  const h = document.getElementById('att_'+row);
  if(h) h.value = val;
  updateCounts();
}

/* Mark all */
function markAll(val) {
  let r = 1;
  while(document.getElementById('att_'+r)) { selectAtt(r, val); r++; }
}

/* Stats */
function updateCounts() {
  let P=0,A=0,L=0;
  let r=1;
  while(document.getElementById('att_'+r)) {
    const v = document.getElementById('att_'+r).value;
    if(v==='P')P++; else if(v==='A')A++; else L++;
    r++;
  }
  document.getElementById('countP').textContent = P;
  document.getElementById('countA').textContent = A;
  document.getElementById('countL').textContent = L;
  const pd = document.getElementById('pctDisp');
  if(pd) pd.textContent = P;
}

function handleSubmit(f){
  const b=document.getElementById('submitBtn');
  b.innerHTML='⏳ Saving...';b.disabled=true;
}

const msg = new URLSearchParams(location.search).get('msg');
if(msg==='saved'){const t=document.getElementById('toast');t.innerHTML='✅ Attendance saved!';t.className='toast success show';setTimeout(()=>t.classList.remove('show'),4000);}
if(msg==='error'){const t=document.getElementById('toast');t.innerHTML='❌ Error saving.';t.className='toast error show';setTimeout(()=>t.classList.remove('show'),4000);}

updateCounts();
</script>
</body>
</html>
