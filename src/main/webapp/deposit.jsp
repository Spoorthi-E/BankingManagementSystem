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
    <title>Deposit Money - Banking System</title>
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
        
        .btn-deposit {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #4caf50 0%, #45a049 100%);
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: transform 0.2s;
        }
        
        .btn-deposit:hover {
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
        <h1>💰 Deposit Money</h1>
        <a href="dashboard.jsp" class="back-btn">← Back to Dashboard</a>
    </div>
    
    <div class="container">
        <div class="form-card">
            <h2>Deposit Funds</h2>
            <p>Add money to your account</p>
            
            <% 
                String error = request.getParameter("error");
                String success = request.getParameter("success");
                
                if (error != null) {
                    String message = "";
                    if (error.equals("noaccounts")) {
                        message = "You don't have any active accounts. Please create an account first.";
                    } else if (error.equals("amount")) {
                        message = "Invalid amount. Minimum deposit is ₹100.";
                    } else {
                        message = "Deposit failed. Please try again.";
                    }
            %>
                <div class="error-message">
                    <%= message %>
                </div>
            <% } %>
            
            <% if (success != null) { %>
                <div class="success-message">
                    ✅ Deposit successful! Amount credited to your account.
                </div>
            <% } %>
            
            <form action="DepositServlet" method="post">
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
                        <p><strong>Current Balance:</strong> <span class="current-balance">₹<span id="accBalance">0.00</span></span></p>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="amount">Deposit Amount (₹)</label>
                    <input type="number" id="amount" name="amount" 
                           min="100" step="0.01" required 
                           placeholder="Enter amount to deposit (minimum ₹100)">
                </div>
                
                <div class="form-group">
                    <label for="description">Description (Optional)</label>
                    <input type="text" id="description" name="description" 
                           placeholder="e.g., Salary, Gift, Savings" maxlength="255">
                </div>
                
                <button type="submit" class="btn-deposit">💰 Deposit Money</button>
            </form>
        </div>
    </div>
    
    <script>
        function updateAccountInfo() {
            const select = document.getElementById('accountId');
            const selectedOption = select.options[select.selectedIndex];
            
            if (selectedOption.value) {
                document.getElementById('accountDetails').style.display = 'block';
                document.getElementById('accNumber').textContent = selectedOption.getAttribute('data-number');
                document.getElementById('accType').textContent = selectedOption.getAttribute('data-type');
                document.getElementById('accBalance').textContent = parseFloat(selectedOption.getAttribute('data-balance')).toFixed(2);
            } else {
                document.getElementById('accountDetails').style.display = 'none';
            }
        }
    </script>
</body>
</html>