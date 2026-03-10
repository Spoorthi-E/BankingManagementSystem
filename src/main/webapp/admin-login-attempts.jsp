<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.bank.util.DBConnection" %>
<%
    // Check if user is logged in and is admin
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String role = (String) session.getAttribute("role");
    if (!"ADMIN".equals(role)) {
        response.sendRedirect("dashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Login Attempts - Admin Dashboard</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f5f5f5;
        }
        
        .navbar {
            background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%);
            color: white;
            padding: 20px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .navbar h1 {
            font-size: 24px;
        }
        
        .back-btn {
            background: white;
            color: #e74c3c;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
            text-decoration: none;
        }
        
        .container {
            max-width: 1400px;
            margin: 40px auto;
            padding: 0 20px;
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .stat-card h3 {
            color: #666;
            font-size: 14px;
            margin-bottom: 10px;
        }
        
        .stat-card .value {
            font-size: 32px;
            font-weight: 700;
        }
        
        .stat-card.success .value {
            color: #27ae60;
        }
        
        .stat-card.failed .value {
            color: #e74c3c;
        }
        
        .attempts-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .attempts-card h2 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .attempts-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .attempts-table th {
            background: #e74c3c;
            color: white;
            padding: 15px;
            text-align: left;
            font-weight: 600;
        }
        
        .attempts-table td {
            padding: 15px;
            border-bottom: 1px solid #eee;
            color: #666;
        }
        
        .attempts-table tr:hover {
            background: #f9f9f9;
        }
        
        .badge {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .badge-success {
            background: #e8f5e9;
            color: #2e7d32;
        }
        
        .badge-failed {
            background: #ffebee;
            color: #c62828;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>🔐 Login Attempts Monitor</h1>
        <a href="admin-dashboard.jsp" class="back-btn">← Back to Admin Dashboard</a>
    </div>
    
    <div class="container">
        <%
        int totalAttempts = 0;
        int successfulLogins = 0;
        int failedLogins = 0;
        
        try {
            Connection conn = DBConnection.getConnection();
            
            String statsSql = "SELECT COUNT(*) as total, " +
                             "SUM(CASE WHEN success = true THEN 1 ELSE 0 END) as successful, " +
                             "SUM(CASE WHEN success = false THEN 1 ELSE 0 END) as failed " +
                             "FROM login_attempts";
            PreparedStatement statsStmt = conn.prepareStatement(statsSql);
            ResultSet statsRs = statsStmt.executeQuery();
            
            if (statsRs.next()) {
                totalAttempts = statsRs.getInt("total");
                successfulLogins = statsRs.getInt("successful");
                failedLogins = statsRs.getInt("failed");
            }
            
            statsRs.close();
            statsStmt.close();
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        %>
        
        <div class="stats-grid">
            <div class="stat-card">
                <h3>Total Login Attempts</h3>
                <div class="value"><%= totalAttempts %></div>
            </div>
            
            <div class="stat-card success">
                <h3>Successful Logins</h3>
                <div class="value"><%= successfulLogins %></div>
            </div>
            
            <div class="stat-card failed">
                <h3>Failed Attempts</h3>
                <div class="value"><%= failedLogins %></div>
            </div>
        </div>
        
        <div class="attempts-card">
            <h2>Recent Login Attempts (Last 50)</h2>
            
            <div style="margin-bottom: 20px;">
                <input type="text" id="attemptSearch" placeholder="🔍 Search by username or IP address..." 
                       style="width: 100%; padding: 15px; border: 1px solid #ddd; border-radius: 8px; font-size: 14px;"
                       onkeyup="searchAttempts()">
            </div>
            
            <table class="attempts-table">
                <thead>
                    <tr>
                        <th>Attempt ID</th>
                        <th>Username</th>
                        <th>IP Address</th>
                        <th>Time</th>
                        <th>Status</th>
                        <th>Failure Reason</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                    try {
                        Connection conn = DBConnection.getConnection();
                        String sql = "SELECT * FROM login_attempts ORDER BY attempt_time DESC LIMIT 50";
                        PreparedStatement stmt = conn.prepareStatement(sql);
                        ResultSet rs = stmt.executeQuery();
                        
                        while (rs.next()) {
                            int attemptId = rs.getInt("attempt_id");
                            String username = rs.getString("username");
                            String ipAddress = rs.getString("ip_address");
                            String attemptTime = rs.getString("attempt_time");
                            boolean success = rs.getBoolean("success");
                            String failureReason = rs.getString("failure_reason");
                    %>
                        <tr>
                            <td>#<%= attemptId %></td>
                            <td><strong><%= username %></strong></td>
                            <td><%= ipAddress %></td>
                            <td><%= attemptTime %></td>
                            <td>
                                <span class="badge <%= success ? "badge-success" : "badge-failed" %>">
                                    <%= success ? "✅ Success" : "❌ Failed" %>
                                </span>
                            </td>
                            <td><%= failureReason != null ? failureReason : "-" %></td>
                        </tr>
                    <%
                        }
                        
                        rs.close();
                        stmt.close();
                        conn.close();
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                    %>
                </tbody>
            </table>
        </div>
    </div>
    
    <script>
    function searchAttempts() {
        const input = document.getElementById('attemptSearch');
        const filter = input.value.toLowerCase();
        const table = document.querySelector('.attempts-table');
        const rows = table.getElementsByTagName('tr');
        
        for (let i = 1; i < rows.length; i++) {
            const row = rows[i];
            const cells = row.getElementsByTagName('td');
            let found = false;
            
            for (let j = 0; j < cells.length; j++) {
                const cell = cells[j];
                if (cell) {
                    const textValue = cell.textContent || cell.innerText;
                    if (textValue.toLowerCase().indexOf(filter) > -1) {
                        found = true;
                        break;
                    }
                }
            }
            
            if (found) {
                row.style.display = '';
            } else {
                row.style.display = 'none';
            }
        }
    }
    </script>
</body>
</html>