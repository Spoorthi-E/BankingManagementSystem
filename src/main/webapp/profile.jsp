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
    String username = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");
    
    // Get user details
    String fullName = "";
    String email = "";
    String phone = "";
    String createdAt = "";
    
    try {
        Connection conn = DBConnection.getConnection();
        String sql = "SELECT * FROM users WHERE user_id = ?";
        PreparedStatement stmt = conn.prepareStatement(sql);
        stmt.setInt(1, userId);
        ResultSet rs = stmt.executeQuery();
        
        if (rs.next()) {
            fullName = rs.getString("full_name");
            email = rs.getString("email");
            phone = rs.getString("phone_number");
            createdAt = rs.getString("created_at");
        }
        
        rs.close();
        stmt.close();
        conn.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Profile - Banking System</title>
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
            max-width: 900px;
            margin: 40px auto;
            padding: 0 20px;
        }
        
        .profile-header {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 20px;
            text-align: center;
        }
        
        .profile-avatar {
            width: 100px;
            height: 100px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 50%;
            margin: 0 auto 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 48px;
            color: white;
        }
        
        .profile-header h2 {
            color: #333;
            margin-bottom: 5px;
        }
        
        .profile-header p {
            color: #666;
        }
        
        .badge {
            display: inline-block;
            background: #667eea;
            color: white;
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            margin-top: 10px;
        }
        
        .profile-sections {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }
        
        .profile-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .profile-card h3 {
            color: #333;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #667eea;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #666;
            font-weight: 500;
            font-size: 14px;
        }
        
        .form-group input {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
        }
        
        .form-group input:focus {
            outline: none;
            border-color: #667eea;
        }
        
        .form-group input[readonly] {
            background: #f9f9f9;
            cursor: not-allowed;
        }
        
        .btn-update {
            width: 100%;
            padding: 12px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: transform 0.2s;
        }
        
        .btn-update:hover {
            transform: translateY(-2px);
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
        
        .info-item {
            display: flex;
            justify-content: space-between;
            padding: 12px 0;
            border-bottom: 1px solid #eee;
        }
        
        .info-item:last-child {
            border-bottom: none;
        }
        
        .info-label {
            color: #666;
            font-size: 14px;
        }
        
        .info-value {
            color: #333;
            font-weight: 600;
        }
        
        @media (max-width: 768px) {
            .profile-sections {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>👤 My Profile</h1>
        <a href="dashboard.jsp" class="back-btn">← Back to Dashboard</a>
    </div>
    
    <div class="container">
        <% 
            String success = request.getParameter("success");
            String error = request.getParameter("error");
            
            if (success != null) {
                String message = "";
                if (success.equals("profile")) {
                    message = "✅ Profile updated successfully!";
                } else if (success.equals("password")) {
                    message = "✅ Password changed successfully!";
                }
        %>
            <div class="success-message"><%= message %></div>
        <% } %>
        
        <% if (error != null) {
            String message = "";
            if (error.equals("mismatch")) {
                message = "New passwords do not match!";
            } else if (error.equals("wrong")) {
                message = "Current password is incorrect!";
            } else if (error.equals("same")) {
                message = "New password must be different from current password!";
            } else {
                message = "Something went wrong. Please try again.";
            }
        %>
            <div class="error-message"><%= message %></div>
        <% } %>
        
        <div class="profile-header">
            <div class="profile-avatar">
                <%= fullName.substring(0, 1).toUpperCase() %>
            </div>
            <h2><%= fullName %></h2>
            <p>@<%= username %></p>
            <span class="badge"><%= role %></span>
        </div>
        
        <div class="profile-sections">
            <!-- Personal Information -->
            <div class="profile-card">
                <h3>📋 Personal Information</h3>
                <form action="UpdateProfileServlet" method="post">
                    <div class="form-group">
                        <label>Full Name</label>
                        <input type="text" name="fullName" value="<%= fullName %>" required>
                    </div>
                    
                    <div class="form-group">
                        <label>Email Address</label>
                        <input type="email" name="email" value="<%= email %>" required>
                    </div>
                    
                    <div class="form-group">
                        <label>Phone Number</label>
                        <input type="tel" name="phone" value="<%= phone %>" required pattern="[0-9]{10}" maxlength="10">
                    </div>
                    
                    <div class="form-group">
                        <label>Username</label>
                        <input type="text" value="<%= username %>" readonly>
                    </div>
                    
                    <button type="submit" class="btn-update">💾 Update Profile</button>
                </form>
            </div>
            
            <!-- Change Password -->
            <div class="profile-card">
                <h3>🔒 Change Password</h3>
                <form action="ChangePasswordServlet" method="post">
                    <div class="form-group">
                        <label>Current Password</label>
                        <input type="password" name="currentPassword" required placeholder="Enter current password">
                    </div>
                    
                    <div class="form-group">
                        <label>New Password</label>
                        <input type="password" name="newPassword" required placeholder="Enter new password" minlength="6">
                    </div>
                    
                    <div class="form-group">
                        <label>Confirm New Password</label>
                        <input type="password" name="confirmPassword" required placeholder="Confirm new password" minlength="6">
                    </div>
                    
                    <button type="submit" class="btn-update">🔑 Change Password</button>
                </form>
            </div>
        </div>
        
        <div class="profile-card" style="margin-top: 20px;">
            <h3>ℹ️ Account Information</h3>
            <div class="info-item">
                <span class="info-label">User ID</span>
                <span class="info-value">#<%= userId %></span>
            </div>
            <div class="info-item">
                <span class="info-label">Account Type</span>
                <span class="info-value"><%= role %></span>
            </div>
            <div class="info-item">
                <span class="info-label">Member Since</span>
                <span class="info-value"><%= createdAt.substring(0, 10) %></span>
            </div>
            <div class="info-item">
                <span class="info-label">Account Status</span>
                <span class="info-value" style="color: #4caf50;">Active</span>
            </div>
        </div>
    </div>
</body>
</html>