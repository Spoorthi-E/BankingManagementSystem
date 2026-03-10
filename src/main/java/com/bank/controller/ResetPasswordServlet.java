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

@WebServlet("/ResetPasswordServlet")
public class ResetPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("reset_username");
        Integer userId = (Integer) session.getAttribute("reset_user_id");
        
        // Check if session is valid
        if (username == null || userId == null) {
            response.sendRedirect("forgot-password.jsp");
            return;
        }
        
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        // Validate passwords match
        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect("reset-password.jsp?error=mismatch");
            return;
        }
        
        Connection conn = null;
        PreparedStatement stmt = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Update password
            String sql = "UPDATE users SET password = ? WHERE user_id = ?";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, newPassword);
            stmt.setInt(2, userId);
            
            int rows = stmt.executeUpdate();
            
            if (rows > 0) {
                // Password reset successful
                // Clear reset session attributes
                session.removeAttribute("reset_username");
                session.removeAttribute("reset_user_id");
                
                // Redirect to login with success message
                response.sendRedirect("login.jsp?reset=success");
            } else {
                response.sendRedirect("reset-password.jsp?error=true");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("reset-password.jsp?error=true");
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