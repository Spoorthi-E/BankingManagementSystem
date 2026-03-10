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
    <title>All Transactions - Admin Dashboard</title>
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
            max-width: 1600px;
            margin: 40px auto;
            padding: 0 20px;
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            border-left: 4px solid #e74c3c;
        }
        
        .stat-card h3 {
            color: #666;
            font-size: 14px;
            margin-bottom: 10px;
        }
        
        .stat-card .value {
            color: #333;
            font-size: 24px;
            font-weight: 700;
        }
        
        .transactions-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .transactions-card h2 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .transactions-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
        }
        
        .transactions-table th {
            background: #e74c3c;
            color: white;
            padding: 12px 10px;
            text-align: left;
            font-weight: 600;
        }
        
        .transactions-table td {
            padding: 12px 10px;
            border-bottom: 1px solid #eee;
            color: #666;
        }
        
        .transactions-table tr:hover {
            background: #f9f9f9;
        }
        
        .badge {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 11px;
            font-weight: 600;
        }
        
        .badge-deposit {
            background: #e8f5e9;
            color: #2e7d32;
        }
        
        .badge-withdrawal {
            background: #ffebee;
            color: #c62828;
        }
        
        .badge-transfer-in {
            background: #e3f2fd;
            color: #1565c0;
        }
        
        .badge-transfer-out {
            background: #fff3e0;
            color: #e65100;
        }
        
        .amount-positive {
            color: #27ae60;
            font-weight: 700;
        }
        
        .amount-negative {
            color: #e74c3c;
            font-weight: 700;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>📊 All Transactions</h1>
        <a href="admin-dashboard.jsp" class="back-btn">← Back to Admin Dashboard</a>
    </div>
    
    <div class="container">
        <%
        // Get transaction statistics
        int totalTransactions = 0;
        double totalDeposits = 0;
        double totalWithdrawals = 0;
        double totalTransferIn = 0;
        double totalTransferOut = 0;
        
        try {
            Connection conn = DBConnection.getConnection();
            
            String statsSql = "SELECT " +
                "COUNT(*) as total, " +
                "COALESCE(SUM(CASE WHEN transaction_type = 'DEPOSIT' THEN amount ELSE 0 END), 0) as deposits, " +
                "COALESCE(SUM(CASE WHEN transaction_type = 'WITHDRAWAL' THEN amount ELSE 0 END), 0) as withdrawals, " +
                "COALESCE(SUM(CASE WHEN transaction_type = 'TRANSFER_IN' THEN amount ELSE 0 END), 0) as transfer_in, " +
                "COALESCE(SUM(CASE WHEN transaction_type = 'TRANSFER_OUT' THEN amount ELSE 0 END), 0) as transfer_out " +
                "FROM transactions";
            PreparedStatement statsStmt = conn.prepareStatement(statsSql);
            ResultSet statsRs = statsStmt.executeQuery();
            
            if (statsRs.next()) {
                totalTransactions = statsRs.getInt("total");
                totalDeposits = statsRs.getDouble("deposits");
                totalWithdrawals = statsRs.getDouble("withdrawals");
                totalTransferIn = statsRs.getDouble("transfer_in");
                totalTransferOut = statsRs.getDouble("transfer_out");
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
                <h3>Total Transactions</h3>
                <div class="value"><%= totalTransactions %></div>
            </div>
            <div class="stat-card">
                <h3>Total Deposits</h3>
                <div class="value" style="color: #27ae60;">₹<%= String.format("%.0f", totalDeposits) %></div>
            </div>
            <div class="stat-card">
                <h3>Total Withdrawals</h3>
                <div class="value" style="color: #e74c3c;">₹<%= String.format("%.0f", totalWithdrawals) %></div>
            </div>
            <div class="stat-card">
                <h3>Transfer In</h3>
                <div class="value" style="color: #3498db;">₹<%= String.format("%.0f", totalTransferIn) %></div>
            </div>
            <div class="stat-card">
                <h3>Transfer Out</h3>
                <div class="value" style="color: #e67e22;">₹<%= String.format("%.0f", totalTransferOut) %></div>
            </div>
        </div>
        
        <div class="transactions-card">
            <h2>Recent Transactions (Latest 50)</h2>
            <div style="margin-bottom: 20px;">
    		<input type="text" id="transactionSearch" placeholder="🔍 Search by account number, owner, type, or description..." 
           style="width: 100%; padding: 15px; border: 1px solid #ddd; border-radius: 8px; font-size: 14px;"
           onkeyup="searchTransactions()">
		</div>
            <table class="transactions-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Date & Time</th>
                        <th>Account Number</th>
                        <th>Owner</th>
                        <th>Type</th>
                        <th>Amount</th>
                        <th>Balance After</th>
                        <th>Description</th>
                        <th>Reference</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                    try {
                        Connection conn = DBConnection.getConnection();
                        String sql = "SELECT t.*, a.account_number, u.username, u.full_name " +
                                    "FROM transactions t " +
                                    "INNER JOIN accounts a ON t.account_id = a.account_id " +
                                    "INNER JOIN users u ON a.user_id = u.user_id " +
                                    "ORDER BY t.transaction_date DESC LIMIT 50";
                        PreparedStatement stmt = conn.prepareStatement(sql);
                        ResultSet rs = stmt.executeQuery();
                        
                        while (rs.next()) {
                            int transactionId = rs.getInt("transaction_id");
                            String transactionDate = rs.getString("transaction_date");
                            String accountNumber = rs.getString("account_number");
                            String username = rs.getString("username");
                            String fullName = rs.getString("full_name");
                            String transactionType = rs.getString("transaction_type");
                            double amount = rs.getDouble("amount");
                            double balanceAfter = rs.getDouble("balance_after");
                            String description = rs.getString("description");
                            String reference = rs.getString("reference_number");
                            
                            String badgeClass = "badge-deposit";
                            String amountClass = "amount-positive";
                            String amountPrefix = "+";
                            
                            if ("WITHDRAWAL".equals(transactionType) || "TRANSFER_OUT".equals(transactionType)) {
                                amountClass = "amount-negative";
                                amountPrefix = "-";
                            }
                            
                            if ("DEPOSIT".equals(transactionType)) badgeClass = "badge-deposit";
                            else if ("WITHDRAWAL".equals(transactionType)) badgeClass = "badge-withdrawal";
                            else if ("TRANSFER_IN".equals(transactionType)) badgeClass = "badge-transfer-in";
                            else if ("TRANSFER_OUT".equals(transactionType)) badgeClass = "badge-transfer-out";
                    %>
                        <tr>
                            <td>#<%= transactionId %></td>
                            <td><%= transactionDate %></td>
                            <td><strong><%= accountNumber %></strong></td>
                            <td>
                                <%= fullName %><br>
                                <small style="color: #999;">@<%= username %></small>
                            </td>
                            <td>
                                <span class="badge <%= badgeClass %>">
                                    <%= transactionType.replace("_", " ") %>
                                </span>
                            </td>
                            <td class="<%= amountClass %>"><%= amountPrefix %>₹<%= String.format("%.2f", amount) %></td>
                            <td>₹<%= String.format("%.2f", balanceAfter) %></td>
                            <td><%= description %></td>
                            <td style="font-size: 11px; color: #999;"><%= reference %></td>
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
function searchTransactions() {
    const input = document.getElementById('transactionSearch');
    const filter = input.value.toLowerCase();
    const table = document.querySelector('.transactions-table');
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