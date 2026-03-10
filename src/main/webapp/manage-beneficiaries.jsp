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
    <title>Manage Beneficiaries - Banking System</title>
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
        
        .add-beneficiary-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 30px;
        }
        
        .add-beneficiary-card h3 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
        }
        
        .form-group label {
            font-size: 14px;
            color: #666;
            margin-bottom: 5px;
            font-weight: 500;
        }
        
        .form-group input {
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
        }
        
        .form-group input:focus {
            outline: none;
            border-color: #667eea;
        }
        
        .btn-add {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 12px 30px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
            font-size: 16px;
        }
        
        .btn-add:hover {
            transform: translateY(-2px);
            transition: transform 0.2s;
        }
        
        .beneficiaries-list {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .beneficiaries-list h3 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .beneficiary-card {
            background: #f9f9f9;
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 15px;
            border-left: 4px solid #667eea;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .beneficiary-info h4 {
            color: #333;
            margin-bottom: 8px;
        }
        
        .beneficiary-info p {
            color: #666;
            font-size: 14px;
            margin: 3px 0;
        }
        
        .beneficiary-actions {
            display: flex;
            gap: 10px;
        }
        
        .btn-transfer {
            background: #4caf50;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            text-decoration: none;
            font-weight: 600;
        }
        
        .btn-delete {
            background: #f44336;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
        }
        
        .no-beneficiaries {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        .success-message {
            background: #e8f5e9;
            color: #2e7d32;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            text-align: center;
        }
        
        .error-message {
            background: #fee;
            color: #c33;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            text-align: center;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>👥 Manage Beneficiaries</h1>
        <a href="dashboard.jsp" class="back-btn">← Back to Dashboard</a>
    </div>
    
    <div class="container">
        <% 
            String success = request.getParameter("success");
            String error = request.getParameter("error");
            
            if (success != null) {
                String message = "";
                if (success.equals("added")) {
                    message = "✅ Beneficiary added successfully!";
                } else if (success.equals("deleted")) {
                    message = "✅ Beneficiary deleted successfully!";
                }
        %>
            <div class="success-message"><%= message %></div>
        <% } %>
        
        <% if (error != null) {
            String message = "";
            if (error.equals("duplicate")) {
                message = "This beneficiary already exists!";
            } else if (error.equals("invalid")) {
                message = "Invalid account number!";
            } else if (error.equals("self")) {
                message = "Cannot add your own account as beneficiary!";
            } else {
                message = "Something went wrong. Please try again.";
            }
        %>
            <div class="error-message"><%= message %></div>
        <% } %>
        
        <div class="add-beneficiary-card">
            <h3>➕ Add New Beneficiary</h3>
            <form action="AddBeneficiaryServlet" method="post">
                <div class="form-grid">
                    <div class="form-group">
                        <label>Beneficiary Name *</label>
                        <input type="text" name="beneficiaryName" required placeholder="Full name">
                    </div>
                    
                    <div class="form-group">
                        <label>Account Number *</label>
                        <input type="text" name="accountNumber" required placeholder="12-digit account number" pattern="[0-9]{12}" maxlength="12">
                    </div>
                    
                    <div class="form-group">
                        <label>Nick Name (Optional)</label>
                        <input type="text" name="nickName" placeholder="e.g., Mom, Best Friend">
                    </div>
                </div>
                
                <button type="submit" class="btn-add">➕ Add Beneficiary</button>
            </form>
        </div>
        
        <div class="beneficiaries-list">
            <h3>📋 Your Beneficiaries</h3>
            
            <%
            try {
                Connection conn = DBConnection.getConnection();
                String sql = "SELECT * FROM beneficiaries WHERE user_id = ? ORDER BY created_at DESC";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setInt(1, userId);
                ResultSet rs = stmt.executeQuery();
                
                boolean hasBeneficiaries = false;
                while (rs.next()) {
                    hasBeneficiaries = true;
                    int beneficiaryId = rs.getInt("beneficiary_id");
                    String beneficiaryName = rs.getString("beneficiary_name");
                    String accountNumber = rs.getString("account_number");
                    String nickName = rs.getString("nick_name");
                    String accountType = rs.getString("account_type");
            %>
                <div class="beneficiary-card">
                    <div class="beneficiary-info">
                        <h4><%= beneficiaryName %> <% if (nickName != null && !nickName.isEmpty()) { %>(<%= nickName %>)<% } %></h4>
                        <p><strong>Account Number:</strong> <%= accountNumber %></p>
                        <% if (accountType != null && !accountType.isEmpty()) { %>
                            <p><strong>Account Type:</strong> <%= accountType %></p>
                        <% } %>
                    </div>
                    <div class="beneficiary-actions">
                        <a href="quick-transfer.jsp?accountNumber=<%= accountNumber %>&name=<%= beneficiaryName %>" class="btn-transfer">💸 Transfer</a>
                        <form action="DeleteBeneficiaryServlet" method="post" style="display: inline;" onsubmit="return confirm('Are you sure you want to delete this beneficiary?');">
                            <input type="hidden" name="beneficiaryId" value="<%= beneficiaryId %>">
                            <button type="submit" class="btn-delete">🗑️ Delete</button>
                        </form>
                    </div>
                </div>
            <%
                }
                
                if (!hasBeneficiaries) {
            %>
                <div class="no-beneficiaries">
                    <p>You haven't added any beneficiaries yet.</p>
                    <p>Add beneficiaries above for quick and easy transfers!</p>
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
</body>
</html>