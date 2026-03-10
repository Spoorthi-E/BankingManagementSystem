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

import com.bank.util.DBConnection;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String fullName = request.getParameter("fullName");
        String username = request.getParameter("username");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        
        // Validate passwords match
        if (!password.equals(confirmPassword)) {
            response.sendRedirect("register.jsp?error=password_mismatch");
            return;
        }
        
        Connection conn = null;
        PreparedStatement checkStmt = null;
        PreparedStatement insertStmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Check if username already exists
         // Check if username already exists
            String checkUserSql = "SELECT username FROM users WHERE username = ?";
            checkStmt = conn.prepareStatement(checkUserSql);
            checkStmt.setString(1, username);
            rs = checkStmt.executeQuery();  // ✅ CORRECT - Use executeQuery() instead
            
            if (rs.next()) {
                response.sendRedirect("register.jsp?error=username");
                return;
            }
            rs.close();
            checkStmt.close();
            
            // Check if phone already exists
            String checkPhoneSql = "SELECT phone_number FROM users WHERE phone_number = ?";
            checkStmt = conn.prepareStatement(checkPhoneSql);
            checkStmt.setString(1, phone);
            rs = checkStmt.executeQuery();
            
            if (rs.next()) {
                response.sendRedirect("register.jsp?error=phone");
                return;
            }
            rs.close();
            checkStmt.close();
            
            // Check if email already exists
            String checkEmailSql = "SELECT email FROM users WHERE email = ?";
            checkStmt = conn.prepareStatement(checkEmailSql);
            checkStmt.setString(1, email);
            rs = checkStmt.executeQuery();
            
            if (rs.next()) {
                response.sendRedirect("register.jsp?error=email");
                return;
            }
            
            // Insert new user
            String insertSql = "INSERT INTO users (username, password, phone_number, email, full_name, role) VALUES (?, ?, ?, ?, ?, 'CUSTOMER')";
            insertStmt = conn.prepareStatement(insertSql);
            insertStmt.setString(1, username);
            insertStmt.setString(2, password);
            insertStmt.setString(3, phone);
            insertStmt.setString(4, email);
            insertStmt.setString(5, fullName);
            
            int rows = insertStmt.executeUpdate();
            
            if (rows > 0) {
                // Registration successful
                response.sendRedirect("login.jsp?registered=true");
            } else {
                response.sendRedirect("register.jsp?error=true");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("register.jsp?error=true");
        } finally {
            try {
                if (rs != null) rs.close();
                if (checkStmt != null) checkStmt.close();
                if (insertStmt != null) insertStmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}