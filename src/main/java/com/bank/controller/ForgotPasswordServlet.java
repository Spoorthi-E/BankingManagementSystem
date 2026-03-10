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

@WebServlet("/ForgotPasswordServlet")
public class ForgotPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String phone = request.getParameter("phone");
        
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Check if user exists with this username and phone number
            String sql = "SELECT user_id, username FROM users WHERE username = ? AND phone_number = ? AND is_active = true";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, username);
            stmt.setString(2, phone);
            
            rs = stmt.executeQuery();
            
            if (rs.next()) {
                // User found - store username in session for password reset
                HttpSession session = request.getSession();
                session.setAttribute("reset_username", rs.getString("username"));
                session.setAttribute("reset_user_id", rs.getInt("user_id"));
                
                // Redirect to reset password page
                response.sendRedirect("reset-password.jsp");
            } else {
                // User not found
                response.sendRedirect("forgot-password.jsp?error=notfound");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("forgot-password.jsp?error=true");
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