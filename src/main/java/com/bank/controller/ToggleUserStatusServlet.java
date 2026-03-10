package com.bank.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.bank.util.DBConnection;

@WebServlet("/ToggleUserStatusServlet")
public class ToggleUserStatusServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String role = (String) session.getAttribute("role");
        
        // Check if user is admin
        if (!"ADMIN".equals(role)) {
            response.sendRedirect("dashboard.jsp");
            return;
        }
        
        int userId = Integer.parseInt(request.getParameter("userId"));
        boolean currentStatus = Boolean.parseBoolean(request.getParameter("currentStatus"));
        
        Connection conn = null;
        PreparedStatement stmt = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Toggle user status
            String sql = "UPDATE users SET is_active = ? WHERE user_id = ?";
            stmt = conn.prepareStatement(sql);
            stmt.setBoolean(1, !currentStatus);
            stmt.setInt(2, userId);
            
            stmt.executeUpdate();
            
            response.sendRedirect("admin-users.jsp?success=true");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin-users.jsp?error=true");
        } finally {
            try {
                if (stmt != null) stmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}