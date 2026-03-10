<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.bank.util.DBConnection" %>
<%
    // Check if user is logged in
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Integer userId = (Integer) session.getAttribute("userId");
    String accountIdParam = request.getParameter("accountId");
    
    if (accountIdParam == null) {
        response.sendRedirect("dashboard.jsp");
        return;
    }
    
    int accountId = Integer.parseInt(accountIdParam);
    
    // Account details
    String accountNumber = "";
    String accountType = "";
    double balance = 0.0;
    String status = "";
    String createdAt = "";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Account Details - Banking System</title>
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
            max-width: 1000px;
            margin: 40px auto;
            padding: 0 20px;
        }
        
        .account-header {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }
        
        .account-header h2 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .account-info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
        }
        
        .info-item {
            padding: 15px;
            background: #f9f9f9;
            border-radius: 5px;
        }
        
        .info-item label {
            display: block;
            font-size: 12px;
            color: #666;
            margin-bottom: 5px;
        }
        
        .info-item .value {
            font-size: 18px;
            font-weight: 600;
            color: #333;
        }
        
        .balance-card {
            background: linear-gradient(135deg, #4caf50 0%, #45a049 100%);
            color: white;
            padding: 30px;
            border-radius: 10px;
            text-align: center;
            margin-bottom: 20px;
        }
        
        .balance-card h3 {
            font-size: 16px;
            margin-bottom: 10px;
            opacity: 0.9;
        }
        
        .balance-card .amount {
            font-size: 48px;
            font-weight: 700;
        }
        
        .transactions-section {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .transactions-section h3 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .transaction-item {
            padding: 15px;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .transaction-item:last-child {
            border-bottom: none;
        }
        
        .transaction-details {
            flex: 1;
        }
        
        .transaction-type {
            font-weight: 600;
            color: #333;
            margin-bottom: 5px;
        }
        
        .transaction-desc {
            font-size: 14px;
            color: #666;
        }
        
        .transaction-date {
            font-size: 12px;
            color: #999;
        }
        
        .transaction-amount {
            font-size: 20px;
            font-weight: 700;
            min-width: 150px;
            text-align: right;
        }
        
        .amount-credit {
            color: #4caf50;
        }
        
        .amount-debit {
            color: #f44336;
        }
        
        .no-transactions {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        .status-badge {
            display: inline-block;
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .status-active {
            background: #e8f5e9;
            color: #2e7d32;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>📊 Account Details</h1>
        <a href="dashboard.jsp" class="back-btn">← Back to Dashboard</a>
    </div>
    
    <div class="container">
        <%
        try {
            Connection conn = DBConnection.getConnection();
            
            // Get account details
            String accountSql = "SELECT * FROM accounts WHERE account_id = ? AND user_id = ?";
            PreparedStatement accountStmt = conn.prepareStatement(accountSql);
            accountStmt.setInt(1, accountId);
            accountStmt.setInt(2, userId);
            ResultSet accountRs = accountStmt.executeQuery();
            
            if (accountRs.next()) {
                accountNumber = accountRs.getString("account_number");
                accountType = accountRs.getString("account_type");
                balance = accountRs.getDouble("balance");
                status = accountRs.getString("status");
                createdAt = accountRs.getString("created_at");
        %>
        
        <div class="account-header">
            <h2><%= accountType %> Account</h2>
            <div class="account-info-grid">
                <div class="info-item">
                    <label>Account Number</label>
                    <div class="value"><%= accountNumber %></div>
                </div>
                <div class="info-item">
                    <label>Account Type</label>
                    <div class="value"><%= accountType %></div>
                </div>
                <div class="info-item">
                    <label>Status</label>
                    <div class="value"><span class="status-badge status-active"><%= status %></span></div>
                </div>
                <div class="info-item">
                    <label>Opened On</label>
                    <div class="value"><%= createdAt.substring(0, 10) %></div>
                </div>
            </div>
        </div>
        
        <div class="balance-card">
    		<h3>Current Balance</h3>
    		<div class="amount">₹<%= String.format("%.2f", balance) %></div>
    		<div style="margin-top: 20px;">
        		<a href="GenerateStatementServlet?accountId=<%= accountId %>" 
           		style="background: white; color: #4caf50; padding: 12px 30px; border-radius: 5px; text-decoration: none; font-weight: 600; display: inline-block;">
            	📄 Download Statement (PDF)
        		</a>
    	</div>
		</div>
		<!-- Close Account Button -->
		<!-- Close Account Button -->
<form action="CloseAccountServlet" method="post" style="display: inline; margin-left: 15px;" 
      onsubmit="return confirm('Are you sure you want to close this account? Any remaining balance of ₹<%= String.format("%.2f", balance) %> will be withdrawn and the account will be permanently closed. This action cannot be undone!');">
    <input type="hidden" name="accountId" value="<%= accountId %>">
    <button type="submit" 
            style="background: #e74c3c; color: white; padding: 12px 30px; border: none; border-radius: 5px; font-weight: 600; cursor: pointer;">
        🔒 Close Account
    </button>
</form>
        
        <div class="transactions-section">
            <h3>Recent Transactions</h3>
            
            <%
                // Get transactions for this account
                String transSql = "SELECT * FROM transactions WHERE account_id = ? ORDER BY transaction_date DESC LIMIT 20";
                PreparedStatement transStmt = conn.prepareStatement(transSql);
                transStmt.setInt(1, accountId);
                ResultSet transRs = transStmt.executeQuery();
                
                boolean hasTransactions = false;
                while (transRs.next()) {
                    hasTransactions = true;
                    String transType = transRs.getString("transaction_type");
                    double amount = transRs.getDouble("amount");
                    String description = transRs.getString("description");
                    String transDate = transRs.getString("transaction_date");
                    String refNumber = transRs.getString("reference_number");
                    
                    String amountClass = "";
                    String sign = "";
                    if (transType.equals("DEPOSIT") || transType.equals("TRANSFER_IN")) {
                        amountClass = "amount-credit";
                        sign = "+";
                    } else {
                        amountClass = "amount-debit";
                        sign = "-";
                    }
            %>
            
            <div class="transaction-item">
                <div class="transaction-details">
                    <div class="transaction-type"><%= transType.replace("_", " ") %></div>
                    <div class="transaction-desc"><%= description %></div>
                    <div class="transaction-date"><%= transDate %> | Ref: <%= refNumber %></div>
                </div>
                <div class="transaction-amount <%= amountClass %>">
                    <%= sign %>₹<%= String.format("%.2f", amount) %>
                </div>
            </div>
            
            <%
                }
                
                if (!hasTransactions) {
            %>
                <div class="no-transactions">
                    No transactions yet.
                </div>
            <%
                }
                
                transRs.close();
                transStmt.close();
            %>
            
        </div>
        
        <%
            } else {
        %>
            <div class="account-header">
                <h2>Account Not Found</h2>
                <p>This account does not exist or does not belong to you.</p>
            </div>
        <%
            }
            
            accountRs.close();
            accountStmt.close();
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        %>
    </div>
</body>
</html>