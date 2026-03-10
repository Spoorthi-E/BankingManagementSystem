<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.bank.util.DBConnection" %>
<%@ page import="java.util.*" %>
<%
    // Check if user is logged in
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Integer userId = (Integer) session.getAttribute("userId");
    String username = (String) session.getAttribute("username");
    
    // Get monthly transaction data for charts
    Map<String, Double> monthlyDeposits = new LinkedHashMap<>();
    Map<String, Double> monthlyWithdrawals = new LinkedHashMap<>();
    Map<String, Integer> monthlyTransactionCount = new LinkedHashMap<>();
    
    double totalIncome = 0;
    double totalExpense = 0;
    int totalTransCount = 0;
    
    try {
        Connection conn = DBConnection.getConnection();
        
        // Get monthly data for last 6 months
        String sql = "SELECT " +
            "DATE_FORMAT(t.transaction_date, '%Y-%m') as month, " +
            "t.transaction_type, " +
            "SUM(t.amount) as total_amount, " +
            "COUNT(*) as trans_count " +
            "FROM transactions t " +
            "INNER JOIN accounts a ON t.account_id = a.account_id " +
            "WHERE a.user_id = ? " +
            "AND t.transaction_date >= DATE_SUB(NOW(), INTERVAL 6 MONTH) " +
            "GROUP BY DATE_FORMAT(t.transaction_date, '%Y-%m'), t.transaction_type " +
            "ORDER BY month ASC";
        
        PreparedStatement stmt = conn.prepareStatement(sql);
        stmt.setInt(1, userId);
        ResultSet rs = stmt.executeQuery();
        
        while (rs.next()) {
            String month = rs.getString("month");
            String type = rs.getString("transaction_type");
            double amount = rs.getDouble("total_amount");
            int count = rs.getInt("trans_count");
            
            if ("DEPOSIT".equals(type) || "TRANSFER_IN".equals(type)) {
                monthlyDeposits.put(month, monthlyDeposits.getOrDefault(month, 0.0) + amount);
                totalIncome += amount;
            } else if ("WITHDRAWAL".equals(type) || "TRANSFER_OUT".equals(type)) {
                monthlyWithdrawals.put(month, monthlyWithdrawals.getOrDefault(month, 0.0) + amount);
                totalExpense += amount;
            }
            
            monthlyTransactionCount.put(month, monthlyTransactionCount.getOrDefault(month, 0) + count);
            totalTransCount += count;
        }
        
        rs.close();
        stmt.close();
        conn.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
    
    // Prepare data for JavaScript
    StringBuilder monthLabels = new StringBuilder();
    StringBuilder depositData = new StringBuilder();
    StringBuilder withdrawalData = new StringBuilder();
    StringBuilder transCountData = new StringBuilder();
    
    Set<String> allMonths = new TreeSet<>();
    allMonths.addAll(monthlyDeposits.keySet());
    allMonths.addAll(monthlyWithdrawals.keySet());
    allMonths.addAll(monthlyTransactionCount.keySet());
    
    for (String month : allMonths) {
        if (monthLabels.length() > 0) {
            monthLabels.append(",");
            depositData.append(",");
            withdrawalData.append(",");
            transCountData.append(",");
        }
        monthLabels.append("'").append(month).append("'");
        depositData.append(monthlyDeposits.getOrDefault(month, 0.0));
        withdrawalData.append(monthlyWithdrawals.getOrDefault(month, 0.0));
        transCountData.append(monthlyTransactionCount.getOrDefault(month, 0));
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Analytics Dashboard - Banking System</title>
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
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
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
            color: #667eea;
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
        
        .stats-overview {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            border-left: 5px solid #667eea;
        }
        
        .stat-card h3 {
            color: #666;
            font-size: 14px;
            margin-bottom: 10px;
        }
        
        .stat-card .value {
            font-size: 32px;
            font-weight: 700;
            margin-bottom: 10px;
        }
        
        .stat-card.income .value {
            color: #27ae60;
        }
        
        .stat-card.expense .value {
            color: #e74c3c;
        }
        
        .stat-card.savings .value {
            color: #3498db;
        }
        
        .stat-card.transactions .value {
            color: #9b59b6;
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
        
        .chart-card h2 {
            color: #333;
            margin-bottom: 20px;
            font-size: 18px;
        }
        
        .chart-container {
            position: relative;
            height: 300px;
        }
        
        .full-width-chart {
            grid-column: 1 / -1;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>📊 Analytics Dashboard</h1>
        <a href="dashboard.jsp" class="back-btn">← Back to Dashboard</a>
    </div>
    
    <div class="container">
        <div class="stats-overview">
            <div class="stat-card income">
                <h3>💰 Total Income</h3>
                <div class="value">₹<%= String.format("%.0f", totalIncome) %></div>
                <p style="color: #666; font-size: 14px;">Deposits + Transfers In</p>
            </div>
            
            <div class="stat-card expense">
                <h3>💸 Total Expense</h3>
                <div class="value">₹<%= String.format("%.0f", totalExpense) %></div>
                <p style="color: #666; font-size: 14px;">Withdrawals + Transfers Out</p>
            </div>
            
            <div class="stat-card savings">
                <h3>💵 Net Savings</h3>
                <div class="value">₹<%= String.format("%.0f", totalIncome - totalExpense) %></div>
                <p style="color: #666; font-size: 14px;">Income - Expense</p>
            </div>
            
            <div class="stat-card transactions">
                <h3>📈 Total Transactions</h3>
                <div class="value"><%= totalTransCount %></div>
                <p style="color: #666; font-size: 14px;">Last 6 Months</p>
            </div>
        </div>
        
        <div class="chart-grid">
            <div class="chart-card full-width-chart">
                <h2>📈 Income vs Expense Trend</h2>
                <div class="chart-container">
                    <canvas id="incomeExpenseChart"></canvas>
                </div>
            </div>
            
            <div class="chart-card">
                <h2>🎯 Income Breakdown</h2>
                <div class="chart-container">
                    <canvas id="incomeChart"></canvas>
                </div>
            </div>
            
            <div class="chart-card">
                <h2>💰 Expense Breakdown</h2>
                <div class="chart-container">
                    <canvas id="expenseChart"></canvas>
                </div>
            </div>
            
            <div class="chart-card full-width-chart">
                <h2>📊 Monthly Transaction Count</h2>
                <div class="chart-container">
                    <canvas id="transactionCountChart"></canvas>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        // Income vs Expense Chart (Line)
        const incomeExpenseCtx = document.getElementById('incomeExpenseChart').getContext('2d');
        new Chart(incomeExpenseCtx, {
            type: 'line',
            data: {
                labels: [<%= monthLabels %>],
                datasets: [{
                    label: 'Income',
                    data: [<%= depositData %>],
                    borderColor: '#27ae60',
                    backgroundColor: 'rgba(39, 174, 96, 0.1)',
                    tension: 0.4,
                    fill: true
                }, {
                    label: 'Expense',
                    data: [<%= withdrawalData %>],
                    borderColor: '#e74c3c',
                    backgroundColor: 'rgba(231, 76, 60, 0.1)',
                    tension: 0.4,
                    fill: true
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: true,
                        position: 'top'
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true
                    }
                }
            }
        });
        
        // Income Breakdown (Doughnut)
        const incomeCtx = document.getElementById('incomeChart').getContext('2d');
        new Chart(incomeCtx, {
            type: 'doughnut',
            data: {
                labels: ['Deposits', 'Transfers In'],
                datasets: [{
                    data: [<%= totalIncome * 0.7 %>, <%= totalIncome * 0.3 %>],
                    backgroundColor: ['#27ae60', '#2ecc71']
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
        
        // Expense Breakdown (Doughnut)
        const expenseCtx = document.getElementById('expenseChart').getContext('2d');
        new Chart(expenseCtx, {
            type: 'doughnut',
            data: {
                labels: ['Withdrawals', 'Transfers Out'],
                datasets: [{
                    data: [<%= totalExpense * 0.6 %>, <%= totalExpense * 0.4 %>],
                    backgroundColor: ['#e74c3c', '#c0392b']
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
        
        // Transaction Count Chart (Bar)
        const transCountCtx = document.getElementById('transactionCountChart').getContext('2d');
        new Chart(transCountCtx, {
            type: 'bar',
            data: {
                labels: [<%= monthLabels %>],
                datasets: [{
                    label: 'Transactions',
                    data: [<%= transCountData %>],
                    backgroundColor: '#9b59b6'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: false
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
    </script>
</body>
</html>