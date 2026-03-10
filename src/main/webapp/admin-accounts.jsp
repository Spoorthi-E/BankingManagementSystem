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
    <title>All Accounts - Admin Dashboard</title>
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
        
        .summary-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .stat-box {
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            border-left: 4px solid #e74c3c;
        }
        
        .stat-box h3 {
            color: #666;
            font-size: 14px;
            margin-bottom: 10px;
        }
        
        .stat-box .value {
            color: #333;
            font-size: 28px;
            font-weight: 700;
        }
        
        .accounts-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .accounts-card h2 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .accounts-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .accounts-table th {
            background: #e74c3c;
            color: white;
            padding: 15px;
            text-align: left;
            font-weight: 600;
        }
        
        .accounts-table td {
            padding: 15px;
            border-bottom: 1px solid #eee;
            color: #666;
        }
        
        .accounts-table tr:hover {
            background: #f9f9f9;
        }
        
        .badge {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .badge-savings {
            background: #e8f5e9;
            color: #2e7d32;
        }
        
        .badge-current {
            background: #e3f2fd;
            color: #1565c0;
        }
        
        .badge-active {
            background: #e8f5e9;
            color: #2e7d32;
        }
        
        .badge-inactive {
            background: #ffebee;
            color: #c62828;
        }
        
        .balance-high {
            color: #27ae60;
            font-weight: 700;
        }
        
        .balance-medium {
            color: #f39c12;
            font-weight: 700;
        }
        
        .balance-low {
            color: #e74c3c;
            font-weight: 700;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>🏦 All Accounts</h1>
        <a href="admin-dashboard.jsp" class="back-btn">← Back to Admin Dashboard</a>
    </div>
    
    <div class="container">
        <%
        // Calculate summary stats
        int totalAccounts = 0;
        int activeAccounts = 0;
        int savingsAccounts = 0;
        int currentAccounts = 0;
        double totalBalance = 0;
        
        try {
            Connection conn = DBConnection.getConnection();
            
            String statsSql = "SELECT " +
                "COUNT(*) as total, " +
                "SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END) as active, " +
                "SUM(CASE WHEN account_type = 'SAVINGS' THEN 1 ELSE 0 END) as savings, " +
                "SUM(CASE WHEN account_type = 'CURRENT' THEN 1 ELSE 0 END) as current, " +
                "COALESCE(SUM(balance), 0) as total_balance " +
                "FROM accounts";
            PreparedStatement statsStmt = conn.prepareStatement(statsSql);
            ResultSet statsRs = statsStmt.executeQuery();
            
            if (statsRs.next()) {
                totalAccounts = statsRs.getInt("total");
                activeAccounts = statsRs.getInt("active");
                savingsAccounts = statsRs.getInt("savings");
                currentAccounts = statsRs.getInt("current");
                totalBalance = statsRs.getDouble("total_balance");
            }
            
            statsRs.close();
            statsStmt.close();
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        %>
        
        <div class="summary-stats">
            <div class="stat-box">
                <h3>Total Accounts</h3>
                <div class="value"><%= totalAccounts %></div>
            </div>
            <div class="stat-box">
                <h3>Active Accounts</h3>
                <div class="value"><%= activeAccounts %></div>
            </div>
            <div class="stat-box">
                <h3>Savings Accounts</h3>
                <div class="value"><%= savingsAccounts %></div>
            </div>
            <div class="stat-box">
                <h3>Current Accounts</h3>
                <div class="value"><%= currentAccounts %></div>
            </div>
            <div class="stat-box">
                <h3>Total Balance</h3>
                <div class="value">₹<%= String.format("%.0f", totalBalance) %></div>
            </div>
        </div>
        
        <div class="accounts-card">
            <h2>All Bank Accounts</h2>
            <div style="margin-bottom: 20px;">
    		<input type="text" id="accountSearch" placeholder="🔍 Search by account number, owner name, or type..." 
           style="width: 100%; padding: 15px; border: 1px solid #ddd; border-radius: 8px; font-size: 14px;"
           onkeyup="searchAccounts()">
			</div>
            <table class="accounts-table">
                <thead>
                    <tr>
                        <th>Account ID</th>
                        <th>Account Number</th>
                        <th>Owner</th>
                        <th>Type</th>
                        <th>Balance</th>
                        <th>Status</th>
                        <th>Created</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                    try {
                        Connection conn = DBConnection.getConnection();
                        String sql = "SELECT a.*, u.username, u.full_name FROM accounts a " +
                                    "INNER JOIN users u ON a.user_id = u.user_id " +
                                    "ORDER BY a.created_at DESC";
                        PreparedStatement stmt = conn.prepareStatement(sql);
                        ResultSet rs = stmt.executeQuery();
                        
                        while (rs.next()) {
                            int accountId = rs.getInt("account_id");
                            String accountNumber = rs.getString("account_number");
                            String accountType = rs.getString("account_type");
                            double balance = rs.getDouble("balance");
                            String status = rs.getString("status");
                            String createdAt = rs.getString("created_at");
                            String username = rs.getString("username");
                            String fullName = rs.getString("full_name");
                            
                            String balanceClass = "balance-medium";
                            if (balance >= 5000) balanceClass = "balance-high";
                            else if (balance < 1000) balanceClass = "balance-low";
                    %>
                        <tr>
                            <td>#<%= accountId %></td>
                            <td><strong><%= accountNumber %></strong></td>
                            <td>
                                <%= fullName %><br>
                                <small style="color: #999;">@<%= username %></small>
                            </td>
                            <td>
                                <span class="badge <%= "SAVINGS".equals(accountType) ? "badge-savings" : "badge-current" %>">
                                    <%= accountType %>
                                </span>
                            </td>
                            <td class="<%= balanceClass %>">₹<%= String.format("%.2f", balance) %></td>
                            <td>
                                <span class="badge <%= "ACTIVE".equals(status) ? "badge-active" : "badge-inactive" %>">
                                    <%= status %>
                                </span>
                            </td>
                            <td><%= createdAt.substring(0, 10) %></td>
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
function searchAccounts() {
    const input = document.getElementById('accountSearch');
    const filter = input.value.toLowerCase();
    const table = document.querySelector('.accounts-table');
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