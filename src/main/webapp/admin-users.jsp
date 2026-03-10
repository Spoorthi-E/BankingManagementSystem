<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.bank.util.DBConnection" %>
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
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Users - Admin Dashboard</title>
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
        
        .users-card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .users-card h2 {
            color: #333;
            margin-bottom: 20px;
        }
        
        .users-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .users-table th {
            background: #e74c3c;
            color: white;
            padding: 15px;
            text-align: left;
            font-weight: 600;
        }
        
        .users-table td {
            padding: 15px;
            border-bottom: 1px solid #eee;
            color: #666;
        }
        
        .users-table tr:hover {
            background: #f9f9f9;
        }
        
        .badge {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .badge-active {
            background: #e8f5e9;
            color: #2e7d32;
        }
        
        .badge-inactive {
            background: #ffebee;
            color: #c62828;
        }
        
        .badge-admin {
            background: #e3f2fd;
            color: #1565c0;
        }
        
        .badge-customer {
            background: #f3e5f5;
            color: #7b1fa2;
        }
        
        .btn-action {
            padding: 8px 15px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
            font-size: 12px;
            margin-right: 5px;
        }
        
        .btn-view {
            background: #2196F3;
            color: white;
        }
        
        .btn-toggle {
            background: #ff9800;
            color: white;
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
        <h1>👥 Manage Users</h1>
        <a href="admin-dashboard.jsp" class="back-btn">← Back to Admin Dashboard</a>
    </div>
    
    <div class="container">
        <div class="users-card">
            <h2>All System Users</h2>
            
            <% 
                String success = request.getParameter("success");
                if (success != null) {
            %>
                <div class="success-message">
                    ✅ User status updated successfully!
                </div>
            <% } %>
            
            <div style="margin-bottom: 20px;">
   				 <input type="text" id="userSearch" placeholder="🔍 Search by name, username, email, or phone..." 
           style="width: 100%; padding: 15px; border: 1px solid #ddd; border-radius: 8px; font-size: 14px;"
           onkeyup="searchUsers()">
			</div>
            <table class="users-table">
                <thead>
                    <tr>
                        <th>User ID</th>
                        <th>Username</th>
                        <th>Full Name</th>
                        <th>Email</th>
                        <th>Phone</th>
                        <th>Role</th>
                        <th>Status</th>
                        <th>Created</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                    try {
                        Connection conn = DBConnection.getConnection();
                        String sql = "SELECT * FROM users ORDER BY created_at DESC";
                        PreparedStatement stmt = conn.prepareStatement(sql);
                        ResultSet rs = stmt.executeQuery();
                        
                        while (rs.next()) {
                            int userId = rs.getInt("user_id");
                            String username = rs.getString("username");
                            String fullName = rs.getString("full_name");
                            String email = rs.getString("email");
                            String phone = rs.getString("phone_number");
                            String userRole = rs.getString("role");
                            boolean isActive = rs.getBoolean("is_active");
                            String createdAt = rs.getString("created_at");
                    %>
                        <tr>
                            <td>#<%= userId %></td>
                            <td><strong><%= username %></strong></td>
                            <td><%= fullName %></td>
                            <td><%= email %></td>
                            <td><%= phone %></td>
                            <td>
                                <span class="badge <%= "ADMIN".equals(userRole) ? "badge-admin" : "badge-customer" %>">
                                    <%= userRole %>
                                </span>
                            </td>
                            <td>
                                <span class="badge <%= isActive ? "badge-active" : "badge-inactive" %>">
                                    <%= isActive ? "Active" : "Inactive" %>
                                </span>
                            </td>
                            <td><%= createdAt.substring(0, 10) %></td>
                            <td>
                                <a href="admin-user-details.jsp?userId=<%= userId %>" class="btn-action btn-view">👁️ View</a>
                                <% if (!"ADMIN".equals(userRole)) { %>
                                <form action="ToggleUserStatusServlet" method="post" style="display: inline;">
                                    <input type="hidden" name="userId" value="<%= userId %>">
                                    <input type="hidden" name="currentStatus" value="<%= isActive %>">
                                    <button type="submit" class="btn-action btn-toggle">
                                        <%= isActive ? "🔒 Deactivate" : "✅ Activate" %>
                                    </button>
                                </form>
                                <% } %>
                            </td>
                        </tr>
                    <%
                        }
                        
                        rs.close();
                        stmt.close();
                        conn.close();
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                    %>
                </tbody>
            </table>
        </div>
    </div>
    <script>
function searchUsers() {
    const input = document.getElementById('userSearch');
    const filter = input.value.toLowerCase();
    const table = document.querySelector('.users-table');
    const rows = table.getElementsByTagName('tr');
    
    for (let i = 1; i < rows.length; i++) {
        const row = rows[i];
        const cells = row.getElementsByTagName('td');
        let found = false;
        
        for (let j = 0; j < cells.length; j++) {
            const cell = cells[j];
            if (cell) {
                const textValue = cell.textContent || cell.innerText;
                if (textValue.toLowerCase().indexOf(filter) > -1) {
                    found = true;
                    break;
                }
            }
        }
        
        if (found) {
            row.style.display = '';
        } else {
            row.style.display = 'none';
        }
    }
}
</script>
</body>
</html>