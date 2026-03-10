package com.bank.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.bank.util.DBConnection;

@WebServlet("/ChangePasswordServlet")
public class ChangePasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        
        // Check if user is logged in
        if (userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        // Validate passwords match
        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect("profile.jsp?error=mismatch");
            return;
        }
        
        // Check if new password is same as current
        if (currentPassword.equals(newPassword)) {
            response.sendRedirect("profile.jsp?error=same");
            return;
        }
        
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Verify current password
            String checkSql = "SELECT password FROM users WHERE user_id = ?";
            stmt = conn.prepareStatement(checkSql);
            stmt.setInt(1, userId);
            rs = stmt.executeQuery();
            
            if (!rs.next()) {
                response.sendRedirect("profile.jsp?error=true");
                return;
            }
            
            String storedPassword = rs.getString("password");
            
            if (!storedPassword.equals(currentPassword)) {
                response.sendRedirect("profile.jsp?error=wrong");
                return;
            }
            
            rs.close();
            stmt.close();
            
            // Update password
            String updateSql = "UPDATE users SET password = ? WHERE user_id = ?";
            stmt = conn.prepareStatement(updateSql);
            stmt.setString(1, newPassword);
            stmt.setInt(2, userId);
            
            int rows = stmt.executeUpdate();
            
            if (rows > 0) {
                response.sendRedirect("profile.jsp?success=password");
            } else {
                response.sendRedirect("profile.jsp?error=true");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("profile.jsp?error=true");
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
