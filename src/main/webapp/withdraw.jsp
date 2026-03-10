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
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Withdraw Money - Banking System</title>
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
            max-width: 600px;
            margin: 40px auto;
            padding: 0 20px;
        }
        
        .form-card {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .form-card h2 {
            color: #333;
            margin-bottom: 10px;
        }
        
        .form-card p {
            color: #666;
            margin-bottom: 30px;
        }
        
        .form-group {
            margin-bottom: 25px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #333;
            font-weight: 500;
        }
        
        .form-group select,
        .form-group input {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        
        .form-group select:focus,
        .form-group input:focus {
            outline: none;
            border-color: #667eea;
        }
        
        .account-info {
            background: #f9f9f9;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
        }
        
        .account-info p {
            margin: 5px 0;
            font-size: 14px;
            color: #666;
        }
        
        .account-info strong {
            color: #333;
        }
        
        .current-balance {
            font-size: 24px;
            color: #4caf50;
            font-weight: 700;
        }
        
        .warning-box {
            background: #fff3cd;
            border-left: 4px solid #ffc107;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            font-size: 14px;
            color: #856404;
        }
        
        .btn-withdraw {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #f44336 0%, #d32f2f 100%);
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: transform 0.2s;
        }
        
        .btn-withdraw:hover {
            transform: translateY(-2px);
        }
        
        .error-message {
            background: #fee;
            color: #c33;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            font-size: 14px;
        }
        
        .success-message {
            background: #e8f5e9;
            color: #2e7d32;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>💸 Withdraw Money</h1>
        <a href="dashboard.jsp" class="back-btn">← Back to Dashboard</a>
    </div>
    
    <div class="container">
        <div class="form-card">
            <h2>Withdraw Funds</h2>
            <p>Take money out from your account</p>
            
            <% 
                String error = request.getParameter("error");
                String success = request.getParameter("success");
                
                if (error != null) {
                    String message = "";
                    if (error.equals("noaccounts")) {
                        message = "You don't have any active accounts.";
                    } else if (error.equals("amount")) {
                        message = "Invalid amount. Minimum withdrawal is ₹100.";
                    } else if (error.equals("insufficient")) {
                        message = "Insufficient balance! You don't have enough money in your account.";
                    } else if (error.equals("minbalance")) {
                        message = "Minimum balance of ₹500 must be maintained in the account!";
                    } else {
                        message = "Withdrawal failed. Please try again.";
                    }
            %>
                <div class="error-message">
                    <%= message %>
                </div>
            <% } %>
            
            <% if (success != null) { %>
                <div class="success-message">
                    ✅ Withdrawal successful! Amount debited from your account.
                </div>
            <% } %>
            
            <div class="warning-box">
                ⚠️ <strong>Important:</strong> Minimum balance of ₹500 must be maintained. Minimum withdrawal amount is ₹100.
            </div>
            
            <form action="WithdrawServlet" method="post">
                <div class="form-group">
                    <label for="accountId">Select Account</label>
                    <select id="accountId" name="accountId" required onchange="updateAccountInfo()">
                        <option value="">-- Select Account --</option>
                        <% 
                        try {
                            Connection conn = DBConnection.getConnection();
                            String sql = "SELECT account_id, account_number, account_type, balance FROM accounts WHERE user_id = ? AND status = 'ACTIVE'";
                            PreparedStatement stmt = conn.prepareStatement(sql);
                            stmt.setInt(1, userId);
                            ResultSet rs = stmt.executeQuery();
                            
                            while (rs.next()) {
                                int accountId = rs.getInt("account_id");
                                String accountNumber = rs.getString("account_number");
                                String accountType = rs.getString("account_type");
                                double balance = rs.getDouble("balance");
                        %>
                            <option value="<%= accountId %>" 
                                    data-number="<%= accountNumber %>" 
                                    data-type="<%= accountType %>" 
                                    data-balance="<%= balance %>">
                                <%= accountType %> - <%= accountNumber %>
                            </option>
                        <%
                            }
                            rs.close();
                            stmt.close();
                            conn.close();
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                        %>
                    </select>
                </div>
                
                <div id="accountDetails" style="display: none;">
                    <div class="account-info">
                        <p><strong>Account Number:</strong> <span id="accNumber">-</span></p>
                        <p><strong>Account Type:</strong> <span id="accType">-</span></p>
                        <p><strong>Available Balance:</strong> <span class="current-balance">₹<span id="accBalance">0.00</span></span></p>
                        <p><strong>Maximum Withdrawal:</strong> <span style="color: #f44336; font-weight: 700;">₹<span id="maxWithdraw">0.00</span></span></p>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="amount">Withdrawal Amount (₹)</label>
                    <input type="number" id="amount" name="amount" 
                           min="100" step="0.01" required 
                           placeholder="Enter amount to withdraw (minimum ₹100)">
                </div>
                
                <div class="form-group">
                    <label for="description">Description (Optional)</label>
                    <input type="text" id="description" name="description" 
                           placeholder="e.g., ATM withdrawal, Cash withdrawal" maxlength="255">
                </div>
                
                <button type="submit" class="btn-withdraw">💸 Withdraw Money</button>
            </form>
        </div>
    </div>
    
    <script>
        function updateAccountInfo() {
            const select = document.getElementById('accountId');
            const selectedOption = select.options[select.selectedIndex];
            
            if (selectedOption.value) {
                const balance = parseFloat(selectedOption.getAttribute('data-balance'));
                const maxWithdraw = Math.max(0, balance - 500); // Minimum balance 500
                
                document.getElementById('accountDetails').style.display = 'block';
                document.getElementById('accNumber').textContent = selectedOption.getAttribute('data-number');
                document.getElementById('accType').textContent = selectedOption.getAttribute('data-type');
                document.getElementById('accBalance').textContent = balance.toFixed(2);
                document.getElementById('maxWithdraw').textContent = maxWithdraw.toFixed(2);
                
                // Update amount input max value
                document.getElementById('amount').max = maxWithdraw;
            } else {
                document.getElementById('accountDetails').style.display = 'none';
            }
        }
    </script>
</body>
</html>