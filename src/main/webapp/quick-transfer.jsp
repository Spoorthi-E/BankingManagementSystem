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
    String toAccountNumber = request.getParameter("accountNumber");
    String beneficiaryName = request.getParameter("name");
    
    if (toAccountNumber == null || toAccountNumber.isEmpty()) {
        response.sendRedirect("manage-beneficiaries.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Quick Transfer - Banking System</title>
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
            max-width: 700px;
            margin: 40px auto;
            padding: 0 20px;
        }
        
        .transfer-card {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .transfer-card h2 {
            color: #333;
            margin-bottom: 10px;
        }
        
        .transfer-card p {
            color: #666;
            margin-bottom: 30px;
        }
        
        .beneficiary-info {
            background: #e3f2fd;
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 30px;
            border-left: 4px solid #2196F3;
        }
        
        .beneficiary-info h3 {
            color: #1565c0;
            margin-bottom: 10px;
        }
        
        .beneficiary-info p {
            color: #0d47a1;
            margin: 5px 0;
            font-size: 14px;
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
            display: none;
        }
        
        .account-info h4 {
            color: #333;
            margin-bottom: 10px;
            font-size: 14px;
        }
        
        .account-info p {
            margin: 5px 0;
            font-size: 14px;
            color: #666;
        }
        
        .current-balance {
            font-size: 20px;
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
        
        .btn-transfer {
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
        
        .btn-transfer:hover {
            transform: translateY(-2px);
        }
        
        .error-message {
            background: #fee;
            color: #c33;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            text-align: center;
        }
        
        .success-message {
            background: #e8f5e9;
            color: #2e7d32;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            text-align: center;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>💸 Quick Transfer</h1>
        <a href="manage-beneficiaries.jsp" class="back-btn">← Back to Beneficiaries</a>
    </div>
    
    <div class="container">
        <div class="transfer-card">
            <h2>Transfer to Beneficiary</h2>
            <p>Send money quickly to your saved beneficiary</p>
            
            <% 
                String error = request.getParameter("error");
                String success = request.getParameter("success");
                
                if (error != null) {
                    String message = "";
                    if (error.equals("noaccounts")) {
                        message = "You don't have any active accounts.";
                    } else if (error.equals("amount")) {
                        message = "Invalid amount. Minimum transfer is ₹100.";
                    } else if (error.equals("insufficient")) {
                        message = "Insufficient balance!";
                    } else if (error.equals("minbalance")) {
                        message = "Minimum balance of ₹500 must be maintained!";
                    } else {
                        message = "Transfer failed. Please try again.";
                    }
            %>
                <div class="error-message"><%= message %></div>
            <% } %>
            
            <% if (success != null) { %>
                <div class="success-message">
                    ✅ Transfer successful! Money sent to <%= beneficiaryName %>.
                </div>
            <% } %>
            
            <div class="beneficiary-info">
                <h3>📤 Transferring To:</h3>
                <p><strong>Beneficiary:</strong> <%= beneficiaryName %></p>
                <p><strong>Account Number:</strong> <%= toAccountNumber %></p>
            </div>
            
            <div class="warning-box">
                ⚠️ <strong>Important:</strong> Minimum balance of ₹500 must be maintained. Minimum transfer amount is ₹100.
            </div>
            
            <form action="TransferServlet" method="post">
                <input type="hidden" name="toAccountNumber" value="<%= toAccountNumber %>">
                
                <div class="form-group">
                    <label for="fromAccountId">From Your Account</label>
                    <select id="fromAccountId" name="fromAccountId" required onchange="updateAccountInfo()">
                        <option value="">-- Select Your Account --</option>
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
                                <%= accountType %> - <%= accountNumber %> (₹<%= String.format("%.2f", balance) %>)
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
                
                <div id="accountDetails" class="account-info">
                    <h4>📊 Account Details</h4>
                    <p><strong>Account Number:</strong> <span id="fromAccNumber">-</span></p>
                    <p><strong>Account Type:</strong> <span id="fromAccType">-</span></p>
                    <p><strong>Available Balance:</strong> <span class="current-balance">₹<span id="fromAccBalance">0.00</span></span></p>
                    <p><strong>Maximum Transfer:</strong> <span style="color: #f44336; font-weight: 700;">₹<span id="maxTransfer">0.00</span></span></p>
                </div>
                
                <div class="form-group">
                    <label for="amount">Transfer Amount (₹)</label>
                    <input type="number" id="amount" name="amount" 
                           min="100" step="0.01" required 
                           placeholder="Enter amount to transfer (minimum ₹100)">
                </div>
                
                <div class="form-group">
                    <label for="description">Description (Optional)</label>
                    <input type="text" id="description" name="description" 
                           placeholder="e.g., Payment, Loan, Gift" maxlength="255">
                </div>
                
                <button type="submit" class="btn-transfer">💸 Transfer Money</button>
            </form>
        </div>
    </div>
    
    <script>
        function updateAccountInfo() {
            const select = document.getElementById('fromAccountId');
            const selectedOption = select.options[select.selectedIndex];
            
            if (selectedOption.value) {
                const balance = parseFloat(selectedOption.getAttribute('data-balance'));
                const maxTransfer = Math.max(0, balance - 500);
                
                document.getElementById('accountDetails').style.display = 'block';
                document.getElementById('fromAccNumber').textContent = selectedOption.getAttribute('data-number');
                document.getElementById('fromAccType').textContent = selectedOption.getAttribute('data-type');
                document.getElementById('fromAccBalance').textContent = balance.toFixed(2);
                document.getElementById('maxTransfer').textContent = maxTransfer.toFixed(2);
                
                document.getElementById('amount').max = maxTransfer;
            } else {
                document.getElementById('accountDetails').style.display = 'none';
            }
        }
    </script>
</body>
</html>