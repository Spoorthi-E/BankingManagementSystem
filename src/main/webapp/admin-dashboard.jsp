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
    
    String username = (String) session.getAttribute("username");
    
    // Get system statistics
    int totalUsers = 0;
    int totalAccounts = 0;
    int totalTransactions = 0;
    double totalDeposits = 0;
    double totalWithdrawals = 0;
    double systemBalance = 0;
    
    try {
        Connection conn = DBConnection.getConnection();
        
        // Total users
        String userSql = "SELECT COUNT(*) as count FROM users WHERE role = 'CUSTOMER'";
        PreparedStatement userStmt = conn.prepareStatement(userSql);
        ResultSet userRs = userStmt.executeQuery();
        if (userRs.next()) {
            totalUsers = userRs.getInt("count");
        }
        userRs.close();
        userStmt.close();
        
        // Total accounts and balance
        String accountSql = "SELECT COUNT(*) as count, COALESCE(SUM(balance), 0) as total FROM accounts WHERE status = 'ACTIVE'";
        PreparedStatement accountStmt = conn.prepareStatement(accountSql);
        ResultSet accountRs = accountStmt.executeQuery();
        if (accountRs.next()) {
            totalAccounts = accountRs.getInt("count");
            systemBalance = accountRs.getDouble("total");
        }
        accountRs.close();
        accountStmt.close();
        
        // Total transactions
        String transSql = "SELECT COUNT(*) as count FROM transactions";
        PreparedStatement transStmt = conn.prepareStatement(transSql);
        ResultSet transRs = transStmt.executeQuery();
        if (transRs.next()) {
            totalTransactions = transRs.getInt("count");
        }
        transRs.close();
        transStmt.close();
        
        // Total deposits and withdrawals
        String depositSql = "SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE transaction_type IN ('DEPOSIT', 'TRANSFER_IN')";
        PreparedStatement depositStmt = conn.prepareStatement(depositSql);
        ResultSet depositRs = depositStmt.executeQuery();
        if (depositRs.next()) {
            totalDeposits = depositRs.getDouble("total");
        }
        depositRs.close();
        depositStmt.close();
        
        String withdrawalSql = "SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE transaction_type IN ('WITHDRAWAL', 'TRANSFER_OUT')";
        PreparedStatement withdrawalStmt = conn.prepareStatement(withdrawalSql);
        ResultSet withdrawalRs = withdrawalStmt.executeQuery();
        if (withdrawalRs.next()) {
            totalWithdrawals = withdrawalRs.getDouble("total");
        }
        withdrawalRs.close();
        withdrawalStmt.close();
        
        conn.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard - Banking System</title>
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
        
        .navbar-right {
            display: flex;
            gap: 15px;
            align-items: center;
        }
        
        .logout-btn {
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
        
        .welcome-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 30px;
        }
        
        .welcome-card h2 {
            color: #333;
            margin-bottom: 5px;
        }
        
        .welcome-card p {
            color: #666;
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
            border-left: 4px solid #e74c3c;
        }
        
        .stat-card h3 {
            color: #666;
            font-size: 14px;
            margin-bottom: 10px;
        }
        
        .stat-card .value {
            color: #333;
            font-size: 32px;
            font-weight: 700;
        }
        
        .stat-card.users {
            border-left-color: #3498db;
        }
        
        .stat-card.accounts {
            border-left-color: #9b59b6;
        }
        
        .stat-card.transactions {
            border-left-color: #e67e22;
        }
        
        .stat-card.deposits {
            border-left-color: #27ae60;
        }
        
        .stat-card.withdrawals {
            border-left-color: #e74c3c;
        }
        
        .stat-card.balance {
            border-left-color: #f39c12;
        }
        
        .quick-actions {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 30px;
        }
        
        .quick-actions h3 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .action-buttons {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
        }
        
        .action-btn {
            background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%);
            color: white;
            padding: 15px 20px;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
            transition: transform 0.2s;
        }
        
        .action-btn:hover {
            transform: translateY(-2px);
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>🔐 Admin Dashboard</h1>
        <div class="navbar-right">
            <span>Admin: <strong><%= username %></strong></span>
            <a href="logout.jsp" class="logout-btn">Logout</a>
        </div>
    </div>
    
    <div class="container">
        <div class="welcome-card">
            <h2>Welcome to Admin Panel</h2>
            <p>Manage users, accounts, and monitor system activity</p>
        </div>
        
        <div class="stats-grid">
            <div class="stat-card users">
                <h3>👥 Total Users</h3>
                <div class="value"><%= totalUsers %></div>
            </div>
            
            <div class="stat-card accounts">
                <h3>🏦 Total Accounts</h3>
                <div class="value"><%= totalAccounts %></div>
            </div>
            
            <div class="stat-card transactions">
                <h3>📊 Total Transactions</h3>
                <div class="value"><%= totalTransactions %></div>
            </div>
            
            <div class="stat-card deposits">
                <h3>💰 Total Deposits</h3>
                <div class="value">₹<%= String.format("%.0f", totalDeposits) %></div>
            </div>
            
            <div class="stat-card withdrawals">
                <h3>💸 Total Withdrawals</h3>
                <div class="value">₹<%= String.format("%.0f", totalWithdrawals) %></div>
            </div>
            
            <div class="stat-card balance">
                <h3>💵 System Balance</h3>
                <div class="value">₹<%= String.format("%.0f", systemBalance) %></div>
            </div>
        </div>
        
        <div class="quick-actions">
            <h3>Admin Actions</h3>
            <div class="action-buttons">
                <a href="admin-users.jsp" class="action-btn">👥 Manage Users</a>
                <a href="admin-accounts.jsp" class="action-btn">🏦 View All Accounts</a>
                <a href="admin-transactions.jsp" class="action-btn">📊 All Transactions</a>
                <a href="admin-reports.jsp" class="action-btn">📈 Reports</a>
                <a href="admin-login-attempts.jsp" class="action-btn">🔐 Login Attempts</a>
            </div>
        </div>
    </div>
</body>
</html>