<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*" %>
<%
    String role = (String) session.getAttribute("role");
    String user = (String) session.getAttribute("username");
    if(role == null){ response.sendRedirect("index.html"); return; }
    List<Map<String, Object>> studentList = (List<Map<String, Object>>) request.getAttribute("studentList");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>View Results – RMS</title>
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
  .page-header{margin-bottom:24px;}
  .page-header h1{font-size:26px;font-weight:700;letter-spacing:-0.5px;}
  .page-header p{color:var(--muted);font-size:14px;margin-top:4px;}

  /* Filter */
  .filter-card{background:var(--card);border:1px solid var(--border);border-radius:16px;padding:20px;margin-bottom:20px;animation:slideDown 0.4s 0.3s ease both;}
  @keyframes slideDown{from{opacity:0;transform:translateY(-10px)}to{opacity:1;transform:translateY(0)}}
  .filter-row{display:flex;gap:12px;flex-wrap:wrap;align-items:flex-end;}
  .filter-group{display:flex;flex-direction:column;gap:6px;flex:1;min-width:150px;}
  .filter-group label{font-size:11px;text-transform:uppercase;letter-spacing:0.8px;color:var(--muted);font-weight:600;}
  input[type="text"],select{width:100%;padding:10px 14px;background:var(--input-bg);border:1px solid var(--border);border-radius:10px;color:var(--text);font-family:'Sora',sans-serif;font-size:14px;outline:none;transition:all 0.3s;}
  input[type="text"]:focus,select:focus{border-color:var(--accent);background:rgba(108,99,255,0.08);box-shadow:0 0 0 3px rgba(108,99,255,0.12);}
  select option{background:#1a1f2e;color:var(--text);}
  .btn-filter{padding:10px 20px;background:linear-gradient(135deg,var(--accent),#8b5cf6);border:none;border-radius:10px;color:white;font-family:'Sora',sans-serif;font-size:14px;font-weight:600;cursor:pointer;transition:all 0.3s;box-shadow:0 4px 16px rgba(108,99,255,0.3);white-space:nowrap;}
  .btn-filter:hover{transform:translateY(-2px);box-shadow:0 8px 24px rgba(108,99,255,0.5);}
  .btn-reset{padding:10px 18px;background:rgba(255,255,255,0.07);border:1px solid var(--border);border-radius:10px;color:var(--muted);font-family:'Sora',sans-serif;font-size:14px;cursor:pointer;text-decoration:none;transition:all 0.25s;white-space:nowrap;display:flex;align-items:center;}
  .btn-reset:hover{background:rgba(255,255,255,0.12);color:var(--text);}

  /* Summary cards for student */
  .summary-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:14px;margin-bottom:20px;}
  .summary-card{background:var(--card);border:1px solid var(--border);border-radius:14px;padding:18px;text-align:center;animation:cardUp 0.4s ease both;}
  .summary-card:nth-child(1){animation-delay:0.1s}
  .summary-card:nth-child(2){animation-delay:0.15s}
  .summary-card:nth-child(3){animation-delay:0.2s}
  .summary-card:nth-child(4){animation-delay:0.25s}
  @keyframes cardUp{from{opacity:0;transform:translateY(15px)}to{opacity:1;transform:translateY(0)}}
  .summary-card .s-val{font-size:28px;font-weight:700;font-family:'JetBrains Mono',monospace;}
  .summary-card .s-lbl{font-size:12px;color:var(--muted);margin-top:4px;}

  /* Table */
  .table-card{background:var(--card);border:1px solid var(--border);border-radius:16px;overflow:hidden;animation:slideUp 0.5s 0.4s ease both;}
  @keyframes slideUp{from{opacity:0;transform:translateY(20px)}to{opacity:1;transform:translateY(0)}}
  .table-toolbar{padding:16px 20px;border-bottom:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;}
  .table-toolbar h3{font-size:15px;font-weight:600;}
  .search-box{position:relative;}
  .search-box input{padding:8px 14px 8px 34px;background:rgba(255,255,255,0.07);border:1px solid var(--border);border-radius:8px;color:var(--text);font-family:'Sora',sans-serif;font-size:13px;outline:none;width:220px;transition:all 0.3s;}
  .search-box input:focus{border-color:var(--accent);width:260px;}
  .search-box .search-icon{position:absolute;left:10px;top:50%;transform:translateY(-50%);font-size:14px;color:var(--muted);}
  .record-count{font-size:12px;color:var(--muted);font-family:'JetBrains Mono',monospace;background:rgba(255,255,255,0.07);padding:5px 12px;border-radius:20px;}

  .table-wrap{overflow-x:auto;}
  table{width:100%;border-collapse:collapse;min-width:1000px;}
  thead th{background:rgba(108,99,255,0.1);color:var(--text);padding:13px 12px;font-size:11px;text-transform:uppercase;letter-spacing:0.8px;font-weight:600;text-align:center;border-bottom:1px solid var(--border);white-space:nowrap;}
  thead th:first-child{text-align:left;padding-left:20px;}
  tbody tr{transition:background 0.2s;animation:rowFade 0.3s ease both;}
  tbody tr:nth-child(odd){background:rgba(255,255,255,0.01);}
  tbody tr:hover{background:rgba(108,99,255,0.07);}
  td{padding:12px;text-align:center;border-bottom:1px solid rgba(255,255,255,0.04);font-size:13px;font-family:'JetBrains Mono',monospace;}
  td:first-child{text-align:left;padding-left:20px;font-family:'Sora',sans-serif;}
  @keyframes rowFade{from{opacity:0;transform:translateX(-8px)}to{opacity:1;transform:translateX(0)}}

  .student-name{font-weight:600;font-size:13px;}
  .student-sub{font-size:11px;color:var(--muted);margin-top:2px;}

  /* Grade badges */
  .grade-badge{display:inline-block;padding:4px 10px;border-radius:6px;font-weight:700;font-size:13px;letter-spacing:0.5px;}
  .g-aplus{background:rgba(0,214,143,0.15);color:#00d68f;border:1px solid rgba(0,214,143,0.3);}
  .g-a    {background:rgba(108,99,255,0.15);color:#8b7ff7;border:1px solid rgba(108,99,255,0.3);}
  .g-b    {background:rgba(0,188,212,0.15); color:#00bcd4;border:1px solid rgba(0,188,212,0.3);}
  .g-c    {background:rgba(255,193,7,0.15); color:#ffc107;border:1px solid rgba(255,193,7,0.3);}
  .g-f    {background:rgba(255,107,107,0.15);color:#ff6b6b;border:1px solid rgba(255,107,107,0.3);}

  /* Score bar in td */
  .pct-wrap{display:flex;flex-direction:column;align-items:center;gap:4px;}
  .pct-val{font-weight:700;}
  .pct-bar{width:60px;height:4px;background:rgba(255,255,255,0.1);border-radius:2px;overflow:hidden;}
  .pct-fill{height:100%;border-radius:2px;transition:width 1s ease;}

  /* Empty state */
  .empty-state{padding:60px 20px;text-align:center;}
  .empty-state .empty-icon{font-size:48px;margin-bottom:16px;}
  .empty-state h3{font-size:18px;font-weight:600;margin-bottom:8px;}
  .empty-state p{font-size:14px;color:var(--muted);}
</style>
</head>
<body>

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
  <a href="dashboard.jsp"     class="nav-link">🏠 Dashboard</a>
  <% if(!"Student".equals(role)) { %>
  <a href="uploadMarks.jsp"   class="nav-link">📝 Upload Marks</a>
  <% } %>
  <% if("Admin".equals(role)) { %>
  <a href="approveUsers.jsp"  class="nav-link">✅ Approve Users</a>
  <% } %>
  <a href="ViewResultServlet" class="nav-link active">📊 View Results</a>
  <div class="sidebar-bottom">
    <a href="LogoutServlet" class="logout-btn">🚪 Logout</a>
  </div>
</nav>

<!-- MAIN -->
<main class="main">
  <div class="page-header">
    <h1>📊 Results Directory</h1>
    <p>
      <% if("Student".equals(role)) { %>Your academic performance overview
      <% } else { %>Manage and view all student marks<% } %>
    </p>
  </div>

  <!-- Filters — not for students -->
  <% if(!"Student".equals(role)) { %>
  <div class="filter-card">
    <form action="ViewResultServlet" method="get">
      <div class="filter-row">
        <div class="filter-group">
          <label>Search</label>
          <input type="text" name="searchKey" placeholder="Username or Subject...">
        </div>
        <div class="filter-group">
          <label>Course</label>
          <select name="course">
            <option value="">All Courses</option>
            <option value="BCA">BCA</option>
            <option value="BTech">BTech</option>
            <option value="MCA">MCA</option>
            <option value="MBA">MBA</option>
          </select>
        </div>
        <div class="filter-group">
          <label>Semester</label>
          <select name="semester">
            <option value="">All Semesters</option>
            <option value="1">Sem 1</option>
            <option value="2">Sem 2</option>
            <option value="3">Sem 3</option>
            <option value="4">Sem 4</option>
            <option value="5">Sem 5</option>
            <option value="6">Sem 6</option>
          </select>
        </div>
        <div class="filter-group" style="flex:0">
          <label>&nbsp;</label>
          <div style="display:flex;gap:8px">
            <button type="submit" class="btn-filter">🔍 Filter</button>
            <a href="ViewResultServlet" class="btn-reset">Reset</a>
          </div>
        </div>
      </div>
    </form>
  </div>
  <% } %>

  <!-- Student summary cards -->
  <% if("Student".equals(role) && studentList != null && !studentList.isEmpty()) {
     double bestScore = 0, totalScore = 0;
     int passCount = 0;
     String bestGrade = "F";
     for(Map m : studentList) {
       double t = ((Number) m.get("total")).doubleValue();
       if(t > bestScore) { bestScore = t; bestGrade = (String)m.get("grade"); }
       totalScore += t;
       if(!"F".equals(m.get("grade"))) passCount++;
     }
     double avg = totalScore / studentList.size();
  %>
  <div class="summary-grid">
    <div class="summary-card">
      <div class="s-val" style="color:var(--accent)"><%=studentList.size()%></div>
      <div class="s-lbl">Subjects</div>
    </div>
    <div class="summary-card">
      <div class="s-val" style="color:var(--success)"><%=String.format("%.1f",avg)%>%</div>
      <div class="s-lbl">Average Score</div>
    </div>
    <div class="summary-card">
      <div class="s-val" style="color:var(--warn)"><%=passCount%></div>
      <div class="s-lbl">Subjects Passed</div>
    </div>
    <div class="summary-card">
      <div class="s-val" style="color:
        <%=bestGrade.equals("A+")?"#00d68f":bestGrade.equals("A")?"#8b7ff7":bestGrade.equals("B")?"#00bcd4":bestGrade.equals("C")?"#ffc107":"#ff6b6b"%>">
        <%=bestGrade%>
      </div>
      <div class="s-lbl">Best Grade</div>
    </div>
  </div>
  <% } %>

  <!-- Table -->
  <div class="table-card">
    <div class="table-toolbar">
      <h3>🗂 Student Records
        <span class="record-count" style="margin-left:8px">
          <%=studentList != null ? studentList.size() : 0%> records
        </span>
      </h3>
      <div class="search-box">
        <span class="search-icon">🔍</span>
        <input type="text" id="liveSearch" placeholder="Filter table..." oninput="filterTable(this.value)">
      </div>
    </div>
    <div class="table-wrap">
      <table id="resultsTable">
        <thead>
          <tr>
            <th>Student</th>
            <th>Course / Sem</th>
            <th>Att.</th>
            <th>Surprise</th>
            <th>MST</th>
            <th>Assign.</th>
            <th>Project</th>
            <th>Final</th>
            <th>Total %</th>
            <th>Grade</th>
          </tr>
        </thead>
        <tbody id="tableBody">
          <% if(studentList != null && !studentList.isEmpty()) {
             int idx = 0;
             for(Map m : studentList) {
               String g = (String) m.get("grade");
               double tot = ((Number) m.get("total")).doubleValue();
               String gClass = g.equals("A+")?"g-aplus":g.equals("A")?"g-a":g.equals("B")?"g-b":g.equals("C")?"g-c":"g-f";
               String barColor = tot>=90?"#00d68f":tot>=70?"#6c63ff":tot>=50?"#ffc107":"#ff6b6b";
          %>
          <tr style="animation-delay:<%=idx*0.04%>s" class="data-row">
            <td>
              <div class="student-name"><%=m.get("username")%></div>
              <div class="student-sub"><%=m.get("subject")%></div>
            </td>
            <td>
              <div style="font-weight:600"><%=m.get("course")%></div>
              <div style="font-size:11px;color:var(--muted)">Sem <%=m.get("semester")%></div>
            </td>
            <td><%=m.get("att")%></td>
            <td><%=m.get("st")%></td>
            <td><%=m.get("mst")%></td>
            <td><%=m.get("asn")%></td>
            <td><%=m.get("prj")%></td>
            <td><%=m.get("fin")%></td>
            <td>
              <div class="pct-wrap">
                <span class="pct-val"><%=String.format("%.1f",tot)%>%</span>
                <div class="pct-bar"><div class="pct-fill" style="width:0%;background:<%=barColor%>" data-width="<%=tot%>"></div></div>
              </div>
            </td>
            <td><span class="grade-badge <%=gClass%>"><%=g%></span></td>
          </tr>
          <% idx++; } } else { %>
          <tr><td colspan="10">
            <div class="empty-state">
              <div class="empty-icon">📭</div>
              <h3>No Records Found</h3>
              <p>Try adjusting your filters or check back when marks have been uploaded.</p>
            </div>
          </td></tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </div>
</main>

<script>
/* ── Animate score bars on load ── */
setTimeout(() => {
  document.querySelectorAll('.pct-fill').forEach(bar => {
    const w = bar.dataset.width;
    bar.style.width = Math.min(w, 100) + '%';
  });
}, 600);

/* ── Live filter ── */
function filterTable(q) {
  const rows = document.querySelectorAll('.data-row');
  const lq = q.toLowerCase();
  rows.forEach(row => {
    row.style.display = row.textContent.toLowerCase().includes(lq) ? '' : 'none';
  });
}

/* ── Row hover stagger on load ── */
document.querySelectorAll('.data-row').forEach((row, i) => {
  row.style.animationDelay = (i * 0.04) + 's';
});
</script>
</body>
</html>
