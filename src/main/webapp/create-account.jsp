<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account - Banking System</title>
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
        
        .info-box {
            background: #e3f2fd;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            font-size: 14px;
            color: #1976d2;
        }
        
        .btn-create {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: transform 0.2s;
        }
        
        .btn-create:hover {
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
        
        .account-types {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
            margin-bottom: 25px;
        }
        
        .account-type-card {
            border: 2px solid #ddd;
            padding: 20px;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .account-type-card:hover {
            border-color: #667eea;
        }
        
        .account-type-card.selected {
            border-color: #667eea;
            background: #f0f4ff;
        }
        
        .account-type-card h4 {
            color: #333;
            margin-bottom: 5px;
        }
        
        .account-type-card p {
            color: #666;
            font-size: 12px;
            margin: 0;
        }
        
        input[type="radio"] {
            display: none;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>🏦 Create New Account</h1>
        <a href="dashboard.jsp" class="back-btn">← Back to Dashboard</a>
    </div>
    
    <div class="container">
        <div class="form-card">
            <h2>Open a New Bank Account</h2>
            <p>Fill in the details below to create your account</p>
            
            <% 
                String error = request.getParameter("error");
                if (error != null) {
                    String message = "";
                    if (error.equals("insufficient")) {
                        message = "Minimum initial deposit is ₹500 for Savings and ₹1000 for Current account!";
                    } else {
                        message = "Account creation failed. Please try again.";
                    }
            %>
                <div class="error-message">
                    <%= message %>
                </div>
            <% } %>
            
            <div class="info-box">
                ℹ️ Your account number will be automatically generated. Minimum initial deposit: ₹500 (Savings), ₹1000 (Current)
            </div>
            
            <form action="CreateAccountServlet" method="post">
                <div class="form-group">
                    <label>Select Account Type</label>
                    <div class="account-types">
                        <label class="account-type-card" onclick="selectAccountType(this, 'SAVINGS')">
                            <input type="radio" name="accountType" value="SAVINGS" required checked>
                            <h4>💰 Savings Account</h4>
                            <p>For personal savings with interest</p>
                        </label>
                        <label class="account-type-card" onclick="selectAccountType(this, 'CURRENT')">
                            <input type="radio" name="accountType" value="CURRENT" required>
                            <h4>🏢 Current Account</h4>
                            <p>For business transactions</p>
                        </label>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="initialDeposit">Initial Deposit Amount (₹)</label>
                    <input type="number" id="initialDeposit" name="initialDeposit" 
                           min="500" step="0.01" required 
                           placeholder="Enter initial deposit amount">
                </div>
                
                <button type="submit" class="btn-create">Create Account</button>
            </form>
        </div>
    </div>
    
    <script>
        // Select first account type by default
        document.addEventListener('DOMContentLoaded', function() {
            document.querySelector('.account-type-card').classList.add('selected');
        });
        
        function selectAccountType(element, type) {
            // Remove selected class from all cards
            document.querySelectorAll('.account-type-card').forEach(card => {
                card.classList.remove('selected');
            });
            
            // Add selected class to clicked card
            element.classList.add('selected');
            
            // Check the radio button
            element.querySelector('input[type="radio"]').checked = true;
            
            // Update minimum deposit based on account type
            const depositInput = document.getElementById('initialDeposit');
            if (type === 'SAVINGS') {
                depositInput.min = 500;
                depositInput.placeholder = 'Minimum ₹500';
            } else {
                depositInput.min = 1000;
                depositInput.placeholder = 'Minimum ₹1000';
            }
        }
    </script>
</body>
</html>