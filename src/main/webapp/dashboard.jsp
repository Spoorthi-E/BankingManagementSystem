<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.bank.util.DBConnection" %>
<%
    // Check if user is logged in
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String username = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");
    Integer userId = (Integer) session.getAttribute("userId");
    
    // Get user's full name and account count
    String fullName = "";
    int accountCount = 0;
    double totalBalance = 0.0;
    
    try {
        Connection conn = DBConnection.getConnection();
        
        // Get full name
        String userSql = "SELECT full_name FROM users WHERE user_id = ?";
        PreparedStatement userStmt = conn.prepareStatement(userSql);
        userStmt.setInt(1, userId);
        ResultSet userRs = userStmt.executeQuery();
        if (userRs.next()) {
            fullName = userRs.getString("full_name");
        }
        userRs.close();
        userStmt.close();
        
        // Get account statistics
        String statsSql = "SELECT COUNT(*) as count, COALESCE(SUM(balance), 0) as total FROM accounts WHERE user_id = ? AND status = 'ACTIVE'";
        PreparedStatement statsStmt = conn.prepareStatement(statsSql);
        statsStmt.setInt(1, userId);
        ResultSet statsRs = statsStmt.executeQuery();
        if (statsRs.next()) {
            accountCount = statsRs.getInt("count");
            totalBalance = statsRs.getDouble("total");
        }
        statsRs.close();
        statsStmt.close();
        conn.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Dashboard - Banking System</title>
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
        
        .user-info {
            display: flex;
            align-items: center;
            gap: 20px;
        }
        
        .logout-btn {
            background: white;
            color: #667eea;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
            text-decoration: none;
        }
        
        .logout-btn:hover {
            background: #f0f0f0;
        }
        
        .container {
            max-width: 1200px;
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
            font-size: 28px;
            margin-bottom: 5px;
        }
        
        .welcome-card p {
            color: #666;
            font-size: 14px;
        }
        
        .badge {
            display: inline-block;
            background: #667eea;
            color: white;
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            margin-left: 10px;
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
            color: #333;
            font-size: 32px;
            font-weight: 700;
        }
        
        .stat-card.balance .value {
            color: #4caf50;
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
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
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
        
        .accounts-section {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .accounts-section h3 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .no-accounts {
            text-align: center;
            padding: 40px;
            color: #666;
        }
        
        .account-card {
            background: #f9f9f9;
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 15px;
            border-left: 4px solid #667eea;
        }

        .account-card:hover {
            background: #f0f4ff;
            transform: translateY(-2px);
            transition: all 0.3s;
        }
        
        .account-card h4 {
            color: #333;
            margin-bottom: 10px;
        }
        
        .account-details {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .account-number {
            color: #666;
            font-size: 14px;
        }
        
        .account-balance {
            color: #4caf50;
            font-size: 24px;
            font-weight: 700;
        }
    </style>
    <style>
    /* Toast Notification Styles */
    .toast {
        position: fixed;
        top: 20px;
        right: 20px;
        background: white;
        padding: 20px 30px;
        border-radius: 10px;
        box-shadow: 0 5px 20px rgba(0,0,0,0.3);
        display: flex;
        align-items: center;
        gap: 15px;
        z-index: 9999;
        animation: slideIn 0.3s ease-out;
        max-width: 400px;
    }
    
    .toast.success {
        border-left: 5px solid #27ae60;
    }
    
    .toast.error {
        border-left: 5px solid #e74c3c;
    }
    
    .toast.info {
        border-left: 5px solid #3498db;
    }
    
    .toast-icon {
        font-size: 32px;
    }
    
    .toast-content {
        flex: 1;
    }
    
    .toast-title {
        font-weight: 700;
        color: #333;
        margin-bottom: 5px;
    }
    
    .toast-message {
        color: #666;
        font-size: 14px;
    }
    
    .toast-close {
        background: none;
        border: none;
        font-size: 24px;
        color: #999;
        cursor: pointer;
        padding: 0;
        width: 30px;
        height: 30px;
    }
    
    @keyframes slideIn {
        from {
            transform: translateX(400px);
            opacity: 0;
        }
        to {
            transform: translateX(0);
            opacity: 1;
        }
    }
    
    @keyframes slideOut {
        from {
            transform: translateX(0);
            opacity: 1;
        }
        to {
            transform: translateX(400px);
            opacity: 0;
        }
    }
    
    /* Loading Spinner */
    .loading-overlay {
        position: fixed;
        top: 0;
        left: 0;
        width: 100%;
        height: 100%;
        background: rgba(0,0,0,0.5);
        display: none;
        justify-content: center;
        align-items: center;
        z-index: 10000;
    }
    
    .spinner {
        width: 50px;
        height: 50px;
        border: 5px solid rgba(255,255,255,0.3);
        border-top: 5px solid white;
        border-radius: 50%;
        animation: spin 1s linear infinite;
    }
    
    @keyframes spin {
        0% { transform: rotate(0deg); }
        100% { transform: rotate(360deg); }
    }
</style>
</head>
<body>
    <div class="navbar">
        <h1>🏦 Banking System</h1>
        <div class="user-info">
            <div style="text-align: right;">
                <div>
                    <span>Welcome, <strong><%= fullName %></strong> <span class="badge"><%= role %></span></span>
                </div>
                <div style="font-size: 11px; color: rgba(255,255,255,0.8); margin-top: 3px;">
                    Last login: <%= new java.text.SimpleDateFormat("dd-MMM-yyyy hh:mm a").format(new java.util.Date()) %>
                </div>
            </div>
            <a href="profile.jsp" class="logout-btn" style="margin-right: 10px;">👤 Profile</a>
            <a href="logout.jsp" class="logout-btn">Logout</a>
        </div>
    </div>
    
    <div class="container">
        <div class="welcome-card">
            <h2>Welcome Back, <%= fullName %>!</h2>
            <p>Manage your accounts and transactions</p>
        </div>
        
        <% 
            String accountCreated = request.getParameter("account");
            if (accountCreated != null && accountCreated.equals("created")) {
        %>
            <div style="background: #e8f5e9; color: #2e7d32; padding: 15px; border-radius: 5px; margin-bottom: 20px; text-align: center;">
                ✅ Account created successfully!
            </div>
        <% } %>
        
        <div class="stats-grid">
            <div class="stat-card">
                <h3>Total Accounts</h3>
                <div class="value"><%= accountCount %></div>
            </div>
            <div class="stat-card balance">
                <h3>Total Balance</h3>
                <div class="value">₹<%= String.format("%.2f", totalBalance) %></div>
            </div>
        </div>
        
        <div class="quick-actions">
            <h3>Quick Actions</h3>
            <div class="action-buttons">
                <a href="create-account.jsp" class="action-btn">➕ Create New Account</a>
                <a href="deposit.jsp" class="action-btn">💰 Deposit Money</a>
                <a href="withdraw.jsp" class="action-btn">💸 Withdraw Money</a>
                <a href="transfer.jsp" class="action-btn">🔄 Transfer Funds</a>
                <a href="transaction-history.jsp" class="action-btn">📜 Transaction History</a>
                <a href="manage-beneficiaries.jsp" class="action-btn">👥 Manage Beneficiaries</a>
                <a href="analytics.jsp" class="action-btn">📊 Analytics</a>
            </div>
        </div>
        
        <!-- Recent Transactions Widget -->
        <div style="background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); margin-bottom: 30px;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                <h3 style="color: #333; margin: 0;">📜 Recent Transactions</h3>
                <a href="transaction-history.jsp" style="color: #667eea; text-decoration: none; font-weight: 600; font-size: 14px;">View All →</a>
            </div>
            
            <%
            try {
                Connection connTrans = DBConnection.getConnection();
                String transSql = "SELECT t.*, a.account_number, a.account_type " +
                                 "FROM transactions t " +
                                 "INNER JOIN accounts a ON t.account_id = a.account_id " +
                                 "WHERE a.user_id = ? " +
                                 "ORDER BY t.transaction_date DESC LIMIT 5";
                PreparedStatement transStmt = connTrans.prepareStatement(transSql);
                transStmt.setInt(1, userId);
                ResultSet transRs = transStmt.executeQuery();
                
                boolean hasTransactions = false;
                while (transRs.next()) {
                    hasTransactions = true;
                    String transType = transRs.getString("transaction_type");
                    double amount = transRs.getDouble("amount");
                    String description = transRs.getString("description");
                    String transDate = transRs.getString("transaction_date");
                    String accountNumber = transRs.getString("account_number");
                    
                    String typeColor = "#667eea";
                    String amountPrefix = "";
                    String amountColor = "#333";
                    
                    if ("DEPOSIT".equals(transType) || "TRANSFER_IN".equals(transType)) {
                        typeColor = "#27ae60";
                        amountPrefix = "+";
                        amountColor = "#27ae60";
                    } else if ("WITHDRAWAL".equals(transType) || "TRANSFER_OUT".equals(transType)) {
                        typeColor = "#e74c3c";
                        amountPrefix = "-";
                        amountColor = "#e74c3c";
                    }
            %>
                <div style="display: flex; justify-content: space-between; align-items: center; padding: 15px; border-bottom: 1px solid #eee;">
                    <div style="flex: 1;">
                        <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 5px;">
                            <span style="background: <%= typeColor %>; color: white; padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 600;">
                                <%= transType.replace("_", " ") %>
                            </span>
                            <span style="color: #999; font-size: 12px;"><%= transDate.substring(0, 16) %></span>
                        </div>
                        <div style="color: #666; font-size: 14px;"><%= description %></div>
                        <div style="color: #999; font-size: 12px;">A/C: <%= accountNumber %></div>
                    </div>
                    <div style="text-align: right;">
                        <div style="color: <%= amountColor %>; font-size: 18px; font-weight: 700;">
                            <%= amountPrefix %>₹<%= String.format("%.2f", amount) %>
                        </div>
                    </div>
                </div>
            <%
                }
                
                if (!hasTransactions) {
            %>
                <div style="text-align: center; padding: 40px; color: #999;">
                    <p>No transactions yet</p>
                    <p style="font-size: 14px; margin-top: 10px;">Start by making a deposit or transfer!</p>
                </div>
            <%
                }
                
                transRs.close();
                transStmt.close();
                connTrans.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
            %>
        </div>
        
        <div class="accounts-section">
            <h3>My Accounts</h3>
                
            <% 
            try {
                Connection conn = DBConnection.getConnection();
                String sql = "SELECT * FROM accounts WHERE user_id = ? AND status = 'ACTIVE' ORDER BY created_at DESC";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setInt(1, userId);
                ResultSet rs = stmt.executeQuery();
                
                boolean hasAccounts = false;
                while (rs.next()) {
                    hasAccounts = true;
            %>
                <div class="account-card" onclick="window.location.href='account-details.jsp?accountId=<%= rs.getInt("account_id") %>'" style="cursor: pointer;">
                    <h4><%= rs.getString("account_type") %> Account</h4>
                    <div class="account-details">
                        <div>
                            <div class="account-number">Account Number: <strong><%= rs.getString("account_number") %></strong></div>
                            <div class="account-number">Status: <%= rs.getString("status") %></div>
                        </div>
                        <div class="account-balance">₹<%= String.format("%.2f", rs.getDouble("balance")) %></div>
                    </div>
                    <div style="text-align: right; margin-top: 10px; font-size: 14px; color: #667eea;">
                        Click to view details →
                    </div>
                </div>
            <%
                }
                
                if (!hasAccounts) {
            %>
                <div class="no-accounts">
                    <p>You don't have any accounts yet.</p>
                    <p>Create your first account to get started!</p>
                </div>
            <%
                }
                
                rs.close();
                stmt.close();
                conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
            %>
        </div>
    </div>
   <script>
// Session timeout after 30 minutes of inactivity
let timeoutId;
const TIMEOUT_DURATION = 30 * 60 * 1000; // 30 minutes

function resetTimer() {
    clearTimeout(timeoutId);
    timeoutId = setTimeout(() => {
        alert('Your session has expired due to inactivity. You will be redirected to the login page.');
        window.location.href = 'session-timeout.jsp';
    }, TIMEOUT_DURATION);
}

// Reset timer on user activity
window.onload = resetTimer;
document.onmousemove = resetTimer;
document.onkeypress = resetTimer;
document.onclick = resetTimer;
document.onscroll = resetTimer;

// Toast Notification System
// Toast Notification System
function showToast(type, title, message) {
    const toast = document.createElement('div');
    
    // Build color based on type
    let borderColor = '#27ae60'; // success green
    if (type === 'error') borderColor = '#e74c3c'; // error red
    if (type === 'info') borderColor = '#3498db'; // info blue
    
    toast.style.cssText = 'position: fixed; top: 20px; right: 20px; background: white; padding: 20px 30px; border-radius: 10px; box-shadow: 0 10px 40px rgba(0,0,0,0.3); border-left: 5px solid ' + borderColor + '; min-width: 300px; z-index: 99999; animation: slideInToast 0.3s ease-out;';
    
    const icons = { success: '✅', error: '❌', info: 'ℹ️' };
    
    toast.innerHTML = '<div style="display: flex; align-items: start; gap: 15px;">' +
        '<div style="font-size: 32px;">' + icons[type] + '</div>' +
        '<div style="flex: 1;">' +
            '<div style="font-weight: 700; color: #333; margin-bottom: 5px; font-size: 16px;">' + title + '</div>' +
            '<div style="color: #666; font-size: 14px;">' + message + '</div>' +
        '</div>' +
        '<button onclick="this.parentElement.parentElement.remove()" style="background: none; border: none; font-size: 24px; color: #999; cursor: pointer; padding: 0;">×</button>' +
    '</div>';
    
    document.body.appendChild(toast);
    
    setTimeout(function() {
        toast.style.animation = 'slideOutToast 0.3s ease-out';
        setTimeout(function() { toast.remove(); }, 300);
    }, 5000);
}
// Add toast animations to page
const toastStyle = document.createElement('style');
toastStyle.textContent = `
    @keyframes slideInToast {
        from { transform: translateX(400px); opacity: 0; }
        to { transform: translateX(0); opacity: 1; }
    }
    @keyframes slideOutToast {
        from { transform: translateX(0); opacity: 1; }
        to { transform: translateX(400px); opacity: 0; }
    }
`;
document.head.appendChild(toastStyle);

// Check URL parameters for success messages
window.addEventListener('load', function() {
    const params = new URLSearchParams(window.location.search);
    if (params.get('account') === 'created') {
        setTimeout(() => {
            showToast('success', 'Account Created! 🎉', 'Your new account has been created successfully.');
        }, 500);
    }
});

<% 
String successMsg = request.getParameter("success");
if (successMsg != null && successMsg.equals("closed")) {
%>
<div style="background: #fff3cd; color: #856404; padding: 15px; border-radius: 5px; margin-bottom: 20px; text-align: center; border-left: 4px solid #ffc107;">
    🔒 Account closed successfully! It will no longer appear in your accounts list.
</div>
<% } %>

// Loading spinner for action buttons
document.querySelectorAll('.action-btn').forEach(btn => {
    btn.addEventListener('click', function(e) {
        if (!this.href.includes('logout') && !this.href.includes('analytics')) {
            const spinner = document.createElement('div');
            spinner.style.cssText = `
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(0,0,0,0.5);
                display: flex;
                justify-content: center;
                align-items: center;
                z-index: 10000;
            `;
            spinner.innerHTML = '<div style="width: 50px; height: 50px; border: 5px solid rgba(255,255,255,0.3); border-top: 5px solid white; border-radius: 50%; animation: spin 1s linear infinite;"></div>';
            
            const spinStyle = document.createElement('style');
            spinStyle.textContent = '@keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }';
            document.head.appendChild(spinStyle);
            
            document.body.appendChild(spinner);
            setTimeout(() => spinner.remove(), 1000);
        }
    });
});
</script>
</body>
</html>
</body>
</html>