<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.bank.util.DBConnection" %>
<%@ page import="java.util.*" %>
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
    
    // Get system-wide analytics
    Map<String, Integer> monthlyUsers = new LinkedHashMap<>();
    Map<String, Double> monthlyTransactions = new LinkedHashMap<>();
    Map<String, Double> monthlyBalance = new LinkedHashMap<>();
    
    int activeUsers = 0;
    int inactiveUsers = 0;
    int savingsCount = 0;
    int currentCount = 0;
    
    try {
        Connection conn = DBConnection.getConnection();
        
        // User status breakdown
        String userStatusSql = "SELECT is_active, COUNT(*) as count FROM users WHERE role = 'CUSTOMER' GROUP BY is_active";
        PreparedStatement userStatusStmt = conn.prepareStatement(userStatusSql);
        ResultSet userStatusRs = userStatusStmt.executeQuery();
        
        while (userStatusRs.next()) {
            if (userStatusRs.getBoolean("is_active")) {
                activeUsers = userStatusRs.getInt("count");
            } else {
                inactiveUsers = userStatusRs.getInt("count");
            }
        }
        userStatusRs.close();
        userStatusStmt.close();
        
        // Account type breakdown
        String accountTypeSql = "SELECT account_type, COUNT(*) as count FROM accounts GROUP BY account_type";
        PreparedStatement accountTypeStmt = conn.prepareStatement(accountTypeSql);
        ResultSet accountTypeRs = accountTypeStmt.executeQuery();
        
        while (accountTypeRs.next()) {
            if ("SAVINGS".equals(accountTypeRs.getString("account_type"))) {
                savingsCount = accountTypeRs.getInt("count");
            } else {
                currentCount = accountTypeRs.getInt("count");
            }
        }
        accountTypeRs.close();
        accountTypeStmt.close();
        
        // Monthly user registrations (last 6 months)
        String monthlyUsersSql = "SELECT DATE_FORMAT(created_at, '%Y-%m') as month, COUNT(*) as count " +
                                "FROM users WHERE role = 'CUSTOMER' " +
                                "AND created_at >= DATE_SUB(NOW(), INTERVAL 6 MONTH) " +
                                "GROUP BY DATE_FORMAT(created_at, '%Y-%m') ORDER BY month ASC";
        PreparedStatement monthlyUsersStmt = conn.prepareStatement(monthlyUsersSql);
        ResultSet monthlyUsersRs = monthlyUsersStmt.executeQuery();
        
        while (monthlyUsersRs.next()) {
            monthlyUsers.put(monthlyUsersRs.getString("month"), monthlyUsersRs.getInt("count"));
        }
        monthlyUsersRs.close();
        monthlyUsersStmt.close();
        
        // Monthly transaction volume
        String monthlyTransSql = "SELECT DATE_FORMAT(transaction_date, '%Y-%m') as month, " +
                                "SUM(amount) as total " +
                                "FROM transactions " +
                                "WHERE transaction_date >= DATE_SUB(NOW(), INTERVAL 6 MONTH) " +
                                "GROUP BY DATE_FORMAT(transaction_date, '%Y-%m') ORDER BY month ASC";
        PreparedStatement monthlyTransStmt = conn.prepareStatement(monthlyTransSql);
        ResultSet monthlyTransRs = monthlyTransStmt.executeQuery();
        
        while (monthlyTransRs.next()) {
            monthlyTransactions.put(monthlyTransRs.getString("month"), monthlyTransRs.getDouble("total"));
        }
        monthlyTransRs.close();
        monthlyTransStmt.close();
        
        // Monthly total balance
        String monthlyBalanceSql = "SELECT DATE_FORMAT(created_at, '%Y-%m') as month, " +
                                  "SUM(balance) as total " +
                                  "FROM accounts " +
                                  "WHERE created_at >= DATE_SUB(NOW(), INTERVAL 6 MONTH) " +
                                  "GROUP BY DATE_FORMAT(created_at, '%Y-%m') ORDER BY month ASC";
        PreparedStatement monthlyBalanceStmt = conn.prepareStatement(monthlyBalanceSql);
        ResultSet monthlyBalanceRs = monthlyBalanceStmt.executeQuery();
        
        double cumulativeBalance = 0;
        while (monthlyBalanceRs.next()) {
            cumulativeBalance += monthlyBalanceRs.getDouble("total");
            monthlyBalance.put(monthlyBalanceRs.getString("month"), cumulativeBalance);
        }
        monthlyBalanceRs.close();
        monthlyBalanceStmt.close();
        
        conn.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
    
    // Prepare data for charts
    StringBuilder monthLabels = new StringBuilder();
    StringBuilder userGrowthData = new StringBuilder();
    StringBuilder transactionVolumeData = new StringBuilder();
    StringBuilder balanceGrowthData = new StringBuilder();
    
    Set<String> allMonths = new TreeSet<>();
    allMonths.addAll(monthlyUsers.keySet());
    allMonths.addAll(monthlyTransactions.keySet());
    allMonths.addAll(monthlyBalance.keySet());
    
    for (String month : allMonths) {
        if (monthLabels.length() > 0) {
            monthLabels.append(",");
            userGrowthData.append(",");
            transactionVolumeData.append(",");
            balanceGrowthData.append(",");
        }
        monthLabels.append("'").append(month).append("'");
        userGrowthData.append(monthlyUsers.getOrDefault(month, 0));
        transactionVolumeData.append(monthlyTransactions.getOrDefault(month, 0.0));
        balanceGrowthData.append(monthlyBalance.getOrDefault(month, 0.0));
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>System Reports - Admin Dashboard</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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
        
        .page-title {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 30px;
        }
        
        .page-title h2 {
            color: #333;
            margin-bottom: 10px;
        }
        
        .page-title p {
            color: #666;
        }
        
        .chart-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(500px, 1fr));
            gap: 30px;
            margin-bottom: 30px;
        }
        
        .chart-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .chart-card h3 {
            color: #333;
            margin-bottom: 20px;
            font-size: 18px;
        }
        
        .chart-container {
            position: relative;
            height: 300px;
        }
        
        .full-width {
            grid-column: 1 / -1;
        }
        
        .breakdown-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 30px;
            margin-bottom: 30px;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>📈 System Reports & Analytics</h1>
        <a href="admin-dashboard.jsp" class="back-btn">← Back to Admin Dashboard</a>
    </div>
    
    <div class="container">
        <div class="page-title">
            <h2>System-Wide Analytics</h2>
            <p>Comprehensive reports on user growth, transactions, and system performance</p>
        </div>
        
        <div class="chart-grid full-width">
            <div class="chart-card">
                <h3>👥 User Growth Trend</h3>
                <div class="chart-container">
                    <canvas id="userGrowthChart"></canvas>
                </div>
            </div>
        </div>
        
        <div class="breakdown-grid">
            <div class="chart-card">
                <h3>👤 User Status Breakdown</h3>
                <div class="chart-container">
                    <canvas id="userStatusChart"></canvas>
                </div>
            </div>
            
            <div class="chart-card">
                <h3>🏦 Account Type Distribution</h3>
                <div class="chart-container">
                    <canvas id="accountTypeChart"></canvas>
                </div>
            </div>
        </div>
        
        <div class="chart-grid">
            <div class="chart-card full-width">
                <h3>💰 Monthly Transaction Volume</h3>
                <div class="chart-container">
                    <canvas id="transactionVolumeChart"></canvas>
                </div>
            </div>
            
            <div class="chart-card full-width">
                <h3>📊 System Balance Growth</h3>
                <div class="chart-container">
                    <canvas id="balanceGrowthChart"></canvas>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        // User Growth Chart
        const userGrowthCtx = document.getElementById('userGrowthChart').getContext('2d');
        new Chart(userGrowthCtx, {
            type: 'line',
            data: {
                labels: [<%= monthLabels %>],
                datasets: [{
                    label: 'New Users',
                    data: [<%= userGrowthData %>],
                    borderColor: '#3498db',
                    backgroundColor: 'rgba(52, 152, 219, 0.1)',
                    tension: 0.4,
                    fill: true
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: true
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            stepSize: 1
                        }
                    }
                }
            }
        });
        
        // User Status Chart
        const userStatusCtx = document.getElementById('userStatusChart').getContext('2d');
        new Chart(userStatusCtx, {
            type: 'doughnut',
            data: {
                labels: ['Active Users', 'Inactive Users'],
                datasets: [{
                    data: [<%= activeUsers %>, <%= inactiveUsers %>],
                    backgroundColor: ['#27ae60', '#e74c3c']
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'bottom'
                    }
                }
            }
        });
        
        // Account Type Chart
        const accountTypeCtx = document.getElementById('accountTypeChart').getContext('2d');
        new Chart(accountTypeCtx, {
            type: 'pie',
            data: {
                labels: ['Savings Accounts', 'Current Accounts'],
                datasets: [{
                    data: [<%= savingsCount %>, <%= currentCount %>],
                    backgroundColor: ['#9b59b6', '#3498db']
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'bottom'
                    }
                }
            }
        });
        
        // Transaction Volume Chart
        const transactionVolumeCtx = document.getElementById('transactionVolumeChart').getContext('2d');
        new Chart(transactionVolumeCtx, {
            type: 'bar',
            data: {
                labels: [<%= monthLabels %>],
                datasets: [{
                    label: 'Transaction Volume (₹)',
                    data: [<%= transactionVolumeData %>],
                    backgroundColor: '#e67e22'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: true
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true
                    }
                }
            }
        });
        
        // Balance Growth Chart
        const balanceGrowthCtx = document.getElementById('balanceGrowthChart').getContext('2d');
        new Chart(balanceGrowthCtx, {
            type: 'line',
            data: {
                labels: [<%= monthLabels %>],
                datasets: [{
                    label: 'Cumulative Balance (₹)',
                    data: [<%= balanceGrowthData %>],
                    borderColor: '#27ae60',
                    backgroundColor: 'rgba(39, 174, 96, 0.2)',
                    tension: 0.4,
                    fill: true
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: true
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true
                    }
                }
            }
        });
    </script>
</body>
</html>